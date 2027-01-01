-- ═══════════════════════════════════════════════════════════════════
--  ECHELON OS  -  Expanded control interface
-- ═══════════════════════════════════════════════════════════════════
--  Reload with: _G.__EchelonOSUnload()

if _G.__EchelonOSUnload then pcall(_G.__EchelonOSUnload) _G.__EchelonOSUnload = nil end
_G.__ModernConfigLoaded = false
_G.__ModernConfigLoaded = true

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
local PathfindingService  = game:GetService("PathfindingService")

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
    KillerESP = true, MaskESP = true, ChasedESP = true, ZombieESP = false,
    -- Object ESP
    GeneratorESP = true, GenProgress = true, GateESP = true, PalletESP = true,
    WindowESP = true, HookESP = true,
    -- Combat
    AutoParry = false,
    InstantHeal = false,
    PathfindingTP = true, AutoFarmPathfinding = true,
    RevolverAimbot = false,
    AntiStun = false, AntiBlind = false,
    -- Vexity-derived movement / skill features
    CountSpeedPerks = true,
    NoTurnSpeedLoss = false,
    SimulatePerfectLanding = false,
    StalkWhileMoving = false,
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
    ShiftLock = false,
    InfinityZoom = false,
    PerfectLandingCooldown = 15,
    ParryRange = 14, ParryDelay = 0, ParryFacingCheck = true, ParryPingCompensation = true, ParryRangeESP = false,
    RevolverAimbot = {Key = "MouseButton2", TargetPart = "UpperTorso", Priority = "Nearest", Smoothness = 0.15, Radius = 150, OffsetX = 0, OffsetY = 0, PredictionEnabled = true, BulletVelocity = 800, ShowFOV = false},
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
local KillerAimActive = false
local KillerAimTarget = nil
local AimLockTarget = nil
local LastAutoFlee = 0
local LastWiggle = 0
local LastStalk = 0
local LastMovingStalk = 0
local PerfectLandingBoostEnd = 0
local PerfectLandingCooldownEnd = 0
local PerfectLandingStateConn = nil
local NoTurnSpeedOriginalAutoRotate = nil
local NoTurnSpeedCharacter = nil
local AutoStalkConnection = nil
local VaultTracks = setmetatable({}, {__mode = "k"})
local FastVaultSpeed = 1.2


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
--  AUTO PARRY (ANIMATION ID + 20 STUD RANGE)
-- ═══════════════════════════════════════════════════════════════════
local Parry = {Last = 0, Count = 0}
local PARRY_COOLDOWN = 0.42
local PARRY_ANIMATION_NAMES = {
    ["113691709436161"] = "Jason",
    ["71001061734896"] = "Veil",
    ["133963973694"] = "Stalker",
    ["76385865186777"] = "Hidden",
    ["78196404793645"] = "Butcher",
    ["135002183282873"] = "Cure",
}
local PARRY_ANIMATION_IDS = {
    ["113691709436161"] = true,
    ["71001061734896"] = true,
    ["133963973694"] = true,
    ["76385865186777"] = true,
    ["78196404793645"] = true,
    ["135002183282873"] = true,
}
local TriggerParryInput
local ParryAnimationHooks = setmetatable({}, {__mode = "k"})
local ParryPlayerHooks = {}
local ParryPlayerAddedHook

local function ParryStep()
    -- Auto Parry is event-driven by killer animation hooks.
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
--  VEXITY-DERIVED MOVEMENT FEATURES
-- ═══════════════════════════════════════════════════════════════════

local function RestoreNoTurnSpeedState()
    local character = NoTurnSpeedCharacter
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid and NoTurnSpeedOriginalAutoRotate ~= nil then
        pcall(function() humanoid.AutoRotate = NoTurnSpeedOriginalAutoRotate end)
    end
    NoTurnSpeedOriginalAutoRotate = nil
    NoTurnSpeedCharacter = nil
end

local function NoTurnSpeedLossStep(dt)
    local boostActive = Toggles.SimulatePerfectLanding and os.clock() < PerfectLandingBoostEnd
    if not Toggles.NoTurnSpeedLoss and not boostActive then
        if NoTurnSpeedCharacter then RestoreNoTurnSpeedState() end
        return
    end
    if Toggles.Moonwalk or Toggles.ReverseMoonwalk or Settings.ShiftLock then
        return
    end

    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not humanoid or not root or humanoid.Health <= 0 or humanoid.Sit then
        if NoTurnSpeedCharacter then RestoreNoTurnSpeedState() end
        return
    end

    if character:GetAttribute("overridelookscript") or character:GetAttribute("Immobile")
        or character:GetAttribute("IsStunned") or character:GetAttribute("IsHooked")
        or character:GetAttribute("Knocked") or character:GetAttribute("IsCarried") then
        return
    end

    if NoTurnSpeedCharacter ~= character then
        RestoreNoTurnSpeedState()
        NoTurnSpeedCharacter = character
        NoTurnSpeedOriginalAutoRotate = humanoid.AutoRotate
    end

    local moveDirection = humanoid.MoveDirection
    if moveDirection.Magnitude <= 0.05 then
        if Toggles.NoTurnSpeedLoss then
            humanoid.AutoRotate = true
        end
        return
    end

    local flatDirection = Vector3.new(moveDirection.X, 0, moveDirection.Z)
    if flatDirection.Magnitude <= 0.001 then return end
    flatDirection = flatDirection.Unit

    local speed = tonumber(character:GetAttribute("Speed")) or 16
    local multiplier = 1
    if Toggles.CountSpeedPerks then
        local perkMultiplier = tonumber(character:GetAttribute("speedboost")) or 1
        -- Keep the perk/slowdown multiplier, including values below 1.
        multiplier = math.clamp(perkMultiplier, 0.1, 3)
    end
    if boostActive then multiplier = multiplier + 0.4 end

    local cap = 1.35
    multiplier = math.min(multiplier, cap)
    local targetSpeed = speed * multiplier
    local velocity = root.AssemblyLinearVelocity
    root.AssemblyLinearVelocity = Vector3.new(
        flatDirection.X * targetSpeed,
        velocity.Y,
        flatDirection.Z * targetSpeed
    )

    if Toggles.NoTurnSpeedLoss then
        humanoid.AutoRotate = false
        humanoid:Move(flatDirection, false)

        local look = root.CFrame.LookVector
        local flatLook = Vector3.new(look.X, 0, look.Z)
        if flatLook.Magnitude > 0.001 then
            local currentYaw = math.atan2(-flatLook.X, -flatLook.Z)
            local targetYaw = math.atan2(-flatDirection.X, -flatDirection.Z)
            local difference = (targetYaw - currentYaw + math.pi) % (2 * math.pi) - math.pi
            local alpha = math.clamp(26 * (dt or 1 / 60), 0, 1)
            local yaw = currentYaw + difference * alpha
            root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)
        end
    end
end

local function HookPerfectLanding(character)
    if PerfectLandingStateConn then
        PerfectLandingStateConn:Disconnect()
        PerfectLandingStateConn = nil
    end
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    PerfectLandingStateConn = humanoid.StateChanged:Connect(function(_, newState)
        if not Toggles.SimulatePerfectLanding or not IsSurvivorRole() then return end
        if newState ~= Enum.HumanoidStateType.Landed then return end
        local now = os.clock()
        if now < PerfectLandingCooldownEnd then return end
        PerfectLandingBoostEnd = now + 3
        PerfectLandingCooldownEnd = now + math.max(0.2, tonumber(Settings.PerfectLandingCooldown) or 15)
    end)
end

local function StalkWhileMovingStep()
    if not Toggles.StalkWhileMoving or not IsKillerPlayer(LocalPlayer) then return end
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 or humanoid.MoveDirection.Magnitude <= 0.05 then return end
    local now = os.clock()
    if now - LastMovingStalk < 0.2 then return end
    LastMovingStalk = now

    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local killers = remotes and remotes:FindFirstChild("Killers")
    local stalker = killers and killers:FindFirstChild("Stalker")
    local startStalking = stalker and stalker:FindFirstChild("StartStalking")
    if not startStalking or not startStalking:IsA("RemoteEvent") then return end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local targetHumanoid = player.Character:FindFirstChildOfClass("Humanoid")
            if targetHumanoid and targetHumanoid.Health > 0 then
                pcall(function() startStalking:FireServer(player) end)
            end
        end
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

        -- Vexity-style target selection: trap-specific targets take priority
        -- when visible, otherwise use the standard skill-check Goal.
        local trapGoal = SkillCheckCheck:FindFirstChild("TrapGoal")
        local trapPerfect = SkillCheckCheck:FindFirstChild("TrapPerfect")
        local goal = SkillCheckCheck:FindFirstChild("Goal")
        local activeGoal =
            (trapGoal and trapGoal.Visible and trapGoal)
            or (trapPerfect and trapPerfect.Visible and trapPerfect)
            or (goal and goal.Visible and goal)
            or SkillCheckGoal
        if not activeGoal or not activeGoal.Parent then
            SkillCheckWasInZone = false
            return
        end

        local lr = SkillCheckLine.Rotation % 360
        local gr = activeGoal.Rotation % 360
        -- Wrap-safe angular window around the active target.
        local startAngle = (gr + 102) % 360
        local endAngle = (gr + 116) % 360
        local isInZone
        if startAngle > endAngle then
            isInZone = lr >= startAngle or lr <= endAngle
        else
            isInZone = lr >= startAngle and lr <= endAngle
        end
        if isInZone and not SkillCheckWasInZone then
            TriggerMobileButton()
        end
        SkillCheckWasInZone = isInZone
    end)
end

local function BindSkillCheck(check)
    if SkillCheckVisibilityConn then SkillCheckVisibilityConn:Disconnect() end
    SkillCheckCheck = check
    SkillCheckLine = check:FindFirstChild("Line") or check:WaitForChild("Line", 5)
    SkillCheckGoal = check:FindFirstChild("Goal")
        or check:FindFirstChild("TrapGoal")
        or check:FindFirstChild("TrapPerfect")
        or check:WaitForChild("Goal", 2)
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
        or check:FindFirstChild("TrapGoal", true)
        or check:FindFirstChild("TrapPerfect", true)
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

TriggerParryInput = function()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")

    -- The dagger is a Tool: activating the Tool is required; a raw mouse/touch
    -- press alone only presses the UI and does not necessarily use the item.
    local tool
    local function findParryTool(container)
        if not container then return nil end
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") then
                local name = item.Name:lower()
                if name:find("parry", 1, true) or name:find("dagger", 1, true) or name:find("knife", 1, true) then
                    return item
                end
            end
        end
    end
    tool = findParryTool(character)
    if not tool then
        tool = findParryTool(backpack)
        if tool and humanoid then
            pcall(function() humanoid:EquipTool(tool) end)
            task.wait(0.04)
        end
    end
    -- Prefer the in-game Action control (the same control used by equipped tools).
    local actionButton = FindNamedGuiButton({"action", "useitem", "use_item"})
    if not actionButton then
        local node = PlayerGui
        for segment in string.gmatch("Survivor-mob.Controls.action.check", "[^%.]+") do
            node = node and node:FindFirstChild(segment)
        end
        if node and node:IsA("GuiObject") and node.Visible then actionButton = node end
    end
    if actionButton and actionButton.Visible then
        if tool and tool.Parent == character then
            local activated = pcall(function() tool:Activate() end)
            if activated then return true end
        end
        local pos, size = actionButton.AbsolutePosition, actionButton.AbsoluteSize
        if size.X > 0 and size.Y > 0 then
            local inset = GuiService:GetGuiInset()
            local x = pos.X + size.X / 2 + inset.X
            local y = pos.Y + size.Y / 2 + inset.Y
            if UserInputService.TouchEnabled then
                pcall(function()
                    VirtualInputManager:SendTouchEvent(8823, 0, x, y)
                    task.wait(0.025)
                    VirtualInputManager:SendTouchEvent(8823, 2, x, y)
                end)
            else
                pcall(function()
                    VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 0)
                    task.wait(0.025)
                    VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 0)
                end)
            end
            return true
        end
    end

    -- If the UI action control is unavailable, activate the equipped Tool directly.
    if tool and tool.Parent == character then
        local ok = pcall(function() tool:Activate() end)
        if ok then return true end
    end

    -- Fallback to the game's normal activation input when no Action button exists.
    if UserInputService.TouchEnabled then
        return pcall(function()
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.ButtonR2, false, game)
            task.wait(0.025)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.ButtonR2, false, game)
        end)
    end
    return pcall(function()
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
        task.wait(0.025)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    end)
end

local function IsKillerFacingMe(killerChar)
    local mine = MyRoot()
    local theirs = killerChar and killerChar:FindFirstChild("HumanoidRootPart")
    if not mine or not theirs then return false end
    local delta = mine.Position - theirs.Position
    if delta.Magnitude < 0.01 then return true end
    return theirs.CFrame.LookVector:Dot(delta.Unit) >= 0.05
end

local function HandleKillerAnimation(player, track)
    if not Toggles.AutoParry or not IsSurvivorRole() or not player or not IsKillerPlayer(player) then return end
    if not track or not track.Animation then return end
    local animationId = tostring(track.Animation.AnimationId):match("%d+")
    if not animationId then return end

    -- Known killer attacks are preferred. Vexity's broader detector also
    -- considers short, non-looped Action-priority tracks as attack candidates.
    local knownAttack = PARRY_ANIMATION_IDS[animationId] == true
    local actionPriority = track.Priority == Enum.AnimationPriority.Action
        or track.Priority == Enum.AnimationPriority.Action2
        or track.Priority == Enum.AnimationPriority.Action3
        or track.Priority == Enum.AnimationPriority.Action4
    local genericAttack = actionPriority and not track.Looped
    if not knownAttack and not genericAttack then return end

    local animationName = PARRY_ANIMATION_NAMES[animationId] or (knownAttack and "Known Attack" or "Action Attack")
    local now = os.clock()
    local timePosition = 0
    pcall(function() timePosition = track.TimePosition or 0 end)
    if timePosition > 0.35 then return end
    if now - Parry.Last < PARRY_COOLDOWN then return end

    local myChar = LocalPlayer.Character
    local myRoot = MyRoot()
    local killerChar = player.Character
    local killerRoot = killerChar and killerChar:FindFirstChild("HumanoidRootPart")
    local myHumanoid = myChar and myChar:FindFirstChildOfClass("Humanoid")
    if not myRoot or not killerRoot or not myHumanoid or myHumanoid.Health <= 0 then return end
    if myChar:GetAttribute("Knocked") or LocalPlayer:GetAttribute("Knocked")
        or myChar:GetAttribute("IsHooked") or LocalPlayer:GetAttribute("IsHooked")
        or myChar:GetAttribute("IsCarried") or LocalPlayer:GetAttribute("IsCarried")
        or myChar:GetAttribute("IsDead") or LocalPlayer:GetAttribute("IsDead") then
        return
    end
    if myHumanoid.MaxHealth > 0 and myHumanoid.Health < myHumanoid.MaxHealth * 0.5 then return end

    local collectionService = game:GetService("CollectionService")
    if collectionService:HasTag(myChar, "Silenced") then return end
    local doingAction = collectionService:HasTag(myRoot, "doing action")
    if doingAction and not _G.EchelonIsParrying then return end

    local interactable = myChar:FindFirstChild("CheckInterractable")
    if interactable then
        for _, attributeName in ipairs({
            "isVaulting", "isSliding", "isDroppingPallet", "isRepairing",
            "isHealing", "isUnhooking", "isExiting"
        }) do
            if interactable:GetAttribute(attributeName) then return end
        end
    end

    local distance = (myRoot.Position - killerRoot.Position).Magnitude
    local parryRange = Settings.ParryRange or 14
    if Settings.ParryPingCompensation then
        local pingMs = 0
        pcall(function() pingMs = LocalPlayer:GetNetworkPing() * 1000 end)
        parryRange = math.clamp(parryRange + math.min(pingMs / 100, 4), 6, 30)
    end
    if distance > parryRange then return end

    -- Ignore an action animation if the killer is clearly facing away.
    local toSurvivor = myRoot.Position - killerRoot.Position
    if Settings.ParryFacingCheck and toSurvivor.Magnitude > 0.01
        and killerRoot.CFrame.LookVector:Dot(toSurvivor.Unit) < -0.15 then
        return
    end

    -- Face the attacker before issuing the parry input.
    local flatTarget = Vector3.new(killerRoot.Position.X, myRoot.Position.Y, killerRoot.Position.Z)
    if (flatTarget - myRoot.Position).Magnitude > 0.01 then
        myRoot.CFrame = CFrame.lookAt(myRoot.Position, flatTarget)
    end
    Parry.Last = now
    Parry.Count += 1
    print("[Echelon OS][Auto Parry] " .. animationName .. " detected | ID: " .. animationId)
    if TriggerParryInput then TriggerParryInput() end
end

local function HookKillerParryCharacter(player, character)
    if not player or player == LocalPlayer or not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
    local animator = humanoid and (humanoid:FindFirstChildOfClass("Animator") or humanoid:WaitForChild("Animator", 5))
    if not animator or ParryAnimationHooks[animator] then return end
    ParryAnimationHooks[animator] = animator.AnimationPlayed:Connect(function(track)
        HandleKillerAnimation(player, track)
    end)
end

local function HookKillerParryPlayer(player)
    if not player or player == LocalPlayer then return end
    if player.Character then task.spawn(HookKillerParryCharacter, player, player.Character) end
    table.insert(ParryPlayerHooks, player.CharacterAdded:Connect(function(character)
        task.wait(0.2)
        HookKillerParryCharacter(player, character)
    end))
end

for _, player in ipairs(Players:GetPlayers()) do HookKillerParryPlayer(player) end
ParryPlayerAddedHook = Players.PlayerAdded:Connect(HookKillerParryPlayer)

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
        if Toggles.AutoFarmPathfinding and _G.EchelonSmartWalkTo then
            task.spawn(function() _G.EchelonSmartWalkTo(point.Position, 4) end)
        else
            pcall(function() root.CFrame = point.CFrame + Vector3.new(0, 4, 0) end)
        end
    end
end

local function AntiKnockdownStep()
    if not Toggles.AntiKnockdown then return end
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return end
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
    -- Aim Survivor: camera tracks the nearest living survivor while enabled.
    if not KillerAimActive or not Toggles.KillerAim then return end
    local target = GetClosestPlayerByRole("survivor", 1000)
    KillerAimTarget = target
    if target then AimCameraAtPlayer(target, 0.22) end
end

local LastAimAttack = 0
local function AimLockAttackStep()
    if not Toggles.AimLockAttack or not IsKillerPlayer(LocalPlayer) then return end
    if os.clock() - LastAimAttack > 0.30 then return end
    local target = GetClosestPlayerByRole("survivor", 350)
    AimLockTarget = target
    if target then AimCameraAtPlayer(target, 0.35) end
end

local function RegisterAttackInput()
    if not Toggles.AimLockAttack or not IsKillerPlayer(LocalPlayer) then return end
    LastAimAttack = os.clock()
end

-- ═══════════════════════════════════════════════════════════════════
--  GUI HELPERS
-- ═══════════════════════════════════════════════════════════════════
local function CreateToggle(parent, label, initial, callback, featureKey, iconName)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -12, 0, 46)
    frame.BackgroundColor3 = Color3.fromRGB(13, 13, 16)
    frame.BackgroundTransparency = 0
    frame.BorderSizePixel = 0
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 11)
    local rowStroke = Instance.new("UIStroke", frame)
    rowStroke.Color = Color3.fromRGB(74, 74, 82)
    rowStroke.Transparency = 0.68
    rowStroke.Thickness = 1

    local hasControls = featureKey ~= nil
    local iconNames = {
        ["Player ESP"]="users", ["Name ESP"]="tag", ["Distance ESP"]="ruler",
        ["Health ESP"]="heart-pulse", ["Killer ESP"]="target", ["Mask ESP"]="scan-face",
        ["Chased ESP"]="footprints", ["Generator ESP"]="zap", ["Generator Progress"]="chart-no-axes-column-increasing",
        ["Gate ESP"]="door-open", ["Pallet ESP"]="layers", ["Window ESP"]="panels-top-left",
        ["Hook ESP"]="anchor", ["Killer Alert"]="bell", ["Auto Parry"]="shield",
        ["No Parry Cooldown"]="timer", ["Auto Pallet Drop"]="package-open", ["Auto Dodge Spear"]="move-horizontal",
        ["Spear Aimbot"]="crosshair", ["Anti Pallet Stun"]="shield-check", ["Anti Blind"]="eye-off",
        ["Auto Skill Check"]="check-circle", ["Moonwalk"]="footprints", ["Reverse Moonwalk"]="refresh-cw",
        ["No Turn Limit"]="rotate-cw", ["No Turn Speed Loss"]="gauge",
        ["Count Speed Perks / Slow Downs"]="activity", ["Simulate Perfect Landing"]="arrow-down-to-line",
        ["Stalk While Moving"]="scan-eye", ["No Fall"]="shield-check", ["Fullbright"]="sun",
        ["Anti Camera Shake"]="camera-off", ["Shift Lock (Face Camera)"]="lock", ["Infinity Zoom Out"]="scan",
        ["Leap Trajectory"]="route", ["Auto Wiggle"]="repeat", ["Auto Flee Killer"]="route",
        ["Anti Knockdown"]="shield-check", ["Fast Vault"]="zap", ["Killer Aim"]="crosshair",
        ["AimLock Attack"]="crosshair", ["Auto Stalk"]="scan-eye"
    }
    local rowIcon = Instance.new("ImageLabel")
    rowIcon.Size = UDim2.fromOffset(17, 17)
    rowIcon.Position = UDim2.new(0, 11, 0.5, -8)
    rowIcon.BackgroundTransparency = 1
    rowIcon.Image = IconLibrary[iconName or iconNames[label] or "activity"] or ""
    rowIcon.ImageColor3 = ACCENT_2
    rowIcon.Parent = frame
    AddIconFallback(rowIcon, "◆")

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, hasControls and -118 or -58, 1, 0)
    lbl.Position = UDim2.new(0, 37, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = TXT
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.Parent = frame

    local track = Instance.new("Frame")
    track.Size = UDim2.new(0, 40, 0, 22)
    track.Position = UDim2.new(1, -46, 0.5, -11)
    track.BackgroundColor3 = initial and ACCENT or TRACK_OFF
    track.BorderSizePixel = 0
    track.Parent = frame
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
    local trackGradient = Instance.new("UIGradient")
    trackGradient.Color = ColorSequence.new(ACCENT, ACCENT_2)
    trackGradient.Enabled = initial
    trackGradient.Parent = track

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = initial and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = initial and BG_DARK or Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local state = initial
    local function setState(value)
        state = value == true
        trackGradient.Enabled = state
        TweenService:Create(track, TweenInfo.new(0.18), {
            BackgroundColor3 = state and ACCENT or TRACK_OFF
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.18), {
            Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
            BackgroundColor3 = state and BG_DARK or Color3.new(1, 1, 1)
        }):Play()
        if callback then callback(state) end
        if featureKey and MobileButtons[featureKey] then
            local outer = MobileButtons[featureKey]
            outer.BackgroundColor3 = state and ACTIVE_MOBILE_COLOR or INACTIVE_MOBILE_COLOR
            local stroke = outer:FindFirstChildOfClass("UIStroke")
            if stroke then stroke.Color = state and Color3.fromRGB(0, 162, 255) or Color3.fromRGB(150, 145, 140) end
        end
    end

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = frame
    btn.MouseButton1Click:Connect(function() setState(not state) end)

    if featureKey then
        local mobileMini = Instance.new("ImageButton")
        mobileMini.Name = "MobileButtonOption"
        mobileMini.Size = UDim2.new(0, 24, 0, 24)
        mobileMini.Position = UDim2.new(1, -102, 0.5, -12)
        mobileMini.BackgroundColor3 = Color3.fromRGB(23, 23, 27)
        mobileMini.BorderSizePixel = 0
        mobileMini.AutoButtonColor = true
        mobileMini.Image = IconLibrary["smartphone"] or ""
        mobileMini.ImageColor3 = Color3.fromRGB(235, 235, 235)
        mobileMini.Parent = frame
        AddIconFallback(mobileMini, "▣")
        Instance.new("UICorner", mobileMini).CornerRadius = UDim.new(0, 6)
        mobileMini.MouseButton1Click:Connect(function()
            if MobileButtons[featureKey] then
                MobileButtons[featureKey]:Destroy()
                MobileButtons[featureKey] = nil
            else
                local floating = Instance.new("TextButton")
                floating.Name = "Mobile_" .. featureKey
                floating.Size = UDim2.fromOffset(MobileControlSize, MobileControlSize)
                local saved = MobilePositions[featureKey]
                floating.Position = saved and UDim2.fromOffset(saved.X, saved.Y)
                    or UDim2.new(1, -MobileControlSize - 26, 0.65, 0)
                floating.BackgroundColor3 = state and ACTIVE_MOBILE_COLOR or INACTIVE_MOBILE_COLOR
                floating.BorderSizePixel = 0
                floating.Text = ""
                floating.AutoButtonColor = false
                floating.Parent = IndicatorGui
                Instance.new("UICorner", floating).CornerRadius = UDim.new(1, 0)
                local ring = Instance.new("UIStroke", floating)
                ring.Thickness = 3
                ring.Color = state and Color3.fromRGB(0, 162, 255) or Color3.fromRGB(150, 145, 140)
                local inner = Instance.new("Frame")
                inner.Size = UDim2.new(1, -10, 1, -10)
                inner.Position = UDim2.new(0, 5, 0, 5)
                inner.BackgroundColor3 = MOBILE_DARK
                inner.BackgroundTransparency = 0.12
                inner.BorderSizePixel = 0
                inner.Parent = floating
                Instance.new("UICorner", inner).CornerRadius = UDim.new(1, 0)
                local image = Instance.new("ImageLabel")
                image.Size = UDim2.new(0.48, 0, 0.48, 0)
                image.AnchorPoint = Vector2.new(0.5, 0.5)
                image.Position = UDim2.new(0.5, 0, 0.5, 0)
                image.BackgroundTransparency = 1
                image.Image = IconLibrary[iconName or "activity"] or ""
                image.ImageColor3 = Color3.fromRGB(245, 245, 245)
                image.Parent = inner
                AddIconFallback(image, "◆")

                local dragging, moved, dragStart, startPos
                floating.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                        dragging = true
                        moved = false
                        dragStart = input.Position
                        startPos = floating.Position
                    end
                end)
                local dragChangedConn = UserInputService.InputChanged:Connect(function(input)
                    if dragging and MobileEditMode and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
                        local delta = input.Position - dragStart
                        if math.abs(delta.X) + math.abs(delta.Y) > 5 then moved = true end
                        local camera = Workspace.CurrentCamera
                        local x, y = startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y
                        if camera then
                            local vp = camera.ViewportSize
                            x = math.clamp(x, 0, math.max(0, vp.X - floating.AbsoluteSize.X))
                            y = math.clamp(y, 0, math.max(0, vp.Y - floating.AbsoluteSize.Y))
                        end
                        floating.Position = UDim2.fromOffset(x, y)
                    end
                end)
                local dragEndedConn = UserInputService.InputEnded:Connect(function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
                        dragging = false
                        if not moved then setState(not state) end
                    end
                end)
                floating.Destroying:Connect(function()
                    if dragChangedConn then dragChangedConn:Disconnect() end
                    if dragEndedConn then dragEndedConn:Disconnect() end
                end)
                MobileButtons[featureKey] = floating
            end
        end)

        local keyBtn = Instance.new("TextButton")
        keyBtn.Name = "KeybindOption"
        keyBtn.Size = UDim2.new(0, 26, 0, 24)
        keyBtn.Position = UDim2.new(1, -72, 0.5, -12)
        keyBtn.BackgroundColor3 = Color3.fromRGB(23, 23, 27)
        keyBtn.BorderSizePixel = 0
        keyBtn.TextColor3 = Color3.fromRGB(235, 235, 235)
        keyBtn.Font = Enum.Font.GothamBold
        keyBtn.TextSize = 10
        keyBtn.Text = "..."
        keyBtn.Parent = frame
        Instance.new("UICorner", keyBtn).CornerRadius = UDim.new(0, 6)
        local boundKey = nil
        keyBtn.MouseButton1Click:Connect(function()
            KeybindCapture = featureKey
            keyBtn.Text = "..."
        end)
        UserInputService.InputBegan:Connect(function(input, processed)
            if processed then return end
            if KeybindCapture == featureKey and input.UserInputType == Enum.UserInputType.Keyboard then
                if input.KeyCode == Enum.KeyCode.Escape then
                    boundKey = nil
                    keyBtn.Text = "..."
                else
                    boundKey = input.KeyCode
                    keyBtn.Text = input.KeyCode.Name
                end
                KeybindCapture = nil
            elseif boundKey and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == boundKey then
                setState(not state)
            end
        end)
        FeatureControls[featureKey] = {Set = setState, Get = function() return state end}
    end
end

local function CreateSlider(parent, label, minValue, maxValue, initialValue, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -12, 0, 76)
    frame.BackgroundColor3 = Color3.fromRGB(13, 13, 16)
    frame.BorderSizePixel = 0
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 11)
    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = Color3.fromRGB(74, 74, 82)
    stroke.Transparency = 0.68
    stroke.Thickness = 1

    local sliderIcon = Instance.new("ImageLabel")
    sliderIcon.Size = UDim2.fromOffset(15, 15)
    sliderIcon.Position = UDim2.new(0, 12, 0, 11)
    sliderIcon.BackgroundTransparency = 1
    sliderIcon.Image = IconLibrary["sliders-horizontal"] or ""
    sliderIcon.ImageColor3 = ACCENT_2
    sliderIcon.Parent = frame
    AddIconFallback(sliderIcon, "≡")

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -76, 0, 24)
    title.Position = UDim2.new(0, 34, 0, 7)
    title.BackgroundTransparency = 1
    title.Text = label
    title.TextColor3 = TXT
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Font = Enum.Font.GothamMedium
    title.TextSize = 12
    title.Parent = frame

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0, 58, 0, 24)
    valueLabel.Position = UDim2.new(1, -70, 0, 7)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(math.floor(initialValue + 0.5))
    valueLabel.TextColor3 = ACCENT
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextSize = 12
    valueLabel.Parent = frame

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -28, 0, 7)
    bar.Position = UDim2.new(0, 14, 0, 48)
    bar.BackgroundColor3 = TRACK_OFF
    bar.BorderSizePixel = 0
    bar.Parent = frame
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((initialValue - minValue) / (maxValue - minValue), 0, 1, 0)
    fill.BackgroundColor3 = ACCENT_2
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((initialValue - minValue) / (maxValue - minValue), 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
    knob.BorderSizePixel = 0
    knob.Parent = bar
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1, 0, 0, 34)
    hit.Position = UDim2.new(0, 0, 0, 39)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.Parent = frame

    local dragging = false
    local function setFromX(x)
        local width = math.max(1, bar.AbsoluteSize.X)
        local alpha = math.clamp((x - bar.AbsolutePosition.X) / width, 0, 1)
        local value = math.floor(minValue + (maxValue - minValue) * alpha + 0.5)
        local pct = (value - minValue) / (maxValue - minValue)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, 0, 0.5, 0)
        valueLabel.Text = tostring(value)
        if callback then callback(value) end
    end
    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function CreateSection(parent, text)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -8, 0, 20)
    f.BackgroundTransparency = 1
    f.Parent = parent
    local line = Instance.new("Frame")
    line.Size = UDim2.new(0, 3, 0, 12)
    line.Position = UDim2.new(0, 7, 0.5, -6)
    line.BackgroundColor3 = ACCENT
    line.BorderSizePixel = 0
    line.Parent = f
    Instance.new("UICorner", line).CornerRadius = UDim.new(1, 0)
    local lineGradient = Instance.new("UIGradient")
    lineGradient.Color = ColorSequence.new(ACCENT, ACCENT_2)
    lineGradient.Parent = line
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -24, 1, 0)
    t.Position = UDim2.new(0, 18, 0, 0)
    t.BackgroundTransparency = 1
    t.Text = text
    t.TextColor3 = ACCENT_2
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Font = Enum.Font.GothamBold
    t.TextSize = 10
    t.Parent = f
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

local function SetTab(name)
    for n, btn in pairs(TabButtons) do
        local active = n == name
        btn.BackgroundColor3 = active and Color3.fromRGB(76, 49, 29) or BG_ROW
        local label = btn:FindFirstChild("TabLabel")
        local icon = btn:FindFirstChild("TabIcon")
        if label then label.TextColor3 = active and Color3.fromRGB(255, 220, 180) or TXT end
        if icon then icon.ImageColor3 = active and ACCENT_2 or ACCENT_2:Lerp(TXT, 0.35) end
        local stroke = btn:FindFirstChildOfClass("UIStroke")
        if stroke then stroke.Transparency = active and 0.18 or 0.72; stroke.Color = active and ACCENT or STROKE_CLR end
    end
    for n, frame in pairs(TabContents) do frame.Visible = (n == name) end
end

local function CreateTabButton(parent, name, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -8, 0, 42)
    btn.LayoutOrder = order
    btn.BackgroundColor3 = BG_ROW
    btn.Text = ""
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
    local stroke = Instance.new("UIStroke", btn)
    stroke.Color = STROKE_CLR
    stroke.Transparency = 0.72
    stroke.Thickness = 1
    local icon = Instance.new("ImageLabel")
    icon.Name = "TabIcon"
    icon.Size = UDim2.fromOffset(18, 18)
    icon.Position = UDim2.new(0, 12, 0.5, -9)
    icon.BackgroundTransparency = 1
    icon.Image = IconLibrary[TAB_ICONS[name]] or ""
    icon.ImageColor3 = ACCENT_2
    icon.Parent = btn
    AddIconFallback(icon, "◆")
    local label = Instance.new("TextLabel")
    label.Name = "TabLabel"
    label.Size = UDim2.new(1, -42, 1, 0)
    label.Position = UDim2.new(0, 39, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = TXT
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 12
    label.Parent = btn
    TabButtons[name] = btn
    btn.MouseButton1Click:Connect(function() SetTab(name) end)
end

local function CreateTabContent(parent, name)
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -4, 1, -4)
    scroll.Position = UDim2.new(0, 2, 0, 2)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = Color3.fromRGB(120, 120, 120)
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Visible = false
    scroll.Parent = parent
    local layout = Instance.new("UIListLayout", scroll)
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    local pad = Instance.new("UIPadding", scroll)
    pad.PaddingTop = UDim.new(0, 4)
    pad.PaddingBottom = UDim.new(0, 4)
    TabContents[name] = scroll
end

local function CreateGUI()
    if MainGui and MainGui.Parent then return end

    local gui = Instance.new("ScreenGui")
    gui.Name = "EchelonOS"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 1000

    local cam = Workspace.CurrentCamera
    local vp  = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local uiW = math.min(GUI_W, math.max(320, vp.X - 24))
    local uiH = math.min(GUI_H, math.max(300, vp.Y - 24))

    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, uiW, 0, uiH)
    main.BackgroundColor3 = BG_DARK
    main.BorderSizePixel = 0
    main.Parent = gui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)
    local mainGradient = Instance.new("UIGradient")
    mainGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 8, 8)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(5, 5, 5)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 11, 11))
    })
    mainGradient.Rotation = 90
    mainGradient.Parent = main
    local stroke = Instance.new("UIStroke", main)
    stroke.Color = Color3.fromRGB(75, 75, 75)
    stroke.Transparency = 0.28
    stroke.Thickness = 1.25

    main.Position = UDim2.new(0, math.max(0, (vp.X - uiW) / 2), 0, math.max(0, (vp.Y - uiH) / 2))

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, HEADER_H)
    header.BackgroundColor3 = BG_HEAD
    header.BorderSizePixel = 0
    header.Parent = main
    Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)
    local headerGradient = Instance.new("UIGradient")
    headerGradient.Color = ColorSequence.new(
        Color3.fromRGB(18, 18, 18),
        Color3.fromRGB(8, 8, 8)
    )
    headerGradient.Rotation = 0
    headerGradient.Parent = header
    local fix = Instance.new("Frame")
    fix.Size = UDim2.new(1, 0, 0, 12)
    fix.Position = UDim2.new(0, 0, 1, -12)
    fix.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
    fix.BorderSizePixel = 0
    fix.Parent = header

    local logo = Instance.new("ImageLabel")
    logo.Name = "EchelonLogo"
    logo.Size = UDim2.fromOffset(32, 32)
    logo.Position = UDim2.new(0, 12, 0.5, -16)
    logo.BackgroundTransparency = 1
    logo.Image = "rbxassetid://99767531103139"
    logo.ScaleType = Enum.ScaleType.Fit
    logo.Parent = header

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -160, 1, 0)
    title.Position = UDim2.new(0, 54, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "ECHELON OS"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Font = Enum.Font.GothamBold
    title.TextSize = 15
    title.Parent = header

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 24, 0, 24)
    minBtn.Position = UDim2.new(1, -58, 0.5, -12)
    minBtn.BackgroundColor3 = TRACK_OFF
    minBtn.Text = ""
    minBtn.TextColor3 = Color3.new(1, 1, 1)
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 15
    minBtn.BorderSizePixel = 0
    minBtn.Parent = header
    local minIcon = Instance.new("ImageLabel")
    minIcon.Size = UDim2.new(0.55, 0, 0.55, 0)
    minIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    minIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
    minIcon.BackgroundTransparency = 1
    minIcon.Image = IconLibrary["minus"] or ""
    minIcon.ImageColor3 = Color3.new(1, 1, 1)
    minIcon.Parent = minBtn
    AddIconFallback(minIcon, "−")
    Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 24, 0, 24)
    closeBtn.Position = UDim2.new(1, -30, 0.5, -12)
    closeBtn.BackgroundColor3 = Color3.fromRGB(52, 52, 52)
    closeBtn.Text = ""
    closeBtn.TextColor3 = Color3.fromRGB(245, 245, 245)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 15
    closeBtn.BorderSizePixel = 0
    closeBtn.Parent = header
    local closeIcon = Instance.new("ImageLabel")
    closeIcon.Size = UDim2.new(0.55, 0, 0.55, 0)
    closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    closeIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
    closeIcon.BackgroundTransparency = 1
    closeIcon.Image = IconLibrary["x"] or ""
    closeIcon.ImageColor3 = Color3.new(1, 1, 1)
    closeIcon.Parent = closeBtn
    AddIconFallback(closeIcon, "×")
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

    local tabBar = Instance.new("Frame")
    tabBar.Size = UDim2.new(0, TABBAR_W, 1, -(HEADER_H + 10))
    tabBar.Position = UDim2.new(0, 8, 0, HEADER_H + 6)
    tabBar.BackgroundTransparency = 1
    tabBar.Parent = main
    local tl = Instance.new("UIListLayout", tabBar)
    tl.FillDirection = Enum.FillDirection.Vertical
    tl.Padding = UDim.new(0, 7)
    tl.SortOrder = Enum.SortOrder.LayoutOrder

    local contentHolder = Instance.new("Frame")
    contentHolder.Size = UDim2.new(1, -(TABBAR_W + 22), 1, -(HEADER_H + 12))
    contentHolder.Position = UDim2.new(0, TABBAR_W + 14, 0, HEADER_H + 6)
    contentHolder.BackgroundTransparency = 1
    contentHolder.Parent = main

    CreateTabButton(tabBar, "ESP",    1)
    CreateTabButton(tabBar, "Combat", 2)
    CreateTabButton(tabBar, "Move",   3)
    CreateTabButton(tabBar, "World",  4)
    CreateTabButton(tabBar, "Aim",    5)
    CreateTabButton(tabBar, "Settings", 6)

    CreateTabContent(contentHolder, "ESP")
    CreateTabContent(contentHolder, "Combat")
    CreateTabContent(contentHolder, "Move")
    CreateTabContent(contentHolder, "World")
    CreateTabContent(contentHolder, "Aim")
    CreateTabContent(contentHolder, "Settings")

    local espTab    = TabContents["ESP"]
    local combatTab = TabContents["Combat"]
    local moveTab   = TabContents["Move"]
    local worldTab  = TabContents["World"]
    local aimTab    = TabContents["Aim"]
    local settingsTab = TabContents["Settings"]

    -- ESP
    CreateSection(espTab, "PLAYER")
    CreateToggle(espTab, "Player ESP",   Toggles.PlayerESP,   function(v) Toggles.PlayerESP   = v end)
    CreateToggle(espTab, "Name ESP",     Toggles.NameESP,     function(v) Toggles.NameESP     = v end)
    CreateToggle(espTab, "Distance ESP", Toggles.DistanceESP, function(v) Toggles.DistanceESP = v end)
    CreateToggle(espTab, "Health ESP",   Toggles.HealthESP,   function(v) Toggles.HealthESP   = v end)
    CreateToggle(espTab, "Killer ESP",   Toggles.KillerESP,   function(v) Toggles.KillerESP   = v end)
    CreateToggle(espTab, "Mask ESP",     Toggles.MaskESP,     function(v) Toggles.MaskESP     = v end)
    CreateToggle(espTab, "Chased ESP",   Toggles.ChasedESP,   function(v) Toggles.ChasedESP   = v end)
    CreateToggle(espTab, "Zombie / SCP ESP", Toggles.ZombieESP, function(v)
        Toggles.ZombieESP = v
    end)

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
    CreateToggle(combatTab, "Auto Parry", Toggles.AutoParry, function(v) Toggles.AutoParry = v end)
    CreateSlider(combatTab, "Parry Range", 6, 25, Settings.ParryRange, function(v) Settings.ParryRange = v end)
    CreateSlider(combatTab, "Parry Reaction Delay (ms)", 0, 300, Settings.ParryDelay * 1000, function(v) Settings.ParryDelay = v / 1000 end)
    CreateToggle(combatTab, "Parry Facing Check", Settings.ParryFacingCheck, function(v) Settings.ParryFacingCheck = v end)
    CreateToggle(combatTab, "Parry Ping Compensation", Settings.ParryPingCompensation, function(v) Settings.ParryPingCompensation = v end)
    CreateToggle(combatTab, "Parry Range ESP", Settings.ParryRangeESP, function(v) Settings.ParryRangeESP = v end)
    CreateToggle(combatTab, "Auto Wiggle", Toggles.AutoWiggle, function(v) Toggles.AutoWiggle = v end, "AutoWiggle", "repeat")
    CreateToggle(combatTab, "Auto Flee Killer", Toggles.AutoFlee, function(v) Toggles.AutoFlee = v end, "AutoFlee", "route")
    CreateToggle(combatTab, "Anti Knockdown", Toggles.AntiKnockdown, function(v) Toggles.AntiKnockdown = v end, "AntiKnockdown", "shield-check")
    CreateToggle(combatTab, "Fast Vault", Toggles.FastVault, function(v) Toggles.FastVault = v end, "FastVault", "zap")
    CreateSlider(combatTab, "Vault Animation Speed", 1, 5, FastVaultSpeed, function(v) FastVaultSpeed = v end)

    CreateSection(combatTab, "REVOLVER AIMBOT [BETA]")
    CreateToggle(combatTab, "Revolver Aimbot", Toggles.RevolverAimbot, function(v) Toggles.RevolverAimbot = v; _G.EchelonAimbotTarget = nil end, "RevolverAimbot", "crosshair")
    CreateToggle(combatTab, "Aimbot FOV Circle", Settings.RevolverAimbot.ShowFOV, function(v) Settings.RevolverAimbot.ShowFOV = v end)
    CreateSlider(combatTab, "Aimbot FOV Radius", 50, 400, Settings.RevolverAimbot.Radius, function(v) Settings.RevolverAimbot.Radius = v end)
    CreateSlider(combatTab, "Aimbot Smoothness", 0, 100, Settings.RevolverAimbot.Smoothness * 100, function(v) Settings.RevolverAimbot.Smoothness = v / 100 end)
    CreateSlider(combatTab, "Bullet Velocity", 100, 2500, Settings.RevolverAimbot.BulletVelocity, function(v) Settings.RevolverAimbot.BulletVelocity = v end)

    CreateSection(combatTab, "SURVIVOR")
    CreateToggle(combatTab, "Auto Pallet Drop",  Toggles.SURV_AutoPallet,     function(v) Toggles.SURV_AutoPallet = v end)
    CreateToggle(combatTab, "Auto Dodge Spear",  Toggles.SURV_AutoDodgeSpear, function(v) Toggles.SURV_AutoDodgeSpear = v end)

    CreateSection(combatTab, "HEALING")
    local healButton = Instance.new("TextButton")
    healButton.Size = UDim2.new(1, -12, 0, 38)
    healButton.BackgroundColor3 = Color3.fromRGB(24, 24, 29)
    healButton.BorderSizePixel = 0
    healButton.Text = "Heal"
    healButton.TextColor3 = Color3.fromRGB(235, 235, 240)
    healButton.Font = Enum.Font.GothamBold
    healButton.TextSize = 13
    healButton.AutoButtonColor = true
    healButton.Parent = combatTab
    Instance.new("UICorner", healButton).CornerRadius = UDim.new(0, 9)
    healButton.MouseButton1Click:Connect(function()
        local character = LocalPlayer.Character
        local root = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso"))
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local healing = remotes and remotes:FindFirstChild("Healing")
        local healEvent = healing and healing:FindFirstChild("HealEvent")
        if root and healEvent and healEvent:IsA("RemoteEvent") then
            local ok = pcall(function() healEvent:FireServer(root, true) end)
            Notify("Heal", ok and "Heal event sent" or "Heal request failed")
        else
            Notify("Heal", "Healing.HealEvent or character root not found")
        end
    end)
    CreateToggle(combatTab, "Instant Heal", Toggles.InstantHeal, function(v)
        Toggles.InstantHeal = v
    end, "InstantHeal", "heart-pulse")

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
    CreateToggle(combatTab, "Stalk While Moving", Toggles.StalkWhileMoving, function(v)
        Toggles.StalkWhileMoving = v
        if not v then LastMovingStalk = 0 end
    end, "StalkWhileMoving", "scan-eye")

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
    CreateToggle(moveTab, "No Turn Speed Loss", Toggles.NoTurnSpeedLoss, function(v)
        Toggles.NoTurnSpeedLoss = v
        if not v and not (Toggles.Moonwalk or Toggles.ReverseMoonwalk or Settings.ShiftLock) then
            RestoreNoTurnSpeedState()
        end
    end, "NoTurnSpeedLoss", "gauge")
    CreateToggle(moveTab, "Count Speed Perks / Slow Downs", Toggles.CountSpeedPerks, function(v)
        Toggles.CountSpeedPerks = v
    end, "CountSpeedPerks", "activity")
    CreateToggle(moveTab, "Simulate Perfect Landing", Toggles.SimulatePerfectLanding, function(v)
        Toggles.SimulatePerfectLanding = v
        if not v then PerfectLandingBoostEnd = 0 end
    end, "SimulatePerfectLanding", "arrow-down-to-line")
    CreateSlider(moveTab, "Perfect Landing Cooldown (s)", 1, 60, Settings.PerfectLandingCooldown, function(v)
        Settings.PerfectLandingCooldown = math.floor(v + 0.5)
    end)
    CreateToggle(moveTab, "No Fall", Toggles.NoFall, function(v) Toggles.NoFall = v end, "NoFall", "shield-check")
    CreateToggle(moveTab, "100% Bypass Pathfinding Walk", Toggles.AutoFarmPathfinding, function(v) Toggles.AutoFarmPathfinding = v end, "AutoFarmPathfinding", "route")
    CreateToggle(moveTab, "Pathfinding TP", Toggles.PathfindingTP, function(v) Toggles.PathfindingTP = v end, "PathfindingTP", "map-pin")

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
    CreateToggle(aimTab, "Aim Survivor", Toggles.KillerAim, function(v)
        Toggles.KillerAim = v
        KillerAimActive = v
        if not v then KillerAimTarget = nil end
    end, "KillerAim", "crosshair")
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
    local editButton = Instance.new("TextButton")
    editButton.Size = UDim2.new(1, -8, 0, 34)
    editButton.BackgroundColor3 = BG_ROW
    editButton.BorderSizePixel = 0
    editButton.Text = "Enable Position Edit"
    editButton.TextColor3 = TXT
    editButton.Font = Enum.Font.GothamMedium
    editButton.TextSize = 12
    editButton.Parent = settingsTab
    Instance.new("UICorner", editButton).CornerRadius = UDim.new(0, 8)
    editButton.MouseButton1Click:Connect(function()
        MobileEditMode = not MobileEditMode
        editButton.Text = MobileEditMode and "Position Edit: ON" or "Enable Position Edit"
        editButton.BackgroundColor3 = MobileEditMode and Color3.fromRGB(0, 70, 115) or BG_ROW
    end)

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
        MobileEditMode = false
        editButton.Text = "Enable Position Edit"
        editButton.BackgroundColor3 = BG_ROW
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
    help.Text = "Use the phone icon beside a feature to create its floating button. Use ... to assign a keyboard key. Enable Position Edit to move buttons, then Save Button Positions."
    help.TextColor3 = ACCENT_2
    help.TextWrapped = true
    help.TextXAlignment = Enum.TextXAlignment.Left
    help.Font = Enum.Font.Gotham
    help.TextSize = 10
    help.Parent = settingsTab

    SetTab("ESP")

    local minimized = false
    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        TweenService:Create(main, TweenInfo.new(0.25), {
            Size = minimized and UDim2.new(0, uiW, 0, HEADER_H) or UDim2.new(0, uiW, 0, uiH)
        }):Play()
        tabBar.Visible = not minimized
        contentHolder.Visible = not minimized
    end)

    local reopenBtn = Instance.new("TextButton")
    reopenBtn.Size = UDim2.new(0, 42, 0, 42)
    reopenBtn.Position = UDim2.new(0, 20, 0.5, -21)
    reopenBtn.Visible = false
    reopenBtn.Text = ""
    reopenBtn.BackgroundColor3 = BG_DARK
    reopenBtn.TextColor3 = Color3.new(1, 1, 1)
    reopenBtn.Font = Enum.Font.GothamBold
    reopenBtn.TextSize = 20
    reopenBtn.BorderSizePixel = 0
    reopenBtn.Parent = gui
    local reopenIcon = Instance.new("ImageLabel")
    reopenIcon.Size = UDim2.new(0.52, 0, 0.52, 0)
    reopenIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    reopenIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
    reopenIcon.BackgroundTransparency = 1
    reopenIcon.Image = IconLibrary["settings"] or ""
    reopenIcon.ImageColor3 = Color3.new(1, 1, 1)
    reopenIcon.Parent = reopenBtn
    AddIconFallback(reopenIcon, "◆")
    Instance.new("UICorner", reopenBtn).CornerRadius = UDim.new(1, 0)
    local reopenGradient = Instance.new("UIGradient")
    reopenGradient.Color = ColorSequence.new(Color3.fromRGB(85, 85, 85), Color3.fromRGB(25, 25, 25))
    reopenGradient.Rotation = 35
    reopenGradient.Parent = reopenBtn
    local rs = Instance.new("UIStroke", reopenBtn)
    rs.Color = Color3.fromRGB(100, 100, 100)
    rs.Thickness = 1.25

    MakeDraggable(main, header, function() return minimized and HEADER_H or uiH end)
    MakeDraggable(reopenBtn, reopenBtn)

    UserInputService.InputBegan:Connect(function(input, processed)
        if not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then
            RegisterAttackInput()
        end
    end)

    -- Mobile attack buttons are usually TextButtons/ImageButtons named with "attack".
    local function HookMobileAttackButtons(root)
        if not root then return end
        for _, item in ipairs(root:GetDescendants()) do
            if (item:IsA("TextButton") or item:IsA("ImageButton"))
                and item.Name:lower():find("attack", 1, true)
                and not item:GetAttribute("EchelonAimHooked") then
                item:SetAttribute("EchelonAimHooked", true)
                item.Activated:Connect(RegisterAttackInput)
            end
        end
    end
    HookMobileAttackButtons(PlayerGui)
    PlayerGui.DescendantAdded:Connect(function(item)
        if (item:IsA("TextButton") or item:IsA("ImageButton"))
            and item.Name:lower():find("attack", 1, true)
            and not item:GetAttribute("EchelonAimHooked") then
            item:SetAttribute("EchelonAimHooked", true)
            item.Activated:Connect(RegisterAttackInput)
        end
    end)

    UserInputService.InputBegan:Connect(function(input, processed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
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
            local show = not main.Visible
            main.Visible = show
            reopenBtn.Visible = not show
        end
    end)

    closeBtn.MouseButton1Click:Connect(function()
        main.Visible = false
        reopenBtn.Visible = true
    end)
    reopenBtn.MouseButton1Click:Connect(function()
        main.Visible = true
        reopenBtn.Visible = false
    end)

    Mount(gui)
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
--  ZOMBIE / SCP ESP
-- ═══════════════════════════════════════════════════════════════════
local ZombieESPObjects = setmetatable({}, {__mode = "k"})
local LastZombieESPScan = 0
local function IsZombieModel(model)
    if not model or not model:IsA("Model") then return false end
    local name = model.Name:lower()
    if name:sub(1, 3) == "scp" or name:find("zombie", 1, true) or name:find("infected", 1, true) then
        return true
    end
    if model:GetAttribute("IsZombie") == true or model:GetAttribute("IsSCP") == true then return true end
    return false
end
local function ClearZombieESP(model)
    local entry = ZombieESPObjects[model]
    if entry then
        if entry.Highlight then pcall(function() entry.Highlight:Destroy() end) end
        if entry.Billboard then pcall(function() entry.Billboard:Destroy() end) end
        ZombieESPObjects[model] = nil
    end
end
local function UpdateZombieESP()
    if not Toggles.ZombieESP then
        for model in pairs(ZombieESPObjects) do ClearZombieESP(model) end
    _G.EchelonSmartWalkTo = nil
    _G.EchelonAimbotTarget = nil
        return
    end
    local now = os.clock()
    if now - LastZombieESPScan < 0.8 then return end
    LastZombieESPScan = now
    local found = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if IsZombieModel(obj) and obj ~= LocalPlayer.Character then
            local root = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
                or obj:FindFirstChildWhichIsA("BasePart", true)
            local hum = obj:FindFirstChildOfClass("Humanoid")
            if root and (not hum or hum.Health > 0) then
                found[obj] = true
                local entry = ZombieESPObjects[obj]
                if not entry then
                    local highlight = Instance.new("Highlight")
                    highlight.Name = "Echelon_ZombieESP"
                    highlight.Adornee = obj
                    highlight.FillColor = Color3.fromRGB(170, 55, 255)
                    highlight.OutlineColor = Color3.fromRGB(220, 170, 255)
                    highlight.FillTransparency = 0.78
                    highlight.OutlineTransparency = 0.08
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlight.Parent = obj
                    local billboard = Instance.new("BillboardGui")
                    billboard.Name = "Echelon_ZombieTag"
                    billboard.Adornee = root
                    billboard.AlwaysOnTop = true
                    billboard.Size = UDim2.fromOffset(130, 26)
                    billboard.StudsOffset = Vector3.new(0, 2.7, 0)
                    billboard.Parent = root
                    local label = Instance.new("TextLabel")
                    label.BackgroundTransparency = 1
                    label.Size = UDim2.fromScale(1, 1)
                    label.Font = Enum.Font.GothamBold
                    label.TextSize = 12
                    label.TextColor3 = Color3.fromRGB(220, 170, 255)
                    label.TextStrokeTransparency = 0.15
                    label.Text = obj.Name
                    label.Parent = billboard
                    entry = {Highlight = highlight, Billboard = billboard, Label = label}
                    ZombieESPObjects[obj] = entry
                else
                    if entry.Highlight and entry.Highlight.Parent ~= obj then entry.Highlight.Adornee = obj end
                    if entry.Billboard and entry.Billboard.Parent ~= root then entry.Billboard.Parent = root; entry.Billboard.Adornee = root end
                end
                local myRoot = MyRoot()
                if myRoot and entry.Label then
                    entry.Label.Text = string.format("%s  [%d]", obj.Name, math.floor((root.Position - myRoot.Position).Magnitude))
                end
            end
        end
    end
    for model in pairs(ZombieESPObjects) do
        if not model.Parent or not found[model] then ClearZombieESP(model) end
    end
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

local WindowESPObjects = setmetatable({}, {__mode = "k"})

local function IsWindowESPObject(obj)
    if not obj or not obj.Parent then return false end
    if not (obj:IsA("Model") or obj:IsA("BasePart")) then return false end
    local lowerName = obj.Name:lower()
    if lowerName == "window" or lowerName:find("window", 1, true)
        or lowerName == "vault" or lowerName:find("vault", 1, true) then
        return true
    end
    if obj:IsA("Model") then
        local bottom, invisWall, vaultTrigger = false, false, false
        for _, child in ipairs(obj:GetDescendants()) do
            local childName = child.Name:lower()
            if childName == "bottom" then bottom = true end
            if childName == "inviswall" then invisWall = true end
            if childName == "vaulttrigger" then vaultTrigger = true end
            if bottom and invisWall and vaultTrigger then return true end
        end
    end
    return false
end

function RefreshESP()
    ActiveGenerators = {}
    local map = Workspace:FindFirstChild("Map")
    local scanRoot = map or Workspace
    local foundWindows = {}

    if Toggles.WindowESP then
        for _, obj in ipairs(scanRoot:GetDescendants()) do
            if IsWindowESPObject(obj) then
                local target = obj
                if obj:IsA("BasePart") then
                    local parentModel = obj:FindFirstAncestorOfClass("Model")
                    if parentModel and IsWindowESPObject(parentModel) then target = parentModel end
                end
                if target:IsA("Model") or target:IsA("BasePart") then
                    foundWindows[target] = true
                    WindowESPObjects[target] = true
                    pcall(function() ApplyHighlight(target, Config.Objects.Window.Color) end)
                end
            end
        end
    end
    for obj in pairs(WindowESPObjects) do
        if not obj.Parent or not foundWindows[obj] then
            pcall(function() RemoveHighlight(obj) end)
            WindowESPObjects[obj] = nil
        end
    end

    if not map then return end
    for _, obj in ipairs(map:GetDescendants()) do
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
    end
end
Players.PlayerAdded:Connect(function(player)
end)
if LocalPlayer.Character then
    task.delay(0.6, function()
        HookFastVault(LocalPlayer.Character)
        HookPerfectLanding(LocalPlayer.Character)
    end)
end
LocalPlayer.CharacterAdded:Connect(function(character)
    task.wait(0.25)
    HookPerfectLanding(character)
    RestoreNoTurnSpeedState()
end)

PlayerGui.ChildAdded:Connect(function(child)
    if child.Name == "SkillCheckPromptGui" then
        task.delay(0.1, function() RescanSkillCheck() end)
        task.delay(0.5, function() RescanSkillCheck() end)
    end
end)

-- Vexity-derived utility features restored into Echelon.
local function EchelonSmartWalkTo(destination, stopDistance)
    if not Toggles.PathfindingTP then return false end
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local target = typeof(destination) == "CFrame" and destination.Position
        or typeof(destination) == "Vector3" and destination
        or (typeof(destination) == "Instance" and destination:IsA("BasePart") and destination.Position)
    if not humanoid or not root or humanoid.Health <= 0 or not target then return false end
    stopDistance = stopDistance or 3.2
    if (target - root.Position).Magnitude <= stopDistance then return true end
    local oldSpeed = humanoid.WalkSpeed
    local completed = false
    for attempt = 1, 4 do
        if not Toggles.AutoFarmPathfinding then break end
        local path = PathfindingService:CreatePath({AgentRadius = 2 + attempt * 0.35, AgentHeight = 5, AgentCanJump = true, AgentJumpHeight = 10 + attempt * 2, AgentMaxSlope = 45, WaypointSpacing = 3.5})
        local ok = pcall(function() path:ComputeAsync(root.Position, target) end)
        local waypoints = (ok and path.Status == Enum.PathStatus.Success) and path:GetWaypoints() or {{Position = target, Action = Enum.PathWaypointAction.Walk}}
        for _, waypoint in ipairs(waypoints) do
            if not Toggles.AutoFarmPathfinding or not root.Parent or humanoid.Health <= 0 then break end
            if (target - root.Position).Magnitude <= stopDistance then completed = true; break end
            humanoid:MoveTo(waypoint.Position)
            if waypoint.Action == Enum.PathWaypointAction.Jump then humanoid.Jump = true end
            local started = os.clock()
            repeat
                task.wait(0.05)
                if not root.Parent or humanoid.Health <= 0 then break end
            until (waypoint.Position - root.Position).Magnitude <= 2.8 or os.clock() - started > 2.5 or not Toggles.AutoFarmPathfinding
        end
        if completed or (target - root.Position).Magnitude <= stopDistance then completed = true; break end
    end
    pcall(function() humanoid:Move(Vector3.zero, false); humanoid.WalkSpeed = oldSpeed end)
    return completed
end
_G.EchelonSmartWalkTo = EchelonSmartWalkTo

local function EchelonInstantHealStep()
    if not Toggles.InstantHeal then return end
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not character or not humanoid or humanoid.Health <= 0 then return end
    if character:GetAttribute("Knocked") == true or LocalPlayer:GetAttribute("Knocked") == true then
        -- Mirrors the source feature's local recovery behavior; server-side game validation may override it.
        pcall(function() humanoid.Health = humanoid.MaxHealth end)
        pcall(function() character:SetAttribute("Knocked", false); LocalPlayer:SetAttribute("Knocked", false) end)
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") and not part.CanCollide then part.CanCollide = true end
        end
    end
end

local EchelonAimbotGui, EchelonAimbotCircle
local ParryRangeDisc
local function UpdateParryRangeDisc()
    local root = MyRoot()
    if not Settings.ParryRangeESP or not Toggles.AutoParry or not root then
        if ParryRangeDisc then ParryRangeDisc:Destroy(); ParryRangeDisc = nil end
        return
    end
    if not ParryRangeDisc or not ParryRangeDisc.Parent then
        ParryRangeDisc = Instance.new("Part")
        ParryRangeDisc.Name = "Echelon_ParryRange"
        ParryRangeDisc.Shape = Enum.PartType.Cylinder
        ParryRangeDisc.Anchored = true
        ParryRangeDisc.CanCollide = false
        ParryRangeDisc.CanTouch = false
        ParryRangeDisc.CanQuery = false
        ParryRangeDisc.Material = Enum.Material.Neon
        ParryRangeDisc.Color = ACCENT
        ParryRangeDisc.Transparency = 0.78
        ParryRangeDisc.Parent = Workspace
    end
    local diameter = (Settings.ParryRange or 14) * 2
    ParryRangeDisc.Size = Vector3.new(0.12, diameter, diameter)
    ParryRangeDisc.CFrame = CFrame.new(root.Position - Vector3.new(0, 2.85, 0)) * CFrame.Angles(0, 0, math.rad(90))
end
local function EchelonAimbotStep()
    local cfg = Settings.RevolverAimbot
    local camera = Workspace.CurrentCamera
    if not camera then return end

    if cfg.ShowFOV then
        if not EchelonAimbotGui or not EchelonAimbotGui.Parent then
            EchelonAimbotGui = Instance.new("ScreenGui")
            EchelonAimbotGui.Name = "Echelon_AimbotFOV"
            EchelonAimbotGui.IgnoreGuiInset = true
            EchelonAimbotGui.ResetOnSpawn = false
            EchelonAimbotGui.DisplayOrder = 100000
            EchelonAimbotGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
            EchelonAimbotGui.Parent = PlayerGui

            EchelonAimbotCircle = Instance.new("Frame")
            EchelonAimbotCircle.Name = "FOVCircle"
            EchelonAimbotCircle.AnchorPoint = Vector2.new(0.5, 0.5)
            EchelonAimbotCircle.BackgroundTransparency = 1
            EchelonAimbotCircle.BorderSizePixel = 0
            EchelonAimbotCircle.ZIndex = 100000
            EchelonAimbotCircle.Visible = true
            EchelonAimbotCircle.Parent = EchelonAimbotGui

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(1, 0)
            corner.Parent = EchelonAimbotCircle
            local outline = Instance.new("UIStroke")
            outline.Color = ACCENT
            outline.Thickness = 2
            outline.Transparency = 0
            outline.Enabled = true
            outline.Parent = EchelonAimbotCircle
        end

        EchelonAimbotGui.Enabled = true
        local viewport = camera.ViewportSize
        local mousePos = UserInputService:GetMouseLocation()
        local inset = GuiService:GetGuiInset()
        local screenPos = Vector2.new(mousePos.X - inset.X, mousePos.Y - inset.Y)
        if UserInputService.TouchEnabled then
            screenPos = viewport * 0.5
        else
            screenPos = Vector2.new(math.clamp(screenPos.X, 0, viewport.X), math.clamp(screenPos.Y, 0, viewport.Y))
        end
        local radius = math.max(10, tonumber(cfg.Radius) or 150)
        EchelonAimbotCircle.Size = UDim2.fromOffset(radius * 2, radius * 2)
        EchelonAimbotCircle.Position = UDim2.fromOffset(screenPos.X, screenPos.Y)
        EchelonAimbotCircle.Visible = true
    elseif EchelonAimbotGui then
        EchelonAimbotGui.Enabled = false
    end

    if not Toggles.RevolverAimbot then
        _G.EchelonAimbotTarget = nil
        return
    end

    local active = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    if UserInputService.TouchEnabled then active = false end
    if not active then _G.EchelonAimbotTarget = nil; return end

    local mouseRaw = UserInputService:GetMouseLocation()
    local mouseInset = GuiService:GetGuiInset()
    local mouse = Vector2.new(mouseRaw.X - mouseInset.X, mouseRaw.Y - mouseInset.Y)
    local candidates = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and (not LocalPlayer.Team or player.Team ~= LocalPlayer.Team) then
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local part = char and (char:FindFirstChild(cfg.TargetPart) or char:FindFirstChild("HumanoidRootPart"))
            if hum and hum.Health > 0 and part then
                local point, visible = camera:WorldToViewportPoint(part.Position)
                if visible then
                    local distance = (Vector2.new(point.X, point.Y) - mouse).Magnitude
                    if distance <= cfg.Radius then
                        table.insert(candidates, {part = part, screen = distance, health = hum.Health})
                    end
                end
            end
        end
    end
    if #candidates == 0 then _G.EchelonAimbotTarget = nil; return end

    table.sort(candidates, function(a, b)
        if cfg.Priority == "Furthest" then return a.screen > b.screen end
        if cfg.Priority == "Injured" then return a.health < b.health end
        if cfg.Priority == "Healed" then return a.health > b.health end
        return a.screen < b.screen
    end)
    local target = candidates[1].part
    _G.EchelonAimbotTarget = target
    local pos = target.Position
    local parent = target.Parent
    local root = parent and parent:FindFirstChild("HumanoidRootPart")
    if cfg.PredictionEnabled and root then
        pos = pos + root.AssemblyLinearVelocity * ((camera.CFrame.Position - pos).Magnitude / math.max(cfg.BulletVelocity, 1))
    end
    pos = pos + camera.CFrame.RightVector * (cfg.OffsetX / 10) + camera.CFrame.UpVector * (cfg.OffsetY / 10)
    local desired = CFrame.new(camera.CFrame.Position, pos)
    camera.CFrame = camera.CFrame:Lerp(desired, math.clamp(cfg.Smoothness <= 0 and 1 or cfg.Smoothness, 0, 1))
end

-- ═══════════════════════════════════════════════════════════════════
--  MAIN LOOP
-- ═══════════════════════════════════════════════════════════════════
RunService.Heartbeat:Connect(function()
    local now = tick()
    if now - LastUpdateTick < 0.05 then return end
    LastUpdateTick = now
    EchelonInstantHealStep()
    EchelonAimbotStep()
    UpdateParryRangeDisc()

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
    StalkWhileMovingStep()
    ParryStep()
    AutoWiggleStep()
    AutoFleeStep()
    AntiKnockdownStep()
    AutoStalkStep()
    AutoPalletStep()
    AutoDodgeSpearStep()
    SpearAimbotStep()
    AlertStep()
    UpdateZombieESP()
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
    NoTurnSpeedLossStep(dt)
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
    if PerfectLandingStateConn then pcall(function() PerfectLandingStateConn:Disconnect() end); PerfectLandingStateConn = nil end
    RestoreNoTurnSpeedState()
    if MainGui then MainGui:Destroy() MainGui = nil end
    if IndicatorGui then IndicatorGui:Destroy() IndicatorGui = nil end
    for model in pairs(ZombieESPObjects) do ClearZombieESP(model) end
    _G.EchelonSmartWalkTo = nil
    _G.EchelonAimbotTarget = nil
    if EchelonAimbotGui then EchelonAimbotGui:Destroy(); EchelonAimbotGui = nil; EchelonAimbotCircle = nil end
    if ParryRangeDisc then ParryRangeDisc:Destroy(); ParryRangeDisc = nil end
    MobileButtons = {}
    FeatureControls = {}
    KillerAimActive = false
    KillerAimTarget = nil
    KeybindCapture = nil
    if SkillCheckHeartbeatConn then SkillCheckHeartbeatConn:Disconnect() SkillCheckHeartbeatConn = nil end
    if SkillCheckVisibilityConn then SkillCheckVisibilityConn:Disconnect() SkillCheckVisibilityConn = nil end
    for _, connection in pairs(ParryAnimationHooks) do pcall(function() connection:Disconnect() end) end
    ParryAnimationHooks = setmetatable({}, {__mode = "k"})
    for _, connection in ipairs(ParryPlayerHooks) do pcall(function() connection:Disconnect() end) end
    ParryPlayerHooks = {}
    if ParryPlayerAddedHook then ParryPlayerAddedHook:Disconnect(); ParryPlayerAddedHook = nil end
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
