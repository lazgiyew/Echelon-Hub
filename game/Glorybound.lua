--[[
    ECHELON HUB  ·  v2.6
    Tabs: Combat · Lobby
    Combat: Kill, Guard, Approach, Ability, Dash, Boss Dodge, ESP
    Lobby: Auto Train, Auto Rebirth
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")

local lp = Players.LocalPlayer

local theme = {
    bg     = Color3.fromRGB(12, 10, 14),
    bg2    = Color3.fromRGB(18, 14, 18),
    bg3    = Color3.fromRGB(32, 22, 28),
    bg4    = Color3.fromRGB(48, 30, 38),
    text   = Color3.fromRGB(248, 242, 244),
    text2  = Color3.fromRGB(190, 166, 173),
    text3  = Color3.fromRGB(132, 111, 119),
    accent = Color3.fromRGB(225, 42, 58),
    accent2= Color3.fromRGB(160, 30, 48),
    green  = Color3.fromRGB(70, 200, 120),
    border = Color3.fromRGB(112, 42, 55),
    red    = Color3.fromRGB(255, 60, 70),
    yellow = Color3.fromRGB(255, 200, 60),
}

local Settings = {
    masterCombat = false, -- master switch for combat tab
    autoKill = false,
    autoGuard = false,
    autoApproach = false,
    autoAbility = false,
    autoDash = false,
    bossDodge = false,
    enemyESP = false,
    faceTarget = true,
    autoJump = false,
    autoShield = false, -- Gladiator only,

    attackRange = 80,
    guardDistance = 15,
    approachDistance = 14, -- stay closer for hits
    idealFightDist = 10,   -- preferred distance while attacking
    guardSpeed = 28,
    approachSpeed = 24,
    abilityInterval = 1.2,
    attackInterval = 0.12,
    dashHealthPct = 20,
    dashCooldown = 2.0,    -- game dash CD ~2s
    killTarget = "Nearest",
    autoTrain = false,
    autoRebirth = false,
    hitDodge = false,
    autoRevive = true, -- pause combat while Downed
    currentKit = "Unknown",
    autoAttackOnly = false, -- Player tab: attack only, no move
    walkSpeedEnabled = false,
    customWalkSpeed = 20,
    jumpPowerEnabled = false,
    customJumpPower = 50,
    infJump = false,
    playerESP = true,
    playerESPHealth = true,

}

local HubDestroyed = false

-- ===== HELPERS =====
local function tween(obj, props, dur)
    if not obj or not obj.Parent then return end
    pcall(function()
        TweenService:Create(obj, TweenInfo.new(dur or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end)
end

local function corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = obj
    return c
end

local function stroke(obj, col, th, tr)
    local s = Instance.new("UIStroke")
    s.Color = col or theme.border
    s.Thickness = th or 1
    s.Transparency = tr or 0
    s.Parent = obj
    return s
end

local function attachGui(gui)
    local parents = {}
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and h then parents[#parents + 1] = h end
    end
    parents[#parents + 1] = CoreGui
    parents[#parents + 1] = lp:WaitForChild("PlayerGui")
    for _, p in ipairs(parents) do
        if pcall(function() gui.Parent = p end) then return true end
    end
    return false
end

local function getHRP()
    local c = lp.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getHum()
    local c = lp.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

-- Match HUD HP (ContentText)
local function parseHpText(s)
    if not s or s == "" then return nil, nil end
    s = tostring(s):gsub(",", "")
    local a, b = s:match("(%d+%.?%d*)%s*/%s*(%d+%.?%d*)")
    if a and b then return tonumber(a), tonumber(b) end
    local n = s:match("(%d+%.?%d*)")
    if n then return tonumber(n), nil end
    return nil, nil
end

local function getMatchHp()
    local ok, hpLabel = pcall(function()
        return lp.PlayerGui.MatchHUD.Root.Match.MainHealth.Value.Row.Hp
    end)
    if ok and hpLabel then
        local txt = nil
        pcall(function() txt = hpLabel.ContentText end)
        if not txt or txt == "" then pcall(function() txt = hpLabel.Text end) end
        local cur, maxv = parseHpText(txt)
        if cur then
            if not maxv or maxv <= 0 then
                local hum = getHum()
                maxv = hum and hum.MaxHealth or 100
            end
            return cur, maxv, (cur / math.max(maxv, 1)) * 100
        end
    end
    local hum = getHum()
    if hum then
        return hum.Health, hum.MaxHealth, (hum.Health / math.max(hum.MaxHealth, 1)) * 100
    end
    return nil, nil, 100
end

local function getHealthPct()
    local _, _, pct = getMatchHp()
    return pct or 100
end

local function applyPlayerStats()
    local hum = getHum()
    if not hum then return end
    if Settings.walkSpeedEnabled then
        pcall(function()
            hum.WalkSpeed = tonumber(Settings.customWalkSpeed) or 20
        end)
    end
    if Settings.jumpPowerEnabled then
        pcall(function()
            hum.UseJumpPower = true
            hum.JumpPower = tonumber(Settings.customJumpPower) or 50
            hum.JumpHeight = (tonumber(Settings.customJumpPower) or 50) / 5
        end)
    end
end


-- ===== KIT / COMBAT STATE =====
local KIT_IDS = { Gladiator = true, Lancer = true, Archer = true, Berserker = true }

local function detectKit()
    local kit = nil
    pcall(function()
        kit = lp:GetAttribute("Kit")
    end)
    if type(kit) ~= "string" or kit == "" then
        pcall(function()
            local cs = lp:FindFirstChild("ClientState") or lp:FindFirstChild("State")
            if cs and cs:GetAttribute("Kit") then kit = cs:GetAttribute("Kit") end
        end)
    end
    if type(kit) ~= "string" or not KIT_IDS[kit] then
        -- backpack / character tool heuristic
        pcall(function()
            local char = lp.Character
            local bag = lp:FindFirstChild("Backpack")
            local names = {}
            for _, container in ipairs({ char, bag }) do
                if container then
                    for _, t in ipairs(container:GetChildren()) do
                        local n = string.lower(t.Name)
                        if n:find("bow") or n:find("archer") then kit = "Archer"
                        elseif n:find("spear") or n:find("lance") then kit = "Lancer"
                        elseif n:find("axe") or n:find("greatsword") or n:find("berserk") then kit = "Berserker"
                        elseif n:find("gladius") or n:find("sword") or n:find("shield") or n:find("scutum") then
                            if not kit then kit = "Gladiator" end
                        end
                    end
                end
            end
        end)
    end
    if type(kit) == "string" and KIT_IDS[kit] then
        Settings.currentKit = kit
        return kit
    end
    Settings.currentKit = Settings.currentKit or "Unknown"
    return Settings.currentKit
end

local function getCombatState()
    local s = nil
    pcall(function() s = lp:GetAttribute("CombatState") end)
    if type(s) ~= "string" then
        pcall(function()
            local char = lp.Character
            if char then s = char:GetAttribute("CombatState") end
        end)
    end
    return s or "Alive"
end

local function isDowned()
    local s = string.lower(tostring(getCombatState()))
    return s == "downed" or s == "down" or s == "dead" or s == "defeated"
end

local function isCombatActive()
    -- false while Downed (auto revive wait)
    if Settings.autoRevive and isDowned() then
        return false
    end
    return true
end

local function kitCanShield()
    return detectKit() == "Gladiator"
end

local function kitFightDistances()
    local kit = detectKit()
    if kit == "Archer" then
        return {
            ideal = 32,
            approachStop = 28,
            guard = 22,
            attackRange = math.max(Settings.attackRange, 70),
        }
    elseif kit == "Lancer" then
        return {
            ideal = 14,
            approachStop = 12,
            guard = 16,
            attackRange = Settings.attackRange,
        }
    elseif kit == "Berserker" then
        return {
            ideal = 9,
            approachStop = 8,
            guard = 14,
            attackRange = Settings.attackRange,
        }
    else -- Gladiator / unknown
        return {
            ideal = Settings.idealFightDist or 10,
            approachStop = Settings.approachDistance or 14,
            guard = Settings.guardDistance or 15,
            attackRange = Settings.attackRange,
        }
    end
end

task.spawn(function()
    while not HubDestroyed do
        detectKit()
        task.wait(1.0)
    end
end)

pcall(function()
    lp:GetAttributeChangedSignal("Kit"):Connect(function()
        detectKit()
    end)
end)
pcall(function()
    lp:GetAttributeChangedSignal("CombatState"):Connect(function() end)
end)



local function dirTo(a, b)
    local d = b - a
    if d.Magnitude < 0.001 then return Vector3.new(0, 0, -1) end
    return d.Unit
end

local function flatDir(v)
    local f = Vector3.new(v.X, 0, v.Z)
    if f.Magnitude < 0.001 then return Vector3.new(0, 0, -1) end
    return f.Unit
end

local function toVectorArg(v3)
    if type(vector) == "table" and type(vector.create) == "function" then
        return vector.create(v3.X, v3.Y, v3.Z)
    end
    return v3
end

local function lookAnglesToTarget(hrp, targetPos)
    local rel = targetPos - hrp.Position
    local flat = Vector3.new(rel.X, 0, rel.Z)
    local yaw = math.deg(math.atan2(-flat.X, -flat.Z))
    local pitch = math.clamp(math.deg(math.atan2(rel.Y, math.max(flat.Magnitude, 0.01))), -80, 80)
    return pitch, yaw
end

-- ===== ENEMIES =====
local function isAliveEnemy(model)
    if not model or not model:IsA("Model") or model == lp.Character then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end
    local part = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
    if not part then return false end
    return true, part, hum
end

local function collectEnemies()
    local folder = workspace:FindFirstChild("ActiveEnemies")
    if not folder then return {} end
    local list = {}
    for _, child in ipairs(folder:GetChildren()) do
        local ok, part, hum = isAliveEnemy(child)
        if ok then list[#list + 1] = { model = child, part = part, hum = hum } end
    end
    return list
end

local function nearestEnemy(fromPos, list)
    local best, bestDist = nil, math.huge
    for _, e in ipairs(list) do
        local d = (e.part.Position - fromPos).Magnitude
        if d < bestDist then bestDist, best = d, e end
    end
    return best, bestDist
end

-- ===== REMOTES =====
local R = {}
local function refreshRemotes()
    local folder = ReplicatedStorage:FindFirstChild("Remotes")
    if not folder then return end
    for _, n in ipairs({ "Attack", "AbilityCast", "Dash", "HeadLook", "Block", "TrainRep", "TrainStop", "Rebirth" }) do
        R[n] = folder:FindFirstChild(n) or R[n]
    end
end
task.spawn(function()
    while not HubDestroyed do refreshRemotes(); task.wait(2) end
end)

local function doAttack(dir)
    refreshRemotes()
    if not R.Attack then return false end
    return pcall(function() R.Attack:FireServer(10, toVectorArg(dir)) end)
end

local function doAbility(dir)
    refreshRemotes()
    if not R.AbilityCast then return false end
    return pcall(function() R.AbilityCast:FireServer(toVectorArg(dir)) end)
end

local lastDashAt = 0
local function canDash()
    return (tick() - lastDashAt) >= (Settings.dashCooldown or 2)
end

local function pressMobileDash()
    local ok = pcall(function()
        local gui = lp:FindFirstChild("PlayerGui")
        if not gui then return end
        local root = gui:FindFirstChild("MobileActions")
        root = root and root:FindFirstChild("Root")
        local dashBtn = root and root:FindFirstChild("Action_dash")
        if not dashBtn then
            -- deep search
            for _, d in ipairs(gui:GetDescendants()) do
                if d.Name == "Action_dash" then dashBtn = d break end
            end
        end
        if not dashBtn then return end
        if dashBtn:IsA("GuiButton") or dashBtn:IsA("TextButton") or dashBtn:IsA("ImageButton") then
            -- firesignal if available, else Activate
            if type(firesignal) == "function" then
                pcall(firesignal, dashBtn.MouseButton1Click)
                pcall(firesignal, dashBtn.Activated)
            end
            pcall(function() dashBtn:Activate() end)
            -- also try VirtualInputManager style via Input
            pcall(function()
                local vim = game:GetService("VirtualInputManager")
                local pos = dashBtn.AbsolutePosition + dashBtn.AbsoluteSize / 2
                vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
                task.wait(0.03)
                vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
            end)
        end
    end)
    return ok
end

local function pressKeyDash()
    -- PC: Q key
    return pcall(function()
        local vim = game:GetService("VirtualInputManager")
        vim:SendKeyEvent(true, Enum.KeyCode.Q, false, game)
        task.wait(0.04)
        vim:SendKeyEvent(false, Enum.KeyCode.Q, false, game)
    end)
end

local function doDash(dir)
    if not canDash() then return false end
    local ok = false
    -- 1) Mobile action button
    if pressMobileDash() then ok = true end
    -- 2) PC Q
    if pressKeyDash() then ok = true end
    -- 3) Remote fallback
    refreshRemotes()
    if R.Dash then
        local okR = pcall(function()
            R.Dash:FireServer(toVectorArg(flatDir(dir or Vector3.new(0, 0, -1))))
        end)
        ok = ok or okR
    end
    if ok then lastDashAt = tick() end
    return ok
end

local function doBlock(state)
    refreshRemotes()
    if not R.Block then
        local folder = ReplicatedStorage:FindFirstChild("Remotes")
        R.Block = folder and folder:FindFirstChild("Block")
    end
    if not R.Block then return false end
    if state then
        return pcall(function() R.Block:FireServer(true, workspace:GetServerTimeNow()) end)
    else
        return pcall(function() R.Block:FireServer(false) end)
    end
end


local function doHeadLook(pitch, yaw)
    refreshRemotes()
    if not R.HeadLook then return false end
    return pcall(function() R.HeadLook:FireServer(pitch, yaw) end)
end

local function faceEnemy(hrp, targetPos)
    if not Settings.faceTarget or not hrp then return end
    local look = flatDir(targetPos - hrp.Position)
    pcall(function() hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + look) end)
    local pitch, yaw = lookAnglesToTarget(hrp, targetPos)
    doHeadLook(pitch, yaw)
end

-- ===== MOVEMENT =====
local moveBV = nil
local function setMoveVelocity(hrp, vel)
    if not hrp then return end
    if not moveBV or not moveBV.Parent then
        moveBV = Instance.new("BodyVelocity")
        moveBV.MaxForce = Vector3.new(1e5, 0, 1e5)
        moveBV.P = 4000
        moveBV.Parent = hrp
    end
    moveBV.Velocity = Vector3.new(vel.X, 0, vel.Z)
end

local function stopMove()
    if moveBV then pcall(function() moveBV:Destroy() end); moveBV = nil end
end

local function freeMoveDirection(hrp, desiredFlat)
    desiredFlat = flatDir(desiredFlat)
    local origin = hrp.Position + Vector3.new(0, 2, 0)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ex = { lp.Character }
    local folder = workspace:FindFirstChild("ActiveEnemies")
    if folder then ex[#ex + 1] = folder end
    params.FilterDescendantsInstances = ex
    local function blocked(dir, dist)
        return workspace:Raycast(origin, dir * dist, params) ~= nil
    end
    if not blocked(desiredFlat, 3.5) then return desiredFlat end
    local right = flatDir(Vector3.new(-desiredFlat.Z, 0, desiredFlat.X))
    if not blocked(right, 3.2) then return right end
    if not blocked(-right, 3.2) then return -right end
    if not blocked(-desiredFlat, 3.2) then return -desiredFlat end
    local a = math.rad(math.random(0, 359))
    return Vector3.new(math.cos(a), 0, math.sin(a))
end

local function wallCast(hrp, dir, dist)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ex = { lp.Character }
    local folder = workspace:FindFirstChild("ActiveEnemies")
    if folder then ex[#ex + 1] = folder end
    params.FilterDescendantsInstances = ex
    return workspace:Raycast(hrp.Position + Vector3.new(0, 2, 0), flatDir(dir) * dist, params)
end

local function isStuck(hrp)
    local hits = 0
    for i = 0, 7 do
        local a = (i / 8) * math.pi * 2
        if wallCast(hrp, Vector3.new(math.cos(a), 0, math.sin(a)), 2.4) then
            hits += 1
        end
    end
    return hits >= 3
end

-- hard unstuck: push out of wall / teleport slightly
local lastUnstuck = 0
local function forceUnstuck(hrp)
    if not hrp or (tick() - lastUnstuck) < 0.35 then return end
    local openDir = nil
    local bestClear = 0
    for i = 0, 15 do
        local a = (i / 16) * math.pi * 2
        local dir = Vector3.new(math.cos(a), 0, math.sin(a))
        local hit = wallCast(hrp, dir, 6)
        local clear = hit and (hit.Distance or 0) or 6
        if clear > bestClear then
            bestClear = clear
            openDir = dir
        end
    end
    if not openDir then openDir = flatDir(hrp.CFrame.LookVector) end
    -- if surrounded, try upward + open
    pcall(function()
        hrp.CFrame = CFrame.new(hrp.Position + openDir * math.max(2.5, bestClear * 0.6) + Vector3.new(0, 1.5, 0))
    end)
    setMoveVelocity(hrp, openDir * (Settings.guardSpeed + 16))
    lastUnstuck = tick()
end


-- ===== ESP =====
local espGui = Instance.new("ScreenGui")
espGui.Name = "EchelonESP"
espGui.IgnoreGuiInset = true
espGui.ResetOnSpawn = false
attachGui(espGui)
local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "ESP"
ESPFolder.Parent = espGui
local espObjects = {}

local function clearESP(model)
    local e = espObjects[model]
    if e then
        pcall(function() e.billboard:Destroy() end)
        pcall(function() e.box:Destroy() end)
        espObjects[model] = nil
    end
end

local function ensureESP(entry)
    local model, part, hum = entry.model, entry.part, entry.hum
    local data = espObjects[model]
    if not data then
        local bb = Instance.new("BillboardGui")
        bb.AlwaysOnTop = true
        bb.Size = UDim2.fromOffset(120, 40)
        bb.StudsOffset = Vector3.new(0, 3.2, 0)
        bb.Adornee = part
        bb.Parent = ESPFolder
        local nameL = Instance.new("TextLabel")
        nameL.Name = "Name"
        nameL.Size = UDim2.new(1, 0, 0, 16)
        nameL.BackgroundTransparency = 1
        nameL.TextColor3 = theme.accent
        nameL.Font = Enum.Font.GothamBold
        nameL.TextSize = 12
        nameL.TextStrokeTransparency = 0.4
        nameL.Parent = bb
        local hpL = Instance.new("TextLabel")
        hpL.Name = "HP"
        hpL.Size = UDim2.new(1, 0, 0, 14)
        hpL.Position = UDim2.new(0, 0, 0, 16)
        hpL.BackgroundTransparency = 1
        hpL.Font = Enum.Font.Gotham
        hpL.TextSize = 11
        hpL.TextStrokeTransparency = 0.5
        hpL.Parent = bb
        local box = Instance.new("BoxHandleAdornment")
        box.Adornee = part
        box.AlwaysOnTop = true
        box.ZIndex = 5
        box.Size = part.Size + Vector3.new(0.6, 0.6, 0.6)
        box.Color3 = theme.accent
        box.Transparency = 0.65
        box.Parent = ESPFolder
        data = { billboard = bb, box = box, nameL = nameL, hpL = hpL }
        espObjects[model] = data
    end
    data.billboard.Adornee = part
    data.box.Adornee = part
    data.box.Size = part.Size + Vector3.new(0.6, 0.6, 0.6)
    data.nameL.Text = model.Name
    if hum then
        local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
        data.hpL.Text = string.format("%d / %d (%.0f%%)", math.floor(hum.Health), math.floor(hum.MaxHealth), pct * 100)
        data.hpL.TextColor3 = pct > 0.5 and theme.green or (pct > 0.25 and theme.yellow or theme.red)
        data.box.Color3 = pct > 0.5 and theme.accent or theme.red
    else
        data.hpL.Text = "HP ?"
        data.hpL.TextColor3 = theme.text2
    end
end

task.spawn(function()
    while not HubDestroyed do
        if Settings.enemyESP then
            local enemies = collectEnemies()
            local seen = {}
            for _, e in ipairs(enemies) do
                seen[e.model] = true
                pcall(ensureESP, e)
            end
            for m in pairs(espObjects) do
                if not seen[m] or not m.Parent then clearESP(m) end
            end
        else
            for m in pairs(espObjects) do clearESP(m) end
        end
        task.wait(0.2)
    end
end)


-- Player ESP (other humans)
local playerEspObjects = {}
local function clearPlayerESP(plr)
    local e = playerEspObjects[plr]
    if e then
        pcall(function() e.billboard:Destroy() end)
        pcall(function() e.box:Destroy() end)
        playerEspObjects[plr] = nil
    end
end

local function ensurePlayerESP(plr)
    if plr == lp then return end
    local char = plr.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local part = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
    if not part then return end
    if hum and hum.Health <= 0 then clearPlayerESP(plr); return end
    local data = playerEspObjects[plr]
    if not data then
        local bb = Instance.new("BillboardGui")
        bb.AlwaysOnTop = true
        bb.Size = UDim2.fromOffset(130, 42)
        bb.StudsOffset = Vector3.new(0, 3.4, 0)
        bb.Adornee = part
        bb.Parent = ESPFolder
        local nameL = Instance.new("TextLabel")
        nameL.Size = UDim2.new(1, 0, 0, 16)
        nameL.BackgroundTransparency = 1
        nameL.TextColor3 = Color3.fromRGB(120, 190, 255)
        nameL.Font = Enum.Font.GothamBold
        nameL.TextSize = 12
        nameL.TextStrokeTransparency = 0.4
        nameL.Parent = bb
        local hpL = Instance.new("TextLabel")
        hpL.Size = UDim2.new(1, 0, 0, 14)
        hpL.Position = UDim2.new(0, 0, 0, 16)
        hpL.BackgroundTransparency = 1
        hpL.Font = Enum.Font.Gotham
        hpL.TextSize = 11
        hpL.TextStrokeTransparency = 0.5
        hpL.Parent = bb
        local box = Instance.new("BoxHandleAdornment")
        box.Adornee = part
        box.AlwaysOnTop = true
        box.ZIndex = 4
        box.Size = Vector3.new(3.2, 5.5, 3.2)
        box.Color3 = Color3.fromRGB(100, 170, 255)
        box.Transparency = 0.7
        box.Parent = ESPFolder
        data = { billboard = bb, box = box, nameL = nameL, hpL = hpL }
        playerEspObjects[plr] = data
    end
    data.billboard.Adornee = part
    data.box.Adornee = part
    data.nameL.Text = plr.DisplayName or plr.Name
    if Settings.playerESPHealth and hum then
        local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
        data.hpL.Text = string.format("%d / %d (%.0f%%)", math.floor(hum.Health), math.floor(hum.MaxHealth), pct * 100)
        data.hpL.TextColor3 = pct > 0.5 and theme.green or (pct > 0.25 and theme.yellow or theme.red)
        data.hpL.Visible = true
    else
        data.hpL.Visible = false
    end
end

task.spawn(function()
    while not HubDestroyed do
        if Settings.playerESP then
            local seen = {}
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= lp and plr.Character then
                    seen[plr] = true
                    pcall(ensurePlayerESP, plr)
                end
            end
            for plr in pairs(playerEspObjects) do
                if not seen[plr] then clearPlayerESP(plr) end
            end
        else
            for plr in pairs(playerEspObjects) do clearPlayerESP(plr) end
        end
        task.wait(0.25)
    end
end)

-- ===== COMBAT LOOPS =====
task.spawn(function()
    while not HubDestroyed do
        if Settings.autoKill and isCombatActive() then
            local hrp = getHRP()
            if hrp then
                local dists = kitFightDistances()
                local enemies = collectEnemies()
                local range = dists.attackRange
                if Settings.killTarget == "All" then
                    for _, e in ipairs(enemies) do
                        if (e.part.Position - hrp.Position).Magnitude <= range then
                            faceEnemy(hrp, e.part.Position)
                            doAttack(dirTo(hrp.Position, e.part.Position))
                        end
                    end
                else
                    local near, dist = nearestEnemy(hrp.Position, enemies)
                    if near and dist <= range then
                        faceEnemy(hrp, near.part.Position)
                        doAttack(dirTo(hrp.Position, near.part.Position))
                    end
                end
            end
            task.wait(Settings.attackInterval)
        else
            task.wait(0.2)
        end
    end
end)

-- Ability ONLY when enemies exist
task.spawn(function()
    while not HubDestroyed do
        if Settings.autoAbility and isCombatActive() then
            local hrp = getHRP()
            local enemies = collectEnemies()
            if hrp and #enemies > 0 then
                local near = nearestEnemy(hrp.Position, enemies)
                if near then
                    faceEnemy(hrp, near.part.Position)
                    doAbility(dirTo(hrp.Position, near.part.Position))
                end
            end
            task.wait(Settings.abilityInterval)
        else
            task.wait(0.25)
        end
    end
end)

task.spawn(function()
    while not HubDestroyed do
        local hrp, hum = getHRP(), getHum()
        if hrp and hum and hum.Health > 0 and isCombatActive() and (Settings.autoGuard or Settings.autoApproach) then
            local enemies = collectEnemies()
            local near, dist = nearestEnemy(hrp.Position, enemies)
            local desired = nil
            local dists = kitFightDistances()
            local kit = detectKit()
            if kit == "Archer" and near then
                -- Archer: keep long range, never close in
                local safe = dists.guard
                if dist < safe then
                    local away = freeMoveDirection(hrp, hrp.Position - near.part.Position)
                    desired = away * (Settings.guardSpeed + 6)
                    faceEnemy(hrp, near.part.Position)
                elseif Settings.autoApproach and dist > dists.ideal then
                    -- only edge closer to max bow range, still stay far
                    desired = freeMoveDirection(hrp, near.part.Position - hrp.Position) * (Settings.approachSpeed * 0.7)
                    faceEnemy(hrp, near.part.Position)
                end
            elseif Settings.autoGuard and near and dist < dists.guard then
                local flee, n = Vector3.zero, 0
                for _, e in ipairs(enemies) do
                    local offset = hrp.Position - e.part.Position
                    local d = offset.Magnitude
                    if d < dists.guard and d > 0.05 then
                        flee += offset.Unit * ((dists.guard - d) / dists.guard)
                        n += 1
                    end
                end
                if n > 0 and flee.Magnitude > 0.05 then
                    desired = freeMoveDirection(hrp, flee) * Settings.guardSpeed
                end
            elseif Settings.autoApproach and near then
                local ideal = dists.ideal
                if dist > ideal then
                    desired = freeMoveDirection(hrp, near.part.Position - hrp.Position) * Settings.approachSpeed
                    faceEnemy(hrp, near.part.Position)
                elseif dist < ideal * 0.55 and not Settings.autoGuard then
                    desired = freeMoveDirection(hrp, hrp.Position - near.part.Position) * (Settings.approachSpeed * 0.6)
                end
            end
            if isStuck(hrp) then
                forceUnstuck(hrp)
                local escape = freeMoveDirection(hrp, near and (hrp.Position - near.part.Position) or hrp.CFrame.LookVector)
                desired = escape * (Settings.guardSpeed + 12)
            end
            if desired then setMoveVelocity(hrp, desired) else stopMove() end
            task.wait(0.05)
        else
            stopMove()
            task.wait(0.15)
        end
    end
end)

task.spawn(function()
    while not HubDestroyed do
        if isCombatActive() and Settings.autoDash then
            local hrp = getHRP()
            if hrp then
                local pct = getHealthPct()
                if pct <= (Settings.dashHealthPct or 20) then
                    local enemies = collectEnemies()
                    local away = Vector3.zero
                    for _, e in ipairs(enemies) do away += (hrp.Position - e.part.Position) end
                    if away.Magnitude < 0.1 then away = -hrp.CFrame.LookVector end
                    away = freeMoveDirection(hrp, away)
                    doDash(away)
                end
            end
            task.wait(0.15)
        else
            task.wait(0.3)
        end
    end
end)

-- Auto Jump: when taking damage or not progressing (stuck / low momentum)
local lastHpSeen = nil
local lastJump = 0
task.spawn(function()
    while not HubDestroyed do
        if Settings.autoJump then
            local hum = getHum()
            local hrp = getHRP()
            local cur, _, pct = getMatchHp()
            if hum and hrp then
                local needJump = false
                if cur and lastHpSeen and cur < lastHpSeen - 0.5 then
                    needJump = true -- took damage
                end
                if isStuck(hrp) then needJump = true end
                -- low horizontal velocity while trying to fight/move
                local spd = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z).Magnitude
                if (Settings.autoApproach or Settings.autoKill) and spd < 1.2 and collectEnemies()[1] then
                    needJump = true
                end
                if needJump and (tick() - lastJump) > 0.45 then
                    pcall(function()
                        hum.Jump = true
                        hum:ChangeState(Enum.HumanoidStateType.Jumping)
                    end)
                    lastJump = tick()
                end
                if cur then lastHpSeen = cur end
            end
            task.wait(0.1)
        else
            task.wait(0.3)
        end
    end
end)

-- Hit recognition + dodge + auto block
local lastHealthForHit = nil
local lastHitDodge = 0
local blockingUntil = 0
task.spawn(function()
    while not HubDestroyed do
        local hrp = getHRP()
        local curHp = select(1, getMatchHp())
        if hrp and curHp then
            if lastHealthForHit and curHp < lastHealthForHit - 0.8 then
                -- got hit
                local enemies = collectEnemies()
                local near = nearestEnemy(hrp.Position, enemies)
                if Settings.autoShield and kitCanShield() and isCombatActive() then
                    doBlock(true)
                    blockingUntil = tick() + 0.55
                    task.delay(0.55, function()
                        if tick() >= blockingUntil - 0.05 then doBlock(false) end
                    end)
                end
                if Settings.hitDodge and isCombatActive() and near and (tick() - lastHitDodge) > 0.35 then
                    -- strafe perpendicular to attacker
                    local toEnemy = near.part.Position - hrp.Position
                    local side = flatDir(Vector3.new(-toEnemy.Z, 0, toEnemy.X))
                    if math.random() > 0.5 then side = -side end
                    local back = flatDir(hrp.Position - near.part.Position)
                    local mix = flatDir(side * 0.75 + back * 0.35)
                    mix = freeMoveDirection(hrp, mix)
                    setMoveVelocity(hrp, mix * (Settings.guardSpeed + 8))
                    if canDash() then doDash(mix) end
                    lastHitDodge = tick()
                end
            end
            lastHealthForHit = curHp
        end
        task.wait(0.08)
    end
end)

-- Boss Dodge: detect BAG_TargetHighlight / red Highlight (from recorder VFX)
-- When YOU are highlighted (Adornee = character), walk-flee away from nearest threat
local function isTargetHighlight(h)
    if not h or not h:IsA("Highlight") then return false end
    local name = string.lower(h.Name or "")
    if name:find("bag_target", 1, true) or name:find("targethighlight", 1, true) or name:find("target_highlight", 1, true) then
        return true
    end
    -- FillColor pure/near red + outline present (matches recorded props)
    local ok, fill = pcall(function() return h.FillColor end)
    if ok and fill then
        local r, g, b = fill.R, fill.G, fill.B
        if r > 0.85 and g < 0.25 and b < 0.25 then
            return true
        end
        if r > 0.7 and g < 0.35 and b < 0.35 then
            return true
        end
    end
    return false
end

local function findTargetHighlights()
    local hits = {}
    local char = lp.Character
    local function scan(container)
        if not container then return end
        for _, inst in ipairs(container:GetDescendants()) do
            if inst:IsA("Highlight") and isTargetHighlight(inst) then
                local adornee = inst.Adornee
                local onMe = false
                if char and adornee then
                    onMe = (adornee == char) or adornee:IsDescendantOf(char)
                end
                -- also if parented under character
                if char and inst:IsDescendantOf(char) then onMe = true end
                hits[#hits + 1] = { highlight = inst, onMe = onMe, adornee = adornee }
            end
        end
    end
    if char then scan(char) end
    scan(workspace)
    local folder = workspace:FindFirstChild("ActiveEnemies")
    if folder then scan(folder) end
    for _, n in ipairs({ "Effects", "VFX", "Visuals", "Attacks", "Indicators" }) do
        scan(workspace:FindFirstChild(n))
    end
    -- PlayerGui / Core sometimes parents highlights? skip
    return hits
end

local lastBossDodge = 0
task.spawn(function()
    while not HubDestroyed do
        if Settings.bossDodge then
            local hrp = getHRP()
            if hrp and (tick() - lastBossDodge) > 0.12 then
                local hits = findTargetHighlights()
                local danger = false
                for _, h in ipairs(hits) do
                    if h.onMe then
                        danger = true
                        break
                    end
                end
                -- if any red target highlight exists near player footprint, also treat as danger
                if not danger then
                    for _, h in ipairs(hits) do
                        local ad = h.adornee
                        if ad then
                            local pos
                            pcall(function()
                                if ad:IsA("Model") then
                                    local p = ad:FindFirstChild("HumanoidRootPart") or ad.PrimaryPart
                                    pos = p and p.Position
                                elseif ad:IsA("BasePart") then
                                    pos = ad.Position
                                end
                            end)
                            if pos and (pos - hrp.Position).Magnitude < 12 then
                                danger = true
                                break
                            end
                        end
                    end
                end
                if danger then
                    local enemies = collectEnemies()
                    local away = Vector3.zero
                    for _, e in ipairs(enemies) do
                        away = away + (hrp.Position - e.part.Position)
                    end
                    if away.Magnitude < 0.1 then
                        -- no enemies: flee opposite look or random
                        away = -hrp.CFrame.LookVector
                        if away.Magnitude < 0.1 then
                            away = Vector3.new(1, 0, 0)
                        end
                    end
                    away = freeMoveDirection(hrp, away)
                    -- WALK flee (primary), optional dash assist
                    setMoveVelocity(hrp, away * (Settings.guardSpeed + 10))
                    if (tick() - lastBossDodge) > 0.8 then
                        doDash(away)
                    end
                    lastBossDodge = tick()
                end
            end
            task.wait(0.06)
        else
            task.wait(0.25)
        end
    end
end)


-- Continuous wall anti-stuck (many enemies push into walls)
task.spawn(function()
    while not HubDestroyed do
        local hrp = getHRP()
        if hrp and isCombatActive() and (Settings.autoKill or Settings.autoGuard or Settings.autoApproach or Settings.autoAttackOnly) then
            if isStuck(hrp) then
                forceUnstuck(hrp)
            end
            -- if moving into wall, slide
            if moveBV and moveBV.Parent then
                local vel = moveBV.Velocity
                if vel.Magnitude > 1 then
                    local hit = wallCast(hrp, vel, 3)
                    if hit then
                        local slide = freeMoveDirection(hrp, vel)
                        setMoveVelocity(hrp, slide * math.max(vel.Magnitude, Settings.guardSpeed))
                    end
                end
            end
        end
        task.wait(0.08)
    end
end)


-- Player tab: Auto Attack only (no approach/flee)
task.spawn(function()
    while not HubDestroyed do
        if Settings.autoAttackOnly and isCombatActive() then
            local hrp = getHRP()
            if hrp then
                local enemies = collectEnemies()
                local near = nearestEnemy(hrp.Position, enemies)
                if near then
                    local d = dirTo(hrp.Position, near.part.Position)
                    faceEnemy(hrp, near.part.Position)
                    doAttack(d)
                end
            end
            task.wait(Settings.attackInterval)
        else
            task.wait(0.2)
        end
    end
end)


-- Player: walkspeed / jump (force every frame so game scripts cannot reset)
RunService.Heartbeat:Connect(function()
    if HubDestroyed then return end
    if not (Settings.walkSpeedEnabled or Settings.jumpPowerEnabled) then return end
    applyPlayerStats()
end)

lp.CharacterAdded:Connect(function()
    task.wait(0.3)
    applyPlayerStats()
end)

UserInputService.JumpRequest:Connect(function()
    if not Settings.infJump or HubDestroyed then return end
    local hum = getHum()
    if hum then
        pcall(function()
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
            hum.Jump = true
        end)
    end
end)

-- ===== LOBBY / TRAIN (fixed re-toggle) =====
local TrainState = {
    busy = false,
    selectedBarbell = nil,
    selectedPrompt = nil,
    loopId = 0,
    status = "Ready",
}
local lobbyStatusLabel = nil -- set later

local function setLobbyStatus(msg)
    TrainState.status = msg
    if lobbyStatusLabel and lobbyStatusLabel.Parent then
        lobbyStatusLabel.Text = msg
    end
end

local function getLobbyPaths()
    local lobby = workspace:FindFirstChild("Lobby")
    if not lobby then return nil end
    local gym = lobby:FindFirstChild("Gym")
    local barbells = gym and gym:FindFirstChild("Barbells")
    local stations = lobby:FindFirstChild("Stations")
    local shrine = stations and stations:FindFirstChild("RebirthShrine")
    local mars = shrine and shrine:FindFirstChild("MarsStatue")
    return barbells, mars
end

local BARBELL_ORDER = { "B12", "B11", "B10", "B13", "B7", "B8", "B9" }

local function teleportTo(object)
    local root = getHRP()
    if not root or not object or not object.Parent then return false end
    local target
    if object:IsA("Model") then
        target = object:GetPivot()
    elseif object:IsA("BasePart") then
        target = object.CFrame
    else
        return false
    end
    root.CFrame = target + Vector3.new(0, 3, 0)
    return true
end

local function findPrompt(model)
    for _, obj in ipairs(model:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Name == "TrainPrompt" then
            return obj
        end
    end
    return nil
end

local function findTrainingSpot()
    local barbells = select(1, getLobbyPaths())
    if not barbells then return nil, nil end
    for _, name in ipairs(BARBELL_ORDER) do
        local model = barbells:FindFirstChild(name)
        if model then
            local prompt = findPrompt(model)
            if prompt then return model, prompt end
        end
    end
    return nil, nil
end

local function activatePrompt(prompt)
    if not prompt or not prompt.Parent then return false end
    return pcall(function()
        prompt:InputHoldBegin()
        task.wait(prompt.HoldDuration or 0.5)
        prompt:InputHoldEnd()
    end)
end

local function readUI(element)
    if not element then return "" end
    local ok, v = pcall(function() return element.ContentText end)
    if ok and v ~= nil then return tostring(v) end
    ok, v = pcall(function() return element.Text end)
    if ok and v ~= nil then return tostring(v) end
    return ""
end

local function isMax()
    local ok, info = pcall(function()
        return lp.PlayerGui.Training.Root.TrainingPanel.Card.Body.Info
    end)
    if not ok or not info then return false end
    if string.find(readUI(info:FindFirstChild("XPNumbers")), "Max", 1, true) then return true end
    local trainingXP = info:FindFirstChild("TrainingXP")
    if trainingXP and string.find(readUI(trainingXP:FindFirstChild("Label")), "Max", 1, true) then return true end
    return false
end

local function fireTrainRep()
    refreshRemotes()
    if R.TrainRep then pcall(function() R.TrainRep:FireServer(1) end) end
end

local function fireTrainStop()
    refreshRemotes()
    if R.TrainStop then pcall(function() R.TrainStop:FireServer() end) end
end

local function fireRebirth()
    refreshRemotes()
    if R.Rebirth then pcall(function() R.Rebirth:FireServer() end) end
end

local function doRebirth()
    if TrainState.busy or not Settings.autoTrain or not Settings.autoRebirth or HubDestroyed then return end
    TrainState.busy = true
    setLobbyStatus("Stopping training...")
    fireTrainStop()
    task.wait(0.4)
    if HubDestroyed or not Settings.autoTrain then
        TrainState.busy = false
        return
    end
    local _, mars = getLobbyPaths()
    setLobbyStatus("Teleporting to Shrine...")
    if mars then teleportTo(mars) end
    task.wait(0.6)
    if Settings.autoRebirth and Settings.autoTrain and not HubDestroyed then
        setLobbyStatus("Rebirth...")
        fireRebirth()
        task.wait(1)
    end
    if Settings.autoTrain and not HubDestroyed then
        -- re-acquire barbell after rebirth
        TrainState.selectedBarbell, TrainState.selectedPrompt = findTrainingSpot()
        if TrainState.selectedBarbell then
            setLobbyStatus("Returning to training...")
            teleportTo(TrainState.selectedBarbell)
            task.wait(0.5)
            if TrainState.selectedPrompt then
                activatePrompt(TrainState.selectedPrompt)
                task.wait(0.3)
            end
        end
    end
    TrainState.busy = false
    if Settings.autoTrain and not HubDestroyed then
        setLobbyStatus("Training active")
    end
end

local function startTrainLoop()
    TrainState.loopId += 1
    local myId = TrainState.loopId
    task.spawn(function()
        -- always re-setup on start so re-toggle works
        TrainState.selectedBarbell, TrainState.selectedPrompt = nil, nil
        setLobbyStatus("Searching barbell...")
        local model, prompt = findTrainingSpot()
        if not model then
            setLobbyStatus("TrainPrompt not found")
            Settings.autoTrain = false
            return
        end
        if myId ~= TrainState.loopId or not Settings.autoTrain then return end
        TrainState.selectedBarbell, TrainState.selectedPrompt = model, prompt
        setLobbyStatus("Found " .. model.Name)
        teleportTo(model)
        task.wait(0.55)
        if myId ~= TrainState.loopId or not Settings.autoTrain then return end
        activatePrompt(prompt)
        task.wait(0.35)

        while Settings.autoTrain and not HubDestroyed and myId == TrainState.loopId do
            if not TrainState.busy then
                if Settings.autoRebirth and isMax() then
                    doRebirth()
                else
                    fireTrainRep()
                    if TrainState.selectedBarbell then
                        setLobbyStatus("Training: " .. TrainState.selectedBarbell.Name)
                    end
                end
            end
            task.wait(0.15)
        end

        if myId == TrainState.loopId then
            fireTrainStop()
            setLobbyStatus("Training stopped")
        end
    end)
end

local function stopTrainLoop()
    TrainState.loopId += 1 -- invalidate running loop
    Settings.autoTrain = false
    TrainState.busy = false
    fireTrainStop()
    setLobbyStatus("Training disabled")
end

lp.CharacterAdded:Connect(function()
    stopMove()
    for m in pairs(espObjects) do clearESP(m) end
end)

-- ===== GUI (YARHM / Echelon style) =====
local LOGO_ID = "rbxassetid://76750791766189"
local IS_MOBILE = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local GUI_W = IS_MOBILE and 520 or 640
local GUI_H = IS_MOBILE and 400 or 480
local SIDE_W = IS_MOBILE and 100 or 130

local Gui = Instance.new("ScreenGui")
Gui.Name = "EchelonHub"
Gui.IgnoreGuiInset = true
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
attachGui(Gui)

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(GUI_W, GUI_H)
Main.Position = UDim2.new(0.5, -GUI_W / 2, 0.5, -GUI_H / 2)
Main.BackgroundColor3 = theme.bg
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = Gui
corner(Main, 16)
stroke(Main, theme.border, 1.2, 0.35)

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 50)
TitleBar.BackgroundColor3 = theme.bg2
TitleBar.BorderSizePixel = 0
TitleBar.Parent = Main
corner(TitleBar, 16)
local titleFix = Instance.new("Frame")
titleFix.Size = UDim2.new(1, 0, 0, 16)
titleFix.Position = UDim2.new(0, 0, 1, -16)
titleFix.BackgroundColor3 = theme.bg2
titleFix.BorderSizePixel = 0
titleFix.Parent = TitleBar

local Logo = Instance.new("ImageLabel")
Logo.Size = UDim2.new(0, 28, 0, 28)
Logo.Position = UDim2.new(0, 12, 0.5, -14)
Logo.BackgroundTransparency = 1
Logo.Image = LOGO_ID
Logo.ScaleType = Enum.ScaleType.Fit
Logo.Parent = TitleBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0, 160, 1, 0)
Title.Position = UDim2.new(0, 48, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "Echelon Hub"
Title.TextColor3 = theme.text
Title.Font = Enum.Font.GothamBold
Title.TextSize = IS_MOBILE and 14 or 15
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

local Ver = Instance.new("TextLabel")
Ver.Size = UDim2.new(0, 36, 0, 16)
Ver.Position = UDim2.new(0, 200, 0.5, -8)
Ver.BackgroundColor3 = theme.bg4
Ver.Text = "v2.6"
Ver.TextColor3 = theme.accent
Ver.Font = Enum.Font.GothamBold
Ver.TextSize = 10
Ver.Parent = TitleBar
corner(Ver, 4)
stroke(Ver, theme.border, 1, 0.5)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -40, 0.5, -15)
CloseBtn.BackgroundColor3 = theme.bg3
CloseBtn.Text = "×"
CloseBtn.TextColor3 = theme.text2
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 18
CloseBtn.BorderSizePixel = 0
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = TitleBar
corner(CloseBtn, 8)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -74, 0.5, -15)
MinBtn.BackgroundColor3 = theme.bg3
MinBtn.Text = "−"
MinBtn.TextColor3 = theme.text2
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 18
MinBtn.BorderSizePixel = 0
MinBtn.AutoButtonColor = false
MinBtn.Parent = TitleBar
corner(MinBtn, 8)

-- Sidebar
local Side = Instance.new("Frame")
Side.Size = UDim2.new(0, SIDE_W, 1, -58)
Side.Position = UDim2.new(0, 8, 0, 54)
Side.BackgroundColor3 = theme.bg2
Side.BackgroundTransparency = 0.15
Side.BorderSizePixel = 0
Side.Parent = Main
corner(Side, 12)
stroke(Side, theme.border, 1, 0.55)

local TabIndicator = Instance.new("Frame")
TabIndicator.Size = UDim2.new(0, 3, 0, 28)
TabIndicator.Position = UDim2.new(0, 2, 0, 10)
TabIndicator.BackgroundColor3 = theme.accent
TabIndicator.BorderSizePixel = 0
TabIndicator.Parent = Side
corner(TabIndicator, 2)

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -(SIDE_W + 24), 1, -62)
Content.Position = UDim2.new(0, SIDE_W + 16, 0, 54)
Content.BackgroundTransparency = 1
Content.Parent = Main

local function makeTabScroll()
    local s = Instance.new("ScrollingFrame")
    s.Size = UDim2.new(1, 0, 1, 0)
    s.BackgroundTransparency = 1
    s.BorderSizePixel = 0
    s.ScrollBarThickness = 3
    s.ScrollBarImageColor3 = theme.accent
    s.CanvasSize = UDim2.new(0, 0, 0, 0)
    s.Visible = false
    s.Parent = Content
    return s
end

local CombatTab = makeTabScroll()
local PlayerTab = makeTabScroll()
local EspTab = makeTabScroll()
local LobbyTab = makeTabScroll()

local function section(parent, text, y)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -8, 0, 18)
    l.Position = UDim2.new(0, 4, 0, y)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = theme.accent
    l.Font = Enum.Font.GothamBold
    l.TextSize = 11
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return y + 22
end

local ToggleUI = {} -- key -> { set=fn, btn=btn }
local function makeToggle(parent, label, desc, y, key, default)
    if Settings[key] == nil then Settings[key] = default end
    default = Settings[key] and true or false
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 48)
    row.Position = UDim2.new(0, 4, 0, y)
    row.BackgroundColor3 = theme.bg3
    row.BorderSizePixel = 0
    row.Parent = parent
    corner(row, 10)
    stroke(row, theme.border, 1, 0.65)

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -70, 0, 20)
    t.Position = UDim2.new(0, 12, 0, 6)
    t.BackgroundTransparency = 1
    t.Text = label
    t.TextColor3 = theme.text
    t.Font = Enum.Font.GothamBold
    t.TextSize = 12
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = row

    local d = Instance.new("TextLabel")
    d.Size = UDim2.new(1, -70, 0, 16)
    d.Position = UDim2.new(0, 12, 0, 26)
    d.BackgroundTransparency = 1
    d.Text = desc
    d.TextColor3 = theme.text3
    d.Font = Enum.Font.Gotham
    d.TextSize = 10
    d.TextXAlignment = Enum.TextXAlignment.Left
    d.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 46, 0, 24)
    btn.Position = UDim2.new(1, -54, 0.5, -12)
    btn.BackgroundColor3 = default and theme.accent or theme.bg4
    btn.Text = default and "ON" or "OFF"
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.BorderSizePixel = 0
    btn.Parent = row
    corner(btn, 12)

    local function applyVisual(state)
        btn.Text = state and "ON" or "OFF"
        btn.BackgroundColor3 = state and theme.accent or theme.bg4
    end
    local function setToggle(state, fire)
        Settings[key] = state and true or false
        applyVisual(Settings[key])
        if fire == false then return end
        if key == "autoTrain" then
            if Settings[key] then startTrainLoop() else stopTrainLoop() end
        elseif key == "autoGuard" or key == "autoApproach" then
            if not Settings.autoGuard and not Settings.autoApproach then stopMove() end
        elseif key == "masterCombat" then
            local keys = {
                "autoKill","autoGuard","autoApproach","autoAbility","autoDash",
                "bossDodge","autoShield","autoJump","hitDodge",
            }
            for _, k in ipairs(keys) do
                Settings[k] = Settings.masterCombat
                if ToggleUI[k] then ToggleUI[k].set(Settings.masterCombat, false) end
            end
            if not Settings.masterCombat then stopMove() end
        elseif key == "walkSpeedEnabled" or key == "jumpPowerEnabled" then
            applyPlayerStats()
        end
    end
    ToggleUI[key] = { set = setToggle, btn = btn }
    btn.MouseButton1Click:Connect(function()
        setToggle(not Settings[key], true)
    end)
    return y + 56
end

local function makeSlider(parent, label, y, key, minV, maxV, step)
    if Settings[key] == nil then Settings[key] = minV end
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 56)
    row.Position = UDim2.new(0, 4, 0, y)
    row.BackgroundColor3 = theme.bg3
    row.BorderSizePixel = 0
    row.Active = true
    row.Parent = parent
    corner(row, 10)
    stroke(row, theme.border, 1, 0.65)

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(1, -16, 0, 18)
    valLbl.Position = UDim2.new(0, 12, 0, 6)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = label .. ": " .. tostring(Settings[key])
    valLbl.TextColor3 = theme.text
    valLbl.Font = Enum.Font.GothamMedium
    valLbl.TextSize = 11
    valLbl.TextXAlignment = Enum.TextXAlignment.Left
    valLbl.Parent = row

    local bar = Instance.new("TextButton")
    bar.Size = UDim2.new(1, -24, 0, 14)
    bar.Position = UDim2.new(0, 12, 0, 30)
    bar.BackgroundColor3 = theme.bg4
    bar.BorderSizePixel = 0
    bar.Text = ""
    bar.AutoButtonColor = false
    bar.Active = true
    bar.Parent = row
    corner(bar, 7)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(math.clamp((Settings[key] - minV) / math.max(maxV - minV, 1), 0, 1), 0, 1, 0)
    fill.BackgroundColor3 = theme.accent
    fill.BorderSizePixel = 0
    fill.Parent = bar
    corner(fill, 7)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(math.clamp((Settings[key] - minV) / math.max(maxV - minV, 1), 0, 1), 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.ZIndex = 2
    knob.Parent = bar
    corner(knob, 7)

    local dragging = false
    local function setFromX(x)
        local absPos = bar.AbsolutePosition.X
        local absSize = math.max(bar.AbsoluteSize.X, 1)
        local rel = math.clamp((x - absPos) / absSize, 0, 1)
        local v = minV + rel * (maxV - minV)
        if step then v = math.floor(v / step + 0.5) * step end
        v = math.clamp(v, minV, maxV)
        if step and step < 1 then
            v = math.floor(v * 100 + 0.5) / 100
        else
            v = math.floor(v + 0.5)
        end
        Settings[key] = v
        local pct = (v - minV) / math.max(maxV - minV, 1)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, 0, 0.5, 0)
        valLbl.Text = label .. ": " .. tostring(v)
        -- live apply for player stats
        if key == "customWalkSpeed" or key == "customJumpPower" then
            applyPlayerStats()
        end
    end

    local function beginDrag(input)
        dragging = true
        setFromX(input.Position.X)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            beginDrag(input)
        end
    end)
    row.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            -- only if click near bar area
            local yRel = input.Position.Y - row.AbsolutePosition.Y
            if yRel >= 24 then beginDrag(input) end
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return y + 64
end

local function makeDropdown(parent, label, y, key, options)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 44)
    row.Position = UDim2.new(0, 4, 0, y)
    row.BackgroundColor3 = theme.bg3
    row.BorderSizePixel = 0
    row.Parent = parent
    corner(row, 10)
    stroke(row, theme.border, 1, 0.65)
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(0.45, 0, 1, 0)
    t.Position = UDim2.new(0, 12, 0, 0)
    t.BackgroundTransparency = 1
    t.Text = label
    t.TextColor3 = theme.text
    t.Font = Enum.Font.GothamMedium
    t.TextSize = 12
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = row
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 100, 0, 26)
    btn.Position = UDim2.new(1, -112, 0.5, -13)
    btn.BackgroundColor3 = theme.bg4
    btn.Text = tostring(Settings[key])
    btn.TextColor3 = theme.text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.BorderSizePixel = 0
    btn.Parent = row
    corner(btn, 7)
    local idx = 1
    for i, o in ipairs(options) do if o == Settings[key] then idx = i break end end
    btn.MouseButton1Click:Connect(function()
        idx = idx % #options + 1
        Settings[key] = options[idx]
        btn.Text = options[idx]
    end)
    return y + 52
end

-- Combat
do
    local y = 4
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -8, 0, 34)
    status.Position = UDim2.new(0, 4, 0, y)
    status.BackgroundColor3 = theme.bg2
    status.Text = "Enemies: 0  ·  Target: —"
    status.TextColor3 = theme.text2
    status.Font = Enum.Font.Gotham
    status.TextSize = 11
    status.Parent = CombatTab
    corner(status, 9)
    stroke(status, theme.border, 1, 0.55)
    y = y + 42

    y = makeToggle(CombatTab, "Combat", "Master: opens all combat features", y, "masterCombat", false)
    y = section(CombatTab, "COMBAT", y)
    y = makeToggle(CombatTab, "Auto Kill Mob", "Attack + face (HeadLook)", y, "autoKill", false)
    y = makeDropdown(CombatTab, "Kill Mode", y, "killTarget", { "Nearest", "All" })
    y = makeSlider(CombatTab, "Attack Range", y, "attackRange", 10, 200, 5)

    y = section(CombatTab, "MOVEMENT", y)
    y = makeToggle(CombatTab, "Auto Guard", "Flee when enemies close", y, "autoGuard", false)
    y = makeToggle(CombatTab, "Auto Approach", "Move toward enemies", y, "autoApproach", false)

    y = section(CombatTab, "DEFENSE", y)
    y = makeToggle(CombatTab, "Auto Dash", "Mobile Action_dash / PC Q (CD 2s)", y, "autoDash", false)
    y = makeToggle(CombatTab, "Boss Dodge", "Walk-flee on BAG_TargetHighlight", y, "bossDodge", false)
    y = makeToggle(CombatTab, "Hit Dodge", "Strafe when you take damage", y, "hitDodge", true)
    y = makeToggle(CombatTab, "Auto Shield", "Gladiator only — Block on hit", y, "autoShield", false)
    y = makeToggle(CombatTab, "Auto Jump", "Jump on damage / stuck", y, "autoJump", false)
    y = makeToggle(CombatTab, "Auto Revive Wait", "Pause all combat while Downed", y, "autoRevive", true)

    y = section(CombatTab, "ABILITY / ESP", y)
    y = makeToggle(CombatTab, "Auto Ability", "Only while enemies alive", y, "autoAbility", false)
    y = makeToggle(CombatTab, "Enemy ESP", "Name + HP on enemies", y, "enemyESP", true)

    CombatTab.CanvasSize = UDim2.new(0, 0, 0, y + 16)

    task.spawn(function()
        while not HubDestroyed and Gui.Parent do
            local hrp = getHRP()
            local enemies = collectEnemies()
            local name = "—"
            if hrp and #enemies > 0 then
                local n = nearestEnemy(hrp.Position, enemies)
                if n then name = n.model.Name end
            end
            local _, _, hpPct = getMatchHp()
            local kit = detectKit()
            local cs = getCombatState()
            status.Text = string.format("%s | %s | HP %.0f%% | E:%d %s", kit, cs, hpPct or 0, #enemies, name)
            task.wait(0.35)
        end
    end)
end


-- Player tab content
do
    local y = 4
    y = section(PlayerTab, "MOVEMENT", y)
    y = makeToggle(PlayerTab, "WalkSpeed", "Custom character speed", y, "walkSpeedEnabled", false)
    y = makeSlider(PlayerTab, "Speed Value", y, "customWalkSpeed", 8, 60, 1)
    y = makeToggle(PlayerTab, "JumpPower", "Custom jump strength", y, "jumpPowerEnabled", false)
    y = makeSlider(PlayerTab, "Jump Value", y, "customJumpPower", 20, 120, 1)
    y = makeToggle(PlayerTab, "Inf Jump", "Jump in air repeatedly", y, "infJump", false)

    y = section(PlayerTab, "COMBAT SIMPLE", y)
    y = makeToggle(PlayerTab, "Auto Attack", "Only Attack remote — no move/flee", y, "autoAttackOnly", false)

    PlayerTab.CanvasSize = UDim2.new(0, 0, 0, y + 16)
end

-- ESP tab content
do
    local y = 4
    y = section(EspTab, "ESP", y)
    y = makeToggle(EspTab, "Enemy ESP", "ActiveEnemies name + HP", y, "enemyESP", true)
    y = makeToggle(EspTab, "Player ESP", "Other players boxes", y, "playerESP", true)
    y = makeToggle(EspTab, "Player HP", "Show player health text", y, "playerESPHealth", true)
    EspTab.CanvasSize = UDim2.new(0, 0, 0, y + 16)
end

-- Lobby
do
    local y = 4
    lobbyStatusLabel = Instance.new("TextLabel")
    lobbyStatusLabel.Size = UDim2.new(1, -8, 0, 36)
    lobbyStatusLabel.Position = UDim2.new(0, 4, 0, y)
    lobbyStatusLabel.BackgroundColor3 = theme.bg2
    lobbyStatusLabel.Text = "Ready"
    lobbyStatusLabel.TextColor3 = theme.text2
    lobbyStatusLabel.Font = Enum.Font.Gotham
    lobbyStatusLabel.TextSize = 12
    lobbyStatusLabel.Parent = LobbyTab
    corner(lobbyStatusLabel, 9)
    stroke(lobbyStatusLabel, theme.border, 1, 0.55)
    y = y + 44

    y = section(LobbyTab, "GYM", y)
    y = makeToggle(LobbyTab, "Auto Train", "Barbell train (re-toggle safe)", y, "autoTrain", false)
    y = makeToggle(LobbyTab, "Auto Rebirth", "Rebirth at Max then return", y, "autoRebirth", false)

    local info = Instance.new("TextLabel")
    info.Size = UDim2.new(1, -8, 0, 64)
    info.Position = UDim2.new(0, 4, 0, y)
    info.BackgroundColor3 = theme.bg3
    info.Text = "Lobby.Gym.Barbells + TrainRep / TrainStop / Rebirth\nOFF stops loop · ON starts fresh search."
    info.TextColor3 = theme.text3
    info.Font = Enum.Font.Gotham
    info.TextSize = 11
    info.TextWrapped = true
    info.Parent = LobbyTab
    corner(info, 9)
    y = y + 74
    LobbyTab.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- Sidebar tabs with icons (YARHM-like)
local TAB_ICONS = {
    Combat = "rbxassetid://81872698913435",
    Player = "rbxassetid://81589895647169",
    ESP = "rbxassetid://100033680381365",
    Lobby = "rbxassetid://84279202219901",
}

local tabs = {
    { name = "Combat", content = CombatTab, icon = TAB_ICONS.Combat },
    { name = "Player", content = PlayerTab, icon = TAB_ICONS.Player },
    { name = "ESP", content = EspTab, icon = TAB_ICONS.ESP },
    { name = "Lobby", content = LobbyTab, icon = TAB_ICONS.Lobby },
}
local tabBtns = {}
local TAB_H = 40

local function switchTab(entry)
    for _, e in ipairs(tabBtns) do
        local on = e == entry
        e.content.Visible = on
        e.btn.BackgroundTransparency = on and 0.15 or 0.55
        e.btn.BackgroundColor3 = on and theme.bg4 or theme.bg3
        e.lbl.TextColor3 = on and theme.text or theme.text2
        e.icon.ImageColor3 = on and theme.accent or theme.text2
        if on then
            tween(TabIndicator, { Position = UDim2.new(0, 2, 0, (e.index - 1) * TAB_H + 10) }, 0.18)
        end
    end
end

for i, tab in ipairs(tabs) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, TAB_H - 6)
    btn.Position = UDim2.new(0, 5, 0, (i - 1) * TAB_H + 8)
    btn.BackgroundColor3 = theme.bg3
    btn.BackgroundTransparency = 0.55
    btn.Text = ""
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Parent = Side
    corner(btn, 8)

    local ic = Instance.new("ImageLabel")
    ic.Size = UDim2.new(0, 16, 0, 16)
    ic.Position = UDim2.new(0, 8, 0.5, -8)
    ic.BackgroundTransparency = 1
    ic.Image = tab.icon
    ic.ImageColor3 = theme.text2
    ic.Parent = btn

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -30, 1, 0)
    lbl.Position = UDim2.new(0, 28, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = tab.name
    lbl.TextColor3 = theme.text2
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = IS_MOBILE and 11 or 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = btn

    local entry = { btn = btn, lbl = lbl, icon = ic, content = tab.content, index = i }
    tabBtns[#tabBtns + 1] = entry
    btn.MouseButton1Click:Connect(function() switchTab(entry) end)
    btn.MouseEnter:Connect(function()
        if not tab.content.Visible then
            tween(btn, { BackgroundTransparency = 0.3 }, 0.12)
            ic.ImageColor3 = theme.accent
        end
    end)
    btn.MouseLeave:Connect(function()
        if not tab.content.Visible then
            tween(btn, { BackgroundTransparency = 0.55 }, 0.12)
            ic.ImageColor3 = theme.text2
        end
    end)
end
switchTab(tabBtns[1])

local isMin = false
MinBtn.MouseButton1Click:Connect(function()
    isMin = not isMin
    Side.Visible = not isMin
    Content.Visible = not isMin
    Ver.Visible = not isMin
    if isMin then
        MinBtn.Text = "+"
        Title.Text = "Echelon"
        tween(Main, { Size = UDim2.fromOffset(IS_MOBILE and 180 or 200, 50) }, 0.2)
    else
        MinBtn.Text = "−"
        Title.Text = "Echelon Hub"
        tween(Main, { Size = UDim2.fromOffset(GUI_W, GUI_H) }, 0.2)
    end
end)

CloseBtn.MouseButton1Click:Connect(function()
    HubDestroyed = true
    Settings.autoTrain = false
    stopTrainLoop()
    stopMove()
    for m in pairs(espObjects) do clearESP(m) end
    pcall(function() espGui:Destroy() end)
    Gui:Destroy()
end)

-- YARHM drag
do
    local dragging, dragStart, startPos = false, nil, nil
    TitleBar.Active = true
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local x = input.Position.X
            if x >= MinBtn.AbsolutePosition.X then return end
            dragging = true
            dragStart = input.Position
            startPos = Main.Position
        end
    end)
    TitleBar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not dragging or not dragStart or not startPos then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local d = input.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

print("[Echelon] Hub v2.6 loaded")
