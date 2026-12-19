--[[
    ECHELON UI
    Reusable Roblox UI library
    Version: 1.0.0

    Load:
        local EchelonUI = loadstring(game:HttpGet("YOUR_RAW_CORE_URL"))()

    Example:
        local Window = EchelonUI:CreateWindow({
            Title = "ECHELON OS",
            Logo = "rbxassetid://99767531103139",
            Theme = "Dark",
            Accent = Color3.fromRGB(0, 162, 255)
        })

        local Tab = Window:CreateTab("Combat", "swords")
        local Section = Tab:CreateSection("PARRY")
        Section:CreateToggle({
            Name = "Auto Parry",
            Default = false,
            Callback = function(value) print(value) end
        })

    Notes:
        - UI-only library. Feature logic stays in the main script.
        - Mobile floating controls and keybinds are optional per control.
        - Designed to be extended with separate component modules in later versions.
]]

local EchelonUI = {}
EchelonUI.__index = EchelonUI

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local DEFAULT_THEME = {
    Background = Color3.fromRGB(8, 8, 10),
    Header = Color3.fromRGB(13, 13, 16),
    Surface = Color3.fromRGB(18, 18, 22),
    SurfaceHover = Color3.fromRGB(27, 27, 33),
    Text = Color3.fromRGB(240, 240, 245),
    Muted = Color3.fromRGB(145, 148, 158),
    Border = Color3.fromRGB(65, 68, 78),
    Accent = Color3.fromRGB(0, 162, 255),
    AccentSoft = Color3.fromRGB(92, 196, 255),
    ToggleOff = Color3.fromRGB(55, 57, 65),
    Danger = Color3.fromRGB(235, 75, 85)
}

local function merge(base, extra)
    local result = {}
    for k, v in pairs(base) do result[k] = v end
    if type(extra) == "table" then
        for k, v in pairs(extra) do result[k] = v end
    end
    return result
end

local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 9)
    c.Parent = parent
    return c
end

local function stroke(parent, color, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Transparency = transparency or 0.55
    s.Thickness = 1
    s.Parent = parent
    return s
end

local function tween(object, properties, duration)
    local info = TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local t = TweenService:Create(object, info, properties)
    t:Play()
    return t
end

local function make(className, properties, parent)
    local object = Instance.new(className)
    for k, v in pairs(properties or {}) do
        object[k] = v
    end
    object.Parent = parent
    return object
end

local function addList(parent, padding)
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, padding or 7)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = parent
    return layout
end

local function makeDraggable(frame, handle)
    local dragging, dragStart, startPosition
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = frame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
            )
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

function EchelonUI.new()
    local self = setmetatable({}, EchelonUI)
    self.Theme = merge(DEFAULT_THEME)
    self.Windows = {}
    self.Version = "1.0.0"
    return self
end

function EchelonUI:SetDefaultTheme(theme)
    self.Theme = merge(self.Theme, theme)
end

function EchelonUI:CreateWindow(options)
    options = options or {}
    local theme = merge(self.Theme, options.ThemeColors)
    if typeof(options.Accent) == "Color3" then theme.Accent = options.Accent end
    self.Theme = theme

    local gui = make("ScreenGui", {
        Name = "EchelonUI_" .. HttpService:GenerateGUID(false),
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = options.DisplayOrder or 100
    })

    local ok = pcall(function() gui.Parent = gethui() end)
    if not ok then
        local coreOk = pcall(function() gui.Parent = game:GetService("CoreGui") end)
        if not coreOk then gui.Parent = PlayerGui end
    end

    local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local width = math.min(options.Width or 760, math.max(330, viewport.X - 24))
    local height = math.min(options.Height or 540, math.max(300, viewport.Y - 24))

    local main = make("Frame", {
        Name = "Main",
        Size = UDim2.fromOffset(width, height),
        Position = UDim2.new(0.5, -width / 2, 0.5, -height / 2),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, gui)
    corner(main, 14)
    stroke(main, theme.Border, 0.25)

    local header = make("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, 50),
        BackgroundColor3 = theme.Header,
        BorderSizePixel = 0
    }, main)
    make("Frame", {
        Size = UDim2.new(1, 0, 0, 12),
        Position = UDim2.new(0, 0, 1, -12),
        BackgroundColor3 = theme.Header,
        BorderSizePixel = 0
    }, header)

    local logo = make("ImageLabel", {
        Name = "Logo",
        Size = UDim2.fromOffset(31, 31),
        Position = UDim2.fromOffset(12, 9),
        BackgroundTransparency = 1,
        Image = options.Logo or "",
        ScaleType = Enum.ScaleType.Fit
    }, header)

    local title = make("TextLabel", {
        Name = "Title",
        Size = UDim2.new(1, -130, 1, 0),
        Position = UDim2.fromOffset(53, 0),
        BackgroundTransparency = 1,
        Text = options.Title or "ECHELON",
        TextColor3 = theme.Text,
        TextSize = 15,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, header)

    local minimize = make("TextButton", {
        Name = "Minimize",
        Size = UDim2.fromOffset(27, 27),
        Position = UDim2.new(1, -65, 0.5, -13),
        BackgroundColor3 = theme.SurfaceHover,
        Text = "—",
        TextColor3 = theme.Text,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0
    }, header)
    corner(minimize, 7)

    local close = make("TextButton", {
        Name = "Close",
        Size = UDim2.fromOffset(27, 27),
        Position = UDim2.new(1, -32, 0.5, -13),
        BackgroundColor3 = theme.SurfaceHover,
        Text = "×",
        TextColor3 = theme.Text,
        TextSize = 19,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0
    }, header)
    corner(close, 7)

    local sidebar = make("ScrollingFrame", {
        Name = "Sidebar",
        Size = UDim2.new(0, options.SidebarWidth or 145, 1, -60),
        Position = UDim2.fromOffset(8, 56),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = theme.Accent,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new()
    }, main)
    addList(sidebar, 6)
    make("UIPadding", {
        PaddingTop = UDim.new(0, 3),
        PaddingBottom = UDim.new(0, 5),
        PaddingLeft = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 2)
    }, sidebar)

    local content = make("Frame", {
        Name = "Content",
        Size = UDim2.new(1, -(options.SidebarWidth or 145) - 24, 1, -60),
        Position = UDim2.new(0, (options.SidebarWidth or 145) + 16, 0, 56),
        BackgroundTransparency = 1
    }, main)

    local window = {
        Gui = gui, Main = main, Header = header, Logo = logo, Title = title,
        Sidebar = sidebar, Content = content, Tabs = {}, Theme = theme,
        _minimized = false, _destroyed = false
    }
    setmetatable(window, {__index = self})
    table.insert(self.Windows, window)

    makeDraggable(main, header)

    minimize.MouseButton1Click:Connect(function()
        window._minimized = not window._minimized
        sidebar.Visible = not window._minimized
        content.Visible = not window._minimized
        tween(main, {Size = window._minimized and UDim2.fromOffset(width, 50)
            or UDim2.fromOffset(width, height)}, 0.22)
    end)

    close.MouseButton1Click:Connect(function() window:Destroy() end)

    return window
end

function EchelonUI:SetLogo(asset)
    self.Logo.Image = asset or ""
end

function EchelonUI:SetTitle(value)
    self.Title.Text = tostring(value or "")
end

function EchelonUI:SetAccent(color)
    if typeof(color) ~= "Color3" then return end
    self.Theme.Accent = color
    for _, tab in pairs(self.Tabs) do
        tab.ButtonStroke.Color = color
    end
end

function EchelonUI:Notify(titleText, bodyText, duration)
    local card = make("Frame", {
        Size = UDim2.new(1, -20, 0, 68),
        Position = UDim2.new(0, 10, 0, -80),
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0
    }, self.Gui)
    corner(card, 10)
    stroke(card, self.Theme.Accent, 0.3)
    make("TextLabel", {
        Size = UDim2.new(1, -20, 0, 25),
        Position = UDim2.fromOffset(10, 7),
        BackgroundTransparency = 1,
        Text = tostring(titleText or "Echelon"),
        TextColor3 = self.Theme.Text,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)
    make("TextLabel", {
        Size = UDim2.new(1, -20, 0, 25),
        Position = UDim2.fromOffset(10, 32),
        BackgroundTransparency = 1,
        Text = tostring(bodyText or ""),
        TextColor3 = self.Theme.Muted,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)
    tween(card, {Position = UDim2.fromOffset(10, 10)}, 0.25)
    task.delay(duration or 3, function()
        if card.Parent then
            tween(card, {Position = UDim2.new(0, 10, 0, -80)}, 0.2)
            task.wait(0.22)
            card:Destroy()
        end
    end)
end

function EchelonUI:CreateTab(name, iconName)
    local window = self
    local theme = window.Theme
    local button = make("TextButton", {
        Name = tostring(name),
        Size = UDim2.new(1, -4, 0, 40),
        BackgroundColor3 = theme.Surface,
        Text = (iconName and (tostring(iconName) .. "   ") or "") .. tostring(name),
        TextColor3 = theme.Muted,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
        AutoButtonColor = false
    }, window.Sidebar)
    corner(button, 8)
    local buttonStroke = stroke(button, theme.Border, 0.8)
    make("UIPadding", {PaddingLeft = UDim.new(0, 12)}, button)

    local page = make("ScrollingFrame", {
        Name = tostring(name) .. "Page",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = theme.Accent,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        Visible = false
    }, window.Content)
    addList(page, 7)
    make("UIPadding", {
        PaddingTop = UDim.new(0, 3),
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 3),
        PaddingRight = UDim.new(0, 5)
    }, page)

    local tab = {
        Window = window, Name = name, Button = button,
        ButtonStroke = buttonStroke, Page = page, Theme = theme
    }
    local firstTab = next(window.Tabs) == nil
    window.Tabs[name] = tab

    button.MouseButton1Click:Connect(function()
        for _, other in pairs(window.Tabs) do
            other.Page.Visible = false
            tween(other.Button, {BackgroundColor3 = theme.Surface}, 0.12)
            other.Button.TextColor3 = theme.Muted
            other.ButtonStroke.Transparency = 0.8
        end
        page.Visible = true
        tween(button, {BackgroundColor3 = theme.Accent:Lerp(theme.Surface, 0.72)}, 0.12)
        button.TextColor3 = theme.Text
        buttonStroke.Transparency = 0.25
    end)

    if firstTab then
        page.Visible = true
        button.TextColor3 = theme.Text
        buttonStroke.Transparency = 0.25
    end
    return tab
end

function EchelonUI:CreateSection(name)
    local theme = self.Theme
    local holder = make("Frame", {
        Name = tostring(name) .. "Section",
        Size = UDim2.new(1, -4, 0, 24),
        BackgroundTransparency = 1
    }, self.Page)
    make("Frame", {
        Size = UDim2.fromOffset(3, 13),
        Position = UDim2.fromOffset(3, 5),
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0
    }, holder)
    make("TextLabel", {
        Size = UDim2.new(1, -18, 1, 0),
        Position = UDim2.fromOffset(13, 0),
        BackgroundTransparency = 1,
        Text = string.upper(tostring(name)),
        TextColor3 = theme.AccentSoft,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, holder)
    return setmetatable({Parent = self.Page, Theme = theme, Gui = self.Gui}, {__index = EchelonUI})
end

local function createRow(parent, height)
    local theme = parent.Theme
    local frame = make("Frame", {
        Size = UDim2.new(1, -4, 0, height),
        BackgroundColor3 = theme.Surface,
        BorderSizePixel = 0
    }, parent.Parent)
    corner(frame, 10)
    stroke(frame, theme.Border, 0.72)
    return frame
end

function EchelonUI:CreateLabel(options)
    options = type(options) == "table" and options or {Text = options}
    local label = make("TextLabel", {
        Size = UDim2.new(1, -8, 0, options.Height or 25),
        BackgroundTransparency = 1,
        Text = tostring(options.Text or ""),
        TextColor3 = options.Color or self.Theme.Text,
        TextSize = options.TextSize or 12,
        Font = options.Bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextWrapped = options.Wrapped ~= false,
        TextXAlignment = Enum.TextXAlignment.Left
    }, self.Page)
    return label
end

function EchelonUI:CreateParagraph(options)
    options = options or {}
    local frame = createRow(self, options.Height or 76)
    make("TextLabel", {
        Size = UDim2.new(1, -20, 0, 22),
        Position = UDim2.fromOffset(10, 7),
        BackgroundTransparency = 1,
        Text = tostring(options.Title or "Information"),
        TextColor3 = self.Theme.Text,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, frame)
    make("TextLabel", {
        Size = UDim2.new(1, -20, 1, -32),
        Position = UDim2.fromOffset(10, 28),
        BackgroundTransparency = 1,
        Text = tostring(options.Content or ""),
        TextColor3 = self.Theme.Muted,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top
    }, frame)
    return frame
end

function EchelonUI:CreateButton(options)
    options = options or {}
    local frame = createRow(self, options.Height or 43)
    local button = make("TextButton", {
        Size = UDim2.new(1, -12, 1, -10),
        Position = UDim2.fromOffset(6, 5),
        BackgroundColor3 = self.Theme.Accent:Lerp(self.Theme.Surface, 0.55),
        Text = tostring(options.Name or "Button"),
        TextColor3 = self.Theme.Text,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        BorderSizePixel = 0,
        AutoButtonColor = false
    }, frame)
    corner(button, 7)
    button.MouseEnter:Connect(function() tween(button, {BackgroundColor3 = self.Theme.Accent:Lerp(self.Theme.Surface, 0.35)}) end)
    button.MouseLeave:Connect(function() tween(button, {BackgroundColor3 = self.Theme.Accent:Lerp(self.Theme.Surface, 0.55)}) end)
    button.MouseButton1Click:Connect(function()
        if options.Callback then task.spawn(options.Callback) end
    end)
    return {Instance = frame, Button = button}
end

function EchelonUI:CreateToggle(options)
    options = options or {}
    local state = options.Default == true
    local frame = createRow(self, 45)
    make("TextLabel", {
        Size = UDim2.new(1, -85, 1, 0),
        Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1,
        Text = tostring(options.Name or "Toggle"),
        TextColor3 = self.Theme.Text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, frame)

    local track = make("Frame", {
        Size = UDim2.fromOffset(39, 21),
        Position = UDim2.new(1, -52, 0.5, -10),
        BackgroundColor3 = state and self.Theme.Accent or self.Theme.ToggleOff,
        BorderSizePixel = 0
    }, frame)
    corner(track, 20)
    local knob = make("Frame", {
        Size = UDim2.fromOffset(15, 15),
        Position = state and UDim2.new(1, -18, 0.5, -7) or UDim2.fromOffset(3, 3),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0
    }, track)
    corner(knob, 20)

    local function set(value, silent)
        state = value == true
        tween(track, {BackgroundColor3 = state and self.Theme.Accent or self.Theme.ToggleOff})
        tween(knob, {Position = state and UDim2.new(1, -18, 0.5, -7) or UDim2.fromOffset(3, 3)})
        if not silent and options.Callback then options.Callback(state) end
    end
    local hit = make("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = ""}, frame)
    hit.MouseButton1Click:Connect(function() set(not state) end)

    local control = {Instance = frame, Set = set, Get = function() return state end}
    if options.Keybind then
        control.Keybind = self:CreateKeybind({
            Name = "Keybind",
            Default = options.Keybind,
            Callback = function() set(not state) end
        })
    end
    if options.MobileButton then
        control.MobileButton = self:CreateMobileButton({
            Name = options.Name,
            Callback = function() set(not state) end
        })
    end
    set(state, true)
    return control
end

function EchelonUI:CreateSlider(options)
    options = options or {}
    local minimum = tonumber(options.Min) or 0
    local maximum = tonumber(options.Max) or 100
    local value = math.clamp(tonumber(options.Default) or minimum, minimum, maximum)
    local frame = createRow(self, 72)
    make("TextLabel", {
        Size = UDim2.new(1, -80, 0, 25),
        Position = UDim2.fromOffset(12, 5),
        BackgroundTransparency = 1,
        Text = tostring(options.Name or "Slider"),
        TextColor3 = self.Theme.Text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, frame)
    local valueLabel = make("TextLabel", {
        Size = UDim2.fromOffset(62, 25),
        Position = UDim2.new(1, -73, 0, 5),
        BackgroundTransparency = 1,
        Text = tostring(value),
        TextColor3 = self.Theme.AccentSoft,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right
    }, frame)
    local bar = make("Frame", {
        Size = UDim2.new(1, -24, 0, 6),
        Position = UDim2.fromOffset(12, 48),
        BackgroundColor3 = self.Theme.ToggleOff,
        BorderSizePixel = 0
    }, frame)
    corner(bar, 10)
    local percent = maximum == minimum and 0 or (value - minimum) / (maximum - minimum)
    local fill = make("Frame", {Size = UDim2.new(percent, 0, 1, 0), BackgroundColor3 = self.Theme.Accent}, bar)
    corner(fill, 10)
    local knob = make("Frame", {
        Size = UDim2.fromOffset(14, 14),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(percent, 0, 0.5, 0),
        BackgroundColor3 = self.Theme.Text,
        BorderSizePixel = 0
    }, bar)
    corner(knob, 10)

    local function set(newValue, silent)
        value = math.clamp(tonumber(newValue) or minimum, minimum, maximum)
        local p = maximum == minimum and 0 or (value - minimum) / (maximum - minimum)
        fill.Size = UDim2.new(p, 0, 1, 0)
        knob.Position = UDim2.new(p, 0, 0.5, 0)
        valueLabel.Text = tostring(value)
        if not silent and options.Callback then options.Callback(value) end
    end
    local hit = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 30),
        Position = UDim2.new(0, 0, 0, 39),
        BackgroundTransparency = 1,
        Text = ""
    }, frame)
    local dragging = false
    local function update(x)
        local p = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
        local step = tonumber(options.Step) or 1
        local v = minimum + (maximum - minimum) * p
        v = minimum + math.floor((v - minimum) / step + 0.5) * step
        set(v)
    end
    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    return {Instance = frame, Set = set, Get = function() return value end}
end

function EchelonUI:CreateDropdown(options)
    options = options or {}
    local items = options.Options or {}
    local selected = options.Default
    local open = false
    local frame = createRow(self, 43)
    local button = make("TextButton", {
        Size = UDim2.new(1, -12, 1, -8),
        Position = UDim2.fromOffset(6, 4),
        BackgroundColor3 = self.Theme.SurfaceHover,
        Text = tostring(options.Name or "Select") .. "     ▾",
        TextColor3 = self.Theme.Text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0
    }, frame)
    corner(button, 7)
    local list = make("Frame", {
        Size = UDim2.new(1, -12, 0, 0),
        Position = UDim2.new(0, 6, 1, 2),
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 5,
        ClipsDescendants = true
    }, frame)
    corner(list, 7)
    stroke(list, self.Theme.Border, 0.35)
    addList(list, 2)

    local function choose(item)
        selected = item
        button.Text = tostring(options.Name or "Select") .. ": " .. tostring(item) .. "   ▾"
        list.Visible = false
        open = false
        tween(list, {Size = UDim2.new(1, -12, 0, 0)}, 0.12)
        if options.Callback then options.Callback(item) end
    end
    for _, item in ipairs(items) do
        local option = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundTransparency = 1,
            Text = tostring(item),
            TextColor3 = self.Theme.Text,
            TextSize = 11,
            Font = Enum.Font.Gotham,
            ZIndex = 6
        }, list)
        option.MouseButton1Click:Connect(function() choose(item) end)
    end
    button.MouseButton1Click:Connect(function()
        open = not open
        list.Visible = true
        tween(list, {Size = UDim2.new(1, -12, 0, open and math.min(#items, 6) * 32 or 0)}, 0.15)
        if not open then task.delay(0.16, function() if not open then list.Visible = false end end) end
    end)
    if selected ~= nil then button.Text = tostring(options.Name or "Select") .. ": " .. tostring(selected) .. "   ▾" end
    return {Instance = frame, Get = function() return selected end, Set = choose}
end

function EchelonUI:CreateKeybind(options)
    options = options or {}
    local key = options.Default
    if typeof(key) == "string" then
        local ok, enumKey = pcall(function() return Enum.KeyCode[key] end)
        if ok then key = enumKey else key = nil end
    end
    local frame = createRow(self, 40)
    make("TextLabel", {
        Size = UDim2.new(1, -100, 1, 0),
        Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1,
        Text = tostring(options.Name or "Keybind"),
        TextColor3 = self.Theme.Text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, frame)
    local button = make("TextButton", {
        Size = UDim2.fromOffset(78, 26),
        Position = UDim2.new(1, -88, 0.5, -13),
        BackgroundColor3 = self.Theme.SurfaceHover,
        Text = key and key.Name or "None",
        TextColor3 = self.Theme.AccentSoft,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0
    }, frame)
    corner(button, 6)
    local listening = false
    button.MouseButton1Click:Connect(function()
        listening = true
        button.Text = "Press key"
    end)
    local connection
    connection = UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if listening and input.UserInputType == Enum.UserInputType.Keyboard then
            listening = false
            if input.KeyCode == Enum.KeyCode.Escape then
                key = nil
            else
                key = input.KeyCode
            end
            button.Text = key and key.Name or "None"
        elseif not listening and key and input.KeyCode == key then
            if options.Callback then options.Callback(key) end
        end
    end)
    return {
        Instance = frame,
        Get = function() return key end,
        Set = function(newKey)
            key = newKey
            button.Text = key and key.Name or "None"
        end,
        Destroy = function()
            if connection then connection:Disconnect() end
            frame:Destroy()
        end
    }
end

function EchelonUI:CreateMobileButton(options)
    options = options or {}
    local size = options.Size or 66
    local button = make("TextButton", {
        Name = "EchelonMobile_" .. tostring(options.Name or "Action"),
        Size = UDim2.fromOffset(size, size),
        Position = options.Position or UDim2.new(1, -size - 24, 0.68, 0),
        BackgroundColor3 = self.Theme.Surface,
        Text = options.Text or tostring(options.Name or "E"),
        TextColor3 = self.Theme.Text,
        TextSize = options.TextSize or 12,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Active = true
    }, self.Gui)
    corner(button, size)
    stroke(button, self.Theme.Accent, 0.15)

    local dragging, moved, start, origin = false, false, nil, nil
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging, moved = true, false
            start, origin = input.Position, button.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - start
            if math.abs(delta.X) + math.abs(delta.Y) > 5 then moved = true end
            button.Position = UDim2.new(origin.X.Scale, origin.X.Offset + delta.X, origin.Y.Scale, origin.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
            if not moved and options.Callback then options.Callback() end
        end
    end)
    return {
        Instance = button,
        SetText = function(value) button.Text = tostring(value) end,
        SetVisible = function(value) button.Visible = value == true end,
        Destroy = function() button:Destroy() end
    }
end

function EchelonUI:CreateInput(options)
    options = options or {}
    local frame = createRow(self, 58)
    make("TextLabel", {
        Size = UDim2.new(1, -16, 0, 20),
        Position = UDim2.fromOffset(9, 3),
        BackgroundTransparency = 1,
        Text = tostring(options.Name or "Input"),
        TextColor3 = self.Theme.Text,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, frame)
    local input = make("TextBox", {
        Size = UDim2.new(1, -16, 0, 26),
        Position = UDim2.fromOffset(8, 27),
        BackgroundColor3 = self.Theme.SurfaceHover,
        Text = tostring(options.Default or ""),
        PlaceholderText = options.Placeholder or "Enter value...",
        TextColor3 = self.Theme.Text,
        PlaceholderColor3 = self.Theme.Muted,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        ClearTextOnFocus = false,
        BorderSizePixel = 0
    }, frame)
    corner(input, 6)
    input.FocusLost:Connect(function(enterPressed)
        if options.Callback then options.Callback(input.Text, enterPressed) end
    end)
    return {Instance = frame, Input = input, Get = function() return input.Text end, Set = function(v) input.Text = tostring(v) end}
end

function EchelonUI:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    if self.Gui then self.Gui:Destroy() end
end

function EchelonUI:Unload()
    for _, window in ipairs(self.Windows) do
        if window and window.Gui then window:Destroy() end
    end
    self.Windows = {}
end

return EchelonUI.new()
