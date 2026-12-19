-- ═══════════════════════════════════════════════════════════════════
--  ECHELON OS  -  Expanded control interface
-- ═══════════════════════════════════════════════════════════════════
--  Reload with: _G.__EchelonOSUnload()

if _G.__EchelonOSUnload then pcall(_G.__EchelonOSUnload) _G.__EchelonOSUnload = nil end
_G.__ModernConfigLoaded = false
_G.__ModernConfigLoaded = true

-- Echelon UI Library: all reusable UI components are bundled in this single source.lua.
local ECHELON_UI_RAW = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/library/source.lua"
local EchelonUI = loadstring(game:HttpGet(ECHELON_UI_RAW))()
assert(type(EchelonUI) == "table" and type(EchelonUI.CreateWindow) == "function", "Echelon UI Library failed to load")

local TweenService        = game:GetService("TweenService")
local UserInputService    = game:GetService("UserInputService")
local Players             = game:GetService("Players")
local RunService          = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager") -- skill-check touch input only
local GuiService          = game:GetService("GuiService")
local Lighting            = game:GetService("Lighting")
local ReplicatedStorage   = game:GetService("ReplicatedStorage")
local Teams               = game:GetService("Teams")
local Workspace           = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")
local RemotesRoot = ReplicatedStorage:FindFirstChild("Remotes")

local getConnections = getconnections or get_signal_cons
local hookMeta       = hookmetamethod
local getNameCall    = getnamecallmethod
local newClosure     = newcclosure or function(fn) return fn end
local getGc          = getgc or get_gc_objects
local getHui         = gethui or get_hidden_gui

-- ═══════════════════════════════════════════════════════════════════
--  CONFIG
-- ═══════════════════════════════════════════════════════════════════
local Config = {
    Players = {
        Killer   = {Color = Color3.fromRGB(255, 93, 108)},
        Survivor = {Color = Color3.fromRGB(64, 224, 255)}
    },
    Objects = {
        Generator = {Color = Color3.fromRGB(150, 0, 200)},
        Gate      = {Color = Color3.fromRGB(255, 255, 255)},
        Pallet    = {Color = Color3.fromRGB(74, 255, 181)},
        Window    = {Color = Color3.fromRGB(74, 255, 181)},
        Hook      = {Color = Color3.fromRGB(132, 255, 169)}
    }
}

local Toggles = {
    -- Player ESP
    PlayerESP = true, NameESP = true, DistanceESP = true, HealthESP = false,
    KillerESP = true, MaskESP = true, ChasedESP = true,
    -- Object ESP
    GeneratorESP = true, GenProgress = true, GateESP = true, PalletESP = true,
    WindowESP = true, HookESP = true,
    -- Combat
    AutoParry = false, NoParryCooldown = false, AnimationRecorder = true,
    AntiStun = false, AntiBlind = false,
    SURV_AutoPallet = false,
    SURV_AutoDodgeSpear = false,
    SPEAR_Aimbot = false,
    -- Movement
    NoTurnLimit = false, NoFall = false,
    Moonwalk = false,
    ReverseMoonwalk = false,
    -- World
    Fullbright = true, AntiShake = false,
    -- Leap Trajectory
    LeapTrajectory = false,
    -- Other
    KillerAlert = true, AutoSkillCheck = true,
    AutoWiggle = false, AutoFlee = false, AntiKnockdown = false, FastVault = false,
    AutoStalk = false, AimLockAttack = false, KillerAim = false,
}

local Settings = {
    MoonwalkZigzagSpeed = 50,
    MoonwalkBoostPower  = 1.08,
    FOV = 90,
    FOVEnabled = false,
    ParryDistance = 15,
    ParryFacingSensitivity = 0.7,
    ShiftLock = false,
    InfinityZoom = false,
    AutoPalletDist      = 20,
    AutoDodgeSpearDist  = 40,
    SpearGravity        = 50,
    SpearSpeed          = 100,
    -- Leap Trajectory
    LeapSpeed     = 45,
    LeapUpBoost   = 35,
    LeapTimeStep  = 0.08,
    LeapMaxTime   = 3.0,
    LeapDashRange = 60,
}

local MaskNames = {
    ["Richard"] = "Rooster",  ["Tony"]   = "Tiger",
    ["Brandon"] = "Panther",  ["Cobra"]  = "Cobra",
    ["Richter"] = "Rat",      ["Rabbit"] = "Rabbit",
    ["Alex"]    = "Chainsaw"
}
local MaskColors = {
    ["Richard"] = Color3.fromRGB(255, 0, 0),    ["Tony"]    = Color3.fromRGB(255, 255, 0),
    ["Brandon"] = Color3.fromRGB(160, 32, 240), ["Cobra"]   = Color3.fromRGB(0, 255, 0),
    ["Richter"] = Color3.fromRGB(0, 0, 0),      ["Rabbit"]  = Color3.fromRGB(255, 105, 180),
    ["Alex"]    = Color3.fromRGB(255, 255, 255)
}

local ACCENT      = Color3.fromRGB(0, 162, 255)
local ACCENT_2    = Color3.fromRGB(92, 196, 255)
local BG_DARK     = Color3.fromRGB(7, 7, 7)
local BG_HEAD     = Color3.fromRGB(12, 12, 12)
local BG_ROW      = Color3.fromRGB(19, 19, 19)
local TXT         = Color3.fromRGB(238, 238, 238)
local TRACK_OFF   = Color3.fromRGB(48, 48, 48)
local STROKE_CLR  = Color3.fromRGB(65, 65, 65)

local GUI_W, GUI_H       = 720, 560
local HEADER_H, TABBAR_W = 48, 138

-- Echelon icon atlas (Lucide-style Roblox image ids)
local ICONS_URL = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/misc/icons.lua"
local IconLibrary = {}
pcall(function()
    if game.HttpGet and loadstring then
        local source = game:HttpGet(ICONS_URL)
        local loader = loadstring(source)
        if loader then
            local result = loader()
            if type(result) == "table" then IconLibrary = result end
        end
    end
end)

local function AddIconFallback(imageLabel, glyph)
    if not imageLabel or not imageLabel.Parent then return end
    if imageLabel.Image and imageLabel.Image ~= "" then return end
    local fallback = Instance.new("TextLabel")
    fallback.Name = "IconFallback"
    fallback.Size = imageLabel.Size
    fallback.Position = imageLabel.Position
    fallback.AnchorPoint = imageLabel.AnchorPoint
    fallback.BackgroundTransparency = 1
    fallback.Text = glyph or "◆"
    fallback.TextColor3 = imageLabel.ImageColor3
    fallback.TextScaled = true
    fallback.Font = Enum.Font.GothamBold
    fallback.ZIndex = imageLabel.ZIndex + 1
    fallback.Parent = imageLabel.Parent
end

local MobileControlSize = 78
local MobileEditMode = false
local MobileButtons = {}
local FeatureControls = {}
local KeybindCapture = nil
local GUIHideKey = Enum.KeyCode.LeftAlt
local GUIHideKeyCapture = false
local MobilePositions = {}
local MOBILE_SAVE_FILE = "EchelonHub_MobileButtons.json"
local ACTIVE_MOBILE_COLOR = Color3.fromRGB(0, 132, 220)
local KillerAimKey = Enum.KeyCode.Q
local KillerAimKeyCapture = false
local KillerAimActive = false
local KillerAimTarget = nil
local AimLockTarget = nil
local LastAutoFlee = 0
local LastWiggle = 0
local LastStalk = 0
local AutoStalkConnection = nil
local VaultTracks = setmetatable({}, {__mode = "k"})
local FastVaultSpeed = 1.2
local KillerAnims = {
    ["105374834496520"] = true, ["113255068724446"] = true,
    ["118907603246885"] = true, ["129784271201071"] = true,
    ["117042998468241"] = true, ["122812055447896"] = true,
    ["78935059863801"] = true, ["74968262036854"] = true,
    ["78432063483146"] = true, ["132817836308238"] = true,
    ["133963973694098"] = true, ["111920872708571"] = true,
    ["80411309607666"] = true, ["98163597193511"] = true,
    ["82666958311998"] = true, ["110355011987939"] = true,
    ["139369275981139"] = true, ["135002183282873"] = true,
    ["121216847022485"] = true, ["130593238885843"] = true,
    ["117070354890871"] = true, ["106871536134254"] = true,
    ["138720291317243"] = true,
}

local INACTIVE_MOBILE_COLOR = Color3.fromRGB(91, 87, 84)
local MOBILE_DARK = Color3.fromRGB(31, 23, 19)

local function LoadMobilePositions()
    if type(readfile) ~= "function" or type(isfile) ~= "function" then return end
    pcall(function()
        if isfile(MOBILE_SAVE_FILE) then
            local decoded = game:GetService("HttpService"):JSONDecode(readfile(MOBILE_SAVE_FILE))
            if type(decoded) == "table" then MobilePositions = decoded end
        end
    end)
end

local function SaveMobilePositions()
    if type(writefile) ~= "function" then return false end
    local data = {}
    for key, button in pairs(MobileButtons) do
        if button and button.Parent then
            data[key] = {X = button.AbsolutePosition.X, Y = button.AbsolutePosition.Y}
        end
    end
    local ok = pcall(function()
        writefile(MOBILE_SAVE_FILE, game:GetService("HttpService"):JSONEncode(data))
    end)
    if ok then MobilePositions = data end
    return ok
end
LoadMobilePositions()

local TouchID    = 8822
local ActionPath = "Survivor-mob.Controls.action.check"

local OriginalFOV = Workspace.CurrentCamera and Workspace.CurrentCamera.FieldOfView or 70
local OriginalCameraMaxZoom = LocalPlayer.CameraMaxZoomDistance
local OriginalCameraMinZoom = LocalPlayer.CameraMinZoomDistance
local ShiftLockState = { Active = false, OriginalAutoRotate = nil }

local OriginalLighting = {
    Ambient        = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    Brightness     = Lighting.Brightness,
    ClockTime      = Lighting.ClockTime,
    GlobalShadows  = Lighting.GlobalShadows,
    FogEnd         = Lighting.FogEnd
}

local function Mount(instance)
    if getHui then
        local ok, hui = pcall(getHui)
        if ok and typeof(hui) == "Instance" and pcall(function() instance.Parent = hui end) then return end
    end
    if pcall(function() instance.Parent = game:GetService("CoreGui") end) then return end
    instance.Parent = PlayerGui
end

-- ═══════════════════════════════════════════════════════════════════
--  REMOTES
-- ═══════════════════════════════════════════════════════════════════
local function FindRemote(...)
    if not RemotesRoot then return nil end
    local path = {...}
    local node = RemotesRoot
    for _, name in ipairs(path) do node = node and node:FindFirstChild(name) end
    if node then return node end
    local target = path[#path]
    local hits = {}
    for _, desc in ipairs(RemotesRoot:GetDescendants()) do
        if desc.Name == target and (desc:IsA("RemoteEvent") or desc:IsA("RemoteFunction") or desc:IsA("BindableEvent")) then
            table.insert(hits, desc)
        end
    end
    if #hits == 1 then return hits[1] end
    return nil
end

local function FindRemoteByKeyword(keyword)
    if not RemotesRoot then return nil end
    keyword = keyword:lower()
    local hits = {}
    for _, desc in ipairs(RemotesRoot:GetDescendants()) do
        if (desc:IsA("RemoteEvent") or desc:IsA("RemoteFunction") or desc:IsA("BindableEvent"))
            and desc.Name:lower():find(keyword, 1, true) then
            table.insert(hits, desc)
        end
    end
    if #hits == 1 then return hits[1] end
    return nil
end

local function RemoteSignal(remote)
    if not remote then return nil end
    if remote:IsA("BindableEvent") then return remote.Event end
    return remote.OnClientEvent
end

local R = {
    Parry    = FindRemote("Items", "Parrying Dagger", "parry") or FindRemoteByKeyword("parry"),
    Stun     = FindRemote("Pallet", "Jason", "Stun") or FindRemoteByKeyword("stun"),
    StunOver = FindRemote("Pallet", "Jason", "Stunover") or FindRemoteByKeyword("stunover"),
    Fall     = FindRemote("Mechanics", "Fall") or FindRemoteByKeyword("fall"),
    Spear    = FindRemoteByKeyword("spear") or FindRemoteByKeyword("throw"),
}
local BlindSignal = RemoteSignal(FindRemote("Items", "Flashlight", "GotBlinded") or FindRemoteByKeyword("gotblinded"))
local ShakeSignal = RemoteSignal(FindRemote("Game", "shake") or FindRemoteByKeyword("shake"))

-- ═══════════════════════════════════════════════════════════════════
--  STATE
-- ═══════════════════════════════════════════════════════════════════
local MainGui, IndicatorGui
local ActiveGenerators   = {}
local LastUpdateTick     = 0
local LastFullESPRefresh = 0

local SkillCheckPromptGui, SkillCheckCheck, SkillCheckLine, SkillCheckGoal
local SkillCheckHeartbeatConn, SkillCheckVisibilityConn

local BlockedConns = {}
local OwnFns       = {}
local NoFallRestore = nil

local function Notify(title, text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title, Text = text, Duration = 3,
        })
    end)
end

local function MyRole() return LocalPlayer.Team and LocalPlayer.Team.Name or nil end
local function IsSurvivorRole()
    local name = (MyRole() or ""):lower()
    return name:find("survivor", 1, true) ~= nil
end
local function IsKillerPlayer(player)
    local teamName = player and player.Team and player.Team.Name or ""
    if teamName:lower():find("killer", 1, true) then return true end
    local char = player and player.Character
    return char ~= nil and char:GetAttribute("IsKiller") == true
end

local function KillerRoot()
    local team = Teams:FindFirstChild("Killer")
    local player = team and team:GetPlayers()[1]
    local char = player and player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function MyRoot()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

-- ═══════════════════════════════════════════════════════════════════
--  SIGNAL BLOCKING
-- ═══════════════════════════════════════════════════════════════════
local function BlockSignal(key, signal)
    if not getConnections or not signal then return end
    if BlockedConns[key] then return end
    BlockedConns[key] = {}
    local ok, conns = pcall(getConnections, signal)
    if not ok or type(conns) ~= "table" then return end
    for _, conn in ipairs(conns) do
        if conn.Enabled and not OwnFns[conn.Function] then
            pcall(function() conn:Disable() end)
            table.insert(BlockedConns[key], conn)
        end
    end
end

local function UnblockSignal(key)
    if not BlockedConns[key] then return end
    for _, conn in ipairs(BlockedConns[key]) do
        pcall(function() conn:Enable() end)
    end
    BlockedConns[key] = nil
end

-- ═══════════════════════════════════════════════════════════════════
--  NO FALL
-- ═══════════════════════════════════════════════════════════════════
local function SyncNoFall()
    if not (hookMeta and getNameCall and R.Fall) then return end
    if Toggles.NoFall and not NoFallRestore then
        local original
        local ok = pcall(function()
            original = hookMeta(game, "__namecall", newClosure(function(self, ...)
                if self == R.Fall then
                    local ok2, method = pcall(getNameCall)
                    if ok2 and method == "FireServer" then return nil end
                end
                return original(self, ...)
            end))
        end)
        if ok and type(original) == "function" then
            NoFallRestore = function() pcall(hookMeta, game, "__namecall", original) end
        end
    elseif not Toggles.NoFall and NoFallRestore then
        pcall(NoFallRestore)
        NoFallRestore = nil
    end
end

-- ═══════════════════════════════════════════════════════════════════
--  PARRY SYSTEM
-- ═══════════════════════════════════════════════════════════════════
local Parry = {
    Last = 0, Count = 0,
    Clients = setmetatable({}, {__mode = "k"}),
    LastScan = 0,
}
local LastEquipAttempt = 0

local function DetectParryItem()
    local attrNames = {"EquippedItem", "CurrentItem", "HeldItem", "SelectedItem",
                       "Item", "Equipped", "HoldingItem", "ActiveItem"}
    for _, attr in ipairs(attrNames) do
        local v = LocalPlayer:GetAttribute(attr)
        if v then
            local s = tostring(v):lower()
            if s:find("parry") or s:find("dagger") then return true end
        end
    end
    local char = LocalPlayer.Character
    if char then
        for _, attr in ipairs(attrNames) do
            local v = char:GetAttribute(attr)
            if v then
                local s = tostring(v):lower()
                if s:find("parry") or s:find("dagger") then return true end
            end
        end
        for _, child in ipairs(char:GetChildren()) do
            if child:IsA("Tool") then
                local n = child.Name:lower()
                if n:find("parry") or n:find("dagger") then return true end
            end
        end
    end
    return false
end

local function TryEquipParry()
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if not bp then return false end
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    for _, child in ipairs(bp:GetChildren()) do
        if child:IsA("Tool") then
            local n = child.Name:lower()
            if n:find("parry") or n:find("dagger") then
                pcall(function() hum:EquipTool(child) end)
                return true
            end
        end
    end
    return false
end

local function GetKillerCharacter()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and IsKillerPlayer(player) and player.Character then
            return player.Character
        end
    end
    return nil
end
local function ParryThreat()
    local myRoot = MyRoot()
    if not myRoot then return false end
    local kChar = GetKillerCharacter()
    if not kChar then return false end
    local kRoot = kChar:FindFirstChild("HumanoidRootPart")
    if not kRoot then return false end
    local offset = myRoot.Position - kRoot.Position
    local dist = offset.Magnitude
    if dist > 18 then return false end
    local closing = 0
    pcall(function()
        local kVel = kRoot.AssemblyLinearVelocity or kRoot.Velocity
        if kVel and offset.Magnitude > 0.1 then
            closing = kVel:Dot(offset.Unit)
        end
    end)
    return closing >= 8 or dist <= 9
end

local function GetParryRemote()
    if R.Parry and R.Parry.Parent then return R.Parry end
    R.Parry = FindRemote("Items", "Parrying Dagger", "parry") or FindRemoteByKeyword("parry")
    return R.Parry
end

local function FindParryClients()
    if not getGc then return end
    local scanDelay = Toggles.NoParryCooldown and 0.25 or 3
    if os.clock() - Parry.LastScan < scanDelay then return end
    Parry.LastScan = os.clock()
    local ok, gc = pcall(getGc, true)
    if not ok or type(gc) ~= "table" then
        ok, gc = pcall(getGc)
        if not ok or type(gc) ~= "table" then return end
    end
    for _, obj in ipairs(gc) do
        if type(obj) == "table" then
            local hasCooldown = rawget(obj, "isParryOnCooldown")
            local hasEvent    = rawget(obj, "parryEvent")
            if hasCooldown == nil and hasEvent == nil then
                hasCooldown = obj.isParryOnCooldown
                hasEvent    = obj.parryEvent
            end
            if hasCooldown ~= nil and hasEvent then
                Parry.Clients[obj] = true
            end
        end
    end
end

local function ClearParryCooldowns()
    FindParryClients()
    for client in pairs(Parry.Clients) do
        pcall(function()
            client.isParryOnCooldown = false
            client.isParryResolving   = false
            client.cooldownToken = (client.cooldownToken or 0) + 1
        end)
    end
end

local function FireParryOnce()
    local remote = GetParryRemote()
    local fired = false
    if remote then
        fired = pcall(function()
            if remote:IsA("RemoteEvent") then
                remote:FireServer()
            elseif remote:IsA("RemoteFunction") then
                remote:InvokeServer()
            elseif remote:IsA("BindableEvent") then
                remote:Fire()
            end
        end)
    end
    -- Some versions expose the parry event through a client module instead.
    pcall(function()
        FindParryClients()
        for client in pairs(Parry.Clients) do
            local event = client.parryEvent
            if typeof(event) == "Instance" then
                if event:IsA("RemoteEvent") then event:FireServer()
                elseif event:IsA("RemoteFunction") then event:InvokeServer()
                elseif event:IsA("BindableEvent") then event:Fire() end
            end
        end
    end)
    return fired
end
local function ParryStep()
    if not (Toggles.AutoParry or Toggles.NoParryCooldown) then return end
    if not IsSurvivorRole() then return end

    if Toggles.NoParryCooldown then ClearParryCooldowns() end
    if not Toggles.AutoParry then return end

    local char = LocalPlayer.Character
    if char and (char:GetAttribute("Knocked") or char:GetAttribute("IsHooked") or char:GetAttribute("IsCarried")) then return end

    local retry = Toggles.NoParryCooldown and 0.25 or 1
    if os.clock() - Parry.Last < retry then return end
    if not ParryThreat() then return end

    if not DetectParryItem() and os.clock() - LastEquipAttempt > 1.5 then
        LastEquipAttempt = os.clock()
        TryEquipParry()
        task.delay(0.1, function()
            if Toggles.AutoParry and ParryThreat() then
                FireParryOnce()
            end
        end)
        Parry.Last = os.clock()
        Parry.Count += 1
        return
    end

    Parry.Last = os.clock()
    Parry.Count += 1
    FireParryOnce()
end

-- ═══════════════════════════════════════════════════════════════════
--  MOONWALK
--  Based on the reference script's camera-yaw + smooth zigzag method.
--  No synthetic key presses, no key spam, and no idle movement.
-- ═══════════════════════════════════════════════════════════════════
local MoonwalkState = {
    LastMode = "Off",
    Yaw = nil,
    Sway = 0,
    OriginalAutoRotate = nil,
}

local function MoonwalkStop()
    if Toggles.Moonwalk or Toggles.ReverseMoonwalk then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and MoonwalkState.LastMode ~= "Off" then
        pcall(function()
            if MoonwalkState.OriginalAutoRotate ~= nil then
                hum.AutoRotate = MoonwalkState.OriginalAutoRotate
            else
                hum.AutoRotate = true
            end
        end)
    end
    MoonwalkState.LastMode = "Off"
    MoonwalkState.Yaw = nil
    MoonwalkState.Sway = 0
    MoonwalkState.OriginalAutoRotate = nil
end

local function MoonwalkStep(dt)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local cam = Workspace.CurrentCamera

    -- Defensive mutual exclusion in case a toggle is changed externally.
    if Toggles.Moonwalk and Toggles.ReverseMoonwalk then
        Toggles.ReverseMoonwalk = false
        local reverseControl = FeatureControls.ReverseMoonwalk
        if reverseControl then reverseControl.Set(false) end
    end

    local mode = Toggles.Moonwalk and "Moonwalk"
        or (Toggles.ReverseMoonwalk and "Reverse" or "Off")

    if mode ~= MoonwalkState.LastMode then
        if hum then
            if mode ~= "Off" then
                if MoonwalkState.LastMode == "Off" then
                    MoonwalkState.OriginalAutoRotate = hum.AutoRotate
                end
                hum.AutoRotate = false
            else
                if MoonwalkState.OriginalAutoRotate ~= nil then
                    hum.AutoRotate = MoonwalkState.OriginalAutoRotate
                else
                    hum.AutoRotate = true
                end
                MoonwalkState.OriginalAutoRotate = nil
            end
        end
        MoonwalkState.LastMode = mode
        if mode ~= "Off" and root then
            local _, y = root.CFrame:ToEulerAnglesYXZ()
            MoonwalkState.Yaw = math.deg(y)
            MoonwalkState.Sway = 0
        elseif mode == "Off" then
            MoonwalkState.Yaw = nil
            MoonwalkState.Sway = 0
        end
    end

    if mode == "Off" then return end
    if not root or not hum or hum.Health <= 0 or hum.Sit then return end

    hum.AutoRotate = false
    local moving = hum.MoveDirection.Magnitude > 0.01
    local currentYaw = MoonwalkState.Yaw
    if currentYaw == nil then
        local _, y = root.CFrame:ToEulerAnglesYXZ()
        currentYaw = math.deg(y)
    end

    -- Normal Moonwalk eases toward camera yaw; Reverse keeps its starting heading.
    if mode == "Moonwalk" and moving and cam then
        local look = cam.CFrame.LookVector
        local flatLook = Vector3.new(look.X, 0, look.Z)
        if flatLook.Magnitude > 0.001 then
            flatLook = flatLook.Unit
            local targetYaw = math.deg(math.atan2(flatLook.X, flatLook.Z))
            local difference = (targetYaw - currentYaw + 180) % 360 - 180
            local rotateAlpha = 1 - math.exp(-7 * math.max(dt or 1 / 60, 1 / 240))
            currentYaw = currentYaw + difference * rotateAlpha
        end
    end
    MoonwalkState.Yaw = currentYaw

    -- A more visible but still smoothly eased zigzag, active only while moving.
    local targetSway = 0
    if moving then
        targetSway = math.sin(os.clock() * (Settings.MoonwalkZigzagSpeed or 11)) * 24
    end
    local sway = MoonwalkState.Sway or 0
    local swayAlpha = 1 - math.exp(-10 * math.max(dt or 1 / 60, 1 / 240))
    sway = sway + (targetSway - sway) * swayAlpha
    MoonwalkState.Sway = sway

    root.CFrame = CFrame.new(root.Position)
        * CFrame.Angles(0, math.rad(currentYaw + sway), 0)

    -- Both modes use the same speed/boost settings and player movement input.
    if moving then
        hum:Move(hum.MoveDirection * (Settings.MoonwalkBoostPower or 1.08), false)
    end
end

--  LEAP TRAJECTORY  (from leap script, reskinned to B&W)
-- ═══════════════════════════════════════════════════════════════════
local LeapTrajectory = {
    Folder    = nil,
    Dots      = {},
    DashFolder = nil,
    DashStart = nil,
    DashEnd   = nil,
    DashBeam  = nil,
    MAX_DOTS  = 40,
    Ready     = false,
}

local function LeapTrajectoryInit()
    if LeapTrajectory.Ready then return end

    local arcFolder = Instance.new("Folder")
    arcFolder.Name = "LeapArcPreview"
    Mount(arcFolder)
    -- Folder doesn't render; Mount with gethui is fine
    if not arcFolder.Parent then arcFolder.Parent = Workspace end
    LeapTrajectory.Folder = arcFolder

    for i = 1, LeapTrajectory.MAX_DOTS do
        local dot = Instance.new("Part")
        dot.Shape = Enum.PartType.Ball
        dot.Size = Vector3.new(0.4, 0.4, 0.4)
        dot.Anchored = true
        dot.CanCollide = false
        dot.CanQuery = false
        dot.CanTouch = false
        dot.CastShadow = false
        dot.Color = Color3.fromRGB(255, 255, 255)  -- White
        dot.Material = Enum.Material.Neon
        dot.Transparency = 1
        dot.Parent = arcFolder
        table.insert(LeapTrajectory.Dots, dot)
    end

    local dashFolder = Instance.new("Folder")
    dashFolder.Name = "DashPreview"
    dashFolder.Parent = arcFolder
    LeapTrajectory.DashFolder = dashFolder

    local dashStartPart = Instance.new("Part")
    dashStartPart.Anchored = true
    dashStartPart.CanCollide = false
    dashStartPart.CanQuery = false
    dashStartPart.Transparency = 1
    dashStartPart.Size = Vector3.new(0.1, 0.1, 0.1)
    dashStartPart.Parent = dashFolder
    LeapTrajectory.DashStart = dashStartPart

    local dashEndPart = dashStartPart:Clone()
    dashEndPart.Parent = dashFolder
    LeapTrajectory.DashEnd = dashEndPart

    local dashBeam = Instance.new("Beam")
    dashBeam.Attachment0 = Instance.new("Attachment", dashStartPart)
    dashBeam.Attachment1 = Instance.new("Attachment", dashEndPart)
    dashBeam.Width0 = 0.15
    dashBeam.Width1 = 0.15
    dashBeam.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
    dashBeam.FaceCamera = true
    dashBeam.Transparency = NumberSequence.new(1)
    dashBeam.Parent = dashStartPart
    LeapTrajectory.DashBeam = dashBeam

    LeapTrajectory.Ready = true
end

local function LeapTrajectoryCleanup()
    if LeapTrajectory.Folder and LeapTrajectory.Folder.Parent then
        LeapTrajectory.Folder:Destroy()
    end
    LeapTrajectory.Folder = nil
    LeapTrajectory.Dots = {}
    LeapTrajectory.DashFolder = nil
    LeapTrajectory.DashStart = nil
    LeapTrajectory.DashEnd = nil
    LeapTrajectory.DashBeam = nil
    LeapTrajectory.Ready = false
end

local function LeapTrajectoryStep()
    if not Toggles.LeapTrajectory then
        if LeapTrajectory.Ready then LeapTrajectoryCleanup() end
        return
    end

    if not LeapTrajectory.Ready then LeapTrajectoryInit() end
    if not LeapTrajectory.Ready then return end

    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end

    local lookVector = cam.CFrame.LookVector
    local startPos = root.Position

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {char, LeapTrajectory.Folder}

    -- Dash line (only when looking roughly horizontal / downward)
    if lookVector.Y <= 0.1 then
        local dashHit = Workspace:Raycast(startPos, lookVector * Settings.LeapDashRange, rayParams)
        local dashEndPos = dashHit and dashHit.Position or (startPos + lookVector * Settings.LeapDashRange)

        if LeapTrajectory.DashStart then
            LeapTrajectory.DashStart.Position = startPos
            LeapTrajectory.DashEnd.Position = dashEndPos
            LeapTrajectory.DashBeam.Transparency = NumberSequence.new(0.6)
        end
    else
        if LeapTrajectory.DashBeam then
            LeapTrajectory.DashBeam.Transparency = NumberSequence.new(1)
        end
    end

    -- Leap arc (only when looking up)
    if lookVector.Y <= 0.1 then
        for _, dot in ipairs(LeapTrajectory.Dots) do dot.Transparency = 1 end
        return
    end

    local initialVelocity = (lookVector * Settings.LeapSpeed) + Vector3.new(0, Settings.LeapUpBoost, 0)
    local gravity = Vector3.new(0, -Workspace.Gravity, 0)

    local currentPos = startPos
    local dotIndex = 1
    local hitSomething = false

    for t = 0, Settings.LeapMaxTime, Settings.LeapTimeStep do
        if dotIndex > LeapTrajectory.MAX_DOTS then break end

        local nextPos = startPos + (initialVelocity * t) + (0.5 * gravity * (t * t))

        if dotIndex > 1 then
            local ray = Workspace:Raycast(currentPos, nextPos - currentPos, rayParams)
            if ray then
                nextPos = ray.Position
                hitSomething = true
            end
        end

        local dot = LeapTrajectory.Dots[dotIndex]
        dot.Position = nextPos
        dot.Transparency = 0.3

        currentPos = nextPos
        dotIndex = dotIndex + 1

        if hitSomething then break end
    end

    for i = dotIndex, LeapTrajectory.MAX_DOTS do
        LeapTrajectory.Dots[i].Transparency = 1
    end
end

-- ═══════════════════════════════════════════════════════════════════
--  AUTO PALLET DROP
-- ═══════════════════════════════════════════════════════════════════
local PalletState = { LastDrop = 0 }

local function FindNearestPallet(maxDist)
    local myRoot = MyRoot()
    if not myRoot then return nil end
    local map = Workspace:FindFirstChild("Map")
    if not map then return nil end
    local nearest, nearestDist = nil, maxDist or 999
    for _, obj in ipairs(map:GetDescendants()) do
        if obj.Name == "Pallet" or obj.Name == "Palletwrong" then
            local part = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)) or obj
            if part and part:IsA("BasePart") then
                local d = (part.Position - myRoot.Position).Magnitude
                if d < nearestDist then
                    nearest, nearestDist = part, d
                end
            end
        end
    end
    return nearest, nearestDist
end

local function AutoPalletStep()
    if not Toggles.SURV_AutoPallet then return end
    if not IsSurvivorRole() then return end
    local char = LocalPlayer.Character
    if char and (char:GetAttribute("Knocked") or char:GetAttribute("IsHooked") or char:GetAttribute("IsCarried")) then return end

    if os.clock() - PalletState.LastDrop < 1 then return end

    local kChar = GetKillerCharacter()
    if not kChar then return end
    local kRoot = kChar:FindFirstChild("HumanoidRootPart")
    if not kRoot then return end

    local myRoot = MyRoot()
    if not myRoot then return end
    local killerDist = (kRoot.Position - myRoot.Position).Magnitude
    if killerDist > Settings.AutoPalletDist then return end

    local pallet = FindNearestPallet(15)
    if not pallet then return end

    PalletState.LastDrop = os.clock()

    pcall(function()
        local prompt = pallet:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt then
            if fireproximityprompt then
                pcall(function() fireproximityprompt(prompt) end)
            else
                local ev = prompt:FindFirstChild("PromptShown")
                if ev then pcall(function() ev:Fire() end) end
            end
        end
    end)

    pcall(function()
        local clickDetector = pallet:FindFirstChildWhichIsA("ClickDetector", true)
        if clickDetector and fireclickdetector then
            pcall(function() fireclickdetector(clickDetector) end)
        end
    end)

    Notify("Auto Pallet", "Pallet dropped!", 1)
end

-- ═══════════════════════════════════════════════════════════════════
--  SURV_AutoDodgeSpear
-- ═══════════════════════════════════════════════════════════════════
local DodgeState = { LastDodge = 0 }

local function AutoDodgeSpearStep()
    if not Toggles.SURV_AutoDodgeSpear then return end
    if not IsSurvivorRole() then return end
    if os.clock() - DodgeState.LastDodge < 0.5 then return end

    local char = LocalPlayer.Character
    if not char then return end
    local myRoot = char:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local name = obj.Name:lower()
            if name:find("spear") or name:find("projectile") then
                local vel = obj.AssemblyLinearVelocity or obj.Velocity
                if vel and vel.Magnitude > 20 then
                    local toMe = myRoot.Position - obj.Position
                    local dist = toMe.Magnitude
                    if dist < Settings.AutoDodgeSpearDist and dist > 1 then
                        local closing = vel:Dot(toMe.Unit)
                        if closing > 30 then
                            local perp = toMe.Unit:Cross(Vector3.new(0, 1, 0))
                            if perp.Magnitude < 0.1 then perp = Vector3.new(1, 0, 0) end
                            local dodgeDir = perp.Unit * (math.random() > 0.5 and 1 or -1)
                            local dodgeDist = math.min(15, dist * 0.4)
                            pcall(function()
                                myRoot.CFrame = myRoot.CFrame + dodgeDir * dodgeDist
                                myRoot.AssemblyLinearVelocity = Vector3.zero
                            end)
                            DodgeState.LastDodge = os.clock()
                            Notify("Spear Dodge", "Dodged!", 1)
                            return
                        end
                    end
                end
            end
        end
    end
end

-- ═══════════════════════════════════════════════════════════════════
--  SPEAR AIMBOT
-- ═══════════════════════════════════════════════════════════════════
local SpearAim = { LastFire = 0 }

local function GetSpearTool()
    local char = LocalPlayer.Character
    if not char then return nil end
    for _, child in ipairs(char:GetChildren()) do
        if child:IsA("Tool") then
            local n = child.Name:lower()
            if n:find("spear") or n:find("knife") or n:find("throw") then return child end
        end
    end
    return nil
end

local function SpearAimbotStep()
    if not Toggles.SPEAR_Aimbot then return end
    if os.clock() - SpearAim.LastFire < 0.3 then return end

    local killerChar = GetKillerCharacter()
    if not killerChar then return end
    local kRoot = killerChar:FindFirstChild("HumanoidRootPart")
    if not kRoot then return end

    local myChar = LocalPlayer.Character
    if not myChar then return end
    local myRoot = myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    local dist = (kRoot.Position - myRoot.Position).Magnitude
    if dist > 150 then return end

    -- Do not take ownership of CurrentCamera here. Writing cam.CFrame from
    -- a Heartbeat loop overrides the Roblox camera controller and can make
    -- mouse / WASD camera input appear stuck or repeatedly snap to a target.
    local speed = Settings.SpearSpeed
    local gravity = Settings.SpearGravity
    local kVel = kRoot.AssemblyLinearVelocity or Vector3.zero
    local t = dist / speed
    local targetPos = kRoot.Position + kVel * t + Vector3.new(0, 0.5 * gravity * t * t, 0)

    -- Keep camera movement entirely player-controlled. The target direction
    -- is still used for the spear action below, without moving the camera.
    local spear = GetSpearTool()
    if spear and R.Spear then
        SpearAim.LastFire = os.clock()
        pcall(function()
            R.Spear:FireServer(spear, (targetPos - myRoot.Position).Unit)
        end)
    end
end

-- ═══════════════════════════════════════════════════════════════════
--  ANTI STUN
-- ═══════════════════════════════════════════════════════════════════
local stunSig = RemoteSignal(R.Stun)
if stunSig then
    local fn = function()
        if not Toggles.AntiStun then return end
        if MyRole() ~= "Killer" then return end
        if R.StunOver then pcall(function() R.StunOver:FireServer() end) end
    end
    stunSig:Connect(fn)
    OwnFns[fn] = true
end

-- ═══════════════════════════════════════════════════════════════════
--  NO TURN LIMIT
-- ═══════════════════════════════════════════════════════════════════
local function NoTurnLimitStep()
    if not Toggles.NoTurnLimit then return end
    -- Moonwalk and Shift Lock already own character facing. Avoid two
    -- separate loops writing HumanoidRootPart.CFrame in the same frame.
    if Toggles.Moonwalk or Toggles.ReverseMoonwalk or Settings.ShiftLock then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hum  = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end
    if hum.AutoRotate then return end
    if char:GetAttribute("overridelookscript") then return end
    if char:GetAttribute("Immobile") then return end
    -- Generator repair owns character orientation/input while its interaction UI is active.
    -- Do not fight the game's repair controller with per-frame CFrame writes.
    local repairing = false
    for _, gui in ipairs(PlayerGui:GetChildren()) do
        local n = gui.Name:lower()
        if gui:IsA("ScreenGui") and gui.Enabled and (n:find("generator") or n:find("repair")) then
            repairing = true
            break
        end
    end
    if repairing then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local look = cam.CFrame.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    if flat.Magnitude > 0 then
        root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
    end
end

-- ═══════════════════════════════════════════════════════════════════
--  KILLER ALERT
-- ═══════════════════════════════════════════════════════════════════
local Alert = { Near = false, Distance = nil }
local function AlertStep()
    local myRoot = MyRoot()
    if not myRoot or not IsSurvivorRole() then
        Alert.Near, Alert.Distance = false, nil
        return
    end
    local kRoot = KillerRoot()
    if not kRoot then Alert.Near, Alert.Distance = false, nil return end
    local dist = (kRoot.Position - myRoot.Position).Magnitude
    Alert.Distance = dist
    local near = dist <= 60
    if near and not Alert.Near and Toggles.KillerAlert then
        Notify("Killer Nearby", string.format("%d studs", math.floor(dist)))
    end
    Alert.Near = near
end

-- ═══════════════════════════════════════════════════════════════════
--  AUTO SKILL CHECK
-- ═══════════════════════════════════════════════════════════════════
local SkillCheckWasInZone = false

local function GetActionTarget()
    -- Use the exact mobile action path from the working reference first.
    local current = PlayerGui
    for segment in string.gmatch(ActionPath, "[^%.]+") do
        current = current and current:FindFirstChild(segment)
    end
    if current and current:IsA("GuiObject") and current.Visible then
        return current
    end

    -- Fallback for UI variants that nest the controls differently.
    local mobile = PlayerGui:FindFirstChild("Survivor-mob")
    local roots = {}
    if mobile then
        local controls = mobile:FindFirstChild("Controls", true)
        if controls then table.insert(roots, controls) end
        table.insert(roots, mobile)
    end
    table.insert(roots, PlayerGui)
    for _, root in ipairs(roots) do
        for _, name in ipairs({"action", "check"}) do
            local candidate = root:FindFirstChild(name, true)
            if candidate and candidate:IsA("GuiObject") and candidate.Visible then
                return candidate
            end
        end
    end
    return nil
end

local function TriggerMobileButton()
    local b = GetActionTarget()
    if b and b:IsA("GuiObject") and b.Visible then
        local p, size, inset = b.AbsolutePosition, b.AbsoluteSize, GuiService:GetGuiInset()
        if size.X > 0 and size.Y > 0 then
            local cx = p.X + size.X / 2 + inset.X
            local cy = p.Y + size.Y / 2 + inset.Y
            local ok = pcall(function()
                VirtualInputManager:SendTouchEvent(TouchID, 0, cx, cy)
                task.wait(0.01)
                VirtualInputManager:SendTouchEvent(TouchID, 2, cx, cy)
            end)
            if ok then return true end
        end
    end
    -- Keyboard fallback used by the reference script when the mobile button is absent.
    return pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
        task.wait(0.01)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
    end)
end

local function OnSkillCheckVisible()
    if SkillCheckHeartbeatConn then
        SkillCheckHeartbeatConn:Disconnect()
        SkillCheckHeartbeatConn = nil
    end
    SkillCheckWasInZone = false
    if not Toggles.AutoSkillCheck then return end
    if not SkillCheckCheck or not SkillCheckCheck.Visible then return end
    if not IsSurvivorRole() then return end
    if not SkillCheckLine or not SkillCheckGoal then return end

    -- Keep tracking for the entire prompt. Disconnecting immediately after one hit
    -- prevented later checks from triggering when the game reused the same GUI.
    SkillCheckHeartbeatConn = RunService.Heartbeat:Connect(function()
        if not Toggles.AutoSkillCheck or not SkillCheckCheck or not SkillCheckCheck.Parent
            or not SkillCheckCheck.Visible or not SkillCheckLine or not SkillCheckLine.Parent
            or not SkillCheckGoal or not SkillCheckGoal.Parent or not IsSurvivorRole() then
            SkillCheckWasInZone = false
            if SkillCheckHeartbeatConn then SkillCheckHeartbeatConn:Disconnect() SkillCheckHeartbeatConn = nil end
            return
        end

        local lr = SkillCheckLine.Rotation % 360
        local gr = SkillCheckGoal.Rotation % 360
        local ss = (gr + 102) % 360
        local se = (gr + 116) % 360
        local isInZone = (ss > se and (lr >= ss or lr <= se)) or (lr >= ss and lr <= se)
        if isInZone and not SkillCheckWasInZone then
            TriggerMobileButton()
        end
        SkillCheckWasInZone = isInZone
    end)
end

local function BindSkillCheck(check)
    if SkillCheckVisibilityConn then SkillCheckVisibilityConn:Disconnect() end
    SkillCheckCheck = check
    SkillCheckLine  = check:WaitForChild("Line", 5)
    SkillCheckGoal  = check:WaitForChild("Goal", 5)
    if not SkillCheckLine or not SkillCheckGoal then return false end
    SkillCheckVisibilityConn = check:GetPropertyChangedSignal("Visible"):Connect(function()
        if check.Visible then OnSkillCheckVisible()
        elseif SkillCheckHeartbeatConn then
            SkillCheckHeartbeatConn:Disconnect()
            SkillCheckHeartbeatConn = nil
            SkillCheckWasInZone = false
        end
    end)
    if check.Visible then OnSkillCheckVisible() end
    return true
end

local function RescanSkillCheck()
    if SkillCheckCheck and SkillCheckCheck.Parent
        and SkillCheckLine and SkillCheckLine.Parent
        and SkillCheckGoal and SkillCheckGoal.Parent then
        return true
    end
    local prompt = PlayerGui:FindFirstChild("SkillCheckPromptGui")
    if not prompt then return false end
    local check = prompt:FindFirstChild("Check", true)
    if not check or not check:IsA("GuiObject") then return false end
    local line = check:FindFirstChild("Line", true)
    local goal = check:FindFirstChild("Goal", true)
    if not line or not goal then return false end
    return BindSkillCheck(check)
end

task.spawn(function()
    while _G.__ModernConfigLoaded do
        RescanSkillCheck()
        task.wait(0.25)
    end
end)

-- ═══════════════════════════════════════════════════════════════════
--  IMPORTED SURVIVOR / KILLER FEATURES
-- ═══════════════════════════════════════════════════════════════════
local function FindNamedGuiButton(names)
    for _, obj in ipairs(PlayerGui:GetDescendants()) do
        if obj:IsA("GuiObject") then
            local n = obj.Name:lower()
            for _, wanted in ipairs(names) do
                if n == wanted or n:find(wanted, 1, true) then
                    if obj.Visible and obj.AbsoluteSize.X > 0 and obj.AbsoluteSize.Y > 0 then return obj end
                end
            end
        end
    end
end

local function TriggerParryInput()
    if UserInputService.TouchEnabled then
        local button = FindNamedGuiButton({"parry", "dagger", "block"})
        if not button then
            local node = PlayerGui
            for segment in string.gmatch("Survivor-mob.Controls.Gui-mob", "[^%.]+") do
                node = node and node:FindFirstChild(segment)
            end
            if node and node:IsA("GuiObject") then button = node end
        end
        if button then
            local pos, size = button.AbsolutePosition, button.AbsoluteSize
            local inset = GuiService:GetGuiInset()
            local x, y = pos.X + size.X / 2 + inset.X, pos.Y + size.Y / 2 + inset.Y
            pcall(function()
                VirtualInputManager:SendTouchEvent(8823, 0, x, y)
                task.wait(0.015)
                VirtualInputManager:SendTouchEvent(8823, 2, x, y)
            end)
        end
    else
        pcall(function()
            VirtualInputManager:SendMouseButtonEvent(0, 0, 1, true, game, 0)
            task.wait(0.025)
            VirtualInputManager:SendMouseButtonEvent(0, 0, 1, false, game, 0)
        end)
    end
end

local function IsKillerFacingMe(killerChar)
    if Settings.ParryFacingSensitivity <= -1 then return true end
    local mine = MyRoot()
    local theirs = killerChar and killerChar:FindFirstChild("HumanoidRootPart")
    if not mine or not theirs then return false end
    local delta = mine.Position - theirs.Position
    if delta.Magnitude < 0.01 then return true end
    return theirs.CFrame.LookVector:Dot(delta.Unit) >= Settings.ParryFacingSensitivity
end

local ParryAnimationHooks = setmetatable({}, {__mode = "k"})
local LastAnimationParry = 0
local RecordedKillerAnimations = {}
local KILLER_ANIMATION_FILE = "EchelonOS_KillerAnimations.json"
local HttpService = game:GetService("HttpService")
local function SaveKillerAnimationList()
    if type(writefile) ~= "function" then return end
    local ids = {}
    for id in pairs(KillerAnims) do table.insert(ids, id) end
    table.sort(ids)
    pcall(function() writefile(KILLER_ANIMATION_FILE, HttpService:JSONEncode(ids)) end)
end
if type(readfile) == "function" and type(isfile) == "function" then
    pcall(function()
        if isfile(KILLER_ANIMATION_FILE) then
            local ids = HttpService:JSONDecode(readfile(KILLER_ANIMATION_FILE))
            if type(ids) == "table" then
                for _, id in ipairs(ids) do
                    local numericId = tostring(id):match("%d+")
                    if numericId then KillerAnims[numericId] = true end
                end
            end
        end
    end)
end
local IgnoredAnimationWords = {
    "walk", "run", "sprint", "idle", "jump", "fall", "land", "climb",
    "swim", "sit", "toolnone", "equip", "unequip", "emote", "dance"
}
local function IsAttackAnimation(track)
    if not track or not track.Animation then return false end
    local priority = track.Priority
    if not priority or priority.Value < Enum.AnimationPriority.Action.Value then return false end
    local length = tonumber(track.Length) or 0
    if length > 0 and (length < 0.22 or length > 8) then return false end
    local name = string.lower(tostring(track.Name or "") .. " " .. tostring(track.Animation.Name or ""))
    for _, word in ipairs(IgnoredAnimationWords) do
        if name:find(word, 1, true) then return false end
    end
    return true
end
local function HookKillerParry(character)
    if not character or ParryAnimationHooks[character] then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 3)
    local animator = humanoid and (humanoid:FindFirstChildOfClass("Animator") or humanoid:WaitForChild("Animator", 3))
    if not animator then return end
    ParryAnimationHooks[character] = animator.AnimationPlayed:Connect(function(track)
        if not (Toggles.AutoParry or Toggles.AnimationRecorder) or not IsSurvivorRole() then return end
        local animation = track.Animation
        local id = animation and tostring(animation.AnimationId):match("%d+")
        if not id then return end
        if not KillerAnims[id] then
            if not Toggles.AnimationRecorder or not IsAttackAnimation(track) then return end
            KillerAnims[id] = true
            SaveKillerAnimationList()
            if not RecordedKillerAnimations[id] then
                RecordedKillerAnimations[id] = true
                print("[Echelon OS][Killer Attack Animation] " .. id .. " | " .. tostring(track.Name or animation.Name or "Unknown"))
            end
        end
        if not Toggles.AutoParry then return end
        local root, myRoot = character:FindFirstChild("HumanoidRootPart"), MyRoot()
        if not root or not myRoot then return end
        if (root.Position - myRoot.Position).Magnitude > Settings.ParryDistance then return end
        if not IsKillerFacingMe(character) then return end
        if os.clock() - LastAnimationParry < 0.22 then return end
        LastAnimationParry = os.clock()
        TriggerParryInput()
        if Toggles.Moonwalk or Toggles.ReverseMoonwalk then MoonwalkStop() end
    end)
end

local function ScanKillerParryHooks()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and IsKillerPlayer(player) and player.Character then
            HookKillerParry(player.Character)
        end
    end
end

local function GetFarthestGeneratorPoint(killerRoot)
    if not killerRoot then return nil end
    local best, farthest = nil, 0
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:match("^GeneratorPoint%d+$") then
            local distance = (obj.Position - killerRoot.Position).Magnitude
            if distance > farthest then best, farthest = obj, distance end
        end
    end
    return best
end

local function AutoWiggleStep()
    if not Toggles.AutoWiggle or os.clock() - LastWiggle < 0.12 then return end
    local character = LocalPlayer.Character
    if not character then return end
    local carried = (character:FindFirstChild("IsCarried") and character.IsCarried.Value)
        or (character:FindFirstChild("IsCarrying") and character.IsCarrying.Value)
    if not carried then return end
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local carry = remotes and remotes:FindFirstChild("Carry")
    local event = carry and carry:FindFirstChild("SelfUnHookEvent")
    if event and event:IsA("RemoteEvent") then
        LastWiggle = os.clock()
        pcall(function() event:FireServer() end)
    end
end

local function AutoFleeStep()
    if not Toggles.AutoFlee or os.clock() - LastAutoFlee < 0.75 then return end
    if not IsSurvivorRole() then return end
    local killerRoot = KillerRoot()
    local root = MyRoot()
    if not killerRoot or not root then return end
    if (killerRoot.Position - root.Position).Magnitude > 50 then return end
    local point = GetFarthestGeneratorPoint(killerRoot)
    if point then
        LastAutoFlee = os.clock()
        pcall(function() root.CFrame = point.CFrame + Vector3.new(0, 4, 0) end)
    end
end

local function AntiKnockdownStep()
    if not Toggles.AntiKnockdown then return end
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return end
    if humanoid.Health < humanoid.MaxHealth then pcall(function() humanoid.Health = humanoid.MaxHealth end) end
    local state = humanoid:GetState()
    if state == Enum.HumanoidStateType.Dead or state == Enum.HumanoidStateType.FallingDown or state == Enum.HumanoidStateType.Ragdoll then
        pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
end

local function HookFastVault(character)
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
    if not animator then return end
    animator.AnimationPlayed:Connect(function(track)
        if not Toggles.FastVault or not track.Animation then return end
        local id = tostring(track.Animation.AnimationId):match("%d+")
        if id ~= "83873880822918" or VaultTracks[track] then return end
        VaultTracks[track] = true
        local animation = Instance.new("Animation")
        animation.AnimationId = "rbxassetid://136962284480779"
        local replacement
        pcall(function() replacement = animator:LoadAnimation(animation) end)
        if replacement then
            track:Stop()
            replacement.Priority = Enum.AnimationPriority.Action
            replacement:Play()
            replacement:AdjustSpeed(FastVaultSpeed)
            replacement.Stopped:Connect(function() VaultTracks[track] = nil; animation:Destroy() end)
        else
            VaultTracks[track] = nil
            animation:Destroy()
        end
    end)
end

local function GetClosestPlayerByRole(roleName, maxDistance)
    local root = MyRoot()
    if not root then return nil end
    local best, shortest = nil, maxDistance or math.huge
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local team = player.Team and player.Team.Name:lower() or ""
            local isRole = roleName == "killer" and IsKillerPlayer(player)
                or roleName == "survivor" and team:find("survivor", 1, true) ~= nil
            local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")
            local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
            if isRole and targetRoot and humanoid and humanoid.Health > 0 then
                local distance = (targetRoot.Position - root.Position).Magnitude
                if distance < shortest then best, shortest = player, distance end
            end
        end
    end
    return best
end

local function AutoStalkStep()
    if not Toggles.AutoStalk or not IsKillerPlayer(LocalPlayer) or os.clock() - LastStalk < 0.25 then return end
    local target = GetClosestPlayerByRole("survivor", 150)
    if not target then return end
    LastStalk = os.clock()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local killers = remotes and remotes:FindFirstChild("Killers")
    local stalker = killers and killers:FindFirstChild("Stalker")
    local event = stalker and stalker:FindFirstChild("StartStalking")
    if event and event:IsA("RemoteEvent") then pcall(function() event:FireServer(target) end) end
end

local function AimCameraAtPlayer(player, alpha)
    local camera = Workspace.CurrentCamera
    local root = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not camera or not root then return false end
    local from = camera.CFrame.Position
    local goal = CFrame.lookAt(from, root.Position + Vector3.new(0, 1.2, 0))
    camera.CFrame = camera.CFrame:Lerp(goal, alpha or 0.18)
    return true
end

local function KillerAimStep()
    if not KillerAimActive or not Toggles.KillerAim then return end
    local target = GetClosestPlayerByRole("killer", 1000)
    KillerAimTarget = target
    if target then AimCameraAtPlayer(target, 0.22) end
end

local function AimLockAttackStep()
    if not Toggles.AimLockAttack or not IsKillerPlayer(LocalPlayer) then return end
    if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
    local target = GetClosestPlayerByRole("survivor", 350)
    AimLockTarget = target
    if target then AimCameraAtPlayer(target, 0.12) end
end

-- ═══════════════════════════════════════════════════════════════════
--  GUI HELPERS
-- ═══════════════════════════════════════════════════════════════════
local TabObjectsByPage = {}
local function CreateToggle(parent, label, initial, callback, featureKey, iconName)
    local tab = TabObjectsByPage[parent]
    if not tab then warn("EchelonUI: tab mapping missing for toggle " .. tostring(label)); return end
    local control = tab:CreateToggle({
        Name = label,
        Default = initial == true,
        Callback = function(value)
            if callback then callback(value) end
            if featureKey and MobileButtons[featureKey] then
                local floating = MobileButtons[featureKey]
                if floating and floating.Parent then
                    floating.BackgroundColor3 = value and ACTIVE_MOBILE_COLOR or INACTIVE_MOBILE_COLOR
                    local ring = floating:FindFirstChildOfClass("UIStroke")
                    if ring then ring.Color = value and Color3.fromRGB(0, 162, 255) or Color3.fromRGB(150, 145, 140) end
                end
            end
        end
    })
    if featureKey then
        FeatureControls[featureKey] = control
        local saved = MobilePositions[featureKey]
        local position = saved and UDim2.fromOffset(saved.X, saved.Y) or nil
        local mobile = tab:CreateMobileButton({
            Name = featureKey,
            Size = MobileControlSize,
            Position = position,
            Text = string.sub(label, 1, 2),
            Callback = function() control:Set(not control:Get()) end
        })
        MobileButtons[featureKey] = mobile.Instance
        mobile.Instance.Visible = false
        mobile.Instance.BackgroundColor3 = initial and ACTIVE_MOBILE_COLOR or INACTIVE_MOBILE_COLOR
        local mobileStroke = mobile.Instance:FindFirstChildOfClass("UIStroke")
        if mobileStroke then mobileStroke.Color = initial and Color3.fromRGB(0, 162, 255) or Color3.fromRGB(150, 145, 140) end
        local mobileOption = Instance.new("TextButton")
        mobileOption.Name = "MobileButtonOption"
        mobileOption.Size = UDim2.fromOffset(23, 23)
        mobileOption.Position = UDim2.new(1, -83, 0.5, -11)
        mobileOption.BackgroundColor3 = tab.Theme.SurfaceHover
        mobileOption.BorderSizePixel = 0
        mobileOption.Text = "▣"
        mobileOption.TextColor3 = tab.Theme.AccentSoft
        mobileOption.TextSize = 13
        mobileOption.Font = Enum.Font.GothamBold
        mobileOption.Parent = control.Instance
        Instance.new("UICorner", mobileOption).CornerRadius = UDim.new(0, 6)
        mobileOption.MouseButton1Click:Connect(function()
            mobile.Instance.Visible = not mobile.Instance.Visible
            mobileOption.TextColor3 = mobile.Instance.Visible and tab.Theme.Accent or tab.Theme.Muted
        end)
        local keybind = tab:CreateKeybind({
            Name = label .. " Key",
            Callback = function() control:Set(not control:Get()) end
        })
        control.Keybind = keybind
        control.MobileButton = mobile
    end
    return control
end

local function CreateSlider(parent, label, minValue, maxValue, initialValue, callback)
    local tab = TabObjectsByPage[parent]
    if not tab then warn("EchelonUI: tab mapping missing for slider " .. tostring(label)); return end
    return tab:CreateSlider({
        Name = label, Min = minValue, Max = maxValue, Default = initialValue,
        Step = 1, Callback = callback
    })
end

local function CreateSection(parent, text)
    local tab = TabObjectsByPage[parent]
    if tab then return tab:CreateSection(text) end
end

local _refreshPending = false
local function RequestRefresh()
    if _refreshPending then return end
    _refreshPending = true
    task.delay(0.1, function()
        if RefreshESP then RefreshESP() end
        _refreshPending = false
    end)
end

local function MakeDraggable(frame, handle, getHeight)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos  = frame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            local cam = Workspace.CurrentCamera
            local nx = startPos.X.Offset + d.X
            local ny = startPos.Y.Offset + d.Y
            if cam then
                local vp = cam.ViewportSize
                local h  = getHeight and getHeight() or frame.AbsoluteSize.Y
                local w  = frame.AbsoluteSize.X
                if w <= 0 then w = frame.Size.X.Offset end
                if h <= 0 then h = frame.Size.Y.Offset end
                nx = math.clamp(nx, 0, math.max(0, vp.X - w))
                ny = math.clamp(ny, 0, math.max(0, vp.Y - h))
            end
            frame.Position = UDim2.new(0, nx, 0, ny)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ═══════════════════════════════════════════════════════════════════
--  TABBED GUI  (now 5 tabs: ESP / Combat / Move / World / Aim)
-- ═══════════════════════════════════════════════════════════════════
local TabButtons, TabContents = {}, {}

local TAB_ICONS = {ESP="scan-eye", Combat="swords", Move="move", World="globe-2", Aim="crosshair", Settings="settings"}

local EchelonWindow
local TabButtons, TabContents = {}, {}
local TAB_ICONS = {ESP="scan-eye", Combat="swords", Move="move", World="globe-2", Aim="crosshair", Settings="settings"}

local function SetTab(name)
    for tabName, tab in pairs(EchelonWindow and EchelonWindow.Tabs or {}) do
        local active = tabName == name
        tab.Page.Visible = active
        tab.Button.BackgroundColor3 = active and tab.Theme.Accent:Lerp(tab.Theme.Surface, 0.72) or tab.Theme.Surface
        tab.Button.TextColor3 = active and tab.Theme.Text or tab.Theme.Muted
        tab.ButtonStroke.Transparency = active and 0.25 or 0.8
    end
end

local function CreateTabButton(parent, name, order)
    local tab = EchelonWindow:CreateTab(name, TAB_ICONS[name])
    tab.Button.LayoutOrder = order
    tab.Parent = tab.Page -- library controls create rows under parent.Parent
    tab.Gui = EchelonWindow.Gui -- required by the library's mobile-button component
    TabButtons[name] = tab.Button
    TabContents[name] = tab.Page
    TabObjectsByPage[tab.Page] = tab
    return tab
end

local function CreateTabContent(parent, name)
    -- CreateTab creates its own scrolling page; keep this adapter for the existing layout builder.
    return TabContents[name]
end

local function CreateGUI()
    if MainGui and MainGui.Parent then return end

    EchelonWindow = EchelonUI:CreateWindow({
        Title = "ECHELON OS",
        Logo = "rbxassetid://99767531103139",
        Theme = "Dark",
        Accent = ACCENT,
        Width = GUI_W,
        Height = GUI_H,
        SidebarWidth = TABBAR_W,
        DisplayOrder = 1000
    })
    local gui = EchelonWindow.Gui
    local main = EchelonWindow.Main
    local header = EchelonWindow.Header
    local title = EchelonWindow.Title
    local tabBar = EchelonWindow.Sidebar
    local contentHolder = EchelonWindow.Content
    local minBtn = header:FindFirstChild("Minimize")
    local closeBtn = header:FindFirstChild("Close")

    CreateTabButton(tabBar, "ESP", 1)
    CreateTabButton(tabBar, "Combat", 2)
    CreateTabButton(tabBar, "Move", 3)
    CreateTabButton(tabBar, "World", 4)
    CreateTabButton(tabBar, "Aim", 5)
    CreateTabButton(tabBar, "Settings", 6)

    local espTab = CreateTabContent(contentHolder, "ESP")
    local combatTab = CreateTabContent(contentHolder, "Combat")
    local moveTab = CreateTabContent(contentHolder, "Move")
    local worldTab = CreateTabContent(contentHolder, "World")
    local aimTab = CreateTabContent(contentHolder, "Aim")
    local settingsTab = CreateTabContent(contentHolder, "Settings")

    -- ESP
    CreateSection(espTab, "PLAYER")
    CreateToggle(espTab, "Player ESP",   Toggles.PlayerESP,   function(v) Toggles.PlayerESP   = v end)
    CreateToggle(espTab, "Name ESP",     Toggles.NameESP,     function(v) Toggles.NameESP     = v end)
    CreateToggle(espTab, "Distance ESP", Toggles.DistanceESP, function(v) Toggles.DistanceESP = v end)
    CreateToggle(espTab, "Health ESP",   Toggles.HealthESP,   function(v) Toggles.HealthESP   = v end)
    CreateToggle(espTab, "Killer ESP",   Toggles.KillerESP,   function(v) Toggles.KillerESP   = v end)
    CreateToggle(espTab, "Mask ESP",     Toggles.MaskESP,     function(v) Toggles.MaskESP     = v end)
    CreateToggle(espTab, "Chased ESP",   Toggles.ChasedESP,   function(v) Toggles.ChasedESP   = v end)

    CreateSection(espTab, "OBJECTS")
    CreateToggle(espTab, "Generator ESP",      Toggles.GeneratorESP, function(v) Toggles.GeneratorESP = v; RequestRefresh() end)
    CreateToggle(espTab, "Generator Progress", Toggles.GenProgress,  function(v) Toggles.GenProgress  = v; RequestRefresh() end)
    CreateToggle(espTab, "Gate ESP",           Toggles.GateESP,      function(v) Toggles.GateESP      = v; RequestRefresh() end)
    CreateToggle(espTab, "Pallet ESP",         Toggles.PalletESP,    function(v) Toggles.PalletESP    = v; RequestRefresh() end)
    CreateToggle(espTab, "Window ESP",         Toggles.WindowESP,    function(v) Toggles.WindowESP    = v; RequestRefresh() end)
    CreateToggle(espTab, "Hook ESP",           Toggles.HookESP,      function(v) Toggles.HookESP      = v; RequestRefresh() end)

    CreateSection(espTab, "RGB COLOR EDITOR")
    local function AddRGBEditor(label, colorGetter, colorSetter)
        local initial = colorGetter()
        local r, g, b = math.floor(initial.R * 255), math.floor(initial.G * 255), math.floor(initial.B * 255)
        CreateSection(espTab, label .. " COLOR")
        CreateSlider(espTab, label .. " Red", 0, 255, r, function(v) r = math.floor(v); colorSetter(Color3.fromRGB(r,g,b)); RequestRefresh() end)
        CreateSlider(espTab, label .. " Green", 0, 255, g, function(v) g = math.floor(v); colorSetter(Color3.fromRGB(r,g,b)); RequestRefresh() end)
        CreateSlider(espTab, label .. " Blue", 0, 255, b, function(v) b = math.floor(v); colorSetter(Color3.fromRGB(r,g,b)); RequestRefresh() end)
    end
    AddRGBEditor("Killer", function() return Config.Players.Killer.Color end, function(c) Config.Players.Killer.Color = c end)
    AddRGBEditor("Survivor", function() return Config.Players.Survivor.Color end, function(c) Config.Players.Survivor.Color = c end)
    AddRGBEditor("Generator", function() return Config.Objects.Generator.Color end, function(c) Config.Objects.Generator.Color = c end)
    AddRGBEditor("Gate", function() return Config.Objects.Gate.Color end, function(c) Config.Objects.Gate.Color = c end)
    AddRGBEditor("Pallet", function() return Config.Objects.Pallet.Color end, function(c) Config.Objects.Pallet.Color = c end)
    AddRGBEditor("Window", function() return Config.Objects.Window.Color end, function(c) Config.Objects.Window.Color = c end)
    AddRGBEditor("Hook", function() return Config.Objects.Hook.Color end, function(c) Config.Objects.Hook.Color = c end)

    CreateSection(espTab, "ALERTS")
    CreateToggle(espTab, "Killer Alert", Toggles.KillerAlert, function(v) Toggles.KillerAlert = v end)

    -- COMBAT
    CreateSection(combatTab, "PARRY")
    CreateToggle(combatTab, "Auto Parry",        Toggles.AutoParry,       function(v) Toggles.AutoParry = v end)
    CreateSlider(combatTab, "Parry Distance", 5, 30, Settings.ParryDistance, function(v) Settings.ParryDistance = v end)
    CreateSlider(combatTab, "Facing Sensitivity", -100, 100, math.floor(Settings.ParryFacingSensitivity * 100), function(v) Settings.ParryFacingSensitivity = v / 100 end)
    CreateToggle(combatTab, "Killer Animation Recorder", Toggles.AnimationRecorder, function(v) Toggles.AnimationRecorder = v end)
    CreateToggle(combatTab, "Auto Wiggle", Toggles.AutoWiggle, function(v) Toggles.AutoWiggle = v end, "AutoWiggle", "repeat")
    CreateToggle(combatTab, "Auto Flee Killer", Toggles.AutoFlee, function(v) Toggles.AutoFlee = v end, "AutoFlee", "route")
    CreateToggle(combatTab, "Anti Knockdown", Toggles.AntiKnockdown, function(v) Toggles.AntiKnockdown = v end, "AntiKnockdown", "shield-check")
    CreateToggle(combatTab, "Fast Vault", Toggles.FastVault, function(v) Toggles.FastVault = v end, "FastVault", "zap")
    CreateSlider(combatTab, "Vault Animation Speed", 1, 5, FastVaultSpeed, function(v) FastVaultSpeed = v end)
    CreateToggle(combatTab, "No Parry Cooldown", Toggles.NoParryCooldown, function(v) Toggles.NoParryCooldown = v end)

    CreateSection(combatTab, "SURVIVOR")
    CreateToggle(combatTab, "Auto Pallet Drop",  Toggles.SURV_AutoPallet,     function(v) Toggles.SURV_AutoPallet = v end)
    CreateToggle(combatTab, "Auto Dodge Spear",  Toggles.SURV_AutoDodgeSpear, function(v) Toggles.SURV_AutoDodgeSpear = v end)

    CreateSection(combatTab, "KILLER")
    CreateToggle(combatTab, "Spear Aimbot",      Toggles.SPEAR_Aimbot,        function(v) Toggles.SPEAR_Aimbot = v end)
    CreateToggle(combatTab, "Anti Pallet Stun",  Toggles.AntiStun,            function(v) Toggles.AntiStun = v end)
    CreateToggle(combatTab, "Anti Blind",        Toggles.AntiBlind,           function(v) Toggles.AntiBlind = v end)

    CreateSection(combatTab, "SKILLS")
    CreateToggle(combatTab, "Auto Skill Check",  Toggles.AutoSkillCheck, function(v)
        Toggles.AutoSkillCheck = v
        if v then
            RescanSkillCheck()
            if SkillCheckCheck and SkillCheckCheck.Visible then OnSkillCheckVisible() end
        elseif SkillCheckHeartbeatConn then
            SkillCheckHeartbeatConn:Disconnect()
            SkillCheckHeartbeatConn = nil
        end
    end)

    -- MOVE
    CreateSection(moveTab, "MOVEMENT")
    CreateToggle(moveTab, "Moonwalk", Toggles.Moonwalk, function(v)
        Toggles.Moonwalk = v
        if v then
            Toggles.ReverseMoonwalk = false
            local reverseControl = FeatureControls.ReverseMoonwalk
            if reverseControl then reverseControl.Set(false) end
        else
            MoonwalkStop()
        end
    end, "Moonwalk", "footprints")
    CreateToggle(moveTab, "Reverse Moonwalk", Toggles.ReverseMoonwalk, function(v)
        Toggles.ReverseMoonwalk = v
        if v then
            Toggles.Moonwalk = false
            local moonwalkControl = FeatureControls.Moonwalk
            if moonwalkControl then moonwalkControl.Set(false) end
        else
            MoonwalkStop()
        end
    end, "ReverseMoonwalk", "footprints")
    CreateSlider(moveTab, "Zigzag Speed", 1, 100, math.clamp(Settings.MoonwalkZigzagSpeed, 1, 100), function(v)
        Settings.MoonwalkZigzagSpeed = v
    end)
    CreateSlider(moveTab, "Movement Boost", 100, 200, math.floor(Settings.MoonwalkBoostPower * 100 + 0.5), function(v)
        Settings.MoonwalkBoostPower = v / 100
    end)
    CreateToggle(moveTab, "No Turn Limit", Toggles.NoTurnLimit, function(v) Toggles.NoTurnLimit = v end, "NoTurnLimit", "refresh-cw")
    CreateToggle(moveTab, "No Fall", Toggles.NoFall, function(v) Toggles.NoFall = v end, "NoFall", "shield-check")

    -- WORLD
    CreateSection(worldTab, "WORLD")
    CreateToggle(worldTab, "Fullbright",         Toggles.Fullbright, function(v) Toggles.Fullbright = v end)
    CreateToggle(worldTab, "Anti Camera Shake",  Toggles.AntiShake,  function(v) Toggles.AntiShake = v end)
    CreateSection(worldTab, "CAMERA")
    CreateToggle(worldTab, "Enable FOV Override", Settings.FOVEnabled, function(v)
        Settings.FOVEnabled = v
        if not v and Workspace.CurrentCamera then
            Workspace.CurrentCamera.FieldOfView = OriginalFOV
        end
    end)
    CreateSlider(worldTab, "Field of View", 30, 140, Settings.FOV, function(value)
        Settings.FOV = value
        if Settings.FOVEnabled and Workspace.CurrentCamera then
            Workspace.CurrentCamera.FieldOfView = value
        end
    end)
    CreateToggle(worldTab, "Shift Lock (Face Camera)", Settings.ShiftLock, function(v)
        Settings.ShiftLock = v
        if not v then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and ShiftLockState.Active then
                if ShiftLockState.OriginalAutoRotate ~= nil then
                    hum.AutoRotate = ShiftLockState.OriginalAutoRotate
                else
                    hum.AutoRotate = true
                end
            end
            ShiftLockState.Active = false
            ShiftLockState.OriginalAutoRotate = nil
        end
    end, "ShiftLock", "lock")
    CreateToggle(worldTab, "Infinity Zoom Out", Settings.InfinityZoom, function(v)
        Settings.InfinityZoom = v
        LocalPlayer.CameraMaxZoomDistance = v and 10000 or OriginalCameraMaxZoom
        LocalPlayer.CameraMinZoomDistance = v and 0 or OriginalCameraMinZoom
    end)

    CreateSection(aimTab, "KILLER ABILITIES")
    local powerSelect = Instance.new("TextButton")
    powerSelect.Size = UDim2.new(1, -8, 0, 36)
    powerSelect.BackgroundColor3 = BG_ROW
    powerSelect.BorderSizePixel = 0
    powerSelect.Text = "Masked Power: Cobra  (click to cycle)"
    powerSelect.TextColor3 = TXT
    powerSelect.Font = Enum.Font.GothamMedium
    powerSelect.TextSize = 11
    powerSelect.Parent = aimTab
    Instance.new("UICorner", powerSelect).CornerRadius = UDim.new(0, 8)
    local maskedPowers = {"Cobra", "Richter", "Brandon", "Rabbit", "Alex"}
    local selectedPower = 1
    powerSelect.MouseButton1Click:Connect(function()
        selectedPower = selectedPower % #maskedPowers + 1
        powerSelect.Text = "Masked Power: " .. maskedPowers[selectedPower] .. "  (click to cycle)"
    end)
    local activatePower = Instance.new("TextButton")
    activatePower.Size = UDim2.new(1, -8, 0, 36)
    activatePower.BackgroundColor3 = Color3.fromRGB(0, 112, 190)
    activatePower.BorderSizePixel = 0
    activatePower.Text = "Activate Power"
    activatePower.TextColor3 = Color3.new(1,1,1)
    activatePower.Font = Enum.Font.GothamBold
    activatePower.TextSize = 12
    activatePower.Parent = aimTab
    local activateIcon = Instance.new("ImageLabel")
    activateIcon.Size = UDim2.fromOffset(16, 16)
    activateIcon.Position = UDim2.new(0, 12, 0.5, -8)
    activateIcon.BackgroundTransparency = 1
    activateIcon.Image = IconLibrary["zap"] or ""
    activateIcon.ImageColor3 = Color3.new(1,1,1)
    activateIcon.Parent = activatePower
    AddIconFallback(activateIcon, "▶")
    Instance.new("UICorner", activatePower).CornerRadius = UDim.new(0, 8)
    activatePower.MouseButton1Click:Connect(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local killers = remotes and remotes:FindFirstChild("Killers")
        local masked = killers and killers:FindFirstChild("Masked")
        local event = masked and masked:FindFirstChild("Activatepower")
        if event and event:IsA("RemoteEvent") then pcall(function() event:FireServer(maskedPowers[selectedPower]) end) end
    end)
    local deactivatePower = Instance.new("TextButton")
    deactivatePower.Size = UDim2.new(1, -8, 0, 36)
    deactivatePower.BackgroundColor3 = BG_ROW
    deactivatePower.BorderSizePixel = 0
    deactivatePower.Text = "Deactivate Power"
    deactivatePower.TextColor3 = TXT
    deactivatePower.Font = Enum.Font.GothamMedium
    deactivatePower.TextSize = 12
    deactivatePower.Parent = aimTab
    local deactivateIcon = Instance.new("ImageLabel")
    deactivateIcon.Size = UDim2.fromOffset(16, 16)
    deactivateIcon.Position = UDim2.new(0, 12, 0.5, -8)
    deactivateIcon.BackgroundTransparency = 1
    deactivateIcon.Image = IconLibrary["power"] or ""
    deactivateIcon.ImageColor3 = TXT
    deactivateIcon.Parent = deactivatePower
    AddIconFallback(deactivateIcon, "■")
    Instance.new("UICorner", deactivatePower).CornerRadius = UDim.new(0, 8)
    deactivatePower.MouseButton1Click:Connect(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local killers = remotes and remotes:FindFirstChild("Killers")
        local masked = killers and killers:FindFirstChild("Masked")
        local event = masked and masked:FindFirstChild("Deactivatepower")
        if event and event:IsA("RemoteEvent") then pcall(function() event:FireServer() end) end
    end)

    -- AIM (new)
    CreateSection(aimTab, "TRAJECTORY")
    CreateSection(aimTab, "TARGET LOCK")
    CreateToggle(aimTab, "Killer Aim", Toggles.KillerAim, function(v) Toggles.KillerAim = v; KillerAimActive = v; if not v then KillerAimTarget = nil end end, "KillerAim", "crosshair")
    local killerAimKeyButton = Instance.new("TextButton")
    killerAimKeyButton.Size = UDim2.new(1, -8, 0, 34)
    killerAimKeyButton.BackgroundColor3 = BG_ROW
    killerAimKeyButton.BorderSizePixel = 0
    killerAimKeyButton.Text = "Killer Aim Key: " .. KillerAimKey.Name .. "  (change)"
    killerAimKeyButton.TextColor3 = TXT
    killerAimKeyButton.Font = Enum.Font.GothamMedium
    killerAimKeyButton.TextSize = 11
    killerAimKeyButton.Parent = aimTab
    Instance.new("UICorner", killerAimKeyButton).CornerRadius = UDim.new(0, 8)
    killerAimKeyButton.MouseButton1Click:Connect(function() KillerAimKeyCapture = true; killerAimKeyButton.Text = "Press a key..." end)
    CreateToggle(aimTab, "AimLock Attack", Toggles.AimLockAttack, function(v) Toggles.AimLockAttack = v end, "AimLockAttack", "crosshair")
    CreateToggle(aimTab, "Auto Stalk", Toggles.AutoStalk, function(v) Toggles.AutoStalk = v end, "AutoStalk", "scan-eye")

        CreateToggle(aimTab, "Leap Trajectory", Toggles.LeapTrajectory, function(v)
        Toggles.LeapTrajectory = v
        if v then
            LeapTrajectoryInit()
        else
            LeapTrajectoryCleanup()
        end
    end, "LeapTrajectory", "route")

    -- GUI VISIBILITY KEYBIND
    CreateSection(settingsTab, "GUI SHORTCUT")
    local guiKeyButton = Instance.new("TextButton")
    guiKeyButton.Size = UDim2.new(1, -8, 0, 34)
    guiKeyButton.BackgroundColor3 = BG_ROW
    guiKeyButton.BorderSizePixel = 0
    guiKeyButton.Text = "Hide / Show GUI Key: " .. GUIHideKey.Name .. "   (...)"
    guiKeyButton.TextColor3 = TXT
    guiKeyButton.Font = Enum.Font.GothamMedium
    guiKeyButton.TextSize = 11
    guiKeyButton.Parent = settingsTab
    Instance.new("UICorner", guiKeyButton).CornerRadius = UDim.new(0, 8)
    guiKeyButton.MouseButton1Click:Connect(function()
        GUIHideKeyCapture = true
        guiKeyButton.Text = "Press a key..."
    end)

    -- MOBILE CONTROLS SETTINGS
    CreateSection(settingsTab, "FLOATING BUTTONS")
    local editHint = Instance.new("TextLabel")
    editHint.Size = UDim2.new(1, -12, 0, 30)
    editHint.BackgroundTransparency = 1
    editHint.Text = "Tap the phone icon beside a feature to show its floating control. Drag it to move."
    editHint.TextColor3 = ACCENT_2
    editHint.TextWrapped = true
    editHint.TextXAlignment = Enum.TextXAlignment.Left
    editHint.Font = Enum.Font.Gotham
    editHint.TextSize = 10
    editHint.Parent = settingsTab

    local saveButton = Instance.new("TextButton")
    saveButton.Size = UDim2.new(1, -8, 0, 34)
    saveButton.BackgroundColor3 = BG_ROW
    saveButton.BorderSizePixel = 0
    saveButton.Text = "Save Button Positions"
    saveButton.TextColor3 = TXT
    saveButton.Font = Enum.Font.GothamMedium
    saveButton.TextSize = 12
    saveButton.Parent = settingsTab
    Instance.new("UICorner", saveButton).CornerRadius = UDim.new(0, 8)
    saveButton.MouseButton1Click:Connect(function()
        local ok = SaveMobilePositions()
        Notify("Echelon OS", ok and "Button positions saved" or "Executor file access unavailable")
    end)

    CreateSlider(settingsTab, "Floating Button Size", 52, 112, MobileControlSize, function(value)
        MobileControlSize = value
        for _, floating in pairs(MobileButtons) do
            if floating and floating.Parent then floating.Size = UDim2.fromOffset(value, value) end
        end
    end)
    CreateSection(settingsTab, "HOW TO USE")
    local help = Instance.new("TextLabel")
    help.Size = UDim2.new(1, -12, 0, 54)
    help.BackgroundTransparency = 1
    help.Text = "Use the phone icon beside a feature to show its floating button. Drag it to move, use its Key control to assign a shortcut, then save positions in Settings."
    help.TextColor3 = ACCENT_2
    help.TextWrapped = true
    help.TextXAlignment = Enum.TextXAlignment.Left
    help.Font = Enum.Font.Gotham
    help.TextSize = 10
    help.Parent = settingsTab

    SetTab("ESP")

    -- The library owns the window close/minimize controls and drag behavior.
    -- Window dragging is handled by EchelonUI itself.


    UserInputService.InputBegan:Connect(function(input, processed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if KillerAimKeyCapture then
            if input.KeyCode ~= Enum.KeyCode.Escape then KillerAimKey = input.KeyCode end
            KillerAimKeyCapture = false
            killerAimKeyButton.Text = "Killer Aim Key: " .. KillerAimKey.Name .. "  (change)"
            return
        end
        if input.KeyCode == KillerAimKey and not processed and Toggles.KillerAim then
            KillerAimActive = not KillerAimActive
            local control = FeatureControls.KillerAim
            if control then control.Set(KillerAimActive) end
        end
        if GUIHideKeyCapture then
            if input.KeyCode == Enum.KeyCode.Escape then
                GUIHideKeyCapture = false
                guiKeyButton.Text = "Hide / Show GUI Key: " .. GUIHideKey.Name .. "   (...)"
                return
            end
            GUIHideKey = input.KeyCode
            GUIHideKeyCapture = false
            guiKeyButton.Text = "Hide / Show GUI Key: " .. GUIHideKey.Name .. "   (...)"
            return
        end
        if processed then return end
        if input.KeyCode == GUIHideKey then
            main.Visible = not main.Visible
        end
    end)

    MainGui = gui
end

local function SetupGui()
    if IndicatorGui and IndicatorGui.Parent then return end
    IndicatorGui = Instance.new("ScreenGui")
    IndicatorGui.Name = "EchelonOS_Indicators"
    IndicatorGui.IgnoreGuiInset = true
    IndicatorGui.DisplayOrder = 999
    IndicatorGui.ResetOnSpawn = false
    Mount(IndicatorGui)
end

-- ═══════════════════════════════════════════════════════════════════
--  ESP UTILITIES
-- ═══════════════════════════════════════════════════════════════════
local function GetGameValue(obj, name)
    if not obj then return nil end
    local attr = obj:GetAttribute(name)
    if attr ~= nil then return attr end
    local child = obj:FindFirstChild(name)
    if child then
        local ok, v = pcall(function() return child.Value end)
        if ok then return v end
    end
    return nil
end

local function ApplyHighlight(object, color)
    local h = object:FindFirstChild("H") or Instance.new("Highlight")
    h.Name = "H"
    h.Adornee = object
    h.FillColor = color
    h.OutlineColor = color
    h.FillTransparency = 0.8
    h.OutlineTransparency = 0.3
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = object
end

local function RemoveHighlight(obj)
    local h = obj:FindFirstChild("H")
    if h then h:Destroy() end
end

local function CreateBillboardTag(text, color, size, textSize)
    local bb = Instance.new("BillboardGui")
    bb.Name = "BitchHook"
    bb.AlwaysOnTop = true
    bb.Size = size or UDim2.new(0, 120, 0, 30)
    local label = Instance.new("TextLabel")
    label.Name = "BitchHook"
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color
    label.TextStrokeTransparency = 0
    label.TextStrokeColor3 = Color3.new(0, 0, 0)
    label.Font = Enum.Font.GothamBold
    label.TextSize = textSize or 10
    label.TextWrapped = true
    label.RichText = true
    label.Parent = bb
    return bb
end

-- ═══════════════════════════════════════════════════════════════════
--  PLAYER NAMETAG
-- ═══════════════════════════════════════════════════════════════════
local function CleanupPlayerESP(player)
    if player.Character then
        local root = player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            for _, n in ipairs({"BitchHook", "MaskHook"}) do
                local o = root:FindFirstChild(n) if o then o:Destroy() end
            end
        end
        local h = player.Character:FindFirstChild("H")
        if h then h:Destroy() end
    end
    if IndicatorGui then
        for _, n in ipairs({player.Name .. "_Chased", player.Name .. "_Killer"}) do
            local o = IndicatorGui:FindFirstChild(n) if o then o:Destroy() end
        end
    end
end

local function BuildNameText(baseName, distance, humanoid)
    local parts = {}
    if Toggles.NameESP and baseName and baseName ~= "" then table.insert(parts, baseName) end
    if Toggles.DistanceESP then table.insert(parts, "[" .. distance .. " studs]") end
    if Toggles.HealthESP and humanoid then
        table.insert(parts, string.format("[%d/%d HP]", math.floor(humanoid.Health), math.floor(humanoid.MaxHealth)))
    end
    return #parts > 0 and table.concat(parts, "\n") or "●"
end

local function updatePlayerNametag(player)
    if not IndicatorGui or not IndicatorGui.Parent then return end
    if not Toggles.PlayerESP then CleanupPlayerESP(player) return end
    if not player.Character then CleanupPlayerESP(player) return end

    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
    if not rootPart then CleanupPlayerESP(player) return end

    local teamName = (player.Team and player.Team.Name:lower()) or ""
    local selectedKillerAttr = GetGameValue(player, "SelectedKiller")
    local rawMask   = GetGameValue(player, "Mask") or GetGameValue(player.Character, "Mask")
    local isKnocked = GetGameValue(player.Character, "Knocked")
    local isHooked  = GetGameValue(player.Character, "IsHooked")
    local isChased  = GetGameValue(player.Character, "IsChased")

    local isKiller = teamName:find("killer") ~= nil
    local color = isKiller and Config.Players.Killer.Color or Config.Players.Survivor.Color

    if isHooked then
        color = Color3.fromRGB(255, 182, 193)
    elseif humanoid and humanoid.Health < humanoid.MaxHealth then
        color = isKnocked and Color3.fromRGB(200, 100, 0) or Color3.fromRGB(200, 200, 0)
    end

    local distance = 0
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        distance = math.floor((rootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude)
    end

    local baseName = (isKiller and selectedKillerAttr and tostring(selectedKillerAttr) ~= "")
        and tostring(selectedKillerAttr) or player.Name

    local billboard = rootPart:FindFirstChild("BitchHook")
    local nameText  = BuildNameText(baseName, distance, humanoid)
    if not billboard then
        billboard = CreateBillboardTag(nameText, color)
        billboard.Adornee = rootPart
        billboard.Parent  = rootPart
    else
        local lbl = billboard:FindFirstChild("BitchHook") or billboard:FindFirstChildOfClass("TextLabel")
        if lbl then lbl.Text = nameText; lbl.TextColor3 = color end
    end
    ApplyHighlight(player.Character, color)

    local hasMask = false
    if Toggles.MaskESP and isKiller and string.match(tostring(selectedKillerAttr):lower(), "masked") and rawMask then
        local searchMask = tostring(rawMask):lower()
        for key, name in pairs(MaskNames) do
            if key:lower() == searchMask then
                hasMask = true
                local mb = rootPart:FindFirstChild("MaskHook")
                if not mb then
                    mb = CreateBillboardTag(name, MaskColors[key] or Color3.new(1,1,1), UDim2.new(0, 100, 0, 20), 12)
                    mb.Name, mb.StudsOffset = "MaskHook", Vector3.new(0, 3, 0)
                    mb.Adornee, mb.Parent    = rootPart, rootPart
                else
                    local lbl = mb:FindFirstChild("BitchHook") or mb:FindFirstChildOfClass("TextLabel")
                    if lbl then lbl.Text = name; lbl.TextColor3 = MaskColors[key] or Color3.new(1,1,1) end
                end
                break
            end
        end
    end
    if not hasMask then
        local mb = rootPart:FindFirstChild("MaskHook")
        if mb then mb:Destroy() end
    end

    local chasedLabel2D = IndicatorGui:FindFirstChild(player.Name .. "_Chased")
    if Toggles.ChasedESP and isChased then
        local ct3 = billboard:FindFirstChild("ChasedLabel")
        if not ct3 then
            ct3 = Instance.new("TextLabel", billboard)
            ct3.Name = "ChasedLabel"
            ct3.Size, ct3.Position, ct3.BackgroundTransparency = UDim2.new(1,0,1,0), UDim2.new(0,0,-1.2,0), 1
            ct3.Font, ct3.TextSize = Enum.Font.GothamBold, 24
        end
        ct3.Text, ct3.TextColor3, ct3.TextStrokeTransparency = "!!", color, 0

        if not chasedLabel2D then
            chasedLabel2D = Instance.new("TextLabel", IndicatorGui)
            chasedLabel2D.Name, chasedLabel2D.BackgroundTransparency = player.Name .. "_Chased", 1
            chasedLabel2D.Font, chasedLabel2D.TextSize, chasedLabel2D.TextStrokeTransparency = Enum.Font.GothamBold, 24, 0
            chasedLabel2D.AnchorPoint = Vector2.new(0.5, 0.5)
        end
        chasedLabel2D.Text, chasedLabel2D.TextColor3 = "!!", color

        local sp, onScreen = Workspace.CurrentCamera:WorldToScreenPoint(rootPart.Position)
        if onScreen then
            chasedLabel2D.Visible = false
        else
            chasedLabel2D.Visible = true
            local vc  = Workspace.CurrentCamera.ViewportSize / 2
            local dir = Vector2.new(sp.X, sp.Y) - vc
            if sp.Z < 0 then dir = -dir end
            local ms = math.max(math.abs(dir.X)/(vc.X-30), math.abs(dir.Y)/(vc.Y-30))
            chasedLabel2D.Position = UDim2.new(0, vc.X + dir.X/(ms==0 and 1 or ms), 0, vc.Y + dir.Y/(ms==0 and 1 or ms))
        end
    else
        if chasedLabel2D then chasedLabel2D:Destroy() end
        local ct3 = billboard:FindFirstChild("ChasedLabel")
        if ct3 then ct3:Destroy() end
    end

    local killerLabel2D = IndicatorGui:FindFirstChild(player.Name .. "_Killer")
    if Toggles.KillerESP and isKiller then
        if not killerLabel2D then
            killerLabel2D = Instance.new("TextLabel", IndicatorGui)
            killerLabel2D.Name, killerLabel2D.BackgroundTransparency = player.Name .. "_Killer", 1
            killerLabel2D.Font, killerLabel2D.TextSize, killerLabel2D.TextStrokeTransparency = Enum.Font.GothamBold, 10, 0
            killerLabel2D.Size, killerLabel2D.RichText, killerLabel2D.AnchorPoint = UDim2.new(0, 120, 0, 30), true, Vector2.new(0.5, 0.5)
        end
        killerLabel2D.Text, killerLabel2D.TextColor3 = BuildNameText(baseName, distance, humanoid), color
        local sp, onScreen = Workspace.CurrentCamera:WorldToScreenPoint(rootPart.Position)
        if not onScreen then
            killerLabel2D.Visible = true
            local vc  = Workspace.CurrentCamera.ViewportSize / 2
            local dir = Vector2.new(sp.X, sp.Y) - vc
            if sp.Z < 0 then dir = -dir end
            local ms = math.max(math.abs(dir.X)/(vc.X-30), math.abs(dir.Y)/(vc.Y-30))
            killerLabel2D.Position = UDim2.new(0, vc.X + dir.X/(ms==0 and 1 or ms), 0, vc.Y + dir.Y/(ms==0 and 1 or ms))
        else
            killerLabel2D.Visible = false
        end
    elseif killerLabel2D then
        killerLabel2D:Destroy()
    end
end

-- ═══════════════════════════════════════════════════════════════════
--  GENERATOR PROGRESS
-- ═══════════════════════════════════════════════════════════════════
local function updateGeneratorProgress(generator)
    if not generator or not generator.Parent then return true end
    if not Toggles.GenProgress then
        local bb = generator:FindFirstChild("GenBitchHook")
        if bb then bb:Destroy() end
        return false
    end
    local percent   = GetGameValue(generator, "RepairProgress") or GetGameValue(generator, "Progress") or 0
    local billboard = generator:FindFirstChild("GenBitchHook")
    if percent >= 100 then
        if billboard then billboard:Destroy() end
        local h = generator:FindFirstChild("H")
        if h then h:Destroy() end
        return true
    end
    local cp = math.clamp(percent, 0, 100)
    local finalColor = cp < 50
        and Config.Objects.Generator.Color:Lerp(Color3.fromRGB(180, 180, 0), cp / 50)
        or  Color3.fromRGB(180, 180, 0):Lerp(Color3.fromRGB(0, 150, 0), (cp - 50) / 50)
    local pctStr = string.format("[%.2f%%]", percent)
    if not billboard then
        billboard = CreateBillboardTag(pctStr, finalColor)
        billboard.Name, billboard.StudsOffset = "GenBitchHook", Vector3.new(0, 2, 0)
        billboard.Adornee = generator:FindFirstChild("defaultMaterial", true) or generator
        billboard.Parent  = generator
    else
        local lbl = billboard:FindFirstChild("BitchHook") or billboard:FindFirstChildOfClass("TextLabel")
        if lbl then lbl.Text = pctStr; lbl.TextColor3 = finalColor end
    end
    return false
end

function RefreshESP()
    ActiveGenerators = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj.Name == "Window" then
            if Toggles.WindowESP then ApplyHighlight(obj, Config.Objects.Window.Color)
            else RemoveHighlight(obj) end
        end
    end
    local Map = Workspace:FindFirstChild("Map")
    if not Map then return end
    for _, obj in ipairs(Map:GetDescendants()) do
        if obj.Name == "Generator" then
            if Toggles.GeneratorESP then
                ApplyHighlight(obj, Config.Objects.Generator.Color)
                if Toggles.GenProgress then table.insert(ActiveGenerators, obj)
                else local bb = obj:FindFirstChild("GenBitchHook") if bb then bb:Destroy() end end
            else
                RemoveHighlight(obj)
                local bb = obj:FindFirstChild("GenBitchHook") if bb then bb:Destroy() end
            end
        elseif obj.Name == "Hook" then
            local m = obj:FindFirstChild("Model")
            if m then
                for _, p in ipairs(m:GetDescendants()) do
                    if p:IsA("MeshPart") then
                        if Toggles.HookESP then ApplyHighlight(p, Config.Objects.Hook.Color)
                        else RemoveHighlight(p) end
                    end
                end
            end
        elseif obj.Name == "Palletwrong" or obj.Name == "Pallet" then
            if Toggles.PalletESP then ApplyHighlight(obj, Config.Objects.Pallet.Color)
            else RemoveHighlight(obj) end
        elseif obj.Name == "Gate" then
            if Toggles.GateESP then ApplyHighlight(obj, Config.Objects.Gate.Color)
            else RemoveHighlight(obj) end
        end
    end
end

-- ═══════════════════════════════════════════════════════════════════
--  EVENTS
-- ═══════════════════════════════════════════════════════════════════
Workspace.ChildAdded:Connect(function(c)
    if c.Name == "Map" then task.wait(1) RefreshESP() end
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.3)
    if not IndicatorGui or not IndicatorGui.Parent then SetupGui() end
    if not MainGui or not MainGui.Parent then CreateGUI() end
    task.delay(1, function() RescanSkillCheck() end)
    task.delay(0.6, function() HookFastVault(LocalPlayer.Character) end)
end)

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        player.CharacterAdded:Connect(function(character) task.delay(0.4, function() if (Toggles.AutoParry or Toggles.AnimationRecorder) and IsKillerPlayer(player) then HookKillerParry(character) end end) end)
    end
end
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character) task.delay(0.4, function() if (Toggles.AutoParry or Toggles.AnimationRecorder) and IsKillerPlayer(player) then HookKillerParry(character) end end) end)
end)
if LocalPlayer.Character then task.delay(0.6, function() HookFastVault(LocalPlayer.Character) end) end

PlayerGui.ChildAdded:Connect(function(child)
    if child.Name == "SkillCheckPromptGui" then
        task.delay(0.1, function() RescanSkillCheck() end)
        task.delay(0.5, function() RescanSkillCheck() end)
    end
end)

-- ═══════════════════════════════════════════════════════════════════
--  MAIN LOOP
-- ═══════════════════════════════════════════════════════════════════
RunService.Heartbeat:Connect(function()
    local now = tick()
    if now - LastUpdateTick < 0.05 then return end
    LastUpdateTick = now

    if not MainGui or not MainGui.Parent then CreateGUI() end
    if not IndicatorGui or not IndicatorGui.Parent then SetupGui() end

    local activeCamera = Workspace.CurrentCamera

    -- Optional Shift Lock, paused while Moonwalk controls facing.
    if Settings.ShiftLock and not Toggles.Moonwalk and not Toggles.ReverseMoonwalk then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if hum and root and activeCamera and hum.Health > 0 then
            if not ShiftLockState.Active then
                ShiftLockState.Active = true
                ShiftLockState.OriginalAutoRotate = hum.AutoRotate
            end
            hum.AutoRotate = false
            local look = activeCamera.CFrame.LookVector
            local targetYaw = math.deg(math.atan2(look.X, look.Z)) + 180
            local _, currentY = root.CFrame:ToEulerAnglesYXZ()
            local currentYaw = math.deg(currentY)
            local diff = (targetYaw - currentYaw + 180) % 360 - 180
            root.CFrame = CFrame.new(root.Position)
                * CFrame.Angles(0, math.rad(currentYaw + diff * 0.22), 0)
        end
    elseif ShiftLockState.Active then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            if ShiftLockState.OriginalAutoRotate ~= nil then
                hum.AutoRotate = ShiftLockState.OriginalAutoRotate
            else
                hum.AutoRotate = true
            end
        end
        ShiftLockState.Active = false
        ShiftLockState.OriginalAutoRotate = nil
    end

    if Toggles.Fullbright then
        Lighting.Ambient        = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.Brightness     = 2
        Lighting.ClockTime      = 14
        Lighting.GlobalShadows  = false
        Lighting.FogEnd         = 9e9
    else
        Lighting.Ambient        = OriginalLighting.Ambient
        Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
        Lighting.Brightness     = OriginalLighting.Brightness
        Lighting.ClockTime      = OriginalLighting.ClockTime
        Lighting.GlobalShadows  = OriginalLighting.GlobalShadows
        Lighting.FogEnd         = OriginalLighting.FogEnd
    end

    if Toggles.AntiBlind and BlindSignal then BlockSignal("Blind", BlindSignal)
    else UnblockSignal("Blind") end
    if Toggles.AntiShake and ShakeSignal then BlockSignal("Shake", ShakeSignal)
    else UnblockSignal("Shake") end

    SyncNoFall()
    NoTurnLimitStep()
    if Toggles.AutoParry or Toggles.AnimationRecorder then ScanKillerParryHooks() end
    if Toggles.NoParryCooldown then ClearParryCooldowns() end
    AutoWiggleStep()
    AutoFleeStep()
    AntiKnockdownStep()
    AutoStalkStep()
    AutoPalletStep()
    AutoDodgeSpearStep()
    SpearAimbotStep()
    AlertStep()
    LeapTrajectoryStep()

    if now - LastFullESPRefresh > 5 then
        LastFullESPRefresh = now
        RefreshESP()
    end

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then updatePlayerNametag(p) end
    end

    for i = #ActiveGenerators, 1, -1 do
        local g = ActiveGenerators[i]
        if g and g.Parent then
            if updateGeneratorProgress(g) then table.remove(ActiveGenerators, i) end
        else
            table.remove(ActiveGenerators, i)
        end
    end
end)


-- Apply FOV after the default camera controller so its update does not fight the game camera.
pcall(function() RunService:UnbindFromRenderStep("EchelonOS_FOV") end)
RunService:BindToRenderStep("EchelonOS_FOV", Enum.RenderPriority.Camera.Value + 1, function()
    local camera = Workspace.CurrentCamera
    if camera and Settings.FOVEnabled and math.abs(camera.FieldOfView - Settings.FOV) > 0.05 then
        camera.FieldOfView = Settings.FOV
    end
end)

-- Moonwalk and camera targeting RenderStepped
RunService.RenderStepped:Connect(function(dt)
    MoonwalkStep(dt)
    KillerAimStep()
    AimLockAttackStep()
end)

LocalPlayer.CharacterAdded:Connect(function()
    MoonwalkStop()
end)

Players.PlayerRemoving:Connect(function(p)
    if not IndicatorGui then return end
    for _, n in ipairs({p.Name .. "_Chased", p.Name .. "_Killer", p.Name}) do
        local obj = IndicatorGui:FindFirstChild(n)
        if obj then obj:Destroy() end
    end
end)

_G.__EchelonOSUnload = function()
    pcall(function() RunService:UnbindFromRenderStep("EchelonOS_FOV") end)
    if MainGui then MainGui:Destroy() MainGui = nil end
    if IndicatorGui then IndicatorGui:Destroy() IndicatorGui = nil end
    MobileButtons = {}
    FeatureControls = {}
    KillerAimActive = false
    KillerAimTarget = nil
    KeybindCapture = nil
    if SkillCheckHeartbeatConn then SkillCheckHeartbeatConn:Disconnect() SkillCheckHeartbeatConn = nil end
    if SkillCheckVisibilityConn then SkillCheckVisibilityConn:Disconnect() SkillCheckVisibilityConn = nil end
    for _, connection in pairs(ParryAnimationHooks) do pcall(function() connection:Disconnect() end) end
    ParryAnimationHooks = setmetatable({}, {__mode = "k"})
    if NoFallRestore then pcall(NoFallRestore) NoFallRestore = nil end
    MoonwalkStop()
    Toggles.Moonwalk = false
    Toggles.ReverseMoonwalk = false
    if ShiftLockState.Active then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                if ShiftLockState.OriginalAutoRotate ~= nil then
                    hum.AutoRotate = ShiftLockState.OriginalAutoRotate
                else
                    hum.AutoRotate = true
                end
            end)
        end
    end
    if Workspace.CurrentCamera then
        pcall(function() Workspace.CurrentCamera.FieldOfView = OriginalFOV end)
    end
    pcall(function()
        LocalPlayer.CameraMaxZoomDistance = OriginalCameraMaxZoom
        LocalPlayer.CameraMinZoomDistance = OriginalCameraMinZoom
    end)
    if LeapTrajectory.Ready then LeapTrajectoryCleanup() end
    for key in pairs(BlockedConns) do UnblockSignal(key) end
    _G.__ModernConfigLoaded = false
end

SetupGui()
CreateGUI()
RefreshESP()
