local accent, removePin, rebuildQuick, highlight, coreGui, userInputService, tweenService, httpService, players, virtualUser, textService, guiService, logService, starterGui, runService, env, running, connections, extraCleanup, track, onCleanup, new, corner, padding, ICON_PATH, ICON_FONT, sans, MONO, C, hasFS, esc, ROOT, FOLDER, MUSIC_DIR, QUICK_SCRIPTS_THUMBS, THUMBS_DIR, fsJoin, fsParent, fsExt, fsStripExt, fsIsDir, fsIsFile, fsRead, fsWrite, fsEnsure, fsParallel, fsList, fsDeleteTree, fsCopyFile, fsCopyTree, fsUnique, fsEnsureStorage, fsMigrateStorage, defaults, accents, settings, saveSettings, bind, setSetting, applyAllSettings, lighten, iconFont, newIcon, iconBtn, UI, accentTargets
;(function()
coreGui = game:GetService("CoreGui")
userInputService = game:GetService("UserInputService")
tweenService = game:GetService("TweenService")
httpService = game:GetService("HttpService")
players = game:GetService("Players")
virtualUser = game:GetService("VirtualUser")
textService = game:GetService("TextService")
guiService = game:GetService("GuiService")
logService = game:GetService("LogService")
starterGui = game:GetService("StarterGui")
runService = game:GetService("RunService")

env = (getgenv and getgenv()) or _G
if type(env.EchelonOSCleanup) == "function" then
	pcall(env.EchelonOSCleanup)
elseif type(env.BasesMenuCleanup) == "function" then
	pcall(env.BasesMenuCleanup)
end
local oldGui = coreGui:FindFirstChild("WindowHost:echelon_os") or coreGui:FindFirstChild("WindowHost:bases_menu")
if oldGui then
	oldGui:Destroy()
end

running = true
connections = {}
extraCleanup = {}
function track(conn)
	connections[#connections + 1] = conn
	return conn
end
function onCleanup(fn)
	extraCleanup[#extraCleanup + 1] = fn
end

function new(class, props, parent)
	local obj = Instance.new(class)
	if props then
		for k, v in pairs(props) do
			obj[k] = v
		end
	end
	if class == "ScrollingFrame" then
		obj.ScrollBarThickness = 0
	end
	if parent then
		obj.Parent = parent
	end
	return obj
end

function corner(parent, radius)
	return new("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

function padding(parent, top, right, bottom, left)
	return new("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingRight = UDim.new(0, right or 0),
		PaddingBottom = UDim.new(0, bottom or 0),
		PaddingLeft = UDim.new(0, left or 0),
	}, parent)
end

ICON_PATH = "rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"
ICON_FONT = Font.new(ICON_PATH, Enum.FontWeight.Regular, Enum.FontStyle.Normal)
function sans(weight)
	return Font.new("rbxasset://fonts/families/BuilderSans.json", weight or Enum.FontWeight.Bold, Enum.FontStyle.Normal)
end
MONO = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)

C = {
	text = Color3.new(0.968, 0.968, 0.972),
	sub = Color3.new(0.639, 0.635, 0.647),
	card = Color3.new(0.12, 0.12, 0.14),
	dark = Color3.new(0.08, 0.08, 0.1),
	dim = Color3.fromRGB(30, 30, 30),
	red = Color3.fromRGB(235, 64, 82),
	yellow = Color3.fromRGB(255, 184, 0),
	green = Color3.fromRGB(46, 204, 113),
}

hasFS = (writefile and readfile and isfolder and makefolder and listfiles and delfile and isfile) and true or false

local escMap = { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;" }
function esc(s)
	return (s:gsub("[&<>\"']", escMap))
end

ROOT = "Echelon OS"
local SETTINGS_FILE = ROOT .. "/Settings.json"
local OLD_ROOT = "BasesMenu"
FOLDER = ROOT .. "/Scripts"
MUSIC_DIR = ROOT .. "/Music"
QUICK_SCRIPTS_THUMBS = ROOT .. "/Quick Scripts"
THUMBS_DIR = ROOT .. "/Thumbs"
local OLD_SETTINGS = "EchelonOSHub_Settings.json"
local OLD_SCRIPTS = "EchelonOSHub_Scripts"
local OLD_MUSIC = "EchelonOSHub_Music"
local OLD_THUMBS = "EchelonOSHub_Thumbs"

local function fsNorm(p)
	p = tostring(p or "")
	p = p:gsub("\\", "/")
	p = p:gsub("/+", "/")
	p = p:gsub("^%./", "")
	p = p:gsub("/$", "")
	if p == "." then
		p = ""
	end
	return p
end
function fsJoin(dir, name)
	dir = fsNorm(dir)
	if dir == "" then
		return name
	end
	return dir .. "/" .. name
end
function fsParent(p)
	return fsNorm(p):match("^(.*)/[^/]*$") or ""
end
function fsExt(name)
	return (tostring(name):match("%.([%w_]+)$") or ""):lower()
end
function fsStripExt(name)
	return (tostring(name):gsub("%.[^%.]+$", ""))
end
function fsIsDir(path)
	local ok, res = pcall(isfolder, path)
	return ok and res == true
end
function fsIsFile(path)
	local ok, res = pcall(isfile, path)
	return ok and res == true
end
function fsRead(path)
	local ok, data = pcall(readfile, path)
	if ok and type(data) == "string" then
		return data
	end
	return nil
end
function fsWrite(path, data)
	return (pcall(writefile, path, data))
end
function fsEnsure(path)
	path = fsNorm(path)
	local acc = ""
	for part in path:gmatch("[^/]+") do
		acc = acc == "" and part or (acc .. "/" .. part)
		if not fsIsDir(acc) then
			pcall(makefolder, acc)
		end
	end
	return path == "" or fsIsDir(path)
end

function fsParallel(count, fn)
	local chunk = 24
	local first = 1
	while first <= count do
		local last = math.min(count, first + chunk - 1)
		local left = last - first + 1
		for k = first, last do
			task.spawn(function()
				pcall(fn, k)
				left -= 1
			end)
		end
		local waited = 0
		while left > 0 and waited < 20 do
			waited += task.wait()
		end
		first = last + 1
	end
end

function fsList(dir, light)
	dir = fsNorm(dir)
	local out, seen = {}, {}
	local ok, res = pcall(listfiles, dir)
	if (not ok or type(res) ~= "table") and dir == "" then
		ok, res = pcall(listfiles, ".")
	end
	if not ok or type(res) ~= "table" then
		return out, false
	end
	for _, entry in pairs(res) do
		local name = fsNorm(entry):match("([^/]+)$")
		if name and name ~= "." and name ~= ".." then
			local path = fsJoin(dir, name)
			local key = path:lower()
			if not seen[key] then
				seen[key] = true
				out[#out + 1] = { name = name, path = path, isDir = false }
			end
		end
	end
	if light then
		for _, e in ipairs(out) do
			e.isDir = fsExt(e.name) == ""
		end
	else
		fsParallel(#out, function(k)
			out[k].isDir = fsIsDir(out[k].path)
		end)
	end
	return out, true
end

function fsDeleteTree(path)
	if fsIsDir(path) then
		for _, e in ipairs(fsList(path)) do
			if e.isDir then
				fsDeleteTree(e.path)
			else
				pcall(delfile, e.path)
			end
		end
		if delfolder then
			pcall(delfolder, path)
		end
		return not fsIsDir(path)
	end
	pcall(delfile, path)
	return not fsIsFile(path)
end

function fsCopyFile(src, dst, deleteSource)
	local data = fsRead(src)
	if not data then
		return false
	end
	fsEnsure(fsParent(dst))
	if not fsWrite(dst, data) then
		return false
	end
	local back = fsRead(dst)
	if not back or #back ~= #data then
		return false
	end
	if deleteSource then
		pcall(delfile, src)
	end
	return true
end

function fsCopyTree(src, dst, deleteSource, depth)
	depth = depth or 0
	if depth > 8 then
		return 0, 1
	end
	if not fsIsDir(src) then
		if fsCopyFile(src, dst, deleteSource) then
			return 1, 0
		end
		return 0, 1
	end
	fsEnsure(dst)
	local okCount, failCount = 0, 0
	for _, e in ipairs(fsList(src)) do
		local a, b = fsCopyTree(e.path, fsJoin(dst, e.name), deleteSource, depth + 1)
		okCount += a
		failCount += b
	end
	if deleteSource and failCount == 0 and delfolder then
		pcall(delfolder, src)
	end
	return okCount, failCount
end

function fsUnique(dir, name)
	local base, ext = name:match("^(.*)(%.[^%.]+)$")
	if not base then
		base, ext = name, ""
	end
	local candidate, n = name, 1
	while fsIsFile(fsJoin(dir, candidate)) or fsIsDir(fsJoin(dir, candidate)) do
		n += 1
		candidate = base .. " " .. n .. ext
	end
	return candidate
end

function fsEnsureStorage()
	fsEnsure(ROOT)
	local dirs = { FOLDER, THUMBS_DIR, QUICK_SCRIPTS_THUMBS }
	fsParallel(#dirs, function(k)
		fsEnsure(dirs[k])
	end)
end

function fsMigrateStorage()
	pcall(function()
		if fsIsDir(OLD_ROOT) then
			local function copyMissing(src, dst, depth)
				depth = depth or 0
				if depth > 8 then return end
				if fsIsDir(src) then
					fsEnsure(dst)
					for _, child in ipairs(fsList(src)) do
						if child.name ~= "Music" then
						copyMissing(child.path, fsJoin(dst, child.name), depth + 1)
					end
					end
				elseif not fsIsFile(dst) then
					fsCopyFile(src, dst, false)
				end
			end
			for _, entry in ipairs(fsList(OLD_ROOT)) do
				if entry.name ~= "Music" then
					copyMissing(entry.path, fsJoin(ROOT, entry.name), 0)
				end
			end
		end
		if fsIsFile(OLD_SETTINGS) then
			if not fsIsFile(SETTINGS_FILE) then
				fsCopyFile(OLD_SETTINGS, SETTINGS_FILE, true)
			else
				pcall(delfile, OLD_SETTINGS)
			end
		end
		if fsIsDir(OLD_SCRIPTS) then
			fsCopyTree(OLD_SCRIPTS, FOLDER, true)
		end
		if fsIsDir(OLD_THUMBS) then
			fsDeleteTree(OLD_THUMBS)
		end
	end)
end

defaults = {
	antiIdle = false,
	unlockFps = false,
	fpsCap = 144,
	highlight = true,
	fontSize = 14,
	tabSize = 4,
	autoIndent = true,
	autoClose = true,
	lineNumbers = true,
	highlightLine = true,
	indentGuides = true,
	bracketMatch = true,
	errorIndicators = true,
	caretBlink = true,
	terminalPort = "8765",
	terminalRoot = "",
	terminalFontSize = 13,
	terminalMaxLines = 5000,
	terminalAutoscroll = true,
	terminalEcho = true,
	terminalHistory = 100,
	statusBar = true,
	autoSave = true,
	autoSaveInterval = 3,
	confirmDelete = true,
	hubMax = 50,
	hideKey = false,
	hidePatched = false,
	verifiedOnly = false,
	consoleCapture = true,
	consoleAutoscroll = true,
	consoleMax = 300,
	hideNotifs = false,
	topmost = true,
	opacity = 0.08,
	accent = 1,
	toggleKey = "RightAlt",
	bgImage = false,
	hideSusImages = false,
	bgTransparency = 0.8,
	moveMenu = false,
	configRev = 5,
	notifyDuration = 5,
	notifyIcons = true,
	safetyCheck = true,
	funcCheck = true,
	errorHints = true,
	autoRejoin = false,
	lowPower = false,
	confirmHub = false,
	editorHeight = 330,
	theme = 1,
	trimOnSave = false,
	execKey = "F5",
	hubThumbs = true,
	hubCategory = 1,
	hubSort = 1,
	openOnStart = false,
	rememberPos = false,
	winX = 0,
	winY = 0,
	playerRefresh = 1,
	playerSort = 1,
	playerDisplayNames = true,
	playerDistance = true,
	tpOffset = 3,
	followDistance = 6,
	hlColor = 1,
	hlFill = 0.5,
	pinned = {},
	history = {},
	collapsed = {},
	tabOrder = {},
	wsSort = 1,
	wsPreview = true,
	wsConfirm = true,
	musicVolume = 0.6,
	musicMuted = false,
	musicSpeed = 1,
	musicShuffle = false,
	musicRepeat = 1,
	musicPreset = 1,
	musicSort = 1,
	musicAutoNext = true,
	musicNotify = false,
	musicTags = true,
	musicCover = true,
	runStats = {},
	lyricsOnline = true,
	lyricsAnim = true,
	lyricsSize = 20,
	lyricsOffset = 0,
	uiScale = 1,
	modalHandler = true,
	smoothAnim = false,
	introSeen = false,
	brandName = "Echelon OS",
	consoleFontSize = 13,
	uiTransitions = true,
	wsLast = "",
	terminalCookies = "",
	musicFade = 1,
	musicResume = false,
	musicLast = "",
	musicContinue = true,
	musicPos = 0,
	musicWasPlaying = false,
	streamerMode = false,
	streamerPlayers = false,
	streamerKey = "None",
	musicFavorites = {},
	musicRecent = {},
	musicPlayKey = "None",
	musicNextKey = "None",
	musicPrevKey = "None",
	musicKeepPitch = false,
	musicSleepFade = true,
	musicSleepDefault = 20,
	storageMigrated = false,
	lpSpeedOn = false,
	lpSpeed = 50,
	lpJumpOn = false,
	lpJump = 100,
	lpInfJump = false,
	lpBhop = false,
	lpFly = false,
	lpFlySpeed = 60,
	lpNoclip = false,
	lpClickTp = false,
	lpFreeze = false,
	lpGravityOn = false,
	lpGravity = 100,
	lpHipOn = false,
	lpHip = 6,
	lpFovOn = false,
	lpFov = 90,
	lpZoomOn = false,
	lpZoom = 500,
	lpFullbright = false,
	lpNoFog = false,
	lpTimeOn = false,
	lpTime = 14,
	lpEspName = false,
	lpEspDistance = false,
	lpEspHighlight = false,
	lpFlyKey = "None", lpSitKey = "None", lpEspNameKey = "None", lpEspDistanceKey = "None", lpEspHighlightKey = "None", lpEmoteKey = "None", lpAimLockKey = "None",
	lpMobileSize = 54, lpMobilePositions = {},
	lpEspMaxDistance = 1000,
	lpEspTeamMode = "All Players",
	lpAimLock = false,
	lpSilentAim = false,
	lpAimTeamCheck = false,
	lpAimWallCheck = false,
	lpAimFovCircle = false,
	lpAimFov = 160,
	lpAimSmoothness = 0.18,
	lpAimPart = "Head",
	lpKorblox = false,
	lpHeadless = false,
}

accents = {
	{ name = "Blue", color = Color3.fromRGB(51, 95, 255) },
	{ name = "Purple", color = Color3.fromRGB(140, 82, 255) },
	{ name = "Green", color = Color3.fromRGB(38, 180, 100) },
	{ name = "Red", color = Color3.fromRGB(235, 64, 82) },
	{ name = "Orange", color = Color3.fromRGB(240, 140, 50) },
	{ name = "Pink", color = Color3.fromRGB(235, 90, 160) },
	{ name = "Cyan", color = Color3.fromRGB(0, 190, 220) },
	{ name = "Teal", color = Color3.fromRGB(0, 150, 145) },
	{ name = "Gold", color = Color3.fromRGB(220, 170, 55) },
	{ name = "White", color = Color3.fromRGB(220, 225, 235) },
}

settings = {}
for k, v in pairs(defaults) do
	settings[k] = (type(v) == "table") and {} or v
end

if hasFS then
	pcall(function()
		local readPath
		if isfile(SETTINGS_FILE) then
			readPath = SETTINGS_FILE
		elseif isfile(OLD_ROOT .. "/Settings.json") then
			readPath = OLD_ROOT .. "/Settings.json"
		elseif isfile(OLD_SETTINGS) then
			readPath = OLD_SETTINGS
		end
		if readPath then
			local data = httpService:JSONDecode(readfile(readPath))
			if type(data) == "table" then
				local rev = tonumber(data.configRev) or 0
				if rev < 3 then
					data.toggleKey = nil
				end
				if rev < 4 then
					data.topmost = nil
					data.editorHeight = nil
				end
				if rev < 5 and type(data.hubCategory) == "number" and data.hubCategory >= 2 then
					data.hubCategory += 1
				end
				for k, v in pairs(data) do
					if defaults[k] ~= nil and type(v) == type(defaults[k]) then
						settings[k] = v
					end
				end
			end
		end
	end)
end
do
	local oldPrefix = OLD_MUSIC .. "/"
	local function fixPath(path)
		if type(path) == "string" and path:sub(1, #oldPrefix) == oldPrefix then
			return MUSIC_DIR .. "/" .. path:sub(#oldPrefix + 1)
		end
		return path
	end
	for _, key in ipairs({ "musicFavorites", "musicRecent" }) do
		for i, path in ipairs(settings[key]) do
			settings[key][i] = fixPath(path)
		end
	end
	settings.musicLast = fixPath(settings.musicLast)
end
settings.accent = math.clamp(math.floor(settings.accent), 1, #accents)
settings.fontSize = math.clamp(settings.fontSize, 10, 24)
settings.tabSize = math.clamp(math.floor(settings.tabSize), 1, 8)
settings.fpsCap = math.clamp(settings.fpsCap, 30, 360)
settings.opacity = math.clamp(settings.opacity, 0, 0.8)
settings.autoSaveInterval = math.max(1, settings.autoSaveInterval)
settings.editorHeight = math.clamp(settings.editorHeight, 200, 420)
settings.theme = math.max(1, math.floor(settings.theme))
settings.hubCategory = math.max(1, math.floor(settings.hubCategory))
settings.hubSort = math.max(1, math.floor(settings.hubSort))
settings.playerRefresh = math.max(0.25, settings.playerRefresh)
settings.hlColor = math.clamp(math.floor(settings.hlColor), 1, 6)
settings.musicRepeat = math.clamp(math.floor(settings.musicRepeat), 1, 3)
settings.uiScale = math.clamp(settings.uiScale, 0.5, 1.5)
settings.consoleFontSize = math.clamp(math.floor(settings.consoleFontSize), 9, 24)
settings.lpEspMaxDistance = math.clamp(tonumber(settings.lpEspMaxDistance) or 1000, 50, 5000)

local saveQueued = false
local rootEnsured = false
function saveSettings()
	if not hasFS or saveQueued then
		return
	end
	saveQueued = true
	task.delay(0.5, function()
		saveQueued = false
		pcall(function()
			if not rootEnsured then
				rootEnsured = fsEnsure(ROOT)
			end
			local out = {}
			for k, v in pairs(settings) do
				if string.sub(k, 1, 2) ~= "lp" then
					out[k] = v
				end
			end
			writefile(SETTINGS_FILE, httpService:JSONEncode(out))
		end)
	end)
end

if settings.hubCategory > 1 then
	saveSettings()
end

local listeners = {}
function bind(key, fn, noInitial)
	listeners[key] = listeners[key] or {}
	table.insert(listeners[key], { fn = fn, noInitial = noInitial })
end
function setSetting(key, value)
	if key == "musicRepeat" then
		value = math.clamp(math.floor(tonumber(value) or 1), 1, 3)
	elseif key == "uiScale" then
		value = math.clamp(tonumber(value) or 1, 0.5, 1.5)
	end
	settings[key] = value
	saveSettings()
	if listeners[key] then
		for _, l in ipairs(listeners[key]) do
			pcall(l.fn, value)
		end
	end
end

function applyAllSettings()
	for key, list in pairs(listeners) do
		for _, l in ipairs(list) do
			if not l.noInitial then
				pcall(l.fn, settings[key])
			end
		end
	end
end

function accent()
	return accents[settings.accent].color
end
function lighten(c)
	return c:Lerp(Color3.new(1, 1, 1), 0.15)
end

function iconFont(filled)
	return Font.new(ICON_PATH, filled and Enum.FontWeight.Bold or Enum.FontWeight.Regular, Enum.FontStyle.Normal)
end

local iconOk
do
	local checked = {}
	iconOk = function(name)
		local known = checked[name]
		if known ~= nil then
			return known
		end
		local ok, width = pcall(function()
			local params = Instance.new("GetTextBoundsParams")
			params.Text = name
			params.Font = iconFont(false)
			params.Size = 16
			params.Width = 10000
			return textService:GetTextBoundsAsync(params).X
		end)
		local good = not (ok and type(width) == "number" and width <= 0)
		checked[name] = good
		return good
	end
end
local function pickIcon(candidates)
	if type(candidates) == "string" then
		candidates = { candidates }
	end
	for _, name in ipairs(candidates) do
		if iconOk(name) then
			return name
		end
	end
	return "diamond-simplified"
end

function newIcon(parent, candidates, filled, size, color)
	local lbl = new("TextLabel", {
		Size = UDim2.fromOffset(size + 4, size + 4),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = color or C.text,
		TextSize = size,
		FontFace = iconFont(filled),
		Visible = false,
	}, parent)
	task.spawn(function()
		local name = pickIcon(candidates)
		if lbl.Parent then
			lbl.Text = name
			lbl.Visible = true
		end
	end)
	return lbl
end

function iconBtn(text, icon, w, parent, h, filled, textSize)
	local b = new("TextButton", {
		Size = UDim2.new(0, w, 0, h or 30),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.3,
		AutoButtonColor = false,
		Text = "",
	}, parent)
	corner(b, 6)
	local holder = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, b)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, holder)
	local ic = newIcon(holder, icon, filled, 16, C.text)
	ic.LayoutOrder = 1
	local lbl
	if text ~= "" then
		lbl = new("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = text,
			TextColor3 = C.text,
			TextSize = textSize or 14,
			FontFace = sans(),
			LayoutOrder = 2,
		}, holder)
	end
	b.MouseEnter:Connect(function()
		b.BackgroundTransparency = 0.05
	end)
	b.MouseLeave:Connect(function()
		b.BackgroundTransparency = 0.3
	end)
	return b, ic, lbl
end

UI = {}
UI.assets = { logo = "rbxassetid://99767531103139" }

-- Secondary image-icon library (icons.lua). BuilderIcons remains the primary source;
-- these image IDs are the fallback shelf for icons not available in the font set.
UI.iconLibraries = {
	primary = "BuilderIcons",
	secondarySource = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/misc/icons.lua",
	secondary = {
		house = "rbxassetid://76201794045889",
		code = "rbxassetid://113882494754985",
		user = "rbxassetid://115081745706227",
		users = "rbxassetid://115802506829292",
		folder = "rbxassetid://74468149216972",
		settings = "rbxassetid://133220441796193",
		clapperboard = "rbxassetid://115477796388441",
		["cloud-download"] = "rbxassetid://133352081791342",
		["circle-play"] = "rbxassetid://98026298413569",
		x = "rbxassetid://77236530693648",
	},
}
function UI.newLibraryImageIcon(parent, name, size, color)
	local imageId = UI.iconLibraries.secondary[name]
	if imageId and imageId ~= "" then
		return new("ImageLabel", {
			Name = "LibraryIcon_" .. tostring(name),
			Size = UDim2.fromOffset(size or 18, size or 18),
			BackgroundTransparency = 1,
			Image = imageId,
			ImageColor3 = color or C.text,
			ScaleType = Enum.ScaleType.Fit,
		}, parent)
	end
	-- Missing secondary IDs previously produced an empty ImageLabel. Fall back to the
	-- validated BuilderIcons font glyph so every action/status icon remains visible.
	return newIcon(parent, { name, "activity", "circle-help" }, false, size or 18, color or C.text)
end

UI.brand = { default = "Echelon OS", max = 30, targets = {} }

function UI.brand.normalize(raw)
	local text = tostring(raw or ""):gsub("%c", " "):gsub("%s+", " "):match("^%s*(.-)%s*$")
	if text == "" then
		return UI.brand.default
	end
	local ok, length = pcall(utf8.len, text)
	if ok and length then
		if length > UI.brand.max then
			text = text:sub(1, utf8.offset(text, UI.brand.max + 1) - 1)
		end
	elseif #text > UI.brand.max then
		text = text:sub(1, UI.brand.max)
	end
	return text
end

if settings.brandName ~= "Echelon OS" then
	settings.brandName = "Echelon OS"
	saveSettings()
end
UI.brand.name = UI.brand.normalize(settings.brandName)

function UI.brand.bind(obj, fmt)
	fmt = fmt or tostring
	UI.brand.targets[#UI.brand.targets + 1] = { obj = obj, fmt = fmt }
	obj.Text = fmt(UI.brand.name)
end

function UI.brand.apply(name)
	UI.brand.name = UI.brand.normalize(name)
	local alive = {}
	for _, target in ipairs(UI.brand.targets) do
		if target.obj.Parent ~= nil then
			target.obj.Text = target.fmt(UI.brand.name)
			alive[#alive + 1] = target
		end
	end
	UI.brand.targets = alive
end

bind("brandName", function(value)
	UI.brand.apply(value)
end, true)


UI.basesScreen = new("ScreenGui", {
	Name = "WindowHost:echelon_os",
	ResetOnSpawn = false,
	DisplayOrder = 100,
}, coreGui)

accentTargets = {}
end)()
local accentize, goToPage, execute, runFind, pruneAccent, applyAccentTargets, notify, runSource, sectionHeader, inputBox, ov, PAD_L, PAD_T, matchPool, themes, HL, normalize, sanitize, scriptData, activeTabIndex, scriptPath, uniqueName, scriptsLoaded, welcomeSource, loadSavedScripts, saveDirty, charW, lineH, canvasW, canvasH, lineCount, maxCols, shownLines, lastText, lastLn, lastCol, IND, findOpen, syncGutter, relayout, applyFont, cursorLineCol, ensureVisible, updateCursorUI, refreshEditor, currentData, histOf, commitEdit, undo, redo, toggleComment, matches, matchIdx, caseSensitive, hideMatchFrames
;(function()
function accentize(obj, prop)
	prop = prop or "BackgroundColor3"
	table.insert(accentTargets, { obj = obj, prop = prop })
	obj[prop] = accent()
end
function pruneAccent()
	for i = #accentTargets, 1, -1 do
		if not accentTargets[i].obj:IsDescendantOf(UI.basesScreen) then
			table.remove(accentTargets, i)
		end
	end
end
function applyAccentTargets()
	pruneAccent()
	for _, t in ipairs(accentTargets) do
		t.obj[t.prop] = accent()
	end
end

UI.windowFrame = new("Frame", {
	Name = "WindowFrame",
	Size = UDim2.new(0, 844, 0, 600),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BackgroundTransparency = 1,
	ClipsDescendants = false,
}, UI.basesScreen)
UI.WINDOW_DEFAULT_POS = UI.windowFrame.Position
UI.scaleValue = 1
UI.scaleObj = new("UIScale", { Scale = 1 }, UI.windowFrame)
function UI.applyScale()
	local want = math.clamp(tonumber(settings.uiScale) or 1, 0.5, 1.5)
	local fit = want
	local cam = workspace.CurrentCamera
	if cam then
		local vp = cam.ViewportSize
		if type(vp.X) == "number" and type(vp.Y) == "number" and vp.X > 0 and vp.Y > 0 then
			fit = math.min(want, math.max(0.4, (vp.X - 16) / 844), math.max(0.4, (vp.Y - 52) / 600))
		end
	end
	UI.scaleValue = fit
	UI.scaleObj.Scale = fit
end
UI.applyScale()

UI.content = new("Frame", {
	Name = "Content",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundColor3 = Color3.new(0.07, 0.07, 0.082),
	BackgroundTransparency = settings.opacity,
	ClipsDescendants = true,
	Visible = false,
}, UI.windowFrame)
corner(UI.content, 8)
new("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder }, UI.content)

UI.stream = { on = settings.streamerMode == true, secrets = {}, hooks = {}, pending = false }

function UI.stream.add(list, seen, value, minLen)
	value = tostring(value or "")
	if #value >= (minLen or 3) then
		local low = value:lower()
		if not seen[low] then
			seen[low] = true
			list[#list + 1] = low
		end
	end
end

function UI.stream.addPlayer(list, seen, p)
	local S = UI.stream
	S.add(list, seen, p.Name)
	S.add(list, seen, p.DisplayName)
	S.add(list, seen, p.UserId, 5)
end

function UI.stream.rebuild()
	local S = UI.stream
	local list, seen = {}, {}
	local me = players.LocalPlayer
	if me then
		S.addPlayer(list, seen, me)
	end
	local job = tostring(game.JobId)
	S.add(list, seen, job, 8)
	S.add(list, seen, job:sub(1, 8), 8)
	if settings.streamerPlayers then
		for _, p in ipairs(players:GetPlayers()) do
			if #list >= 150 then
				break
			end
			if p ~= me then
				S.addPlayer(list, seen, p)
			end
		end
	end
	S.secrets = list
	S.seen = seen
end

function UI.stream.maskWith(text, list)
	text = tostring(text)
	if #text < 3 or #list == 0 then
		return text
	end
	local low = text:lower()
	local spans
	for i = 1, #list do
		local s = list[i]
		local from = 1
		while true do
			local a, b = low:find(s, from, true)
			if not a then
				break
			end
			local before = a == 1 or not low:sub(a - 1, a - 1):match("[%w_]")
			local after = b == #low or not low:sub(b + 1, b + 1):match("[%w_]")
			if before and after then
				spans = spans or {}
				spans[#spans + 1] = { a, b }
			end
			from = b + 1
		end
	end
	if not spans then
		return text
	end
	table.sort(spans, function(x, y)
		return x[1] < y[1]
	end)
	local out, pos = {}, 1
	for _, sp in ipairs(spans) do
		local a, b = sp[1], sp[2]
		if b >= pos then
			if a < pos then
				a = pos
			end
			out[#out + 1] = text:sub(pos, a - 1)
			out[#out + 1] = string.rep("*", b - a + 1)
			pos = b + 1
		end
	end
	out[#out + 1] = text:sub(pos)
	return table.concat(out)
end

function UI.stream.maskPaths(text)
	if not (text:find("Users", 1, true) or text:find("two-people", 1, true) or text:find("/home/", 1, true)) then
		return text
	end
	local function hide(prefix, name)
		local low = name:lower()
		if low == "public" or low == "default" or low == "all users" or low == "shared" then
			return prefix .. name
		end
		return prefix .. string.rep("*", #name)
	end
	text = text:gsub("([A-Za-z]:[\\/][Uu]sers[\\/])([^\\/%c\"'<>|]+)", hide)
	text = text:gsub("(/[Uu]sers/)([^/%c%s\"'<>|]+)", hide)
	text = text:gsub("(/home/)([^/%c%s\"'<>|]+)", hide)
	return text
end

function UI.stream.mask(text)
	local S = UI.stream
	if not S.on then
		return text
	end
	text = S.maskPaths(tostring(text))
	return S.maskWith(text, S.secrets)
end

function UI.stream.hides(p)
	return UI.stream.on and (p == players.LocalPlayer or settings.streamerPlayers == true)
end

function UI.stream.player(p, text)
	local S = UI.stream
	if not S.hides(p) then
		return text
	end
	local list = {}
	S.addPlayer(list, {}, p)
	return S.maskWith(text, list)
end

function UI.stream.apply()
	local S = UI.stream
	S.on = settings.streamerMode == true
	S.rebuild()
	for _, fn in ipairs(S.hooks) do
		pcall(fn)
	end
end

UI.stream.hooks[1] = function()
	if UI.home and UI.home.identify then
		UI.home.identify()
	end
	if UI.session and UI.session.describe then
		UI.session.describe()
	end
end

UI.stream.rebuild()
bind("streamerMode", UI.stream.apply, true)
bind("streamerPlayers", UI.stream.apply, true)

track(players.PlayerAdded:Connect(function(p)
	local S = UI.stream
	if S.on and settings.streamerPlayers and S.seen and #S.secrets < 150 then
		S.addPlayer(S.secrets, S.seen, p)
	end
end))
track(players.PlayerRemoving:Connect(function()
	local S = UI.stream
	if S.on and settings.streamerPlayers and not S.pending then
		S.pending = true
		task.delay(1, function()
			S.pending = false
			if running then
				S.rebuild()
			end
		end)
	end
end))
task.spawn(function()
	local waited = 0
	while running and not players.LocalPlayer and waited < 30 do
		task.wait(0.25)
		waited += 0.25
	end
	local me = players.LocalPlayer
	if not me or not running then
		return
	end
	UI.stream.rebuild()
	if UI.stream.on then
		for _, fn in ipairs(UI.stream.hooks) do
			pcall(fn)
		end
	end
	track(me:GetPropertyChangedSignal("DisplayName"):Connect(UI.stream.apply))
end)

UI.notifyIcons = {
	style = "regular",
	base = "https://raw.githubusercontent.com/fiangg20/Builder-Icons/main/raw/",
	dir = ROOT .. "/NotifyIcons",
	names = { info = "circle-i", success = "circle-check", warn = "triangle-exclamation", error = "circle-x" },
	assets = {},
	failed = {},
	pending = {},
	rules = {
		{ "^syntax error", "bug" },
		{ "^runtime error", "bug" },
		{ "^local player error", "bug" },
		{ "^could not build the report", "bug" },
		{ "^debug report", "bug" },
		{ "^your executor does not support", "circle-slash" },
		{ "^replayed", "arrow-spin-clockwise" },
		{ "^blocking", "circle-slash" },
		{ "^unblocked", "circle-check" },
		{ "^update", "arrow-down-to-line" },
		{ "^updating", "arrow-down-to-line" },
		{ "^you are on the latest", "circle-check" },
		{ "^disconnected", "arrow-spin-clockwise" },
		{ "^ignoring", "eye-slash" },
		{ "^recording", "circle-play" },
		{ "^remote spy", "rectangle-list" },
		{ "run it again within", "shield-lock" },
		{ "^executed", "circle-play" },
		{ "^nothing to execute", "circle-minus" },
		{ "^menu name", "pencil" },
		{ "^removed pinned", "pin-slash" },
		{ "^pinned", "pin" },
		{ "^nothing to pin", "pin-slash" },
		{ "^nothing to copy", "two-stacked-squares" },
		{ "^replaced", "magnifying-glass" },
		{ "^scripts are still loading", "clock" },
		{ "^click delete again", "trash-can" },
		{ "^deleted", "trash-can" },
		{ "^cleared favorite", "heart" },
		{ "^cleared recent", "clock-spin-reverse" },
		{ "^cleared saved cover", "image" },
		{ "^cleared the terminal", "teletype" },
		{ "^cleared", "trash-can" },
		{ "^removed %d+ cached", "image" },
		{ "^removed %d+ saved lyric", "microphone-text-box" },
		{ "^removed", "trash-can" },
		{ "^copied song info", "music-note" },
		{ "^copied.*to your music library", "music-note" },
		{ "^copied", "two-stacked-squares" },
		{ "^saved %-?%d+, %-?%d+", "location-pin" },
		{ "^saved.*to your music library", "music-note" },
		{ "^saved", "floppy-disk" },
		{ "^settings reset", "gear" },
		{ "^imported", "arrow-down-to-line" },
		{ "^ui scale", "gear" },
		{ "^select some code", "cursor" },
		{ "^script re", "four-bars-horizontal-left-aligned" },
		{ "^could not format", "four-bars-horizontal-left-aligned" },
		{ "^enter a script url", "chain-link" },
		{ "^could not download", "cloud-arrow-down" },
		{ "^could not open script details", "globe-detailed" },
		{ "^script hub", "globe-detailed" },
		{ "^teleport", "person-teleport" },
		{ "^respawning", "person-standing-arrow-reverse" },
		{ "^health restored", "heart" },
		{ "^turned off", "toggle-left" },
		{ "^nothing was turned on", "toggle-left" },
		{ "^save a position first", "location-pin" },
		{ "^this game has no spawn", "flag" },
		{ "^streamer mode", "eye-slash" },
		{ "^player list", "two-people" },
		{ "^that's you", "person" },
		{ "^that's a folder", "folder" },
		{ "^that name already exists", "stackable-exclamation" },
		{ "^renamed", "pencil-square" },
		{ "^created", "plus-large" },
		{ "^could not create the folder", "folder" },
		{ "^could not create the file", "page" },
		{ "^could not duplicate", "stacked-squares-plus" },
		{ "^could not read the server list", "globe-simplified" },
		{ "^could not read", "document-circle-slash" },
		{ "^could not rename", "pencil-square" },
		{ "^could not delete", "trash-can" },
		{ "^could not copy", "two-stacked-squares" },
		{ "^could not save", "floppy-disk" },
		{ "^could not load", "music-note" },
		{ "^could not play", "music-note" },
		{ "^could not open the inspect", "person-magnifying-glass" },
		{ "^could not open the friend", "person-plus" },
		{ "^could not open the block", "circle-slash" },
		{ "^pick an", "music-note" },
		{ "^found", "magnifying-glass" },
		{ "^now playing", "music-note" },
		{ "^continuing", "music-note" },
		{ "^no songs", "headphones-x" },
		{ "^sleep timer", "moon" },
		{ "^music will stop", "moon" },
		{ "^rejoin", "arrow-spin-clockwise" },
		{ "^looking for another server", "globe-simplified" },
		{ "^no other servers", "globe-simplified" },
		{ "^server hop", "globe-simplified" },
		{ "^one of you has no character", "person-circle-slash" },
		{ "^no character", "person-circle-slash" },
		{ "^clipboard", "clipboard-pencil" },
		{ "^the terminal", "teletype" },
		{ "^terminal", "teletype" },
		{ "^connect the terminal", "teletype" },
		{ "no character", "person-circle-slash" },
		{ "not supported", "circle-slash" },
		{ "no file system", "circle-slash" },
		{ "already pinned", "pin" },
		{ "no source to pin", "pin-slash" },
		{ "no source to run", "code" },
		{ "copied", "two-stacked-squares" },
	},
}

function UI.notifyIcons.pick(msg, kind)
	local N = UI.notifyIcons
	local lower = tostring(msg):lower()
	for _, rule in ipairs(N.rules) do
		local ok, hit = pcall(string.find, lower, rule[1])
		if ok and hit then
			return rule[2]
		end
	end
	return N.names[kind] or N.names.info
end

function UI.notifyIcons.fetch(url)
	local http = request or http_request or (syn and syn.request) or (http and http.request)
	for _ = 1, 3 do
		local body
		if http then
			local ok, res = pcall(http, { Url = url, Method = "GET" })
			if ok and type(res) == "table" and res.StatusCode == 200 then
				body = res.Body
			end
		else
			local ok, res = pcall(function()
				return game:HttpGet(url)
			end)
			if ok then
				body = res
			end
		end
		if type(body) == "string" and body:sub(2, 4) == "PNG" then
			return body
		end
		task.wait(0.25)
	end
	return nil
end

function UI.notifyIcons.path(name)
	return UI.notifyIcons.dir .. "/" .. UI.notifyIcons.style .. "-" .. name .. ".png"
end

function UI.notifyIcons.get(name)
	local N = UI.notifyIcons
	if N.assets[name] then
		return N.assets[name]
	end
	if N.failed[name] or not hasFS or not getcustomasset then
		return nil
	end
	if N.pending[name] then
		local waited = 0
		while N.pending[name] and waited < 6 do
			task.wait(0.1)
			waited += 0.1
		end
		return N.assets[name]
	end
	N.pending[name] = true
	local path = N.path(name)
	local ok = pcall(function()
		if not isfile(path) then
			fsEnsure(N.dir)
			local body = N.fetch(N.base .. N.style .. "/png/" .. name .. ".png")
			if not body then
				error("download failed")
			end
			writefile(path, body)
		end
		N.assets[name] = getcustomasset(path)
	end)
	N.pending[name] = nil
	if not ok or not N.assets[name] then
		N.failed[name] = true
		return nil
	end
	return N.assets[name]
end

function UI.notifyIcons.peek(name)
	local N = UI.notifyIcons
	if N.assets[name] then
		return N.assets[name]
	end
	if N.failed[name] or N.pending[name] or not hasFS or not getcustomasset then
		return nil
	end
	local path = N.path(name)
	local onDisk, found = pcall(isfile, path)
	if onDisk and found then
		return N.get(name)
	end
	task.spawn(N.get, name)
	return nil
end

function UI.notifyIcons.warm()
	local N = UI.notifyIcons
	if settings.notifyIcons == false then
		return
	end
	local list, seen = {}, {}
	local function add(name)
		if name and not seen[name] then
			seen[name] = true
			list[#list + 1] = name
		end
	end
	for _, name in pairs(N.names) do
		add(name)
	end
	add("backpack")
	for _, rule in ipairs(N.rules) do
		add(rule[2])
	end
	local nextIndex = 0
	for _ = 1, 6 do
		task.spawn(function()
			while true do
				nextIndex += 1
				local name = list[nextIndex]
				if not name then
					return
				end
				pcall(N.get, name)
			end
		end)
	end
end

function notify(msg, kind, icon)
	kind = kind or "info"
	if kind == "success" and settings.hideNotifs then
		return
	end
	local topic = UI.notifyIcons.pick(msg, kind)
	msg = UI.stream.mask(tostring(msg))
	if #msg > 200 then
		msg = msg:sub(1, 200) .. "..."
	end
	local titles = { error = "Error", warn = "Warning", success = "Success" }
	task.spawn(function()
		local image
		if settings.notifyIcons ~= false then
			local N = UI.notifyIcons
			image = N.peek(icon or topic) or N.peek(N.names[kind] or N.names.info)
		end
		for _ = 1, 6 do
			local ok = pcall(function()
				starterGui:SetCore("SendNotification", {
					Title = titles[kind] or UI.brand.name,
					Text = msg,
					Icon = image,
					Duration = settings.notifyDuration,
				})
			end)
			if ok then
				return
			end
			task.wait(0.5)
		end
	end)
end

UI.run = { last = nil }

function runSource(src, label, opts)
	if not src or src:match("^%s*$") then
		notify("Nothing to execute", "warn")
		return
	end
	if opts and opts.scan then
		if not UI.safety.check(src, label) then
			return
		end
		UI.support.report(src)
	end
	local clicked = os.clock()
	task.spawn(function()
		local started = os.clock()
		local name = tostring(label or "script")
		local fn, err = loadstring(src, "=" .. name)
		local compiled = os.clock()
		local stat = { label = name, size = #src, queued = started - clicked, compile = compiled - started }
		UI.run.last = stat
		if not fn then
			notify(UI.hints.message("Syntax error: ", err), "error", "bug")
			if UI.history then
				UI.history.add(label, src, false, err)
			end
			return
		end
		local entry
		local function record(good, why)
			if not UI.history then
				return
			end
			if entry then
				if not good then
					UI.history.fail(entry, why)
				end
			else
				entry = UI.history.add(label, src, good, why)
			end
		end
		local failed = false
		task.defer(function()
			if failed then
				return
			end
			record(true)
			if stat.compile > 0.25 then
				notify(string.format("Executed %s (compiling took %d ms)", name, math.floor(stat.compile * 1000)), "success")
			else
				notify("Executed " .. name, "success")
			end
		end)
		local ok, runErr = pcall(fn)
		stat.run = os.clock() - compiled
		if not ok then
			failed = true
			record(false, runErr)
			notify(UI.hints.message("Runtime error: ", runErr), "error", "bug")
		end
	end)
end

UI.topBar = new("Frame", { Name = "TopBar", Size = UDim2.new(1, 0, 0, 64), BackgroundTransparency = 1, LayoutOrder = 1 }, UI.content)
UI.leading = new("Frame", { Name = "Leading", Size = UDim2.new(1, -180, 1, 0), BackgroundTransparency = 1 }, UI.topBar)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 16),
}, UI.leading)
padding(UI.leading, 0, 0, 0, 16)

UI.logo = new("ImageLabel", {
	Name = "EchelonLogo",
	Size = UDim2.new(0, 36, 0, 36),
	BackgroundTransparency = 1,
	Image = UI.assets.logo,
	ScaleType = Enum.ScaleType.Fit,
}, UI.leading)

UI.titleBox = new("TextBox", {
	Name = "Title",
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.new(0, 0, 1, 0),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 1,
	Text = UI.brand.name,
	PlaceholderText = UI.brand.default,
	ClearTextOnFocus = false,
	TextColor3 = C.text,
	TextSize = 20,
	FontFace = sans(),
	TextXAlignment = Enum.TextXAlignment.Left,
}, UI.leading)
corner(UI.titleBox, 6)
padding(UI.titleBox, 0, 4, 0, 4)
new("UISizeConstraint", { MinSize = Vector2.new(60, 0) }, UI.titleBox)
UI.brand.bind(UI.titleBox, tostring)

function UI.brand.commit(raw)
	local name = UI.brand.normalize(raw)
	UI.titleBox.Text = name
	if name == UI.brand.name and settings.brandName == name then
		return
	end
	setSetting("brandName", name)
	UI.titleBox.Text = UI.brand.name
	if name == UI.brand.default then
		notify("Menu name reset", "success")
	else
		notify("Menu name set to " .. name, "success")
	end
end

UI.titleBox.Focused:Connect(function()
	UI.titleBox.BackgroundTransparency = 0.88
end)
UI.titleBox.FocusLost:Connect(function(_, input)
	UI.titleBox.BackgroundTransparency = 1
	if input and input.KeyCode == Enum.KeyCode.Escape then
		UI.titleBox.Text = UI.brand.name
		return
	end
	UI.brand.commit(UI.titleBox.Text)
end)
UI.titleBox:GetPropertyChangedSignal("Text"):Connect(function()
	local text = UI.titleBox.Text
	if type(text) == "string" and #text > UI.brand.max * 4 then
		UI.titleBox.Text = text:sub(1, UI.brand.max * 4)
	end
end)

UI.trailing = new("Frame", {
	Name = "Trailing",
	Size = UDim2.new(0, 168, 1, 0),
	Position = UDim2.new(1, -168, 0, 0),
	BackgroundTransparency = 1,
}, UI.topBar)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 8),
}, UI.trailing)
padding(UI.trailing, 0, 16, 0, 0)

local function iconTopButton(name, icon)
	return new("TextButton", {
		Name = name,
		Size = UDim2.new(0, 40, 0, 40),
		BackgroundTransparency = 1,
		Text = icon,
		TextColor3 = C.text,
		TextSize = 24,
		FontFace = ICON_FONT,
	}, UI.trailing)
end
UI.dotsBtn = iconTopButton("Dots", "three-dots-horizontal")
UI.searchTopBtn = iconTopButton("Search", "magnifying-glass")
UI.closeButton = iconTopButton("Close", "x")
UI.closeButton.Name = "CloseButton"

UI.tabsContainer = new("Frame", { Name = "TabsContainer", Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, LayoutOrder = 2 }, UI.content)
UI.tabScroll = new("ScrollingFrame", {
	Name = "ScrollingFrame",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	ScrollingDirection = Enum.ScrollingDirection.X,
	ScrollBarThickness = 0,
	AutomaticCanvasSize = Enum.AutomaticSize.X,
}, UI.tabsContainer)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder }, UI.tabScroll)
padding(UI.tabScroll, 0, 24, 48, 24)

new("Frame", {
	Name = "BottomBorder",
	Size = UDim2.new(1, 0, 0, 1),
	Position = UDim2.new(0, 0, 1, 0),
	AnchorPoint = Vector2.new(0, 1),
	BackgroundColor3 = Color3.new(0.815, 0.85, 0.984),
	BackgroundTransparency = 0.88,
	BorderSizePixel = 0,
}, UI.tabsContainer)
UI.animatedBorder = new("Frame", {
	Name = "AnimatedBorder",
	Size = UDim2.new(0, 0, 0, 2),
	Position = UDim2.new(0, 0, 1, 0),
	AnchorPoint = Vector2.new(0, 1),
	BackgroundColor3 = C.text,
	BorderSizePixel = 0,
}, UI.tabsContainer)

UI.pageContainer = new("Frame", {
	Name = "PageContainer",
	Size = UDim2.new(1, 0, 1, -112),
	BackgroundTransparency = 1,
	LayoutOrder = 3,
}, UI.content)

UI.executorPage = new("ScrollingFrame", {
	Name = "ExecutorPage",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(150, 150, 165),
	ScrollBarImageTransparency = 0.45,
	ElasticBehavior = Enum.ElasticBehavior.Never,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	Visible = true,
}, UI.pageContainer)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 16) }, UI.executorPage)
padding(UI.executorPage, 16, 24, 24, 24)

function sectionHeader(text, parent, order)
	local header = new("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = order }, parent)
	new("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundTransparency = 1,
		RichText = true,
		Text = text .. " <font color='rgb(213, 215, 221)'><font family='" .. ICON_PATH .. "'>chevron-large-right</font></font>",
		TextColor3 = C.text,
		TextSize = 18,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, header)
	return header
end
sectionHeader("Executor", UI.executorPage, 0)

UI.scriptTabsContainer = new("Frame", { Name = "ScriptTabsContainer", Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 1 }, UI.executorPage)
UI.scriptTabScroll = new("ScrollingFrame", {
	Size = UDim2.new(1, -148, 1, 0),
	BackgroundTransparency = 1,
	ScrollingDirection = Enum.ScrollingDirection.X,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = Color3.fromRGB(150, 150, 165),
	ScrollBarImageTransparency = 0.45,
	ElasticBehavior = Enum.ElasticBehavior.Never,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
}, UI.scriptTabsContainer)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, UI.scriptTabScroll)

local function squareIconButton(icon, size, x, parent)
	local b = new("TextButton", {
		Size = UDim2.new(0, 32, 0, 32),
		Position = x,
		BackgroundTransparency = 0.6,
		BackgroundColor3 = C.card,
		Text = icon,
		TextColor3 = C.text,
		TextSize = size,
		FontFace = Font.new(ICON_PATH),
	}, parent)
	corner(b, 6)
	return b
end
UI.delTabBtn = squareIconButton("trash-can", 18, UDim2.new(1, -68, 0, 0), UI.scriptTabsContainer)
UI.addTabBtn = squareIconButton("plus-small", 22, UDim2.new(1, -32, 0, 0), UI.scriptTabsContainer)
UI.moveLeftBtn = squareIconButton("chevron-small-left", 20, UDim2.new(1, -140, 0, 0), UI.scriptTabsContainer)
UI.moveRightBtn = squareIconButton("chevron-small-right", 20, UDim2.new(1, -104, 0, 0), UI.scriptTabsContainer)
UI.scriptTabScroll.Size = UDim2.new(1, -220, 1, 0)
UI.scriptTabScroll.ScrollBarThickness = 0
UI.tabScrollLeftBtn = squareIconButton("double-chevron-large-left", 16, UDim2.new(1, -212, 0, 0), UI.scriptTabsContainer)
UI.tabScrollRightBtn = squareIconButton("double-chevron-large-right", 16, UDim2.new(1, -176, 0, 0), UI.scriptTabsContainer)

local function smallBtn(text, w, parent, h)
	local b = new("TextButton", {
		Size = UDim2.new(0, w, 0, h or 30),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.3,
		AutoButtonColor = false,
		Text = text,
		TextColor3 = C.text,
		TextSize = 14,
		FontFace = sans(),
	}, parent)
	corner(b, 6)
	b.MouseEnter:Connect(function()
		b.BackgroundTransparency = 0.05
	end)
	b.MouseLeave:Connect(function()
		b.BackgroundTransparency = 0.3
	end)
	return b
end
function inputBox(placeholder, parent)
	local b = new("TextBox", {
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.3,
		Text = "",
		PlaceholderText = placeholder,
		PlaceholderColor3 = C.sub,
		TextColor3 = C.text,
		TextSize = 14,
		FontFace = sans(Enum.FontWeight.Regular),
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
	}, parent)
	corner(b, 6)
	padding(b, 0, 8, 0, 8)
	return b
end

UI.safety = {
	armed = {},
	window = 12,
	rules = {
		{ ".roblosecurity", "reads your Roblox login cookie" },
		{ "authentication-ticket", "asks Roblox for a login ticket" },
		{ "api/webhooks", "sends data to a Discord webhook" },
		{ "ipify", "looks up your IP address" },
		{ "ip-api.com", "looks up your IP address" },
		{ "ipinfo.io", "looks up your IP address" },
		{ "checkip.amazonaws", "looks up your IP address" },
	},
}

function UI.safety.scan(src)
	local lower = tostring(src):lower()
	local found, seen = {}, {}
	for _, rule in ipairs(UI.safety.rules) do
		if not seen[rule[2]] and lower:find(rule[1], 1, true) then
			seen[rule[2]] = true
			found[#found + 1] = rule[2]
		end
	end
	return found
end

function UI.safety.check(src, label)
	if settings.safetyCheck == false then
		return true
	end
	local found = UI.safety.scan(src)
	if #found == 0 then
		return true
	end
	local key = #src .. ":" .. src:sub(1, 48) .. src:sub(-48)
	local now = os.clock()
	local armedAt = UI.safety.armed[key]
	if armedAt and now - armedAt < UI.safety.window then
		UI.safety.armed[key] = nil
		return true
	end
	UI.safety.armed[key] = now
	local name = tostring(label or "script")
	if #name > 22 then
		name = name:sub(1, 22) .. "..."
	end
	notify("'" .. name .. "' " .. table.concat(found, " and ") .. ". Run it again within " .. UI.safety.window .. " seconds if you trust it.", "warn", "shield-lock")
	return false
end

UI.hints = {
	rules = {
		{ "attempt to index nil with '([^']+)'", "Something this script needs is empty, so it could not read '%1'. The game may not have loaded it yet. Wait a moment or respawn, then try again." },
		{ "attempt to index nil", "Something this script needs is empty. The game may not have loaded it yet. Wait a moment or respawn, then try again." },
		{ "attempt to call a nil value %(global '([^']+)'%)", "This script uses '%1', which does not exist. Your executor may not support it." },
		{ "attempt to call a nil value %(method '([^']+)'%)", "A function called '%1' is missing. The script may be outdated." },
		{ "attempt to call a nil value", "The script tried to run something that does not exist. It may be outdated or need a function your executor lacks." },
		{ "([%w_%.]+) is not a valid member of", "'%1' is not in this game. The script was probably made for a different game." },
		{ "httpservice is not enabled", "This game has HTTP requests turned off, so the script cannot download anything." },
		{ "http %d%d%d", "The script could not download something. The link may be dead, so check your connection or try another script." },
		{ "httpget", "The script could not download something. The link may be dead, so check your connection or try another script." },
		{ "unexpected symbol", "The code looks incomplete or is not Lua. If you copied a web page, use the raw script link instead." },
		{ "expected .- near", "The code looks incomplete or is not Lua. If you copied a web page, use the raw script link instead." },
		{ "stack overflow", "The script kept calling itself and crashed." },
		{ "attempt to perform arithmetic", "The script used an empty value or text in math. It is probably outdated or made for another game." },
		{ "attempt to compare", "The script compared two values that do not match. It is probably outdated or made for another game." },
		{ "lacking capability", "Roblox blocked this action because of a permission limit. Try a different script or executor." },
		{ "cannot be accessed by the current thread", "Roblox blocked this action because of a permission limit. Try a different script or executor." },
		{ "current thread cannot", "Roblox blocked this action because of a permission limit. Try a different script or executor." },
	},
}

function UI.hints.explain(err)
	if settings.errorHints == false then
		return nil
	end
	local lower = tostring(err):lower()
	for _, rule in ipairs(UI.hints.rules) do
		local ok, a, b, capture = pcall(string.find, lower, rule[1])
		if ok and a then
			local shown = capture
			if capture then
				local from = lower:find(capture, 1, true)
				if from then
					shown = tostring(err):sub(from, from + #capture - 1)
				end
			end
			local text = rule[2]:gsub("%%1", function()
				return shown or "it"
			end)
			return text
		end
	end
	return nil
end

function UI.hints.message(prefix, err)
	local hint = UI.hints.explain(err)
	if hint then
		return hint .. " (" .. tostring(err):gsub("^[^:]*:%d+:%s*", "") .. ")"
	end
	return prefix .. tostring(err)
end

UI.support = {
	cache = {},
	names = {
		"checkcaller",
		"clonefunction",
		"getfunctionhash",
		"hookfunction",
		"hookmetamethod",
		"iscclosure",
		"isexecutorclosure",
		"islclosure",
		"loadstring",
		"newcclosure",
		"restorefunction",
		"debug.getconstant",
		"debug.getconstants",
		"debug.getproto",
		"debug.getprotos",
		"debug.getstack",
		"debug.getupvalue",
		"debug.getupvalues",
		"debug.setconstant",
		"debug.setstack",
		"debug.setupvalue",
		"cleardrawcache",
		"getrenderproperty",
		"isrenderobj",
		"setrenderproperty",
		"Drawing.new",
		"base64decode",
		"base64encode",
		"lz4compress",
		"lz4decompress",
		"getgc",
		"getreg",
		"getrenv",
		"filtergc",
		"appendfile",
		"delfile",
		"delfolder",
		"getcustomasset",
		"isfile",
		"isfolder",
		"listfiles",
		"loadfile",
		"makefolder",
		"readfile",
		"writefile",
		"cloneref",
		"compareinstances",
		"fireclickdetector",
		"fireproximityprompt",
		"firetouchinterest",
		"getcallbackvalue",
		"gethui",
		"getinstances",
		"getnilinstances",
		"getnamecallmethod",
		"getrawmetatable",
		"isreadonly",
		"setrawmetatable",
		"setreadonly",
		"identifyexecutor",
		"request",
		"gethiddenproperty",
		"getthreadidentity",
		"isscriptable",
		"sethiddenproperty",
		"setscriptable",
		"setthreadidentity",
		"getcallingscript",
		"getloadedmodules",
		"getrunningscripts",
		"getscriptbytecode",
		"getscriptclosure",
		"getscriptfromthread",
		"getscripthash",
		"getscripts",
		"getsenv",
		"firesignal",
		"getconnections",
		"replicatesignal",
		"WebSocket.connect",
		"cache.invalidate",
		"cache.iscached",
		"cache.replace",
		"crypt.base64encode",
		"crypt.base64decode",
		"crypt.encrypt",
		"crypt.decrypt",
		"crypt.generatebytes",
		"crypt.generatekey",
		"crypt.hash",
		"setclipboard",
		"setfpscap",
		"queue_on_teleport",
		"mouse1click",
		"mouse1press",
		"mouse1release",
		"mousemoverel",
		"mousemoveabs",
		"mousescroll",
		"keypress",
		"keyrelease",
		"isrbxactive",
	},
}

function UI.support.has(name)
	local cache = UI.support.cache
	if cache[name] ~= nil then
		return cache[name]
	end
	local found = false
	local ok, node = pcall(function()
		return (getgenv and getgenv()) or _G
	end)
	if ok and node then
		local current = node
		for part in name:gmatch("[^%.]+") do
			local good, nextNode = pcall(function()
				return current[part]
			end)
			if not good or nextNode == nil then
				current = nil
				break
			end
			current = nextNode
		end
		found = current ~= nil
	end
	if not found and loadstring then
		local fn = loadstring("return " .. name)
		if fn then
			local good, value = pcall(fn)
			found = good and value ~= nil
		end
	end
	cache[name] = found
	return found
end

function UI.support.missing(src)
	local tokens = {}
	for token in tostring(src):gmatch("[%a_][%w_%.]*") do
		tokens[(token:gsub("%.+$", ""))] = true
	end
	local out = {}
	for _, name in ipairs(UI.support.names) do
		if tokens[name] and not UI.support.has(name) then
			out[#out + 1] = name
		end
	end
	return out
end

function UI.support.report(src)
	if settings.funcCheck == false then
		return
	end
	local ok, list = pcall(UI.support.missing, src)
	if not ok or #list == 0 then
		return
	end
	local shown = {}
	for i = 1, math.min(#list, 4) do
		shown[i] = list[i]
	end
	local more = #list > 4 and (" and " .. (#list - 4) .. " more") or ""
	notify("Your executor does not support " .. table.concat(shown, ", ") .. more .. ". This script may not work.", "warn")
end
UI.overlay = new("Frame", {
	Name = "Overlay",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 100,
}, UI.pageContainer)

UI.anim = { ready = false, closing = false, list = {}, driver = nil, rest = nil, visibilityToken = 0 }
function UI.anim.enabled()
	return UI.anim.ready and settings.smoothAnim == true
end
function UI.anim.drive(dt)
	local list = UI.anim.list
	if #list == 0 then
		return
	end
	dt = math.min(dt, 0.05)
	local steps = math.max(1, math.ceil(dt / 0.008))
	local h = dt / steps
	local i = 1
	while i <= #list do
		local s = list[i]
		local x, v, target, w, z = s.x, s.v, s.target, s.omega, s.zeta
		for _ = 1, steps do
			v = v + (w * w * (target - x) - 2 * z * w * v) * h
			x = x + v * h
		end
		if math.abs(target - x) < s.eps and math.abs(v) < s.eps * 10 then
			s.x, s.v, s.active = target, 0, false
			list[i] = list[#list]
			list[#list] = nil
			pcall(s.apply, target, 0)
			local done = s.done
			s.done = nil
			if done then
				pcall(done)
			end
		else
			s.x, s.v = x, v
			pcall(s.apply, x, v)
			i = i + 1
		end
	end
end
function UI.anim.spring(initial, apply, freq, damping, eps)
	local s = { x = initial, v = 0, target = initial, omega = freq or 36, zeta = damping or 0.9, eps = eps or 0.004, apply = apply, active = false, done = nil }
	local function leave()
		if s.active then
			s.active = false
			local list = UI.anim.list
			for i = 1, #list do
				if list[i] == s then
					list[i] = list[#list]
					list[#list] = nil
					break
				end
			end
		end
	end
	function s.cancel(value)
		leave()
		s.done = nil
		if value ~= nil then
			s.x = value
		end
		s.v, s.target = 0, s.x
	end
	function s.snap(value)
		s.cancel(value)
		pcall(s.apply, s.x, 0)
	end
	function s.to(target, done)
		if not UI.anim.enabled() then
			s.snap(target)
			if done then
				pcall(done)
			end
			return
		end
		s.target = target
		s.done = done
		if not s.active then
			s.active = true
			UI.anim.list[#UI.anim.list + 1] = s
		end
		if not UI.anim.driver and running then
			UI.anim.driver = track(runService.Heartbeat:Connect(UI.anim.drive))
		end
	end
	return s
end

ov = { layer = nil, input = nil, parts = nil, dying = nil, dyingSpring = nil }

local function zAll(root, z)
	root.ZIndex = z
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("GuiObject") then
			d.ZIndex = z + 1
		end
	end
end

function ov.close(instant)
	if ov.input then
		ov.input:Disconnect()
		ov.input = nil
	end
	if ov.dying then
		if ov.dyingSpring then
			ov.dyingSpring.cancel()
			ov.dyingSpring = nil
		end
		pcall(function()
			ov.dying:Destroy()
		end)
		ov.dying = nil
	end
	local layer = ov.layer
	local parts = ov.parts
	ov.layer = nil
	ov.parts = nil
	if layer and not instant and UI.anim.enabled() and parts and parts.spring then
		ov.dying = layer
		ov.dyingSpring = parts.spring
		parts.spring.to(parts.out, function()
			if ov.dying == layer then
				ov.dying, ov.dyingSpring = nil, nil
				pcall(function()
					layer:Destroy()
				end)
				if not ov.layer then
					UI.overlay.Visible = false
				end
			end
		end)
		return
	end
	if layer then
		layer:Destroy()
	end
	UI.overlay.Visible = false
end

function ov.modal(opts)
	ov.close(true)
	local fields = opts.fields or {}
	local width = opts.width or 420
	local descHeight = opts.descHeight or (opts.desc and 44 or 0)
	local height = 18 + 26 + descHeight + #fields * 46 + 26 + 10 + 36 + 18
	local layer = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 100 }, UI.overlay)
	local dim = new("TextButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 101,
	}, layer)
	local box = new("Frame", {
		Size = UDim2.fromOffset(width, height),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(0.1, 0.1, 0.12),
		BorderSizePixel = 0,
	}, layer)
	corner(box, 12)
	new("TextLabel", {
		Position = UDim2.new(0, 20, 0, 18),
		Size = UDim2.new(1, -40, 0, 26),
		BackgroundTransparency = 1,
		Text = opts.title or "",
		TextColor3 = C.text,
		TextSize = 18,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, box)
	if opts.desc then
		new("TextLabel", {
			Position = UDim2.new(0, 20, 0, 46),
			Size = UDim2.new(1, -40, 0, descHeight - 4),
			BackgroundTransparency = 1,
			Text = opts.desc,
			RichText = opts.descRich == true,
			TextColor3 = C.sub,
			TextSize = 13,
			FontFace = sans(Enum.FontWeight.Medium),
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		}, box)
	end
	local inputs = {}
	for i, f in ipairs(fields) do
		local tb = inputBox(f.placeholder or "", box)
		tb.Position = UDim2.new(0, 20, 0, 48 + descHeight + (i - 1) * 46)
		tb.Size = UDim2.new(1, -40, 0, 36)
		tb.Text = f.text or ""
		inputs[i] = tb
	end
	local status = new("TextLabel", {
		Position = UDim2.new(0, 20, 0, 48 + descHeight + #fields * 46),
		Size = UDim2.new(1, -40, 0, 22),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = C.sub,
		TextSize = 13,
		FontFace = sans(Enum.FontWeight.Medium),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, box)
	local okBtn = iconBtn(opts.okText or "Enter", { opts.okIcon or "check" }, 124, box, 36, true)
	okBtn.Position = UDim2.new(1, -144, 1, -54)
	okBtn.BackgroundTransparency = 0.1
	if opts.danger then
		okBtn.BackgroundColor3 = C.red
	else
		accentize(okBtn)
	end
	local cancelBtn = iconBtn(opts.cancelText or "Cancel", { "x" }, 110, box, 36, false)
	cancelBtn.Position = UDim2.new(1, -262, 1, -54)
	local extraBtn
	if opts.extraText then
		extraBtn = iconBtn(opts.extraText, { opts.extraIcon or "arrow-rotate-right" }, 112, box, 36, false)
		extraBtn.Position = UDim2.new(0, 18, 1, -54)
	end

	local busy = false
	local api = {}
	function api.status(text, color)
		status.Text = text or ""
		status.TextColor3 = color or C.sub
	end
	local progressBar = new("Frame", { Position = UDim2.new(0, 20, 0, 48 + descHeight + #fields * 46 + 22), Size = UDim2.new(1, -40, 0, 3), BackgroundColor3 = C.dim, BorderSizePixel = 0, Visible = false }, box)
	corner(progressBar, 2)
	local progressFill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, progressBar)
	corner(progressFill, 2)
	accentize(progressFill)
	function api.progress(frac)
		progressBar.Visible = frac ~= nil
		if frac then
			progressFill.Size = UDim2.new(math.clamp(frac, 0, 1), 0, 1, 0)
		end
	end
	function api.isOpen()
		return ov.layer == layer
	end
	function api.close()
		if ov.layer == layer then
			ov.close()
		end
	end
	function api.busy(b)
		busy = b
		okBtn.BackgroundTransparency = b and 0.6 or 0.1
	end
	if extraBtn then
		extraBtn.MouseButton1Click:Connect(function()
			if not busy and opts.onExtra then
				local ok, err = pcall(opts.onExtra, api)
				if not ok then
					api.status(tostring(err), C.red)
				end
			end
		end)
	end
	local function submit()
		if busy then
			return
		end
		local vals = {}
		for i, f in ipairs(fields) do
			vals[f.key or i] = inputs[i].Text
		end
		if not opts.onSubmit then
			ov.close()
			return
		end
		local ok, res = pcall(opts.onSubmit, vals, api)
		if not ok then
			api.status(tostring(res), C.red)
		elseif res == true then
			ov.close()
		end
	end
	okBtn.MouseButton1Click:Connect(submit)
	cancelBtn.MouseButton1Click:Connect(function()
		if opts.onCancel then
			pcall(opts.onCancel)
		end
		ov.close()
	end)
	for i, tb in ipairs(inputs) do
		tb.FocusLost:Connect(function(enter)
			if enter then
				if i < #inputs then
					inputs[i + 1]:CaptureFocus()
				else
					submit()
				end
			end
		end)
	end
	dim.MouseButton1Click:Connect(function() end)

	zAll(box, 102)
	ov.layer = layer
	ov.parts = nil
	UI.overlay.Visible = true
	if UI.anim.enabled() then
		local slide = UI.anim.spring(24, function(off)
			box.Position = UDim2.new(0.5, 0, 0.5, off)
		end, 34, 0.8, 0.3)
		ov.parts = { spring = slide, out = 14 }
		slide.snap(24)
		slide.to(0)
	end
	if inputs[1] then
		task.defer(function()
			if inputs[1].Parent then
				inputs[1]:CaptureFocus()
			end
		end)
	end
	return api
end

function ov.panel(width, height)
	ov.close(true)
	local scale = UI.scaleValue or 1
	pcall(function()
		local size = UI.overlay.AbsoluteSize / scale
		if type(size.X) == "number" and size.X > 100 and type(size.Y) == "number" and size.Y > 100 then
			width = math.min(width, size.X - 24)
			height = math.min(height, size.Y - 24)
		end
	end)
	local layer = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 100 }, UI.overlay)
	local dim = new("TextButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 101,
	}, layer)
	local box = new("Frame", {
		Size = UDim2.fromOffset(width, height),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(0.1, 0.1, 0.12),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, layer)
	corner(box, 12)
	local api = { box = box, layer = layer, width = width, height = height }
	function api.isOpen()
		return ov.layer == layer
	end
	function api.close()
		if ov.layer == layer then
			ov.close()
		end
	end
	function api.show()
		zAll(box, 102)
		ov.layer = layer
		ov.parts = nil
		UI.overlay.Visible = true
		if UI.anim.enabled() then
			local slide = UI.anim.spring(24, function(off)
				box.Position = UDim2.new(0.5, 0, 0.5, off)
			end, 34, 0.8, 0.3)
			ov.parts = { spring = slide, out = 14 }
			slide.snap(24)
			slide.to(0)
		end
	end
	dim.MouseButton1Click:Connect(api.close)
	return api
end

function ov.dropdown(anchor, options, current, onPick, opts)
	opts = opts or {}
	ov.close(true)
	if #options == 0 then
		return
	end
	local rowH = 34
	local searchable = opts.search ~= false and #options > 8
	local searchH = searchable and 44 or 0
	local scale = UI.scaleValue or 1
	local ovSize = UI.overlay.AbsoluteSize / scale
	local listH = math.min(#options * (rowH + 2) + 10, opts.maxHeight or 264)
	local totalH = math.min(listH + searchH, math.max(80, ovSize.Y - 16))
	listH = totalH - searchH
	local width = math.max(anchor.AbsoluteSize.X / scale, opts.minWidth or 190)
	local origin = UI.overlay.AbsolutePosition
	local ax = (anchor.AbsolutePosition.X - origin.X) / scale
	local ay = (anchor.AbsolutePosition.Y - origin.Y) / scale
	local x = math.clamp(ax, 8, math.max(8, ovSize.X - width - 8))
	local y = ay + anchor.AbsoluteSize.Y / scale + 4
	if y + totalH > ovSize.Y - 8 then
		y = ay - totalH - 4
	end
	y = math.clamp(y, 8, math.max(8, ovSize.Y - totalH - 8))

	local layer = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 100 }, UI.overlay)
	local dim = new("TextButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 101,
	}, layer)
	dim.MouseButton1Click:Connect(ov.close)
	local pop = new("Frame", {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(width, totalH),
		BackgroundColor3 = Color3.new(0.1, 0.1, 0.12),
		BorderSizePixel = 0,
	}, layer)
	corner(pop, 10)
	local search
	if searchable then
		search = inputBox("Search...", pop)
		search.Position = UDim2.new(0, 8, 0, 8)
		search.Size = UDim2.new(1, -16, 0, 30)
	end
	local list = new("ScrollingFrame", {
		Position = UDim2.new(0, 0, 0, searchH),
		Size = UDim2.new(1, 0, 0, listH),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, pop)
	padding(list, 5, 6, 5, 6)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, list)

	local function build(filter)
		for _, c in ipairs(list:GetChildren()) do
			if c:IsA("TextButton") then
				c:Destroy()
			end
		end
		local selIndex = 0
		local shown = 0
		for _, o in ipairs(options) do
			if filter == "" or tostring(o.label):lower():find(filter, 1, true) then
				shown += 1
				local sel = o.value == current
				if sel then
					selIndex = shown
				end
				local row = new("TextButton", {
					Size = UDim2.new(1, 0, 0, rowH),
					BackgroundColor3 = accent(),
					BackgroundTransparency = sel and 0.55 or 1,
					AutoButtonColor = false,
					Text = "",
					LayoutOrder = shown,
				}, list)
				corner(row, 7)
				local textX = 12
				if o.icon then
					local ic = newIcon(row, { o.icon }, sel, 16, sel and C.text or C.sub)
					ic.Position = UDim2.new(0, 10, 0.5, -10)
					textX = 36
				end
				new("TextLabel", {
					Position = UDim2.new(0, textX, 0, 0),
					Size = UDim2.new(1, -(textX + (o.desc and 90 or 34)), 1, 0),
					BackgroundTransparency = 1,
					Text = tostring(o.label),
					TextColor3 = C.text,
					TextSize = 14,
					FontFace = sans(sel and Enum.FontWeight.Bold or Enum.FontWeight.Medium),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, row)
				if o.desc then
					new("TextLabel", {
						Position = UDim2.new(1, -92, 0, 0),
						Size = UDim2.new(0, 56, 1, 0),
						BackgroundTransparency = 1,
						Text = tostring(o.desc),
						TextColor3 = C.sub,
						TextSize = 12,
						FontFace = sans(Enum.FontWeight.Medium),
						TextXAlignment = Enum.TextXAlignment.Right,
					}, row)
				end
				if sel then
					local ck = newIcon(row, { "check" }, true, 16, C.text)
					ck.Position = UDim2.new(1, -28, 0.5, -10)
				end
				row.MouseEnter:Connect(function()
					if not sel then
						row.BackgroundTransparency = 0.8
					end
				end)
				row.MouseLeave:Connect(function()
					if not sel then
						row.BackgroundTransparency = 1
					end
				end)
				row.MouseButton1Click:Connect(function()
					ov.close()
					onPick(o.value, o)
				end)
			end
		end
		zAll(list, 102)
		task.defer(function()
			if list.Parent and filter == "" and selIndex > 2 then
				list.CanvasPosition = Vector2.new(0, (selIndex - 2) * (rowH + 2))
			end
		end)
	end
	build("")
	if search then
		search:GetPropertyChangedSignal("Text"):Connect(function()
			build(search.Text:lower())
		end)
	end
	zAll(pop, 102)
	ov.layer = layer
	ov.parts = nil
	UI.overlay.Visible = true
	if UI.anim.enabled() then
		pop.ClipsDescendants = true
		local grow = UI.anim.spring(0, function(h)
			pop.Size = UDim2.fromOffset(width, math.max(0, h))
		end, 40, 1, 0.3)
		ov.parts = { spring = grow, out = 0 }
		grow.snap(0)
		grow.to(totalH)
	end
end

UI.findBar = new("Frame", { Name = "FindBar", Size = UDim2.new(1, 0, 0, 68), BackgroundTransparency = 1, LayoutOrder = 2, Visible = false }, UI.executorPage)
UI.findBox = inputBox("Find...", UI.findBar)
UI.findBox.Size = UDim2.new(1, -274, 0, 30)
UI.replaceBox = inputBox("Replace with...", UI.findBar)
UI.replaceBox.Size = UDim2.new(1, -274, 0, 30)
UI.replaceBox.Position = UDim2.new(0, 0, 0, 38)

UI.findRight = new("Frame", { Size = UDim2.new(0, 266, 0, 30), Position = UDim2.new(1, -266, 0, 0), BackgroundTransparency = 1 }, UI.findBar)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, UI.findRight)
UI.countLabel = new("TextLabel", { Size = UDim2.new(0, 64, 0, 30), BackgroundTransparency = 1, Text = "", TextColor3 = C.sub, TextSize = 14, FontFace = sans(), LayoutOrder = 1 }, UI.findRight)
UI.caseBtn = smallBtn("Aa", 36, UI.findRight)
UI.caseBtn.LayoutOrder = 2
UI.prevBtn = iconBtn("", { "chevron-small-up" }, 34, UI.findRight, 30, false)
UI.prevBtn.LayoutOrder = 3
UI.nextBtn = iconBtn("", { "chevron-small-down" }, 34, UI.findRight, 30, false)
UI.nextBtn.LayoutOrder = 4
UI.findCloseBtn = iconBtn("", { "x" }, 34, UI.findRight, 30, false)
UI.findCloseBtn.LayoutOrder = 5

UI.replaceRight = new("Frame", { Size = UDim2.new(0, 266, 0, 30), Position = UDim2.new(1, -266, 0, 38), BackgroundTransparency = 1 }, UI.findBar)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, UI.replaceRight)
UI.replaceBtn = iconBtn("Replace", { "two-arrows-left-right" }, 100, UI.replaceRight, 30, false)
UI.replaceBtn.LayoutOrder = 1
UI.replaceAllBtn = iconBtn("Replace All", { "two-arrows-loop-clockwise" }, 124, UI.replaceRight, 30, true)
UI.replaceAllBtn.LayoutOrder = 2

local EDITOR_H = 260
PAD_L, PAD_T = 8, 8

UI.editorHolder = new("Frame", {
	Name = "EditorHolder",
	Size = UDim2.new(1, 0, 0, settings.editorHeight),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.6,
	ClipsDescendants = true,
	LayoutOrder = 3,
}, UI.executorPage)
corner(UI.editorHolder, 8)

UI.gutter = new("Frame", {
	Name = "Gutter",
	Size = UDim2.new(0, 40, 1, 0),
	BackgroundColor3 = Color3.new(0.05, 0.05, 0.065),
	BackgroundTransparency = 0.5,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, UI.editorHolder)
UI.lineNumbers = new("TextLabel", {
	Name = "LineNumbers",
	BackgroundTransparency = 1,
	Text = "1",
	TextColor3 = Color3.new(0.4, 0.4, 0.45),
	TextSize = settings.fontSize,
	FontFace = MONO,
	TextXAlignment = Enum.TextXAlignment.Right,
	TextYAlignment = Enum.TextYAlignment.Top,
	Size = UDim2.new(1, -10, 0, 20),
	Position = UDim2.new(0, 0, 0, PAD_T),
}, UI.gutter)

UI.editorScroll = new("ScrollingFrame", {
	Name = "EditorScroll",
	Position = UDim2.new(0, 40, 0, 0),
	Size = UDim2.new(1, -40, 1, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 6,
	ScrollBarImageColor3 = Color3.new(0.5, 0.5, 0.55),
	ScrollingDirection = Enum.ScrollingDirection.XY,
	AutomaticCanvasSize = Enum.AutomaticSize.None,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ElasticBehavior = Enum.ElasticBehavior.Never,
	Active = true,
}, UI.editorHolder)

UI.curLine = new("Frame", {
	Name = "CurrentLine",
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0.95,
	BorderSizePixel = 0,
	ZIndex = 1,
}, UI.editorScroll)

matchPool = {}

UI.activeNum = new("TextLabel", {
	Name = "ActiveLineNumber",
	BackgroundTransparency = 1,
	Text = "1",
	TextColor3 = C.text,
	TextSize = settings.fontSize,
	FontFace = MONO,
	TextXAlignment = Enum.TextXAlignment.Right,
	TextYAlignment = Enum.TextYAlignment.Top,
	Size = UDim2.new(1, -10, 0, 20),
	Position = UDim2.new(0, 0, 0, PAD_T),
	ZIndex = 2,
}, UI.gutter)
UI.errGutter, UI.errLines, UI.brFrames = {}, {}, {}
for i = 1, 2 do
	UI.errGutter[i] = new("Frame", {
		Name = "ErrorGutterMark",
		BackgroundColor3 = C.red,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(3, 18),
		Visible = false,
		ZIndex = 3,
	}, UI.gutter)
	UI.errLines[i] = new("Frame", {
		Name = "ErrorUnderline",
		BackgroundColor3 = C.red,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(10, 2),
		Visible = false,
		ZIndex = 1,
	}, UI.editorScroll)
	UI.brFrames[i] = new("Frame", {
		Name = "BracketMark",
		BackgroundColor3 = accent(),
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(8, 18),
		Visible = false,
		ZIndex = 1,
	}, UI.editorScroll)
	corner(UI.brFrames[i], 3)
end
UI.caret = new("Frame", {
	Name = "TextCaret",
	BackgroundColor3 = C.text,
	BorderSizePixel = 0,
	Size = UDim2.fromOffset(2, 18),
	Visible = false,
	ZIndex = 4,
}, UI.editorScroll)

UI.highlighter = new("TextLabel", {
	Name = "Highlighter",
	Position = UDim2.new(0, PAD_L, 0, PAD_T),
	BackgroundTransparency = 1,
	Text = "",
	RichText = true,
	TextColor3 = Color3.new(0.9, 0.9, 0.9),
	TextSize = settings.fontSize,
	FontFace = MONO,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	TextWrapped = false,
	ZIndex = 2,
}, UI.editorScroll)

UI.editorBox = new("TextBox", {
	Name = "EditorBox",
	Position = UDim2.new(0, PAD_L, 0, PAD_T),
	BackgroundTransparency = 1,
	TextTransparency = 1,
	PlaceholderText = "",
	Text = "",
	TextColor3 = Color3.new(0.9, 0.9, 0.9),
	TextSize = settings.fontSize,
	FontFace = MONO,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ClearTextOnFocus = false,
	TextWrapped = false,
	MultiLine = true,
	ZIndex = 3,
}, UI.editorScroll)

UI.hint = {}
UI.hint.label = new("TextLabel", {
	Name = "EmptyHint",
	Position = UDim2.new(0, PAD_L, 0, PAD_T),
	AutomaticSize = Enum.AutomaticSize.XY,
	Size = UDim2.new(0, 0, 0, 0),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = Color3.new(0.4, 0.4, 0.45),
	TextSize = settings.fontSize,
	FontFace = MONO,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	TextWrapped = false,
	Visible = false,
	Active = false,
	ZIndex = 2,
}, UI.editorScroll)

function UI.hint.lines()
	if UI.editorBox.TextEditable == false then
		return { "-- Loading your scripts..." }
	end
	return {
		"-- Write or paste your script here.",
		"-- Press " .. tostring(settings.execKey) .. " or click Execute to run it.",
		"-- Ctrl+F finds text, Ctrl+S saves, Ctrl+/ comments a line.",
		"-- Load one from Script Hub, or use Snippets and Recent below.",
	}
end

function UI.hint.update()
	local label = UI.hint.label
	local empty = UI.editorBox.Text == ""
	label.Visible = empty
	if empty then
		label.Text = table.concat(UI.hint.lines(), "\n")
		label.TextSize = settings.fontSize
	end
end

UI.editorBox:GetPropertyChangedSignal("Text"):Connect(UI.hint.update)

UI.statusBar = new("Frame", { Name = "StatusBar", Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 4 }, UI.executorPage)
local function statusLabel(align, x, w)
	return new("TextLabel", {
		Size = UDim2.new(w, 0, 1, 0),
		Position = UDim2.new(x, 0, 0, 0),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = C.sub,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Medium),
		TextXAlignment = align,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, UI.statusBar)
end
UI.statusLeft = statusLabel(Enum.TextXAlignment.Left, 0, 0.3)
UI.statusMid = statusLabel(Enum.TextXAlignment.Center, 0.3, 0.4)
UI.statusRight = statusLabel(Enum.TextXAlignment.Right, 0.7, 0.3)

UI.executorActions = new("Frame", { Name = "ExecutorActions", Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = 5 }, UI.executorPage)
UI.actions2 = new("Frame", { Name = "ExecutorActions2", Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = 6 }, UI.executorPage)

local function createNativeButton(name, icon, text, isPrimary, parent, width, filled)
	local btn = new("ImageButton", {
		Name = name,
		Size = UDim2.new(0, width or 130, 1, 0),
		BackgroundColor3 = isPrimary and accent() or C.dim,
		AutoButtonColor = false,
		BackgroundTransparency = isPrimary and 0.6 or 0.35,
	}, parent)
	corner(btn, 8)
	local holder = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, btn)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, holder)
	local ic
	if icon then
		ic = newIcon(holder, icon, filled, 18, Color3.fromRGB(247, 247, 247))
		ic.LayoutOrder = 1
	end
	new("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = Color3.fromRGB(247, 247, 247),
		TextSize = 14,
		FontFace = sans(),
		LayoutOrder = 2,
	}, holder)
	if isPrimary then
		accentize(btn)
	end
	btn.MouseEnter:Connect(function()
		tweenService:Create(btn, TweenInfo.new(0.2), { BackgroundColor3 = isPrimary and lighten(accent()) or Color3.fromRGB(40, 40, 40) }):Play()
	end)
	btn.MouseLeave:Connect(function()
		tweenService:Create(btn, TweenInfo.new(0.2), { BackgroundColor3 = isPrimary and accent() or C.dim }):Play()
	end)
	return btn, ic
end

UI.executeBtn = createNativeButton("ExecuteBtn", { "play-small" }, "Execute", true, UI.executorActions, 100, true)
UI.runSelBtn = createNativeButton("RunSelBtn", { "circle-play" }, "Run Selection", false, UI.executorActions, 100, true)
UI.copyBtn = createNativeButton("CopyBtn", { "two-stacked-squares" }, "Copy", false, UI.executorActions, 100, false)
UI.pasteBtn = createNativeButton("PasteBtn", { "clipboard-pencil" }, "Paste", false, UI.executorActions, 100, false)
UI.clearBtn = createNativeButton("ClearBtn", { "trash-can" }, "Clear", false, UI.executorActions, 100, false)
UI.formatBtn = createNativeButton("FormatBtn", { "four-bars-horizontal-left-aligned" }, "Format", false, UI.executorActions, 100, false)
UI.saveBtn = createNativeButton("SaveBtn", { "floppy-disk" }, "Save", false, UI.actions2, 100, false)
UI.dupBtn = createNativeButton("DupBtn", { "stacked-squares-plus" }, "Duplicate", false, UI.actions2, 100, false)
UI.undoBtn = createNativeButton("UndoBtn", { "arrow-spin-counter-clockwise" }, "Undo", false, UI.actions2, 100, false)
UI.redoBtn = createNativeButton("RedoBtn", { "arrow-spin-clockwise" }, "Redo", false, UI.actions2, 100, false)
UI.findBtn = createNativeButton("FindBtn", { "magnifying-glass" }, "Find", false, UI.actions2, 100, false)
UI.pinBtn = createNativeButton("PinBtn", { "pin" }, "Pin Quick", false, UI.actions2, 100, false)

UI.actionGrid = { gap = 8, weights = { 1, 1.3, 1, 1, 1, 1 } }
function UI.actionGrid.layout(row, list)
	local width = row.AbsoluteSize.X
	if width <= 0 then
		return
	end
	local total = 0
	for _, w in ipairs(UI.actionGrid.weights) do
		total += w
	end
	local usable = width - UI.actionGrid.gap * (#list - 1)
	local x = 0
	for i, b in ipairs(list) do
		local right = (i == #list) and width or math.floor(x + usable * UI.actionGrid.weights[i] / total + 0.5)
		b.Position = UDim2.fromOffset(x, 0)
		b.Size = UDim2.fromOffset(right - x, row.AbsoluteSize.Y)
		x = right + UI.actionGrid.gap
	end
end
for _, pair in ipairs({
	{ UI.executorActions, { UI.executeBtn, UI.runSelBtn, UI.copyBtn, UI.pasteBtn, UI.clearBtn, UI.formatBtn } },
	{ UI.actions2, { UI.saveBtn, UI.dupBtn, UI.undoBtn, UI.redoBtn, UI.findBtn, UI.pinBtn } },
}) do
	local row, list = pair[1], pair[2]
	for i, b in ipairs(list) do
		b.LayoutOrder = i
	end
	row:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		UI.actionGrid.layout(row, list)
	end)
	UI.actionGrid.layout(row, list)
end

UI.urlRow = new("Frame", { Name = "UrlRow", Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 7 }, UI.executorPage)
UI.urlBox = inputBox("Script URL (raw link, runs with loadstring)...", UI.urlRow)
UI.urlBox.Size = UDim2.new(1, -258, 1, 0)
UI.urlBox:FindFirstChildOfClass("UIPadding").PaddingLeft = UDim.new(0, 34)
UI.urlIcon = newIcon(UI.urlBox, { "chain-link" }, false, 16, C.sub)
UI.urlIcon.Position = UDim2.new(0, -26, 0.5, -10)
UI.urlRight = new("Frame", { Size = UDim2.new(0, 250, 1, 0), Position = UDim2.new(1, -250, 0, 0), BackgroundTransparency = 1 }, UI.urlRow)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, UI.urlRight)
UI.urlRunBtn = iconBtn("Run", { "play-small" }, 90, UI.urlRight, 34, true)
UI.urlRunBtn.LayoutOrder = 1
UI.urlLoadBtn = iconBtn("Open in Tab", { "arrow-down-to-line" }, 140, UI.urlRight, 34, false)
UI.urlLoadBtn.LayoutOrder = 2

sectionHeader("Quick Scripts", UI.executorPage, 8)
UI.quickScriptsScroll = new("ScrollingFrame", {
	Name = "QuickScriptsScroll",
	Size = UDim2.new(1, 0, 0, 112),
	BackgroundTransparency = 1,
	ScrollingDirection = Enum.ScrollingDirection.X,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(150, 150, 165),
	ScrollBarImageTransparency = 0.45,
	ElasticBehavior = Enum.ElasticBehavior.Never,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	LayoutOrder = 9,
}, UI.executorPage)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12) }, UI.quickScriptsScroll)

UI.quickDrag = { active = false, moved = false, startX = 0, startPos = 0 }
function UI.quickScrollBy(dx)
	local sc = UI.quickScriptsScroll
	sc.CanvasPosition = Vector2.new(math.max(0, sc.CanvasPosition.X + dx), 0)
end
function UI.quickDrag.over()
	local ok, inside = pcall(function()
		local mouse = userInputService:GetMouseLocation() - guiService:GetGuiInset()
		local sc = UI.quickScriptsScroll
		local pos, size = sc.AbsolutePosition, sc.AbsoluteSize
		local canvas = sc.AbsoluteCanvasSize
		if type(canvas.X) == "number" and canvas.X <= size.X + 1 then
			return false
		end
		return mouse.X >= pos.X and mouse.X <= pos.X + size.X and mouse.Y >= pos.Y and mouse.Y <= pos.Y + size.Y
	end)
	return ok and inside == true
end
function UI.quickDrag.overPage()
	local ok, inside = pcall(function()
		local mouse = userInputService:GetMouseLocation() - guiService:GetGuiInset()
		local function within(gui)
			local pos, size = gui.AbsolutePosition, gui.AbsoluteSize
			return mouse.X >= pos.X and mouse.X <= pos.X + size.X and mouse.Y >= pos.Y and mouse.Y <= pos.Y + size.Y
		end
		return within(UI.executorPage) and not within(UI.editorHolder)
	end)
	return ok and inside == true
end
function UI.quickDrag.begin(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		local drag = UI.quickDrag
		drag.active = true
		drag.moved = false
		drag.startX = input.Position.X
		drag.startPos = UI.quickScriptsScroll.CanvasPosition.X
	end
end
UI.quickScriptsScroll.InputBegan:Connect(UI.quickDrag.begin)
track(userInputService.InputChanged:Connect(function(input)
	local drag = UI.quickDrag
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		if UI.executorPage.Visible and UI.content.Visible and drag.over() then
			UI.quickScrollBy(-input.Position.Z * 90)
		elseif UI.executorPage.Visible and UI.content.Visible and drag.overPage() then
			local page = UI.executorPage
			local before = page.CanvasPosition.Y
			local step = -input.Position.Z * 70
			task.delay(0.03, function()
				if page.CanvasPosition.Y == before then
					page.CanvasPosition = Vector2.new(0, math.max(0, before + step))
				end
			end)
		end
	elseif drag.active and input.UserInputType == Enum.UserInputType.MouseMovement then
		local dx = input.Position.X - drag.startX
		if math.abs(dx) > 5 then
			drag.moved = true
		end
		if drag.moved then
			UI.quickScriptsScroll.CanvasPosition = Vector2.new(math.max(0, drag.startPos - dx / (UI.scaleValue or 1)), 0)
		end
	end
end))
track(userInputService.InputEnded:Connect(function(input)
	local drag = UI.quickDrag
	if input.UserInputType == Enum.UserInputType.MouseButton1 and drag.active then
		drag.active = false
		if drag.moved then
			task.delay(0.15, function()
				drag.moved = false
			end)
		end
	end
end))

local quickOrder = 0

local function createQuickScript(name, source, imgPaths, pinData)
	local imgPath = imgPaths and (QUICK_SCRIPTS_THUMBS .. "/" .. imgPaths) or nil
	quickOrder += 1
	local btn = new("ImageButton", {
		Name = pinData and "Pinned" or "Builtin",
		Size = UDim2.new(0, 160, 0, 100),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.6,
		AutoButtonColor = false,
		LayoutOrder = pinData and (1000 + quickOrder) or quickOrder,
	}, UI.quickScriptsScroll)
	corner(btn, 8)
	btn:SetAttribute("SearchTitle", name)
	local bgImage = new("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		ImageTransparency = 0.8,
		ZIndex = 1,
	}, btn)
	if imgPath and hasFS and getcustomasset then
		task.spawn(function()
			pcall(function()
				if isfile(imgPath) then
					bgImage.Image = getcustomasset(imgPath)
				end
			end)
		end)
	end
	corner(bgImage, 8)
	local ic = newIcon(btn, pinData and { "pin" } or { "play-small" }, pinData ~= nil, 18, Color3.new(0.835, 0.843, 0.866))
	ic.Position = UDim2.new(0, 10, 0, 8)
	ic.ZIndex = 2
	new("TextLabel", {
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.new(0, 8, 0, 0),
		BackgroundTransparency = 1,
		Text = name,
		TextColor3 = Color3.new(0.835, 0.843, 0.866),
		TextSize = 14,
		FontFace = sans(),
		TextWrapped = true,
		ZIndex = 2,
	}, btn)
	btn.InputBegan:Connect(UI.quickDrag.begin)
	btn.MouseButton1Click:Connect(function()
		if UI.quickDrag.moved then
			return
		end
		runSource(source, name)
	end)
	if pinData then
		btn.MouseButton2Click:Connect(function()
			removePin(pinData)
		end)
	end
end

removePin = function(entry)
	local list = settings.pinned
	for i, p in ipairs(list) do
		if p == entry then
			table.remove(list, i)
			break
		end
	end
	setSetting("pinned", list)
	rebuildQuick()
	notify("Removed pinned script '" .. tostring(entry.name) .. "'", "info")
end
rebuildQuick = function()
	for _, c in ipairs(UI.quickScriptsScroll:GetChildren()) do
		if c.Name == "Pinned" then
			c:Destroy()
		end
	end
	for _, p in ipairs(settings.pinned) do
		if type(p) == "table" and type(p.source) == "string" then
			createQuickScript(tostring(p.name or "Pinned"), p.source, nil, p)
		end
	end
end

createQuickScript("Infinite Yield", "loadstring(game:HttpGet('https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source'))()", "infy.png")
createQuickScript("Dex Explorer", "loadstring(game:HttpGet('https://github.com/Tesker-103/DexRecontinued/releases/latest/download/out.lua'))()", "drc.png")
createQuickScript("Freecam", "loadstring(game:HttpGet('https://gist.githubusercontent.com/fiangg20/94b8192bb1e3299dd71ecfcfa777cffa/raw/freecam.luau'))()", "frc.png")
createQuickScript("whatever hub", "loadstring(game:HttpGet('https://gist.githubusercontent.com/fiangg20/f2a909efffd5e7b0cba095bf1c6c214c/raw/whateverhub.luau'))()", "whatever.png")
rebuildQuick()


themes = {
	{
		name = "One Dark",
		colors = { comment = "#7C7C8A", string = "#A5E590", number = "#E5C07B", keyword = "#C678DD", const = "#D19A66", builtin = "#61AFEF", func = "#56B6C2", op = "#C8CCD4" },
	},
	{
		name = "Monokai",
		colors = { comment = "#75715E", string = "#E6DB74", number = "#AE81FF", keyword = "#F92672", const = "#AE81FF", builtin = "#66D9EF", func = "#A6E22E", op = "#F8F8F2" },
	},
	{
		name = "Dracula",
		colors = { comment = "#6272A4", string = "#F1FA8C", number = "#BD93F9", keyword = "#FF79C6", const = "#BD93F9", builtin = "#8BE9FD", func = "#50FA7B", op = "#F8F8F2" },
	},
	{
		name = "Solarized",
		colors = { comment = "#586E75", string = "#2AA198", number = "#D33682", keyword = "#859900", const = "#CB4B16", builtin = "#268BD2", func = "#B58900", op = "#93A1A1" },
	},
	{
		name = "Tokyo Night",
		colors = { comment = "#565F89", string = "#9ECE6A", number = "#FF9E64", keyword = "#BB9AF7", const = "#FF9E64", builtin = "#7AA2F7", func = "#7DCFFF", op = "#89DDFF" },
	},
}
HL = {}
for k, c in pairs(themes[1].colors) do
	HL[k] = c
end
local keywords, consts, builtins = {}, { ["true"] = true, ["false"] = true, ["nil"] = true }, {}
for w in ("and break continue do else elseif end for function goto if in local not or repeat return then until while"):gmatch("%S+") do
	keywords[w] = true
end
for w in ([[game workspace script math string table task coroutine Instance Color3 Vector3 Vector2 UDim2 UDim Enum CFrame Ray Rect
	TweenInfo Random Font BrickColor NumberRange NumberSequence ColorSequence print warn error require pcall xpcall loadstring
	tostring tonumber ipairs pairs next select type typeof unpack getgenv getrenv getfenv setfenv os debug bit32 utf8 wait spawn delay
	tick time assert rawget rawset setmetatable getmetatable shared _G _VERSION Drawing]]):gmatch("%S+") do
	builtins[w] = true
end

function highlight(src)
	local out, n = {}, 0
	local len = #src
	local i = 1
	local prevWord, lastSig = "", ""
	local function add(s)
		n += 1
		out[n] = s
	end
	local function tok(color, s)
		add('<font color="' .. color .. '">' .. esc(s) .. "</font>")
	end

	while i <= len do
		local c = src:sub(i, i)
		if c == "-" and src:sub(i + 1, i + 1) == "-" then
			local eq = src:match("^%-%-%[(=*)%[", i)
			local e
			if eq then
				local _, ce = src:find("]" .. eq .. "]", i + 4 + #eq, true)
				e = ce or len
			else
				local nl = src:find("\n", i, true)
				e = nl and (nl - 1) or len
			end
			tok(HL.comment, src:sub(i, e))
			i = e + 1
			lastSig = ""
		elseif c == '"' or c == "'" then
			local j = i + 1
			while j <= len do
				local d = src:sub(j, j)
				if d == "\\" then
					j += 2
				elseif d == c or d == "\n" then
					break
				else
					j += 1
				end
			end
			local e
			if src:sub(j, j) == c then
				e = j
			else
				e = math.min(j - 1, len)
			end
			tok(HL.string, src:sub(i, e))
			i = e + 1
			lastSig = c
		elseif c == "[" and src:match("^%[=*%[", i) then
			local eq = src:match("^%[(=*)%[", i)
			local _, ce = src:find("]" .. eq .. "]", i + 2 + #eq, true)
			local e = ce or len
			tok(HL.string, src:sub(i, e))
			i = e + 1
			lastSig = "]"
		elseif c:match("%d") or (c == "." and src:sub(i + 1, i + 1):match("%d")) then
			local s = src:match("^0[xX][%x_]+", i) or src:match("^0[bB][01_]+", i)
			if not s then
				s = src:match("^%d[%d_]*%.?[%d_]*", i) or src:match("^%.%d[%d_]*", i)
				if s:sub(-1) == "." and src:sub(i + #s, i + #s) == "." then
					s = s:sub(1, -2)
				end
				local ex = src:match("^[eE][%+%-]?%d+", i + #s)
				if ex then
					s = s .. ex
				end
			end
			tok(HL.number, s)
			i += #s
			lastSig = "0"
		elseif c:match("[%a_]") then
			local w = src:match("^[%a_][%w_]*", i)
			local j = i + #w
			local member = (lastSig == "." or lastSig == ":")
			local color
			if member then
				if src:match("^%s*%(", j) then
					color = HL.func
				end
			elseif keywords[w] then
				color = HL.keyword
			elseif consts[w] then
				color = HL.const
			elseif prevWord == "function" or src:match("^%s*%(", j) then
				color = builtins[w] and HL.builtin or HL.func
			elseif builtins[w] then
				color = HL.builtin
			end
			if color then
				tok(color, w)
			else
				add(w)
			end
			prevWord = w
			lastSig = w:sub(-1)
			i = j
		elseif c:match("%s") then
			local ws = src:match("^%s+", i)
			add(ws)
			i += #ws
		else
			local run = src:match("^[%+%*/%%%^#=~<>]+", i)
			if run then
				tok(HL.op, run)
				i += #run
				lastSig = run:sub(-1)
			elseif c == "-" then
				tok(HL.op, "-")
				i += 1
				lastSig = "-"
			else
				add(esc(c))
				lastSig = c
				i += 1
			end
		end
	end
	return table.concat(out)
end

function normalize(src)
	src = tostring(src or "")
	src = src:gsub("\r\n", "\n")
	src = src:gsub("\r", "\n")
	src = src:gsub("\226\128[\168\169]", "\n")
	src = src:gsub("\t", string.rep(" ", settings.tabSize))
	return src
end

function sanitize(name)
	name = tostring(name or "")
	name = name:gsub("[^%w%s%-%_%.%(%)]", "")
	name = name:match("^%s*(.-)%s*$")
	if name == "" then
		name = "Unnamed"
	end
	return name:sub(1, 40)
end

scriptData = {}
activeTabIndex = 1

function scriptPath(name)
	return FOLDER .. "/" .. name .. ".lua"
end

function uniqueName(base, ignoreIndex)
	local taken = {}
	for i, d in ipairs(scriptData) do
		if i ~= ignoreIndex then
			taken[d.name:lower()] = true
		end
	end
	local name, n = base, 1
	while taken[name:lower()] do
		n += 1
		name = base .. " " .. n
	end
	return name
end

scriptsLoaded = not hasFS
function welcomeSource()
		return "print('EchelonOS Injection Successful')\n-- Welcome to " .. UI.brand.name
	end
table.insert(scriptData, {
	name = "Script 1",
	source = hasFS and "" or welcomeSource(),
	dirty = not hasFS,
	placeholder = hasFS or nil,
})

function loadSavedScripts()
	local names, seen = {}, {}
	local entries, listed = fsList(FOLDER, true)
	table.sort(entries, function(a, b)
		return a.name:lower() < b.name:lower()
	end)
	for _, e in ipairs(entries) do
		local name = not e.isDir and e.name:match("^(.+)%.lua$")
		if name and not seen[name:lower()] then
			seen[name:lower()] = true
			names[#names + 1] = name
		end
	end
	for _, name in ipairs(settings.tabOrder) do
		if type(name) == "string" and not seen[name:lower()] then
			seen[name:lower()] = true
			names[#names + 1] = name
		end
	end
	local sources = {}
	fsParallel(#names, function(k)
		sources[k] = fsRead(scriptPath(names[k]))
	end)
	local loaded = {}
	for k, name in ipairs(names) do
		if sources[k] then
			loaded[#loaded + 1] = { name = name, source = normalize(sources[k]), dirty = false }
		end
	end
	return loaded, listed
end

function saveDirty(force)
	if not hasFS or not scriptsLoaded then
		return 0
	end
	local count = 0
	for _, d in ipairs(scriptData) do
		if d.dirty or force then
			local body = d.source
			if settings.trimOnSave then
				body = body:gsub("[ \t]+\n", "\n")
				body = body:gsub("[ \t]+$", "")
			end
			if pcall(writefile, scriptPath(d.name), body) then
				d.dirty = false
				count += 1
			end
		end
	end
	return count
end
task.spawn(function()
	while running do
		task.wait(math.max(1, settings.autoSaveInterval))
		if running and settings.autoSave then
			saveDirty()
		end
	end
end)

charW, lineH = settings.fontSize * 0.6, settings.fontSize * 1.2
canvasW, canvasH = 700, EDITOR_H
local gutterW = 40
lineCount, maxCols, shownLines = 1, 0, 0
lastText = ""
lastLn, lastCol = 1, 1
IND = { marks = {}, lintToken = 0, pairs = {}, unmatched = {}, guideFrames = {}, selFrames = {} }
findOpen = false
local HIGHLIGHT_LIMIT = 20000
local MAX_COLS_LAYOUT = 3000

function syncGutter()
	local y = PAD_T - UI.editorScroll.CanvasPosition.Y
	UI.lineNumbers.Position = UDim2.new(0, 0, 0, y)
	UI.activeNum.Position = UDim2.new(0, 0, 0, y + (lastLn - 1) * lineH)
	for i, g in ipairs(UI.errGutter) do
		local m = IND.marks[i]
		if m then
			g.Position = UDim2.new(0, 0, 0, y + (m.line - 1) * lineH)
		end
	end
end

function relayout()
	local showNums = settings.lineNumbers
	local digits = #tostring(lineCount)
	gutterW = showNums and math.max(36, math.ceil(digits * charW) + 20) or 0
	UI.gutter.Visible = showNums
	UI.gutter.Size = UDim2.new(0, gutterW, 1, 0)
	UI.editorScroll.Position = UDim2.new(0, gutterW, 0, 0)
	UI.editorScroll.Size = UDim2.new(1, -gutterW, 1, 0)

	local holderW = UI.editorHolder.AbsoluteSize.X / (UI.scaleValue or 1)
	if holderW < 100 then
		holderW = 796
	end
	local holderH = UI.editorHolder.AbsoluteSize.Y / (UI.scaleValue or 1)
	if holderH < 50 then
		holderH = settings.editorHeight
	end
	local thick = UI.editorScroll.ScrollBarThickness
	local viewW = holderW - gutterW - thick
	local viewH = holderH - thick

	local cols = math.min(maxCols, MAX_COLS_LAYOUT)
	canvasW = math.max(viewW, PAD_L * 2 + (cols + 3) * charW)
	canvasH = math.max(viewH, PAD_T * 2 + (lineCount + 1) * lineH)
	UI.editorScroll.CanvasSize = UDim2.fromOffset(canvasW, canvasH)

	local tw, th = canvasW - PAD_L, canvasH - PAD_T
	UI.highlighter.Size = UDim2.fromOffset(tw, th)
	UI.editorBox.Size = UDim2.fromOffset(tw, th)

	if lineCount ~= shownLines then
		shownLines = lineCount
		local t = table.create(lineCount)
		for k = 1, lineCount do
			t[k] = k
		end
		UI.lineNumbers.Text = table.concat(t, "\n")
	end
	UI.lineNumbers.Size = UDim2.new(1, -10, 0, lineCount * lineH + 4)
	syncGutter()
	if IND.update then
		IND.guideKey = nil
		IND.update()
	end
end

local function measureFont()
	local size = settings.fontSize
	local ok = pcall(function()
		local p = Instance.new("GetTextBoundsParams")
		p.Font = MONO
		p.Size = size
		p.Width = 100000
		p.Text = string.rep("M", 100)
		local w = textService:GetTextBoundsAsync(p)
		p.Text = "M"
		local h1 = textService:GetTextBoundsAsync(p)
		p.Text = "M\nM"
		local h2 = textService:GetTextBoundsAsync(p)
		charW = w.X / 100
		lineH = h2.Y - h1.Y
	end)
	if not ok or charW < 3 or lineH < 6 then
		charW, lineH = size * 0.6, size * 1.2
	end
end

function applyFont()
	UI.highlighter.TextSize = settings.fontSize
	UI.editorBox.TextSize = settings.fontSize
	UI.lineNumbers.TextSize = settings.fontSize
	UI.hint.update()
	task.spawn(function()
		measureFont()
		relayout()
	end)
end

function cursorLineCol()
	local text = UI.editorBox.Text
	local cur = UI.editorBox.CursorPosition
	if cur < 1 then
		return lastLn, lastCol
	end
	local ln, lastNl = 1, 0
	for pos in text:sub(1, cur - 1):gmatch("()\n") do
		ln += 1
		lastNl = pos
	end
	lastLn, lastCol = ln, cur - lastNl
	return lastLn, lastCol
end

function ensureVisible(x, y, w)
	local pos = UI.editorScroll.CanvasPosition
	local view = UI.editorScroll.AbsoluteSize / (UI.scaleValue or 1)
	local vw, vh = view.X - 10, view.Y - 10
	local nx, ny = pos.X, pos.Y
	w = w or charW
	if y < ny then
		ny = y - lineH
	elseif y + lineH * 2 > ny + vh then
		ny = y + lineH * 2 - vh
	end
	if x < nx then
		nx = x - charW * 4
	elseif x + w + charW * 2 > nx + vw then
		nx = x + w + charW * 2 - vw
	end
	nx, ny = math.max(0, nx), math.max(0, ny)
	if nx ~= pos.X or ny ~= pos.Y then
		UI.editorScroll.CanvasPosition = Vector2.new(nx, ny)
	end
end

function updateCursorUI()
	local ln, col = cursorLineCol()
	if settings.highlightLine then
		UI.curLine.Visible = true
		UI.curLine.Position = UDim2.fromOffset(0, PAD_T + (ln - 1) * lineH)
		UI.curLine.Size = UDim2.fromOffset(canvasW, lineH)
	else
		UI.curLine.Visible = false
	end
	if IND.update then
		IND.update(ln)
		IND.status(ln, col)
	end
	return ln, col
end

function refreshEditor()
	local text = lastText
	local n, maxc, len = 1, 0, #text
	local lineStart = 1
	while true do
		local nl = string.find(text, "\n", lineStart, true)
		local l = (nl or (len + 1)) - lineStart
		if l > maxc then
			maxc = l
		end
		if not nl then
			break
		end
		n += 1
		lineStart = nl + 1
	end
	lineCount, maxCols = n, maxc

	local useHL = settings.highlight and len <= HIGHLIGHT_LIMIT
	UI.highlighter.Visible = useHL
	UI.editorBox.TextTransparency = useHL and 1 or 0
	if useHL then
		if len == 0 then
			UI.highlighter.Text = ""
		else
			local ok, res = pcall(highlight, text)
			UI.highlighter.Text = ok and res or esc(text)
		end
	end
	UI.hint.update()
	relayout()
	updateCursorUI()
end

function currentData()
	return scriptData[activeTabIndex]
end
function histOf(d)
	if not d.hist then
		d.hist = { stack = { { text = d.source, cursor = 1 } }, idx = 1, t = 0 }
	end
	return d.hist
end
local function pushHistory(cursor)
	local d = currentData()
	if not d then
		return
	end
	local h = histOf(d)
	if h.stack[h.idx] and h.stack[h.idx].text == lastText then
		return
	end
	local entry = { text = lastText, cursor = cursor or UI.editorBox.CursorPosition }
	local now = os.clock()
	if h.idx == #h.stack and h.idx > 1 and (now - h.t) < 0.7 then
		h.stack[h.idx] = entry
	else
		for i = #h.stack, h.idx + 1, -1 do
			h.stack[i] = nil
		end
		table.insert(h.stack, entry)
		h.idx = #h.stack
		if #h.stack > 200 then
			table.remove(h.stack, 1)
			h.idx -= 1
		end
	end
	h.t = now
end

local function afterChange(pushHist, cursor)
	local d = currentData()
	if d then
		d.source = lastText
		d.dirty = true
	end
	if pushHist then
		pushHistory(cursor)
	end
	refreshEditor()
	if findOpen and runFind then
		runFind(true)
	end
end

function commitEdit(newText, cursor)
	lastText = newText
	UI.editorBox.Text = newText
	pcall(function()
		UI.editorBox.CursorPosition = math.clamp(cursor or (#newText + 1), 1, #newText + 1)
	end)
	afterChange(true, cursor)
end

local function applyEntry(e)
	lastText = e.text
	UI.editorBox.Text = e.text
	pcall(function()
		UI.editorBox.CursorPosition = math.clamp(e.cursor, 1, #e.text + 1)
	end)
	afterChange(false)
end
function undo()
	local d = currentData()
	if not d then
		return
	end
	local h = histOf(d)
	if h.idx > 1 then
		h.idx -= 1
		h.t = 0
		applyEntry(h.stack[h.idx])
	end
end
function redo()
	local d = currentData()
	if not d then
		return
	end
	local h = histOf(d)
	if h.idx < #h.stack then
		h.idx += 1
		h.t = 0
		applyEntry(h.stack[h.idx])
	end
end

local closers = { ["("] = ")", ["["] = "]", ["{"] = "}", ['"'] = '"', ["'"] = "'" }
local closerSet = { [")"] = true, ["]"] = true, ["}"] = true, ['"'] = true, ["'"] = true }
local dedentWords = { ["end"] = true, ["else"] = true, ["until"] = true }

local function lineStartOf(text, idx)
	local p = idx - 1
	while p >= 1 and text:sub(p, p) ~= "\n" do
		p -= 1
	end
	return p + 1
end

local function smartInsert(text, idx, ch)
	local nextCh = text:sub(idx + 1, idx + 1)
	local prevCh = idx > 1 and text:sub(idx - 1, idx - 1) or ""
	local tabSize = settings.tabSize

	if ch == "\n" then
		if not settings.autoIndent then
			return nil
		end
		local prevStart = lineStartOf(text, idx)
		local prevLine = text:sub(prevStart, idx - 1)
		local indent = prevLine:match("^ *")
		local code = prevLine:gsub("%-%-.*$", "")
		code = code:gsub("%s+$", "")
		local opens = code:match("%f[%w_]then$")
			or code:match("%f[%w_]do$")
			or code:match("%f[%w_]else$")
			or code:match("%f[%w_]repeat$")
			or code:match("[%({]$")
			or code:match("%f[%w_]function%s*[%w_%.:]*%s*%b()$")
		local extra = opens and string.rep(" ", tabSize) or ""
		if indent == "" and extra == "" then
			return nil
		end
		local before, after = text:sub(1, idx), text:sub(idx + 1)
		local pairClose = ({ ["("] = ")", ["{"] = "}" })[code:sub(-1)]
		if opens and pairClose and nextCh == pairClose then
			return before .. indent .. extra .. "\n" .. indent .. after, idx + #indent + #extra + 1
		end
		return before .. indent .. extra .. after, idx + #indent + #extra + 1
	end

	if settings.autoIndent and (ch:match("%a") or ch == "}" or ch == ")" or ch == "]") and (nextCh == "" or nextCh == "\n") then
		local ls = lineStartOf(text, idx)
		local le = text:find("\n", idx + 1, true) or (#text + 1)
		local line = text:sub(ls, le - 1)
		local trimmed = line:match("^%s*(.-)%s*$")
		if dedentWords[trimmed] or (not ch:match("%a") and trimmed == ch) then
			local indent = line:match("^ *")
			if #indent >= tabSize then
				return text:sub(1, ls - 1) .. line:sub(tabSize + 1) .. text:sub(le), idx + 1 - tabSize
			end
		end
	end

	if settings.autoClose then
		if closerSet[ch] and nextCh == ch then
			return text:sub(1, idx - 1) .. text:sub(idx + 1), idx + 1
		end
		local close = closers[ch]
		if close then
			local nextOk = nextCh == "" or nextCh:match("[%s%)%]}%,;]") ~= nil
			if (ch == '"' or ch == "'") and prevCh:match("[%w_]") then
				nextOk = false
			end
			if nextOk then
				return text:sub(1, idx) .. close .. text:sub(idx + 1), idx + 1
			end
		end
	end
	return nil
end

local function onTextChanged()
	local text = UI.editorBox.Text
	if text == lastText then
		return
	end
	local old = lastText
	local cursor = UI.editorBox.CursorPosition
	local newText, newCursor, modified = text, cursor, false

	if text:find("[\t\r\226]") then
		local fixed = normalize(text)
		if fixed ~= text then
			newText = fixed
			newCursor = cursor >= 1 and (#normalize(text:sub(1, cursor - 1)) + 1) or cursor
			modified = true
		end
	end
	if not modified and #text == #old + 1 and cursor > 1 then
		local idx = cursor - 1
		if text:sub(1, idx - 1) == old:sub(1, idx - 1) and text:sub(idx + 1) == old:sub(idx) then
			local t2, c2 = smartInsert(text, idx, text:sub(idx, idx))
			if t2 then
				newText, newCursor, modified = t2, c2, true
			end
		end
	end

	lastText = newText
	if modified then
		UI.editorBox.Text = newText
		pcall(function()
			UI.editorBox.CursorPosition = newCursor
		end)
	end
	afterChange(true, newCursor)
	if UI.editorBox:IsFocused() then
		local ln, col = updateCursorUI()
		ensureVisible(PAD_L + (col - 1) * charW, PAD_T + (ln - 1) * lineH)
	end
	if math.abs(#newText - #old) > 1 then
		task.defer(relayout)
	end
end
UI.editorBox:GetPropertyChangedSignal("Text"):Connect(onTextChanged)
UI.editorBox:GetPropertyChangedSignal("CursorPosition"):Connect(function()
	local ln, col = updateCursorUI()
	if UI.editorBox:IsFocused() then
		ensureVisible(PAD_L + (col - 1) * charW, PAD_T + (ln - 1) * lineH)
	end
end)
UI.editorScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(syncGutter)
UI.editorHolder:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout)

function toggleComment()
	local text = lastText
	local cur = UI.editorBox.CursorPosition
	if cur < 1 then
		return
	end
	local sel = UI.editorBox.SelectionStart
	local a, b = cur, cur
	if sel ~= -1 then
		a, b = math.min(cur, sel), math.max(cur, sel)
	end
	local ls = lineStartOf(text, a)
	local endPos = b
	if b > a and text:sub(b - 1, b - 1) == "\n" then
		endPos = b - 1
	end
	local le = text:find("\n", endPos, true) or (#text + 1)
	local block = text:sub(ls, le - 1)
	local lines = {}
	for line in (block .. "\n"):gmatch("(.-)\n") do
		lines[#lines + 1] = line
	end
	local allCommented = true
	for _, l in ipairs(lines) do
		if l:match("%S") and not l:match("^%s*%-%-") then
			allCommented = false
			break
		end
	end
	local out = {}
	for _, l in ipairs(lines) do
		if not l:match("%S") then
			out[#out + 1] = l
		elseif allCommented then
			out[#out + 1] = (l:gsub("^(%s*)%-%- ?", "%1"))
		else
			out[#out + 1] = (l:gsub("^(%s*)", "%1-- "))
		end
	end
	local newBlock = table.concat(out, "\n")
	local newText = text:sub(1, ls - 1) .. newBlock .. text:sub(le)
	local newCursor
	if #lines == 1 then
		newCursor = math.max(ls, cur + (#newBlock - #block))
	else
		newCursor = ls + #newBlock
	end
	commitEdit(newText, newCursor)
end

matches, matchIdx, caseSensitive = {}, 0, false

function hideMatchFrames(from)
	for i = from, #matchPool do
		matchPool[i].Visible = false
	end
end

end)()
local hlColor, refreshWorkspace, refreshMusicList, refreshNowPlaying, playTrack, rescanMusic, drawMatches, openFind, renderScriptTabs, loadTab, saveTabOrder, addTab, hubRequest, hubLoaded, lastQuery, fetchScripts, plSpectating, plFollowing, plFollowToken, plAllHighlight, hlColorOptions, copyText, plRefreshBtn, plEspBtn, plEspIcon, setHighlight, stopSpectate, stopFollow, setAllHighlights, updateActionStates, styleRows, updatePlayers
;(function()
local function buildLineStarts(text)
	local starts, p = { 1 }, 1
	while true do
		local nl = text:find("\n", p, true)
		if not nl then
			break
		end
		starts[#starts + 1] = nl + 1
		p = nl + 1
	end
	return starts
end
local function lineColOf(starts, index)
	local lo, hi = 1, #starts
	while lo < hi do
		local mid = math.floor((lo + hi + 1) / 2)
		if starts[mid] <= index then
			lo = mid
		else
			hi = mid - 1
		end
	end
	return lo, index - starts[lo]
end

IND.LIMIT = 60000
IND.openers = { ["("] = true, ["["] = true, ["{"] = true }
IND.closerOf = { [")"] = "(", ["]"] = "[", ["}"] = "{" }
IND.brackets = { ["("] = true, ["["] = true, ["{"] = true, [")"] = true, ["]"] = true, ["}"] = true }

function IND.getStarts()
	if IND.startsText ~= lastText then
		IND.starts = buildLineStarts(lastText)
		IND.startsText = lastText
	end
	return IND.starts
end

function IND.scanBrackets(src)
	local map, unmatched, stack, err = {}, {}, {}, nil
	local len, i = #src, 1
	local pat = "[%(%)%[%]{}\"'`%-]"
	while i <= len do
		local s = src:find(pat, i)
		if not s then
			break
		end
		local c = src:sub(s, s)
		if c == "-" then
			if src:sub(s + 1, s + 1) == "-" then
				local eq = src:match("^%-%-%[(=*)%[", s)
				if eq then
					local _, ce = src:find("]" .. eq .. "]", s + 4 + #eq, true)
					i = (ce or len) + 1
				else
					i = (src:find("\n", s, true) or len) + 1
				end
			else
				i = s + 1
			end
		elseif c == '"' or c == "'" or c == "`" then
			local strPat = c == "`" and "[\\`]" or ("[\\\n" .. c .. "]")
			local j = s + 1
			while true do
				local p = src:find(strPat, j)
				if not p then
					j = len + 1
					break
				end
				if src:sub(p, p) == "\\" then
					j = p + 2
				else
					j = p
					break
				end
			end
			i = j + 1
		elseif c == "[" and src:match("^%[=*%[", s) then
			local eq = src:match("^%[(=*)%[", s)
			local _, ce = src:find("]" .. eq .. "]", s + 2 + #eq, true)
			i = (ce or len) + 1
		elseif IND.openers[c] then
			stack[#stack + 1] = { c = c, pos = s }
			i = s + 1
		else
			local top = stack[#stack]
			if top and top.c == IND.closerOf[c] then
				stack[#stack] = nil
				map[top.pos] = s
				map[s] = top.pos
			else
				unmatched[s] = true
				if not err then
					err = { pos = s, msg = "Unexpected '" .. c .. "'" }
				end
			end
			i = s + 1
		end
	end
	for _, t in ipairs(stack) do
		unmatched[t.pos] = true
		if not err or t.pos < err.pos then
			err = { pos = t.pos, msg = "Unclosed '" .. t.c .. "'" }
		end
	end
	return map, unmatched, err
end

function IND.ensureBrackets()
	if IND.bracketText ~= lastText then
		IND.bracketText = lastText
		IND.pairs, IND.unmatched, IND.bErr = IND.scanBrackets(lastText)
	end
end

function IND.layoutBars(ln)
	local on = settings.highlightLine
	UI.activeNum.Visible = on and settings.lineNumbers
	if on then
		UI.activeNum.Text = tostring(ln)
		UI.activeNum.TextSize = settings.fontSize
		UI.activeNum.Size = UDim2.new(1, -10, 0, lineH + 4)
	end
	syncGutter()
end

function IND.drawBrackets()
	local a, b = UI.brFrames[1], UI.brFrames[2]
	a.Visible, b.Visible = false, false
	if not settings.bracketMatch or #lastText > IND.LIMIT then
		return
	end
	local text = lastText
	local cur = UI.editorBox.CursorPosition
	if cur < 1 then
		return
	end
	local pos
	if cur > 1 and IND.brackets[text:sub(cur - 1, cur - 1)] then
		pos = cur - 1
	elseif IND.brackets[text:sub(cur, cur)] then
		pos = cur
	end
	if not pos then
		return
	end
	IND.ensureBrackets()
	local mate = IND.pairs[pos]
	if not mate and not IND.unmatched[pos] then
		return
	end
	local starts = IND.getStarts()
	local function place(f, p, color, transparency)
		local line, col = lineColOf(starts, p)
		f.Visible = true
		f.BackgroundColor3 = color
		f.BackgroundTransparency = transparency
		f.Position = UDim2.fromOffset(PAD_L + col * charW, PAD_T + (line - 1) * lineH)
		f.Size = UDim2.fromOffset(charW, lineH)
	end
	if mate then
		place(a, pos, accent(), 0.55)
		place(b, mate, accent(), 0.55)
	else
		place(a, pos, C.red, 0.4)
	end
end

function IND.drawGuides(force)
	local frames = IND.guideFrames
	if not settings.indentGuides or #lastText > IND.LIMIT then
		for _, f in ipairs(frames) do
			f.Visible = false
		end
		IND.guideKey = nil
		return
	end
	local sc = UI.editorScroll
	local viewH = sc.AbsoluteSize.Y / (UI.scaleValue or 1)
	if viewH < 50 then
		viewH = settings.editorHeight
	end
	local top = sc.CanvasPosition.Y
	local first = math.max(1, math.floor((top - PAD_T) / lineH) + 1)
	local last = math.min(lineCount, math.ceil((top + viewH - PAD_T) / lineH) + 1)
	local tab = settings.tabSize
	local activeLine = lastLn
	local key = table.concat({ first, last, tab, activeLine, math.floor(charW * 100), math.floor(lineH * 100) }, ":")
	if not force and IND.guideKey == key and IND.guideText == lastText then
		return
	end
	IND.guideKey, IND.guideText = key, lastText

	local text = lastText
	local starts = IND.getStarts()
	local from, to = math.max(1, first - 40), math.min(lineCount, last + 40)
	local ind = {}
	for i = from, to do
		local s = starts[i]
		local e = (starts[i + 1] or (#text + 2)) - 2
		local n = #text:match("^ *", s)
		ind[i] = (s + n > e) and -1 or n
	end
	local nextNon, carry = {}, 0
	for i = to, from, -1 do
		if ind[i] >= 0 then
			carry = ind[i]
		end
		nextNon[i] = carry
	end
	local prev = 0
	for i = from, to do
		if ind[i] >= 0 then
			prev = ind[i]
		else
			ind[i] = math.min(prev, nextNon[i])
		end
	end

	local act = ind[activeLine] or 0
	local activeLevel = act > 0 and (math.floor((act - 1) / tab) + 1) or 0
	local maxInd = 0
	for i = first, last do
		if ind[i] and ind[i] > maxInd then
			maxInd = ind[i]
		end
	end

	local used = 0
	local function put(level, l0, l1)
		used += 1
		if used > 400 then
			return
		end
		local f = frames[used]
		if not f then
			f = new("Frame", { Name = "IndentGuide", BorderSizePixel = 0, ZIndex = 1 }, UI.editorScroll)
			frames[used] = f
		end
		local isActive = level == activeLevel and activeLine >= l0 and activeLine <= l1
		f.Visible = true
		f.BackgroundColor3 = isActive and accent() or Color3.new(1, 1, 1)
		f.BackgroundTransparency = isActive and 0.45 or 0.9
		f.Position = UDim2.fromOffset(PAD_L + (level - 1) * tab * charW, PAD_T + (l0 - 1) * lineH)
		f.Size = UDim2.fromOffset(1, (l1 - l0 + 1) * lineH)
	end
	for level = 1, math.floor((maxInd - 1) / tab) + 1 do
		local col = (level - 1) * tab
		local start
		for i = first, last + 1 do
			local ok = i <= last and ind[i] > col
			if ok and not start then
				start = i
			elseif not ok and start then
				put(level, start, i - 1)
				start = nil
			end
		end
	end
	for i = math.min(used, 400) + 1, #frames do
		frames[i].Visible = false
	end
end

function IND.drawErrors()
	local text = lastText
	local starts = IND.getStarts()
	for i = 1, 2 do
		local m = IND.marks[i]
		local underline, gutterMark = UI.errLines[i], UI.errGutter[i]
		if m and settings.errorIndicators and m.line <= lineCount then
			local s = starts[m.line]
			local e = (starts[m.line + 1] or (#text + 2)) - 2
			local lineText = text:sub(s, e)
			local first = lineText:find("%S") or 1
			local last = math.max(#lineText, first)
			local color = m.primary and C.red or C.yellow
			underline.Visible = true
			underline.BackgroundColor3 = color
			underline.BackgroundTransparency = m.primary and 0.1 or 0.45
			underline.Position = UDim2.fromOffset(PAD_L + (first - 1) * charW, PAD_T + m.line * lineH - 2)
			underline.Size = UDim2.fromOffset(math.max(charW * 2, (last - first + 1) * charW), 2)
			gutterMark.Visible = true
			gutterMark.BackgroundColor3 = color
			gutterMark.Size = UDim2.fromOffset(3, lineH)
		else
			underline.Visible = false
			gutterMark.Visible = false
		end
	end
	syncGutter()
end

function IND.status(ln, col)
	ln, col = ln or lastLn, col or lastCol
	local left = string.format("Ln %d, Col %d", ln, col)
	local a, b = UI.editorBox.SelectionStart, UI.editorBox.CursorPosition
	local selecting = a ~= -1 and b ~= -1 and a ~= b
	if selecting then
		local chunk = lastText:sub(math.min(a, b), math.max(a, b) - 1)
		local _, breaks = chunk:gsub("\n", "")
		local extra = breaks > 0 and string.format(", %d lines", breaks + 1) or ""
		local preview = (chunk:sub(1, 60):gsub("\n", "\\n"))
		if #chunk > 60 then
			preview = preview .. "..."
		end
		left = string.format('%s  (%d selected%s)  "%s"', left, #chunk, extra, preview)
	end
	UI.statusLeft.Text = left
	UI.statusLeft.Size = UDim2.new(selecting and 0.7 or 0.3, 0, 1, 0)
	UI.statusMid.Visible = not selecting
	if UI.statusMidBtn then
		UI.statusMidBtn.Visible = not selecting
	end
	if IND.errMsg and settings.errorIndicators then
		if IND.errLine then
			UI.statusMid.Text = string.format("Error Ln %d: %s", IND.errLine, IND.errMsg)
		else
			UI.statusMid.Text = "Error: " .. IND.errMsg
		end
		UI.statusMid.TextColor3 = C.red
	else
		UI.statusMid.Text = string.format("%d lines | %d chars", lineCount, #lastText)
		UI.statusMid.TextColor3 = C.sub
	end
	local d = currentData()
	local state = ""
	if hasFS and d and scriptsLoaded then
		state = d.dirty and "Unsaved | " or "Saved | "
	end
	UI.statusRight.Text = string.format("Spaces: %d | %sLua", settings.tabSize, state)
end

function IND.setError(line, msg, related)
	IND.errLine, IND.errMsg = nil, msg
	IND.marks = {}
	if line then
		line = math.clamp(line, 1, lineCount)
		IND.errLine = line
		IND.marks[1] = { line = line, primary = true }
		if related and related ~= line and related >= 1 and related <= lineCount then
			IND.marks[2] = { line = related, primary = false }
		end
	end
	IND.drawErrors()
	IND.status()
end

function IND.runLint()
	local text = lastText
	if not settings.errorIndicators or not scriptsLoaded or text == "" or #text > IND.LIMIT then
		IND.setError(nil, nil)
		return
	end
	local line, msg
	local compiled = false
	if loadstring then
		local ok, fn, err = pcall(loadstring, text, "=bases")
		if ok then
			compiled = true
			if not fn then
				err = tostring(err or "Syntax error")
				local l, m = err:match("^.-:(%d+):%s*(.*)$")
				if l then
					line, msg = tonumber(l), m
				else
					msg = err
				end
			end
		end
	end
	if not compiled then
		IND.ensureBrackets()
		local e = IND.bErr
		if e then
			line = lineColOf(IND.getStarts(), e.pos)
			msg = e.msg
		end
	end
	local related
	if msg then
		msg = (msg:gsub("%s+", " "))
		related = tonumber(msg:match("at line (%d+)"))
	end
	IND.setError(line, msg, related)
end

function IND.scheduleLint()
	IND.lintToken += 1
	local token = IND.lintToken
	task.delay(0.6, function()
		if token == IND.lintToken and running then
			IND.runLint()
		end
	end)
end

function IND.caretActive()
	return UI.editorBox:IsFocused() and UI.highlighter.Visible and UI.editorBox.CursorPosition >= 1
end

function IND.layoutCaret()
	local c = UI.caret
	if not IND.caretActive() then
		c.Visible = false
		IND.caretFocused = false
		return
	end
	IND.caretFocused = true
	IND.caretReset = os.clock()
	c.Position = UDim2.fromOffset(PAD_L + (lastCol - 1) * charW - 1, PAD_T + (lastLn - 1) * lineH)
	c.Size = UDim2.fromOffset(2, lineH)
	c.Visible = true
end

function IND.blink()
	local c = UI.caret
	if not IND.caretActive() then
		if c.Visible then
			c.Visible = false
		end
		IND.caretFocused = false
		return
	end
	if not IND.caretFocused then
		cursorLineCol()
		IND.layoutCaret()
		return
	end
	local on = true
	if settings.caretBlink then
		on = ((os.clock() - (IND.caretReset or 0)) % 1.06) < 0.53
	end
	if c.Visible ~= on then
		c.Visible = on
	end
end

function IND.drawSelection()
	local frames = IND.selFrames
	local a, b = UI.editorBox.SelectionStart, UI.editorBox.CursorPosition
	if a == -1 or b == -1 or a == b or not UI.highlighter.Visible then
		for _, f in ipairs(frames) do
			f.Visible = false
		end
		return
	end
	local text = lastText
	local lo, hi = math.min(a, b), math.min(math.max(a, b), #text + 1)
	local starts = IND.getStarts()
	local l1, c1 = lineColOf(starts, lo)
	local l2, c2 = lineColOf(starts, hi)
	local lastLine = l2
	if c2 == 0 and l2 > l1 then
		lastLine = l2 - 1
	end
	local sc = UI.editorScroll
	local viewH = sc.AbsoluteSize.Y / (UI.scaleValue or 1)
	if viewH < 50 then
		viewH = settings.editorHeight
	end
	local top = sc.CanvasPosition.Y
	local first = math.max(1, math.floor((top - PAD_T) / lineH) + 1)
	local last = math.min(lineCount, math.ceil((top + viewH - PAD_T) / lineH) + 1)
	local used = 0
	for line = math.max(l1, first), math.min(lastLine, last) do
		local s = starts[line]
		local e = (starts[line + 1] or (#text + 2)) - 2
		local len = e - s + 1
		local x0 = line == l1 and c1 or 0
		local x1 = line == l2 and c2 or len + 1
		if x1 > x0 then
			used += 1
			local f = frames[used]
			if not f then
				f = new("Frame", { Name = "SelectionBlock", BorderSizePixel = 0, ZIndex = 1 }, UI.editorScroll)
				frames[used] = f
			end
			f.Visible = true
			f.BackgroundColor3 = accent()
			f.BackgroundTransparency = 0.6
			f.Position = UDim2.fromOffset(PAD_L + x0 * charW, PAD_T + (line - 1) * lineH)
			f.Size = UDim2.fromOffset((x1 - x0) * charW, lineH)
		end
	end
	for i = used + 1, #frames do
		frames[i].Visible = false
	end
end

function IND.update(ln)
	ln = ln or lastLn
	IND.layoutBars(ln)
	IND.layoutCaret()
	IND.drawSelection()
	IND.drawBrackets()
	IND.drawGuides()
	local owner = currentData()
	if IND.lintOwner ~= owner then
		IND.lintOwner = owner
		IND.lintText = nil
		if IND.errMsg or #IND.marks > 0 then
			IND.setError(nil, nil)
		end
	end
	if settings.errorIndicators and IND.lintText ~= lastText then
		IND.lintText = lastText
		IND.scheduleLint()
	end
end

UI.editorScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
	IND.drawGuides()
	IND.drawSelection()
end)

UI.editorBox:GetPropertyChangedSignal("SelectionStart"):Connect(function()
	IND.drawSelection()
	IND.status()
end)

UI.statusMidBtn = new("TextButton", {
	Name = "StatusErrorButton",
	Size = UDim2.new(0.4, 0, 1, 0),
	Position = UDim2.new(0.3, 0, 0, 0),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	ZIndex = 2,
}, UI.statusBar)
UI.statusMidBtn.MouseButton1Click:Connect(function()
	if not IND.errLine then
		return
	end
	local pos = IND.getStarts()[IND.errLine]
	if not pos then
		return
	end
	UI.editorBox:CaptureFocus()
	task.defer(function()
		UI.editorBox.CursorPosition = pos
		ensureVisible(PAD_L, PAD_T + (IND.errLine - 1) * lineH)
	end)
end)

task.spawn(function()
	while running do
		task.wait(0.7)
		if running and UI.statusBar.Visible then
			IND.status()
		end
	end
end)

task.spawn(function()
	while running do
		task.wait(0.08)
		if running then
			IND.blink()
		end
	end
end)

function drawMatches()
	local starts = buildLineStarts(lastText)
	local drawn = 0
	for i, m in ipairs(matches) do
		if i <= 300 or i == matchIdx then
			drawn += 1
			local f = matchPool[drawn]
			if not f then
				f = new("Frame", { BorderSizePixel = 0, ZIndex = 1 }, UI.editorScroll)
				matchPool[drawn] = f
			end
			local line, col = lineColOf(starts, m[1])
			f.Visible = true
			f.Position = UDim2.fromOffset(PAD_L + col * charW, PAD_T + (line - 1) * lineH)
			f.Size = UDim2.fromOffset(math.max(charW, (m[2] - m[1] + 1) * charW), lineH)
			if i == matchIdx then
				f.BackgroundColor3 = accent()
				f.BackgroundTransparency = 0.35
			else
				f.BackgroundColor3 = Color3.fromRGB(255, 200, 60)
				f.BackgroundTransparency = 0.75
			end
		end
	end
	hideMatchFrames(drawn + 1)
end

local function goToMatch(i)
	if #matches == 0 then
		return
	end
	matchIdx = ((i - 1) % #matches) + 1
	drawMatches()
	UI.countLabel.Text = matchIdx .. "/" .. #matches
	local starts = buildLineStarts(lastText)
	local m = matches[matchIdx]
	local line, col = lineColOf(starts, m[1])
	ensureVisible(PAD_L + col * charW, PAD_T + (line - 1) * lineH, (m[2] - m[1] + 1) * charW)
end

runFind = function(keepIdx)
	local q = UI.findBox.Text
	matches = {}
	if q == "" then
		UI.countLabel.Text = ""
		hideMatchFrames(1)
		return
	end
	local hay, needle = lastText, q
	if not caseSensitive then
		hay, needle = hay:lower(), needle:lower()
	end
	local init = 1
	while #matches < 2000 do
		local s, e = hay:find(needle, init, true)
		if not s then
			break
		end
		matches[#matches + 1] = { s, e }
		init = e + 1
	end
	if #matches == 0 then
		matchIdx = 0
		UI.countLabel.Text = "0/0"
		hideMatchFrames(1)
		return
	end
	if not keepIdx or matchIdx < 1 or matchIdx > #matches then
		matchIdx = 1
		local cur = math.max(UI.editorBox.CursorPosition, 1)
		for i, m in ipairs(matches) do
			if m[1] >= cur then
				matchIdx = i
				break
			end
		end
	end
	drawMatches()
	UI.countLabel.Text = matchIdx .. "/" .. #matches
	if not keepIdx then
		goToMatch(matchIdx)
	end
end

function openFind()
	findOpen = true
	UI.findBar.Visible = true
	local a, b = UI.editorBox.SelectionStart, UI.editorBox.CursorPosition
	if a ~= -1 and b ~= -1 and a ~= b then
		local s = lastText:sub(math.min(a, b), math.max(a, b) - 1)
		if #s > 0 and #s < 100 and not s:find("\n") then
			UI.findBox.Text = s
		end
	end
	runFind(false)
	task.defer(function()
		UI.findBox:CaptureFocus()
	end)
end
local function closeFind()
	findOpen = false
	UI.findBar.Visible = false
	matches = {}
	hideMatchFrames(1)
end

UI.findBox:GetPropertyChangedSignal("Text"):Connect(function()
	if findOpen then
		runFind(false)
	end
end)
UI.findBox.FocusLost:Connect(function(enter)
	if enter then
		goToMatch(matchIdx + 1)
	end
end)
UI.nextBtn.MouseButton1Click:Connect(function()
	goToMatch(matchIdx + 1)
end)
UI.prevBtn.MouseButton1Click:Connect(function()
	goToMatch(matchIdx - 1)
end)
UI.findCloseBtn.MouseButton1Click:Connect(closeFind)
UI.caseBtn.MouseButton1Click:Connect(function()
	caseSensitive = not caseSensitive
	UI.caseBtn.TextColor3 = caseSensitive and accent() or C.text
	runFind(false)
end)
UI.replaceBtn.MouseButton1Click:Connect(function()
	local m = matches[matchIdx]
	if not m then
		return
	end
	local rep = UI.replaceBox.Text
	commitEdit(lastText:sub(1, m[1] - 1) .. rep .. lastText:sub(m[2] + 1), m[1] + #rep)
end)
UI.replaceAllBtn.MouseButton1Click:Connect(function()
	if #matches == 0 then
		return
	end
	local rep, text, count = UI.replaceBox.Text, lastText, #matches
	for i = #matches, 1, -1 do
		local m = matches[i]
		text = text:sub(1, m[1] - 1) .. rep .. text:sub(m[2] + 1)
	end
	commitEdit(text, 1)
	notify("Replaced " .. count .. " occurrence(s)", "success")
end)


function renderScriptTabs() end

function loadTab(i)
	local d = scriptData[i]
	local owner = UI.viewOwner
	if owner and owner ~= d and scriptsLoaded then
		owner.ln, owner.col = lastLn, lastCol
		owner.sx, owner.sy = UI.editorScroll.CanvasPosition.X, UI.editorScroll.CanvasPosition.Y
	end
	UI.viewOwner = d
	activeTabIndex = i
	d.source = normalize(d.source)
	lastText = d.source
	UI.editorBox.Text = d.source
	local _, breaks = d.source:gsub("\n", "")
	lastLn = math.clamp(d.ln or 1, 1, breaks + 1)
	lastCol = math.max(d.col or 1, 1)
	histOf(d)
	refreshEditor()
	UI.editorScroll.CanvasPosition = Vector2.new(d.sx or 0, d.sy or 0)
	if findOpen then
		runFind(false)
	end
	renderScriptTabs()
end

function saveTabOrder()
	if not scriptsLoaded then
		return
	end
	local names = {}
	for i, d in ipairs(scriptData) do
		names[i] = d.name
	end
	setSetting("tabOrder", names)
end

local function moveTab(dir)
	if not scriptsLoaded then
		notify("Scripts are still loading", "warn")
		return
	end
	local i = activeTabIndex
	local j = i + dir
	if j < 1 or j > #scriptData then
		return
	end
	scriptData[i], scriptData[j] = scriptData[j], scriptData[i]
	activeTabIndex = j
	saveTabOrder()
	renderScriptTabs()
end

local function renameTab(i, raw)
	local d = scriptData[i]
	if not d then
		return
	end
	local newName = uniqueName(sanitize(raw), i)
	if newName ~= d.name then
		local old = d.name
		d.name = newName
		if hasFS and scriptsLoaded then
			pcall(writefile, scriptPath(newName), d.source)
			if old:lower() ~= newName:lower() then
				pcall(delfile, scriptPath(old))
			end
			d.dirty = false
		elseif hasFS then
			d.dirty = true
		end
		saveTabOrder()
	end
	renderScriptTabs()
end

local tabRenderToken = 0
UI.tabDrag = { active = false, moved = false, startX = 0, startPos = 0 }
local function tabScrollBy(dx)
	local sc = UI.scriptTabScroll
	sc.CanvasPosition = Vector2.new(math.max(0, sc.CanvasPosition.X + dx), 0)
end
UI.tabScrollBy = tabScrollBy
local function overTabStrip()
	local ok, inside = pcall(function()
		local mouse = userInputService:GetMouseLocation() - guiService:GetGuiInset()
		local sc = UI.scriptTabScroll
		local pos, size = sc.AbsolutePosition, sc.AbsoluteSize
		return mouse.X >= pos.X and mouse.X <= pos.X + size.X and mouse.Y >= pos.Y and mouse.Y <= pos.Y + size.Y
	end)
	return ok and inside == true
end
function UI.tabDrag.begin(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		local drag = UI.tabDrag
		drag.active = true
		drag.moved = false
		drag.startX = input.Position.X
		drag.startPos = UI.scriptTabScroll.CanvasPosition.X
	end
end
track(userInputService.InputChanged:Connect(function(input)
	local drag = UI.tabDrag
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		if UI.executorPage.Visible and UI.content.Visible and overTabStrip() then
			tabScrollBy(-input.Position.Z * 90)
		end
	elseif drag.active and input.UserInputType == Enum.UserInputType.MouseMovement then
		local dx = input.Position.X - drag.startX
		if math.abs(dx) > 5 then
			drag.moved = true
		end
		if drag.moved then
			UI.scriptTabScroll.CanvasPosition = Vector2.new(math.max(0, drag.startPos - dx / (UI.scaleValue or 1)), 0)
		end
	end
end))
track(userInputService.InputEnded:Connect(function(input)
	local drag = UI.tabDrag
	if input.UserInputType == Enum.UserInputType.MouseButton1 and drag.active then
		drag.active = false
		if drag.moved then
			task.delay(0.15, function()
				drag.moved = false
			end)
		end
	end
end))
UI.scriptTabScroll.InputBegan:Connect(UI.tabDrag.begin)
local function holdScroll(btn, dir)
	local token = 0
	local function stop()
		token = token + 1
	end
	btn.MouseButton1Down:Connect(function()
		token = token + 1
		local mine = token
		tabScrollBy(dir * 140)
		task.spawn(function()
			task.wait(0.35)
			while running and token == mine do
				tabScrollBy(dir * 45)
				task.wait(0.03)
			end
		end)
	end)
	btn.MouseButton1Up:Connect(stop)
	btn.MouseLeave:Connect(stop)
end
holdScroll(UI.tabScrollLeftBtn, -1)
holdScroll(UI.tabScrollRightBtn, 1)

renderScriptTabs = function()
	tabRenderToken += 1
	local token = tabRenderToken
	for _, child in ipairs(UI.scriptTabScroll:GetChildren()) do
		if child:IsA("TextButton") or child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	if not scriptsLoaded then
		new("TextLabel", {
			Name = "LoadingLabel",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 0, 32),
			BackgroundTransparency = 1,
			Text = "Loading scripts...",
			TextColor3 = C.sub,
			TextSize = 14,
			FontFace = sans(),
			LayoutOrder = 1,
		}, UI.scriptTabScroll)
		return
	end
	local activeBtn
	for i, data in ipairs(scriptData) do
		local active = i == activeTabIndex
		local tBtn = new("TextButton", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 0, 32),
			BackgroundColor3 = active and accent() or C.dim,
			BackgroundTransparency = 0.6,
			Text = "",
			AutoButtonColor = false,
			ClipsDescendants = true,
			LayoutOrder = i,
		}, UI.scriptTabScroll)
		corner(tBtn, 6)
		new("UISizeConstraint", { MinSize = Vector2.new(64, 32), MaxSize = Vector2.new(260, 32) }, tBtn)
		local holder = new("Frame", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,
		}, tBtn)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, holder)
		padding(holder, 0, 14, 0, 14)
		if active then
			activeBtn = tBtn
			local nameBox = new("TextBox", {
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.new(0, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = data.name,
				TextColor3 = C.text,
				TextSize = 14,
				FontFace = sans(),
				ClearTextOnFocus = false,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, holder)
			new("UISizeConstraint", { MinSize = Vector2.new(36, 0), MaxSize = Vector2.new(232, 32) }, nameBox)
			nameBox.FocusLost:Connect(function()
				renameTab(i, nameBox.Text)
			end)
		else
			local label = new("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.new(0, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = data.name,
				TextColor3 = C.sub,
				TextSize = 14,
				FontFace = sans(),
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, holder)
			new("UISizeConstraint", { MinSize = Vector2.new(36, 0), MaxSize = Vector2.new(232, 32) }, label)
		end
		tBtn.MouseButton1Click:Connect(function()
			if UI.tabDrag.moved then
				return
			end
			if i ~= activeTabIndex then
				loadTab(i)
			end
		end)
		tBtn.InputBegan:Connect(UI.tabDrag.begin)
	end
	task.spawn(function()
		task.wait()
		task.wait()
		if token ~= tabRenderToken or not activeBtn or not activeBtn.Parent then
			return
		end
		local sc = UI.scriptTabScroll
		local scale = UI.scaleValue or 1
		local pos, w = sc.CanvasPosition.X, sc.AbsoluteSize.X / scale
		local x = (activeBtn.AbsolutePosition.X - sc.AbsolutePosition.X) / scale + pos
		local bw = activeBtn.AbsoluteSize.X / scale
		if x < pos then
			sc.CanvasPosition = Vector2.new(math.max(0, x - 8), 0)
		elseif w > 0 and x + bw > pos + w then
			sc.CanvasPosition = Vector2.new(x + bw - w + 8, 0)
		end
	end)
end

function addTab(name, source)
	if not scriptsLoaded then
		notify("Scripts are still loading", "warn")
		return
	end
	local base = sanitize(name or ("Script " .. (#scriptData + 1)))
	local d = { name = uniqueName(base), source = normalize(source or ""), dirty = true }
	table.insert(scriptData, d)
	if hasFS and scriptsLoaded then
		pcall(writefile, scriptPath(d.name), d.source)
		d.dirty = false
	end
	saveTabOrder()
	loadTab(#scriptData)
end

UI.addTabBtn.MouseButton1Click:Connect(function()
	addTab(nil, "")
end)

UI.moveLeftBtn.MouseButton1Click:Connect(function()
	moveTab(-1)
end)
UI.moveRightBtn.MouseButton1Click:Connect(function()
	moveTab(1)
end)

local delToken = 0
local function resetDelBtn()
	UI.delTabBtn.BackgroundColor3 = C.card
	UI.delTabBtn.BackgroundTransparency = 0.6
end
UI.delTabBtn.MouseButton1Click:Connect(function()
	if not scriptsLoaded then
		notify("Scripts are still loading", "warn")
		return
	end
	local d = currentData()
	if not d then
		return
	end
	if settings.confirmDelete and UI.delTabBtn.BackgroundColor3 ~= C.red then
		UI.delTabBtn.BackgroundColor3 = C.red
		UI.delTabBtn.BackgroundTransparency = 0.3
		notify("Click delete again to remove '" .. d.name .. "'", "warn")
		delToken += 1
		local token = delToken
		task.delay(2.5, function()
			if token == delToken then
				resetDelBtn()
			end
		end)
		return
	end
	delToken += 1
	resetDelBtn()
	if hasFS and scriptsLoaded then
		pcall(delfile, scriptPath(d.name))
	end
	table.remove(scriptData, activeTabIndex)
	if #scriptData == 0 then
		table.insert(scriptData, { name = "Script 1", source = "", dirty = true })
	end
	saveTabOrder()
	loadTab(math.max(1, activeTabIndex - 1))
end)

function execute()
	local d = currentData()
	runSource(lastText, d and d.name or "script")
end
UI.executeBtn.MouseButton1Click:Connect(execute)
UI.clearBtn.MouseButton1Click:Connect(function()
	commitEdit("", 1)
end)
UI.copyBtn.MouseButton1Click:Connect(function()
	if setclipboard then
		pcall(setclipboard, lastText)
		notify("Copied to clipboard", "success")
	else
		notify("setclipboard is not supported by your executor", "warn")
	end
end)
UI.saveBtn.MouseButton1Click:Connect(function()
	if not hasFS then
		notify("Your executor has no file system support", "warn")
		return
	end
	local n = saveDirty(true)
	notify("Saved " .. n .. " script(s)", "success")
end)
UI.undoBtn.MouseButton1Click:Connect(undo)
UI.redoBtn.MouseButton1Click:Connect(redo)
UI.findBtn.MouseButton1Click:Connect(function()
	if findOpen then
		closeFind()
	else
		openFind()
	end
end)

local caret = { cursor = nil, sel = -1, text = nil }
local function trackCaret()
	local c, s = UI.editorBox.CursorPosition, UI.editorBox.SelectionStart
	if c >= 1 then
		caret.cursor, caret.sel = c, s
		if s ~= -1 and s ~= c then
			caret.text = lastText:sub(math.min(c, s), math.max(c, s) - 1)
		else
			caret.text = nil
		end
	end
end
UI.editorBox:GetPropertyChangedSignal("CursorPosition"):Connect(trackCaret)
UI.editorBox:GetPropertyChangedSignal("SelectionStart"):Connect(trackCaret)

local function insertText(str)
	local c = caret.cursor or (#lastText + 1)
	local s = caret.sel
	local a, b = c, c
	if s and s ~= -1 and s ~= c then
		a, b = math.min(c, s), math.max(c, s)
	end
	commitEdit(lastText:sub(1, a - 1) .. str .. lastText:sub(b), a + #str)
end

local function formatCode(text)
	local size = settings.tabSize
	local out, stack = {}, {}
	local longClose
	local lineNo = 0
	local function distinct()
		local n, last = 0, nil
		for _, l in ipairs(stack) do
			if l ~= last then
				n += 1
				last = l
			end
		end
		return n
	end
	for line in (text .. "\n"):gmatch("(.-)\n") do
		lineNo += 1
		if longClose then
			out[#out + 1] = line
			if line:find(longClose, 1, true) then
				longClose = nil
			end
		else
			local trimmed = line:match("^%s*(.-)%s*$")
			local noStr = trimmed:gsub('"[^"]*"', '""'):gsub("'[^']*'", "''")
			local eq = noStr:match("%[(=*)%[")
			if eq then
				local s = noStr:find("%[" .. eq .. "%[")
				if not noStr:find("]" .. eq .. "]", s + #eq + 2, true) then
					longClose = "]" .. eq .. "]"
				end
			end
			local code = noStr:gsub("%-%-.*$", "")
			code = code:gsub("%[=*%[.*$", "")
			local indent
			local function settle()
				if indent == nil then
					indent = distinct()
				end
			end
			local i = 1
			while i <= #code do
				local ch = code:sub(i, i)
				if ch:match("[%w_]") then
					local word = code:match("^[%w_]+", i)
					i += #word
					if word == "end" or word == "until" then
						table.remove(stack)
					elseif word == "else" or word == "elseif" then
						table.remove(stack)
						settle()
						if word == "else" then
							table.insert(stack, lineNo)
						end
					elseif word == "function" or word == "do" or word == "then" or word == "repeat" then
						settle()
						table.insert(stack, lineNo)
					else
						settle()
					end
				elseif ch == "(" or ch == "{" then
					settle()
					table.insert(stack, lineNo)
					i += 1
				elseif ch == ")" or ch == "}" then
					table.remove(stack)
					i += 1
				else
					if not ch:match("%s") then
						settle()
					end
					i += 1
				end
			end
			settle()
			if trimmed == "" then
				out[#out + 1] = ""
			else
				out[#out + 1] = string.rep(" ", size * indent) .. trimmed
			end
		end
	end
	return table.concat(out, "\n")
end

UI.runSelBtn.MouseButton1Click:Connect(function()
	local sel = caret.text
	if sel and sel:match("%S") then
		runSource(sel, "selection")
	else
		notify("Select some code in the editor first", "warn")
	end
end)
UI.pasteBtn.MouseButton1Click:Connect(function()
	if not getclipboard then
		notify("getclipboard is not supported by your executor", "warn")
		return
	end
	local ok, clip = pcall(getclipboard)
	if ok and type(clip) == "string" and clip ~= "" then
		insertText(normalize(clip))
	else
		notify("Clipboard is empty", "warn")
	end
end)
UI.dupBtn.MouseButton1Click:Connect(function()
	local d = currentData()
	addTab((d and d.name or "Script") .. " copy", lastText)
end)
UI.pinBtn.MouseButton1Click:Connect(function()
	local d = currentData()
	if not d or not lastText:match("%S") then
		notify("Nothing to pin", "warn")
		return
	end
	local list = settings.pinned
	table.insert(list, { name = d.name, source = lastText })
	setSetting("pinned", list)
	rebuildQuick()
	notify("Pinned '" .. d.name .. "' to Quick Scripts. Right-click a pinned tile to remove it.", "success")
end)
UI.formatBtn.MouseButton1Click:Connect(function()
	local ok, res = pcall(formatCode, lastText)
	if ok and type(res) == "string" then
		commitEdit(res, math.min(caret.cursor or 1, #res + 1))
		notify("Script re-indented", "success")
	else
		notify("Could not format this script", "error")
	end
end)

local function fetchUrl(url)
	url = url:match("^%s*(.-)%s*$")
	if url == "" then
		notify("Enter a script URL first", "warn")
		return nil
	end
	if not url:match("^https?://") then
		url = "https://" .. url
	end
	local ok, res = pcall(function()
		return game:HttpGet(url)
	end)
	if not ok or type(res) ~= "string" or res == "" then
		notify("Could not download that URL", "error")
		return nil
	end
	return res
end
local function runUrl()
	task.spawn(function()
		local src = fetchUrl(UI.urlBox.Text)
		if src then
			runSource(src, "URL script", { scan = true })
		end
	end)
end
UI.urlRunBtn.MouseButton1Click:Connect(runUrl)
UI.urlBox.FocusLost:Connect(function(enter)
	if enter then
		runUrl()
	end
end)
UI.urlLoadBtn.MouseButton1Click:Connect(function()
	task.spawn(function()
		local src = fetchUrl(UI.urlBox.Text)
		if src then
			addTab("URL script", src)
		end
	end)
end)

UI.scriptHubPage = new("Frame", { Name = "ScriptHubPage", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false }, UI.pageContainer)

UI.searchContainer = new("Frame", {
	Name = "SearchContainer",
	Size = UDim2.new(1, -328, 0, 44),
	Position = UDim2.new(0, 24, 0, 16),
	BackgroundColor3 = C.card,
}, UI.scriptHubPage)
corner(UI.searchContainer, 8)
new("TextLabel", {
	Size = UDim2.new(0, 44, 1, 0),
	BackgroundTransparency = 1,
	Text = "magnifying-glass",
	TextColor3 = C.sub,
	TextSize = 20,
	FontFace = ICON_FONT,
}, UI.searchContainer)
UI.searchBox = new("TextBox", {
	Size = UDim2.new(1, -56, 1, 0),
	Position = UDim2.new(0, 44, 0, 0),
	BackgroundTransparency = 1,
	Text = "",
	PlaceholderText = "Search Scripts...",
	PlaceholderColor3 = C.sub,
	TextColor3 = C.text,
	TextSize = 16,
	FontFace = sans(Enum.FontWeight.Regular),
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
}, UI.searchContainer)

UI.hub = {
	sorts = {
		{ name = "Default", params = "" },
		{ name = "Updated", params = "&sortBy=updatedAt&order=desc" },
		{ name = "Newest", params = "&sortBy=createdAt&order=desc" },
		{ name = "Oldest", params = "&sortBy=createdAt&order=asc" },
		{ name = "Most Viewed", params = "&sortBy=views&order=desc" },
		{ name = "Most Liked", params = "&sortBy=likeCount&order=desc" },
	},
	game = { name = nil, search = nil },
}

function UI.hub.sort()
	return UI.hub.sorts[settings.hubSort] or UI.hub.sorts[1]
end

function UI.hub.clean(name)
	local s = tostring(name or "")
	s = s:gsub("%b[]", " "):gsub("%b()", " "):gsub("[^%w%s'%-]", " "):gsub("%s+", " ")
	s = s:match("^%s*(.-)%s*$") or ""
	local words = {}
	for w in s:gmatch("%S+") do
		words[#words + 1] = w
		if #words >= 5 then
			break
		end
	end
	return table.concat(words, " ")
end

function UI.hub.norm(name)
	return (tostring(name or ""):lower():gsub("[^%w]", ""))
end

function UI.hub.gameName()
	local G = UI.hub.game
	if G.name then
		return G.name
	end
	local ok, product = pcall(function()
		return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
	end)
	if ok and type(product) == "table" and type(product.Name) == "string" and product.Name ~= "" then
		G.name = product.Name
		return G.name
	end
	return tostring(game.Name)
end

function UI.hub.searchName()
	local name = UI.hub.gameName()
	local cleaned = UI.hub.clean(name)
	if cleaned == "" then
		cleaned = name
	end
	return cleaned
end

function UI.hub.matches(s)
	local g = type(s) == "table" and s.game
	if type(g) ~= "table" then
		return false
	end
	if tostring(g.gameId) == tostring(game.PlaceId) then
		return true
	end
	local a = UI.hub.norm(g.name)
	local b = UI.hub.norm(UI.hub.gameName())
	if #a < 3 or #b < 3 then
		return false
	end
	return a == b or a:find(b, 1, true) ~= nil or b:find(a, 1, true) ~= nil
end

UI.hub.sortBtn = new("TextButton", {
	Name = "SortButton",
	Size = UDim2.new(0, 220, 0, 44),
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -76, 0, 16),
	BackgroundColor3 = C.card,
	AutoButtonColor = false,
	Text = "",
}, UI.scriptHubPage)
corner(UI.hub.sortBtn, 8)
UI.hub.sortIcon = newIcon(UI.hub.sortBtn, { "dual-arrows-vertical", "two-arrows-down-and-up" }, false, 18, C.sub)
UI.hub.sortIcon.AnchorPoint = Vector2.new(0, 0.5)
UI.hub.sortIcon.Position = UDim2.new(0, 14, 0.5, 0)
UI.hub.sortLabel = new("TextLabel", {
	Name = "SortLabel",
	Size = UDim2.new(1, -70, 1, 0),
	Position = UDim2.new(0, 42, 0, 0),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = C.text,
	TextSize = 14,
	FontFace = sans(),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, UI.hub.sortBtn)
UI.hub.sortChevron = newIcon(UI.hub.sortBtn, { "chevron-small-down" }, false, 16, C.sub)
UI.hub.sortChevron.AnchorPoint = Vector2.new(1, 0.5)
UI.hub.sortChevron.Position = UDim2.new(1, -12, 0.5, 0)
UI.hub.sortBtn.MouseEnter:Connect(function()
	tweenService:Create(UI.hub.sortBtn, TweenInfo.new(0.15), { BackgroundColor3 = lighten(C.card) }):Play()
end)
UI.hub.sortBtn.MouseLeave:Connect(function()
	tweenService:Create(UI.hub.sortBtn, TweenInfo.new(0.15), { BackgroundColor3 = C.card }):Play()
end)

UI.hub.refreshBtn = new("TextButton", {
	Name = "RefreshButton",
	Size = UDim2.new(0, 44, 0, 44),
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -24, 0, 16),
	BackgroundColor3 = C.card,
	AutoButtonColor = false,
	Text = "",
}, UI.scriptHubPage)
corner(UI.hub.refreshBtn, 8)
UI.hub.refreshIcon = newIcon(UI.hub.refreshBtn, { "arrow-rotate-right", "arrow-spin-clockwise" }, false, 20, C.text)
UI.hub.refreshIcon.AnchorPoint = Vector2.new(0.5, 0.5)
UI.hub.refreshIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
UI.hub.refreshBtn.MouseEnter:Connect(function()
	tweenService:Create(UI.hub.refreshBtn, TweenInfo.new(0.15), { BackgroundColor3 = lighten(C.card) }):Play()
end)
UI.hub.refreshBtn.MouseLeave:Connect(function()
	tweenService:Create(UI.hub.refreshBtn, TweenInfo.new(0.15), { BackgroundColor3 = C.card }):Play()
end)

function UI.hub.refreshSort()
	UI.hub.sortLabel.Text = "Sort by: " .. UI.hub.sort().name
	local on = settings.hubSort > 1
	UI.hub.sortIcon.TextColor3 = on and accent() or C.sub
end

UI.hubCats = new("ScrollingFrame", {
	Name = "HubCategories",
	Size = UDim2.new(1, -48, 0, 34),
	Position = UDim2.new(0, 24, 0, 68),
	BackgroundTransparency = 1,
	ScrollingDirection = Enum.ScrollingDirection.X,
	ScrollBarThickness = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
}, UI.scriptHubPage)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, UI.hubCats)
UI.hubScroll = new("ScrollingFrame", {
	Name = "HubScroll",
	Size = UDim2.new(1, 0, 1, -112),
	Position = UDim2.new(0, 0, 0, 112),
	BackgroundTransparency = 1,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(150, 150, 165),
	ScrollBarImageTransparency = 0.45,
	ElasticBehavior = Enum.ElasticBehavior.Never,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, UI.scriptHubPage)
new("UIGridLayout", { CellSize = UDim2.new(0, 254, 0, 260), CellPadding = UDim2.new(0, 16, 0, 16), SortOrder = Enum.SortOrder.LayoutOrder }, UI.hubScroll)
padding(UI.hubScroll, 8, 24, 24, 24)

UI.hubStatus = new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 30),
	Position = UDim2.new(0, 0, 0, 140),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = C.sub,
	TextSize = 16,
	FontFace = sans(),
}, UI.scriptHubPage)

hubRequest, hubLoaded, lastQuery = 0, false, ""

UI.hubMore = { cell = nil, state = "ready", loaded = 0, page = 1, seen = {} }

function UI.hubMore.remove()
	local M = UI.hubMore
	if M.cell then
		pcall(function()
			M.cell:Destroy()
		end)
		M.cell = nil
	end
end

function UI.hubMore.show(state)
	local M = UI.hubMore
	M.state = state
	if not M.cell or not M.cell.Parent then
		local cell = new("Frame", {
			Name = "ShowMore",
			BackgroundColor3 = C.card,
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			LayoutOrder = 1000000,
		}, UI.hubScroll)
		corner(cell, 8)
		new("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.82, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, cell)
		M.icon = newIcon(cell, { "plus-small" }, false, 34, C.text)
		M.icon.AnchorPoint = Vector2.new(0.5, 0.5)
		M.icon.Position = UDim2.new(0.5, 0, 0.5, -34)
		M.title = new("TextLabel", {
			Name = "Title",
			Size = UDim2.new(1, -24, 0, 24),
			Position = UDim2.new(0, 12, 0.5, -8),
			BackgroundTransparency = 1,
			TextColor3 = C.text,
			TextSize = 17,
			FontFace = sans(),
		}, cell)
		M.sub = new("TextLabel", {
			Name = "Sub",
			Size = UDim2.new(1, -24, 0, 20),
			Position = UDim2.new(0, 12, 0.5, 18),
			BackgroundTransparency = 1,
			TextColor3 = C.sub,
			TextSize = 13,
			FontFace = sans(Enum.FontWeight.Regular),
		}, cell)
		M.button = new("TextButton", {
			Name = "ShowMoreButton",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 5,
		}, cell)
		M.button.MouseEnter:Connect(function()
			cell.BackgroundTransparency = 0.2
		end)
		M.button.MouseLeave:Connect(function()
			cell.BackgroundTransparency = 0.45
		end)
		M.button.MouseButton1Click:Connect(function()
			UI.hubMore.load()
		end)
		M.cell = cell
	end
	if state == "loading" then
		M.title.Text = "Loading..."
		M.sub.Text = "Page " .. (M.page + 1)
	elseif state == "retry" then
		M.title.Text = "Retry"
		M.sub.Text = "Could not load page " .. (M.page + 1)
	else
		M.title.Text = "Show more"
		M.sub.Text = "Loaded " .. M.loaded .. " scripts"
	end
end


local function clearHub()
	UI.hubMore.cell = nil
	pruneAccent()
	for _, child in ipairs(UI.hubScroll:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
end

local function createScriptTile(titleText, descText, gameId, imgUrl, scriptSource, info)
	info = type(info) == "table" and info or { title = titleText, script = scriptSource, game = { name = descText, gameId = gameId } }
	local tile = new("Frame", { BackgroundColor3 = C.card, BorderSizePixel = 0 })
	corner(tile, 8)

	local mediaWrapper = new("Frame", {
		Size = UDim2.new(1, 0, 0, 120),
		BackgroundColor3 = C.dark,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, tile)
	corner(mediaWrapper, 8)
	new("Frame", {
		Size = UDim2.new(1, 0, 0, 8),
		Position = UDim2.new(0, 0, 1, -8),
		BackgroundColor3 = C.dark,
		BorderSizePixel = 0,
	}, mediaWrapper)
	local gameImage = new("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
	}, mediaWrapper)

	local chipRow = new("Frame", { Name = "Chips", Size = UDim2.new(1, -16, 0, 20), Position = UDim2.new(0, 8, 0, 8), BackgroundTransparency = 1 }, mediaWrapper)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, chipRow)
	for i, def in ipairs({
		{ info.verified == true, "Verified", Color3.fromRGB(90, 210, 130) },
		{ info.key == true, "Key", Color3.fromRGB(245, 185, 70) },
		{ info.isPatched == true, "Patched", Color3.fromRGB(240, 95, 95) },
	}) do
		if def[1] then
			local chip = new("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.new(0, 0, 1, 0),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.35,
				Text = def[2],
				TextColor3 = def[3],
				TextSize = 11,
				FontFace = sans(),
				LayoutOrder = i,
			}, chipRow)
			corner(chip, 10)
			padding(chip, 0, 8, 0, 8)
		end
	end

	task.spawn(function()
		if hasFS and getcustomasset and settings.hubThumbs and imgUrl and imgUrl ~= "" then
			local path = THUMBS_DIR
			pcall(function()
				if not isfolder(path) then
					makefolder(path)
				end
			end)
			local filePath = path .. "/" .. UI.hubInfo.thumbName(imgUrl)
			pcall(function()
				if isfile(filePath) then
					gameImage.Image = getcustomasset(filePath)
				else
					local ok, data = pcall(function()
						return game:HttpGet(imgUrl)
					end)
					if ok and type(data) == "string" and #data > 64 then
						writefile(filePath, data)
						if gameImage.Parent and isfile(filePath) then
							gameImage.Image = getcustomasset(filePath)
						end
					end
				end
			end)
		end
	end)

	local header = new("Frame", { Size = UDim2.new(1, 0, 0, 36), Position = UDim2.new(0, 0, 0, 126), BackgroundTransparency = 1 }, tile)
	padding(header, 0, 12, 0, 12)
	new("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = titleText,
		TextColor3 = C.text,
		TextSize = 16,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, header)

	local descFrame = new("Frame", { Size = UDim2.new(1, 0, 0, 44), Position = UDim2.new(0, 0, 0, 162), BackgroundTransparency = 1 }, tile)
	padding(descFrame, 0, 12, 0, 12)
	new("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = (type(info.views) == "number" or type(info.executes) == "number")
				and (descText .. "\n" .. UI.hubInfo.count(info.views) .. " views  -  " .. UI.hubInfo.count(info.executes) .. " runs")
			or descText,
		TextColor3 = C.sub,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Regular),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, descFrame)

	local function tileButton(text, icon, pos, size, primary, filled)
		local b = new("ImageButton", {
			Size = size,
			Position = pos,
			BackgroundTransparency = 0.6,
			BackgroundColor3 = primary and accent() or C.dim,
			AutoButtonColor = false,
		}, tile)
		corner(b, 8)
		local holder = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, b)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, holder)
		local ic = newIcon(holder, icon, filled, 18, C.text)
		ic.LayoutOrder = 1
		local lbl = new("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = text,
			TextColor3 = C.text,
			TextSize = 14,
			FontFace = sans(),
			LayoutOrder = 2,
		}, holder)
		if primary then
			accentize(b)
		end
		b.MouseEnter:Connect(function()
			tweenService:Create(b, TweenInfo.new(0.2), { BackgroundColor3 = primary and lighten(accent()) or Color3.fromRGB(45, 45, 45) }):Play()
		end)
		b.MouseLeave:Connect(function()
			tweenService:Create(b, TweenInfo.new(0.2), { BackgroundColor3 = primary and accent() or C.dim }):Play()
		end)
		return b, lbl
	end
	local execBtn, execLabel = tileButton("Execute", { "play-small" }, UDim2.new(0, 12, 1, -48), UDim2.new(0.5, -18, 0, 36), true, true)
	local editBtn = tileButton("Edit", { "pencil" }, UDim2.new(0.5, 6, 1, -48), UDim2.new(0.5, -18, 0, 36), false, false)
	local armed = 0
	execBtn.MouseButton1Click:Connect(function()
		armed += 1
		local mine = armed
		if settings.confirmHub and execLabel.Text ~= "Confirm?" then
			execLabel.Text = "Confirm?"
			task.delay(2.5, function()
				if armed == mine and execLabel.Parent then
					execLabel.Text = "Execute"
				end
			end)
			return
		end
		execLabel.Text = "Execute"
		runSource(scriptSource, titleText, { scan = true })
	end)
	editBtn.MouseButton1Click:Connect(function()
		addTab(titleText, scriptSource)
		if goToPage then
			goToPage("Executor")
		end
	end)

	local open = new("TextButton", {
		Name = "TileOpen",
		Size = UDim2.new(1, 0, 1, -56),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 5,
	}, tile)
	open.MouseEnter:Connect(function()
		tweenService:Create(tile, TweenInfo.new(0.15), { BackgroundColor3 = lighten(C.card) }):Play()
	end)
	open.MouseLeave:Connect(function()
		tweenService:Create(tile, TweenInfo.new(0.15), { BackgroundColor3 = C.card }):Play()
	end)
	open.MouseButton1Click:Connect(function()
		local ok, err = pcall(UI.hubDetail, info, gameImage.Image)
		if not ok then
			notify("Could not open script details: " .. tostring(err), "error")
		end
	end)

	tile.Parent = UI.hubScroll
end

local hubCategories = {
	{ name = "All", icon = { "grid" } },
	{ name = "This Game", icon = { "location-pin" }, thisGame = true },
	{ name = "Trending", icon = { "flame" }, trending = true },
	{ name = "Newest", icon = { "clock" }, params = "&sortBy=createdAt&order=desc" },
	{ name = "Most Viewed", icon = { "eye" }, params = "&sortBy=views&order=desc" },
	{ name = "Most Liked", icon = { "heart" }, params = "&sortBy=likeCount&order=desc" },
	{ name = "Universal", icon = { "globe-simplified" }, params = "&universal=1" },
	{ name = "Verified", icon = { "verified-check" }, params = "&verified=1" },
	{ name = "Free", icon = { "gift-box" }, params = "&mode=free" },
	{ name = "No Key", icon = { "key" }, params = "&key=0" },
	{ name = "Admin", icon = { "crown" }, query = "admin" },
	{ name = "ESP", icon = { "binoculars" }, query = "esp" },
	{ name = "Aimbot", icon = { "crosshairs" }, query = "aimbot" },
	{ name = "Fly", icon = { "paper-airplane" }, query = "fly" },
	{ name = "Auto Farm", icon = { "gear" }, query = "auto farm" },
	{ name = "Hubs", icon = { "squares-grid-plus" }, query = "hub" },
	{ name = "Teleport", icon = { "person-teleport" }, query = "teleport" },
}

local function hubUrl(query, cat, page)
	page = page or 1
	local max = "&max=" .. settings.hubMax
	local params = cat.params or ""
	local sort = UI.hub.sort()
	if sort.params ~= "" then
		params = params:gsub("&sortBy=[^&]*", ""):gsub("&order=[^&]*", "") .. sort.params
	end
	local catQuery = cat.query
	if cat.thisGame then
		catQuery = UI.hub.searchName()
	end
	local pageParam = page > 1 and ("&page=" .. page) or ""
	if query ~= "" then
		return "https://scriptblox.com/api/script/search?q=" .. httpService:UrlEncode(query) .. max .. params .. pageParam
	end
	if cat.trending then
		return "https://scriptblox.com/api/script/trending?max=" .. settings.hubMax
	end
	if catQuery then
		return "https://scriptblox.com/api/script/search?q=" .. httpService:UrlEncode(catQuery) .. max .. params .. pageParam
	end
	return "https://scriptblox.com/api/script/fetch?page=" .. page .. max .. params
end

function fetchScripts(query, page)
	page = page or 1
	local append = page > 1
	query = query or ""
	local M = UI.hubMore
	if append then
		M.show("loading")
	else
		lastQuery = query
		hubLoaded = true
		M.seen, M.loaded, M.page = {}, 0, 1
	end
	hubRequest += 1
	local myId = hubRequest
	local cat = hubCategories[settings.hubCategory] or hubCategories[1]
	if not append then
		clearHub()
		UI.hubStatus.Text = "Loading..."
		if cat.thisGame and game.PlaceId == 0 then
			UI.hubStatus.Text = "Join a game first"
			return
		end
	end
	task.spawn(function()
		local ok, response = pcall(function()
			return game:HttpGet(hubUrl(query, cat, page))
		end)
		if myId ~= hubRequest or not running then
			return
		end
		if not ok or not response then
			if append then
				M.show("retry")
			else
				UI.hubStatus.Text = "Request failed"
			end
			notify("Script Hub request failed", "error")
			return
		end
		local okDecode, decoded = pcall(function()
			return httpService:JSONDecode(response)
		end)
		local result = okDecode and type(decoded) == "table" and decoded.result
		local list = type(result) == "table" and (result.scripts or (result[1] and result))
		if not list then
			if append then
				M.remove()
			else
				UI.hubStatus.Text = "No results"
			end
			return
		end
		if append then
			M.remove()
		end
		local shown = 0
		for _, s in ipairs(list) do
			if myId ~= hubRequest or not running then
				return
			end
			local id = s._id or s.slug
			local skip = (settings.hideKey and s.key == true) or (settings.hidePatched and s.isPatched == true) or (settings.verifiedOnly and s.verified == false)
			if cat.thisGame and not UI.hub.matches(s) then
				skip = true
			end
			if id then
				if M.seen[id] then
					skip = true
				end
				M.seen[id] = true
			end
			if not skip then
				local gameName, gameId = "Universal", ""
				if type(s.game) == "table" then
					gameName = s.game.name or gameName
					gameId = s.game.gameId or ""
				end
				local imgUrl = UI.hubInfo.imageUrl(s)
				createScriptTile(s.title or "Unknown Script", gameName, gameId, imgUrl, s.script or "", s)
				shown += 1
				if shown % 10 == 0 then
					task.wait()
				end
			end
		end
		M.loaded += shown
		M.page = page
		UI.hubStatus.Text = M.loaded == 0 and (cat.thisGame and ("No scripts found for " .. UI.hub.gameName()) or "No results") or ""
		local pageable = not (cat.trending and query == "")
		local more = false
		if pageable then
			if type(result.nextPage) == "number" then
				more = true
			elseif type(result.totalPages) == "number" then
				more = page < result.totalPages
			else
				more = #list >= settings.hubMax
			end
		end
		if cat.thisGame and more and M.loaded < 8 and page < 8 then
			UI.hubStatus.Text = M.loaded == 0 and "Searching more pages..." or ""
			fetchScripts(query, page + 1)
			return
		end
		if more then
			M.show("ready")
		else
			M.remove()
		end
	end)
end

function UI.hubMore.load()
	local M = UI.hubMore
	if M.state == "loading" then
		return
	end
	fetchScripts(lastQuery, M.page + 1)
end

local hubChips = {}
local function refreshChips()
	for i, chip in ipairs(hubChips) do
		local sel = i == settings.hubCategory
		chip.btn.BackgroundColor3 = sel and accent() or C.card
		chip.btn.BackgroundTransparency = sel and 0.2 or 0.4
		chip.icon.FontFace = iconFont(sel)
	end
end
for i, cat in ipairs(hubCategories) do
	local btn = new("TextButton", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 0, 34),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.4,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = i,
	}, UI.hubCats)
	corner(btn, 17)
	local holder = new("Frame", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), BackgroundTransparency = 1 }, btn)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, holder)
	padding(holder, 0, 14, 0, 14)
	local ic = newIcon(holder, cat.icon, false, 16, C.text)
	ic.LayoutOrder = 1
	new("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = cat.name,
		TextColor3 = C.text,
		TextSize = 14,
		FontFace = sans(),
		LayoutOrder = 2,
	}, holder)
	btn.MouseButton1Click:Connect(function()
		setSetting("hubCategory", i)
		fetchScripts(UI.searchBox.Text)
	end)
	hubChips[i] = { btn = btn, icon = ic }
end
bind("hubCategory", refreshChips)
bind("accent", refreshChips, true)

bind("hubSort", UI.hub.refreshSort)
bind("accent", UI.hub.refreshSort, true)

UI.hub.sortBtn.MouseButton1Click:Connect(function()
	local options = {}
	for i, s in ipairs(UI.hub.sorts) do
		options[i] = { label = s.name, value = i }
	end
	ov.dropdown(UI.hub.sortBtn, options, settings.hubSort, function(value)
		setSetting("hubSort", value)
		fetchScripts(UI.searchBox.Text)
	end, { minWidth = 220 })
end)

UI.hub.refreshBtn.MouseButton1Click:Connect(function()
	UI.hub.game.name = nil
	UI.hub.refreshIcon.Rotation = 0
	tweenService:Create(UI.hub.refreshIcon, TweenInfo.new(0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Rotation = 360 }):Play()
	fetchScripts(UI.searchBox.Text)
end)

UI.searchBox.FocusLost:Connect(function()
	if UI.searchBox.Text ~= lastQuery then
		fetchScripts(UI.searchBox.Text)
	end
end)

UI.hubInfo = {}

function UI.hubInfo.count(n)
	if type(n) ~= "number" then
		return "-"
	end
	if n >= 1000000 then
		return string.format("%.1fM", n / 1000000)
	elseif n >= 10000 then
		return string.format("%.1fK", n / 1000)
	end
	local s = tostring(math.floor(n))
	while true do
		local r, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
		s = r
		if k == 0 then
			break
		end
	end
	return s
end

function UI.hubInfo.stamp(iso)
	if type(iso) ~= "string" or iso == "" then
		return nil
	end
	local ok, text = pcall(function()
		local dt = DateTime.fromIsoDate(iso)
		if not dt then
			error("bad date")
		end
		local day = dt:FormatUniversalTime("D MMM YYYY", "en-us")
		local diff = os.time() - dt.UnixTimestamp
		local ago
		if diff < 90 then
			ago = "just now"
		elseif diff < 5400 then
			ago = math.floor(diff / 60 + 0.5) .. "m ago"
		elseif diff < 129600 then
			ago = math.floor(diff / 3600 + 0.5) .. "h ago"
		elseif diff < 86400 * 60 then
			ago = math.floor(diff / 86400 + 0.5) .. "d ago"
		elseif diff < 86400 * 730 then
			ago = math.floor(diff / 86400 / 30 + 0.5) .. "mo ago"
		else
			ago = math.floor(diff / 86400 / 365 + 0.5) .. "y ago"
		end
		return day .. "  (" .. ago .. ")"
	end)
	if ok and type(text) == "string" then
		return text
	end
	return iso:sub(1, 10)
end

function UI.hubInfo.name(v)
	if type(v) == "string" and v ~= "" then
		return v
	end
	if type(v) == "table" then
		local n = v.username or v.name or v.displayName
		if type(n) == "string" and n ~= "" then
			return n
		end
	end
	return nil
end

function UI.hubInfo.tags(v)
	if type(v) ~= "table" then
		return nil
	end
	local out = {}
	for _, t in ipairs(v) do
		local n = UI.hubInfo.name(t)
		if n then
			out[#out + 1] = n
		end
	end
	if #out == 0 then
		return nil
	end
	return table.concat(out, ", ")
end

function UI.hubInfo.imageUrl(s)
	local pick
	if type(s) == "table" then
		local own = s.image
		local fromGame = type(s.game) == "table" and s.game.imageUrl or nil
		if type(own) == "string" and own ~= "" then
			pick = own
		elseif type(fromGame) == "string" and fromGame ~= "" then
			pick = fromGame
		end
	end
	if not pick then
		return ""
	end
	if pick:sub(1, 4) == "http" then
		return pick
	end
	return "https://scriptblox.com" .. (pick:sub(1, 1) == "/" and "" or "/") .. pick
end

function UI.hubInfo.thumbName(url)
	local hash = 5381
	for i = 1, #url do
		hash = (hash * 33 + string.byte(url, i)) % 4294967296
	end
	local readable = string.sub((string.gsub(string.gsub(url, "^https?://[^/]+", ""), "[^%w]", "_")), -48)
	return readable .. "_" .. string.format("%08x", hash) .. ".png"
end

function UI.hubDetail(info, thumb)
	info = type(info) == "table" and info or {}
	local I = UI.hubInfo
	local title = tostring(info.title or "Unknown Script")
	local source = type(info.script) == "string" and info.script or ""
	local gameInfo = type(info.game) == "table" and info.game or {}
	local universal = info.isUniversal == true or (info.game == nil)
	local gameName = universal and "Universal" or tostring(gameInfo.name or "Unknown game")
	local gameId = gameInfo.gameId ~= nil and tostring(gameInfo.gameId) or nil
	local slug = type(info.slug) == "string" and info.slug or nil
	local keyLink = type(info.keyLink) == "string" and info.keyLink ~= "" and info.keyLink or nil
	local forThisGame = false
	if gameId and not universal then
		forThisGame = gameId == tostring(game.GameId) or gameId == tostring(game.PlaceId)
	end

	local panel = ov.panel(620, 560)
	local box = panel.box
	local ACTION_H = 100

	local body = new("ScrollingFrame", {
		Name = "DetailBody",
		Size = UDim2.new(1, 0, 1, -ACTION_H),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Color3.fromRGB(150, 150, 165),
		ScrollBarImageTransparency = 0.45,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, box)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 14) }, body)
	padding(body, 0, 20, 16, 20)
	local order = 0
	local function nextOrder()
		order += 1
		return order
	end

	local banner = new("Frame", {
		Name = "Banner",
		Size = UDim2.new(1, 0, 0, 140),
		BackgroundColor3 = C.dark,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = nextOrder(),
	}, body)
	corner(banner, 10)
	local art = new("ImageLabel", {
		Name = "Art",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		Image = type(thumb) == "string" and thumb or "",
	}, banner)
	new("Frame", {
		Name = "Fade",
		Size = UDim2.new(1, 0, 0, 44),
		Position = UDim2.new(0, 0, 1, -44),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
	}, banner)
	new("TextLabel", {
		Name = "GameLabel",
		Size = UDim2.new(1, -24, 0, 24),
		Position = UDim2.new(0, 12, 1, -32),
		BackgroundTransparency = 1,
		Text = gameName,
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 15,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, banner)

	new("TextLabel", {
		Name = "Title",
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		Text = title,
		TextColor3 = C.text,
		TextSize = 22,
		FontFace = sans(),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = nextOrder(),
	}, body)

	local badges = new("Frame", {
		Name = "Badges",
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
	}, body)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Wraps = true,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
	}, badges)
	local badgeCount = 0
	local function pill(text, color)
		badgeCount += 1
		local p = new("Frame", {
			Name = "Badge",
			AutomaticSize = Enum.AutomaticSize.XY,
			Size = UDim2.new(0, 0, 0, 24),
			BackgroundColor3 = color,
			BackgroundTransparency = 0.78,
			BorderSizePixel = 0,
			LayoutOrder = badgeCount,
		}, badges)
		corner(p, 12)
		padding(p, 0, 10, 0, 10)
		new("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = text,
			TextColor3 = color,
			TextSize = 12,
			FontFace = sans(),
		}, p)
	end
	local GREEN, AMBER, RED, BLUE, GREY = Color3.fromRGB(90, 210, 130), Color3.fromRGB(245, 185, 70), Color3.fromRGB(240, 95, 95), Color3.fromRGB(110, 170, 255), Color3.fromRGB(175, 178, 190)
	pill(info.verified == true and "Verified" or "Unverified", info.verified == true and GREEN or GREY)
	pill(info.key == true and "Key required" or "No key", info.key == true and AMBER or GREEN)
	pill(tostring(info.scriptType) == "paid" and "Paid" or "Free", tostring(info.scriptType) == "paid" and AMBER or GREEN)
	pill(universal and "Universal" or "Game specific", BLUE)
	if forThisGame then
		pill("Made for this game", GREEN)
	end
	if info.isHub == true then
		pill("Hub", BLUE)
	end
	if info.isPatched == true then
		pill("Patched", RED)
	end

	local stats = new("Frame", { Name = "Stats", Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1, LayoutOrder = nextOrder() }, body)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, stats)
	local statLabels = {}
	local lineCount = 1
	for _ in source:gmatch("\n") do
		lineCount += 1
	end
	for i, def in ipairs({
		{ "views", "Views", I.count(info.views) },
		{ "executes", "Executes", I.count(info.executes) },
		{ "likes", "Likes", "..." },
		{ "dislikes", "Dislikes", "..." },
		{ "lines", "Lines", source == "" and "-" or I.count(lineCount) },
	}) do
		local cell = new("Frame", {
			Name = "Stat_" .. def[1],
			Size = UDim2.new(0.2, -7, 1, 0),
			BackgroundColor3 = C.card,
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			LayoutOrder = i,
		}, stats)
		corner(cell, 8)
		statLabels[def[1]] = new("TextLabel", {
			Name = "Value",
			Size = UDim2.new(1, 0, 0, 30),
			Position = UDim2.new(0, 0, 0, 8),
			BackgroundTransparency = 1,
			Text = def[3],
			TextColor3 = C.text,
			TextSize = 20,
			FontFace = sans(),
		}, cell)
		new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 16),
			Position = UDim2.new(0, 0, 0, 38),
			BackgroundTransparency = 1,
			Text = def[2],
			TextColor3 = C.sub,
			TextSize = 12,
			FontFace = sans(Enum.FontWeight.Regular),
		}, cell)
	end

	local facts = new("Frame", {
		Name = "Facts",
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
	}, body)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, facts)
	local factRows = {}
	local function setFact(key, value)
		local row = factRows[key]
		if not row then
			return
		end
		row.frame.Visible = value ~= nil
		if value ~= nil then
			row.value.Text = tostring(value)
		end
	end
	for i, def in ipairs({
		{ "author", "Author" },
		{ "published", "Published" },
		{ "updated", "Updated" },
		{ "bumped", "Last bumped" },
		{ "reviewed", "Reviewed" },
		{ "game", "Game" },
		{ "gameId", "Game ID" },
		{ "scriptId", "Script ID" },
		{ "tags", "Tags" },
		{ "keyLink", "Key link" },
	}) do
		local frame = new("Frame", {
			Name = "Fact_" .. def[1],
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
			Visible = false,
			LayoutOrder = i,
		}, facts)
		new("TextLabel", {
			Size = UDim2.new(0, 110, 0, 20),
			BackgroundTransparency = 1,
			Text = def[2],
			TextColor3 = C.sub,
			TextSize = 13,
			FontFace = sans(Enum.FontWeight.Regular),
			TextXAlignment = Enum.TextXAlignment.Left,
		}, frame)
		local value = new("TextLabel", {
			Name = "Value",
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, -118, 0, 20),
			Position = UDim2.new(0, 118, 0, 0),
			BackgroundTransparency = 1,
			Text = "",
			TextColor3 = C.text,
			TextSize = 13,
			FontFace = sans(),
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		}, frame)
		factRows[def[1]] = { frame = frame, value = value }
	end
	setFact("author", I.name(info.owner))
	setFact("published", I.stamp(info.createdAt))
	setFact("updated", I.stamp(info.updatedAt))
	setFact("bumped", I.stamp(info.lastBump))
	setFact("reviewed", I.stamp(info.reviewedAt))
	setFact("game", gameName)
	setFact("gameId", (gameId and not universal) and gameId or nil)
	setFact("scriptId", info._id)
	setFact("keyLink", keyLink)

	local aboutHead = new("TextLabel", {
		Name = "AboutHead",
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = "About",
		TextColor3 = C.text,
		TextSize = 15,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = false,
		LayoutOrder = nextOrder(),
	}, body)
	local about = new("TextLabel", {
		Name = "About",
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = C.sub,
		TextSize = 13,
		FontFace = sans(Enum.FontWeight.Regular),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Visible = false,
		LayoutOrder = nextOrder(),
	}, body)
	local function setAbout(text)
		if type(text) == "string" and text:match("%S") then
			aboutHead.Visible = true
			about.Visible = true
			about.Text = text
		end
	end
	setAbout(info.features)

	new("TextLabel", {
		Name = "CodeHead",
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = "Code preview",
		TextColor3 = C.text,
		TextSize = 15,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = nextOrder(),
	}, body)
	local codeBox = new("Frame", {
		Name = "Code",
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundColor3 = C.dark,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(),
	}, body)
	corner(codeBox, 8)
	padding(codeBox, 10, 12, 10, 12)
	local previewLabel = new("TextLabel", {
		Name = "Preview",
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = C.text,
		TextSize = 12,
		FontFace = MONO,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, codeBox)
	local function applySource()
		local preview = source:sub(1, 2400)
		if #source > 2400 then
			preview = preview .. "\n... (" .. I.count(#source - 2400) .. " more characters)"
		end
		if source == "" then
			preview = "-- no source returned by ScriptBlox"
		end
		previewLabel.Text = preview
		local total = 1
		for _ in source:gmatch("\n") do
			total += 1
		end
		statLabels.lines.Text = source == "" and "-" or I.count(total)
	end
	applySource()

	local bar = new("Frame", {
		Name = "Actions",
		Size = UDim2.new(1, 0, 0, ACTION_H),
		Position = UDim2.new(0, 0, 1, -ACTION_H),
		BackgroundColor3 = Color3.new(0.085, 0.085, 0.105),
		BorderSizePixel = 0,
	}, box)
	padding(bar, 12, 20, 12, 20)
	new("UIGridLayout", {
		CellSize = UDim2.new(0.25, -6, 0, 34),
		CellPadding = UDim2.new(0, 8, 0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, bar)
	local actionOrder = 0
	local function action(text, icon, primary, onClick)
		actionOrder += 1
		local b, _, lbl = iconBtn(text, icon, 120, bar, 34, primary)
		b.Name = "Action_" .. text:gsub("%s", "")
		b.LayoutOrder = actionOrder
		if primary then
			accentize(b)
			b.BackgroundTransparency = 0.1
		end
		b.MouseButton1Click:Connect(function()
			onClick(b, lbl)
		end)
		return b, lbl
	end
	local function armedAction(text, icon, primary, confirmText, needsConfirm, onClick)
		local armed = 0
		return action(text, icon, primary, function(_, lbl)
			armed += 1
			local mine = armed
			if needsConfirm() and lbl and lbl.Text ~= confirmText then
				lbl.Text = confirmText
				task.delay(2.5, function()
					if armed == mine and lbl.Parent then
						lbl.Text = text
					end
				end)
				return
			end
			if lbl then
				lbl.Text = text
			end
			onClick()
		end)
	end
	local function copy(value, what)
		if setclipboard and value and value ~= "" then
			pcall(setclipboard, tostring(value))
			notify(what .. " copied", "success")
		elseif value and value ~= "" then
			notify("setclipboard is not supported by your executor", "warn")
		else
			notify("Nothing to copy", "warn")
		end
	end

	armedAction("Execute", { "play-small" }, true, "Confirm?", function()
		return settings.confirmHub == true
	end, function()
		if source == "" then
			notify("This script has no source to run", "warn")
			return
		end
		runSource(source, title, { scan = true })
	end)
	action("Edit", { "pencil" }, false, function()
		panel.close()
		addTab(title, source)
		if goToPage then
			goToPage("Executor")
		end
	end)
	action("Copy Script", { "stacked-squares-plus", "clipboard-pencil" }, false, function()
		copy(source, "Script")
	end)
	action("Pin Quick", { "pin" }, false, function()
		if source == "" then
			notify("This script has no source to pin", "warn")
			return
		end
		local list = settings.pinned
		for _, p in ipairs(list) do
			if type(p) == "table" and p.name == title and p.source == source then
				notify("'" .. title .. "' is already pinned", "info")
				return
			end
		end
		table.insert(list, { name = title, source = source })
		setSetting("pinned", list)
		rebuildQuick()
		notify("Pinned '" .. title .. "' to Quick Scripts", "success")
	end)
	if slug then
		action("Copy Link", { "chain-link" }, false, function()
			copy("https://scriptblox.com/script/" .. slug, "Link")
		end)
	end
	local keyBtn
	if info.key == true or keyLink then
		keyBtn = action("Key Link", { "key" }, false, function()
			copy(keyLink, "Key link")
		end)
	end
	local placeNumber = gameId and tonumber(gameId)
	if placeNumber and not universal and not forThisGame then
		armedAction("Join Game", { "person-teleport" }, false, "Confirm?", function()
			return true
		end, function()
			local ok, err = pcall(function()
				game:GetService("TeleportService"):Teleport(placeNumber)
			end)
			if ok then
				notify("Teleporting to " .. gameName .. "...", "info")
			else
				notify("Teleport failed: " .. tostring(err), "error")
			end
		end)
	end
	action("Close", { "x" }, false, panel.close)

	local closeX = new("TextButton", {
		Name = "CloseX",
		Size = UDim2.fromOffset(30, 30),
		Position = UDim2.new(1, -42, 0, 10),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		AutoButtonColor = false,
		Text = "",
	}, box)
	corner(closeX, 15)
	local xi = newIcon(closeX, { "x" }, false, 16, Color3.new(1, 1, 1))
	xi.AnchorPoint = Vector2.new(0.5, 0.5)
	xi.Position = UDim2.new(0.5, 0, 0.5, 0)
	closeX.MouseButton1Click:Connect(panel.close)

	panel.show()

	if slug then
		task.spawn(function()
			local ok, response = pcall(function()
				return game:HttpGet("https://scriptblox.com/api/script/" .. slug)
			end)
			if not panel.isOpen() then
				return
			end
			local decoded = ok and select(2, pcall(function()
				return httpService:JSONDecode(response)
			end))
			local d = type(decoded) == "table" and (decoded.script or (type(decoded.result) == "table" and decoded.result.script))
			if type(d) ~= "table" then
				statLabels.likes.Text = "-"
				statLabels.dislikes.Text = "-"
				return
			end
			statLabels.likes.Text = I.count(d.likeCount)
			statLabels.dislikes.Text = I.count(d.dislikeCount)
			if source == "" and type(d.script) == "string" and d.script ~= "" then
				source = d.script
				applySource()
			end
			setFact("author", I.name(d.owner) or I.name(info.owner))
			setFact("updated", I.stamp(d.updatedAt))
			setFact("tags", I.tags(d.tags))
			if type(d.reviewed) == "table" then
				local who = I.name(d.reviewed.by) or I.name(d.reviewed.user) or I.name(d.reviewed)
				local when = I.stamp(d.reviewed.at or d.reviewed.date or d.reviewed.reviewedAt)
				setFact("reviewed", who and (when and (who .. "  -  " .. when) or who) or when)
			end
			if type(d.keyLink) == "string" and d.keyLink ~= "" then
				keyLink = d.keyLink
				setFact("keyLink", keyLink)
			end
			setAbout(d.features)
		end)
	end
	return panel
end

UI.playersPage = new("Frame", { Name = "PlayersPage", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false }, UI.pageContainer)

local localPlayer = players.LocalPlayer
local plRows, plSelected = {}, nil
plSpectating, plFollowing, plFollowToken, plAllHighlight = nil, nil, 0, false
local plHighlights, plHlConns = {}, {}
local plActionButtons = {}
local hlFolder = new("Folder", { Name = "EchelonOSHighlights" }, coreGui)

hlColorOptions = {
	{ label = "Accent", value = 1 },
	{ label = "Red", value = 2, color = Color3.fromRGB(235, 64, 82) },
	{ label = "Green", value = 3, color = Color3.fromRGB(46, 204, 113) },
	{ label = "Blue", value = 4, color = Color3.fromRGB(70, 130, 255) },
	{ label = "Yellow", value = 5, color = Color3.fromRGB(255, 200, 40) },
	{ label = "White", value = 6, color = Color3.fromRGB(255, 255, 255) },
}
function hlColor()
	local o = hlColorOptions[settings.hlColor]
	return (o and o.color) or accent()
end

local function charOf(p)
	return p and p.Character
end
local function rootOf(p)
	local c = charOf(p)
	return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso"))
end
local function humOf(p)
	local c = charOf(p)
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function distanceTo(p)
	local a, b = rootOf(localPlayer), rootOf(p)
	if a and b then
		return (a.Position - b.Position).Magnitude
	end
	return nil
end
function copyText(s, what)
	if setclipboard then
		pcall(setclipboard, tostring(s))
		notify("Copied " .. what, "success")
	else
		notify("setclipboard is not supported by your executor", "warn")
	end
end
local function needOther(p)
	if p == localPlayer then
		notify("That's you", "warn")
		return false
	end
	return true
end

local plSearchFrame = new("Frame", {
	Position = UDim2.new(0, 24, 0, 16),
	Size = UDim2.new(0, 208, 0, 40),
	BackgroundColor3 = C.card,
}, UI.playersPage)
corner(plSearchFrame, 8)
local plSearchIcon = newIcon(plSearchFrame, { "magnifying-glass" }, false, 18, C.sub)
plSearchIcon.Position = UDim2.new(0, 10, 0.5, -11)
UI.plSearch = new("TextBox", {
	Position = UDim2.new(0, 38, 0, 0),
	Size = UDim2.new(1, -46, 1, 0),
	BackgroundTransparency = 1,
	Text = "",
	PlaceholderText = "Search players...",
	PlaceholderColor3 = C.sub,
	TextColor3 = C.text,
	TextSize = 15,
	FontFace = sans(Enum.FontWeight.Regular),
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
}, plSearchFrame)

plRefreshBtn = iconBtn("", { "arrow-rotate-right" }, 40, UI.playersPage, 40, false)
plRefreshBtn.Position = UDim2.new(0, 240, 0, 16)
plEspBtn, plEspIcon = iconBtn("", { "eye" }, 40, UI.playersPage, 40, false)
plEspBtn.Position = UDim2.new(0, 288, 0, 16)

UI.plList = new("ScrollingFrame", {
	Position = UDim2.new(0, 24, 0, 64),
	Size = UDim2.new(0, 304, 1, -88),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, UI.playersPage)
corner(UI.plList, 8)
padding(UI.plList, 6, 6, 6, 6)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, UI.plList)

UI.plPanel = new("Frame", {
	Position = UDim2.new(0, 344, 0, 16),
	Size = UDim2.new(1, -368, 1, -40),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
}, UI.playersPage)
corner(UI.plPanel, 8)
UI.plEmpty = new("TextLabel", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "Select a player from the list",
	TextColor3 = C.sub,
	TextSize = 16,
	FontFace = sans(),
}, UI.plPanel)
UI.plContent = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false }, UI.plPanel)
UI.plAvatar = new("ImageLabel", {
	Position = UDim2.new(0, 16, 0, 16),
	Size = UDim2.fromOffset(96, 96),
	BackgroundColor3 = C.dark,
	BorderSizePixel = 0,
}, UI.plContent)
corner(UI.plAvatar, 12)
local function plLabel(y, size, color, weight)
	return new("TextLabel", {
		Position = UDim2.new(0, 128, 0, y),
		Size = UDim2.new(1, -144, 0, size + 6),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = color,
		TextSize = size,
		FontFace = sans(weight),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, UI.plContent)
end
UI.plName = plLabel(16, 22, C.text, Enum.FontWeight.Bold)
UI.plUser = plLabel(46, 14, C.sub, Enum.FontWeight.Medium)
UI.plId = plLabel(68, 14, C.sub, Enum.FontWeight.Medium)
UI.plAge = plLabel(90, 14, C.sub, Enum.FontWeight.Medium)

local plInfo = {}
local function infoCell(col, row, title)
	local x = 16 + col * 152
	local y = 124 + row * 36
	new("TextLabel", {
		Position = UDim2.new(0, x, 0, y),
		Size = UDim2.new(0, 148, 0, 14),
		BackgroundTransparency = 1,
		Text = title,
		TextColor3 = C.sub,
		TextSize = 11,
		FontFace = sans(Enum.FontWeight.Medium),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, UI.plContent)
	return new("TextLabel", {
		Position = UDim2.new(0, x, 0, y + 14),
		Size = UDim2.new(0, 148, 0, 18),
		BackgroundTransparency = 1,
		Text = "-",
		TextColor3 = C.text,
		TextSize = 14,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, UI.plContent)
end
plInfo.team = infoCell(0, 0, "TEAM")
plInfo.health = infoCell(1, 0, "HEALTH")
plInfo.distance = infoCell(2, 0, "DISTANCE")
plInfo.tool = infoCell(0, 1, "EQUIPPED")
plInfo.speed = infoCell(1, 1, "WALK SPEED")
plInfo.status = infoCell(2, 1, "STATUS")

UI.plActions = new("ScrollingFrame", {
	Position = UDim2.new(0, 16, 0, 204),
	Size = UDim2.new(1, -32, 1, -216),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 0,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, UI.plContent)
new("UIGridLayout", {
	CellSize = UDim2.fromOffset(142, 38),
	CellPadding = UDim2.fromOffset(8, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, UI.plActions)

function setHighlight(p, on)
	local existing = plHighlights[p]
	if on then
		if existing then
			return
		end
		local h = new("Highlight", {
			FillColor = hlColor(),
			FillTransparency = settings.hlFill,
			OutlineColor = Color3.new(1, 1, 1),
			DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			Adornee = p.Character,
		}, hlFolder)
		plHighlights[p] = h
		plHlConns[p] = p.CharacterAdded:Connect(function(c)
			if plHighlights[p] then
				plHighlights[p].Adornee = c
			end
		end)
	elseif existing then
		existing:Destroy()
		plHighlights[p] = nil
		if plHlConns[p] then
			plHlConns[p]:Disconnect()
			plHlConns[p] = nil
		end
	end
end
local function refreshHighlightStyle()
	for _, h in pairs(plHighlights) do
		h.FillColor = hlColor()
		h.FillTransparency = settings.hlFill
	end
end
bind("hlColor", refreshHighlightStyle, true)
bind("hlFill", refreshHighlightStyle, true)

function stopSpectate()
	plSpectating = nil
	local cam = workspace.CurrentCamera
	local h = humOf(localPlayer)
	if cam and h then
		cam.CameraSubject = h
	end
end
local function startSpectate(p)
	local h = humOf(p)
	if not h then
		notify(p.DisplayName .. " has no character right now", "warn")
		return
	end
	plSpectating = p
	workspace.CurrentCamera.CameraSubject = h
end
track(runService.Heartbeat:Connect(function()
	if plSpectating then
		local h = humOf(plSpectating)
		local cam = workspace.CurrentCamera
		if h and cam and cam.CameraSubject ~= h then
			cam.CameraSubject = h
		end
	end
end))

function stopFollow()
	plFollowToken += 1
	plFollowing = nil
end
local function startFollow(p)
	plFollowToken += 1
	local mine = plFollowToken
	plFollowing = p
	task.spawn(function()
		while running and plFollowing == p and plFollowToken == mine do
			local me, them, hum = rootOf(localPlayer), rootOf(p), humOf(localPlayer)
			if me and them and hum then
				if (me.Position - them.Position).Magnitude > settings.followDistance then
					hum:MoveTo(them.Position)
				end
			end
			task.wait(0.15)
		end
	end)
end

function setAllHighlights(on)
	plAllHighlight = on
	for _, p in ipairs(players:GetPlayers()) do
		if p ~= localPlayer then
			setHighlight(p, on)
		end
	end
	plEspIcon.FontFace = iconFont(on)
	plEspBtn.BackgroundColor3 = on and accent() or C.card
end

onCleanup(function()
	stopFollow()
	stopSpectate()
	for _, c in pairs(plHlConns) do
		c:Disconnect()
	end
	hlFolder:Destroy()
end)

function updateActionStates()
	for _, a in ipairs(plActionButtons) do
		if a.active then
			local on = plSelected ~= nil and a.active(plSelected)
			a.btn.BackgroundColor3 = on and accent() or C.card
			a.btn.BackgroundTransparency = on and 0.35 or 0.3
			a.icon.FontFace = iconFont(on)
		end
	end
end

local function updatePanel()
	local p = plSelected
	if not p then
		return
	end
	local hum = humOf(p)
	local d = distanceTo(p)
	UI.plName.Text = UI.stream.player(p, p.DisplayName)
	UI.plUser.Text = UI.stream.player(p, "@" .. p.Name)
	UI.plId.Text = UI.stream.player(p, "User ID: " .. p.UserId)
	UI.plAvatar.ImageTransparency = UI.stream.hides(p) and 1 or 0
	UI.plAge.Text = "Account age: " .. p.AccountAge .. " days"
	plInfo.team.Text = p.Team and p.Team.Name or "None"
	plInfo.health.Text = hum and (math.floor(hum.Health) .. " / " .. math.floor(hum.MaxHealth)) or "N/A"
	plInfo.distance.Text = d and (math.floor(d) .. " studs") or "N/A"
	local tool = p.Character and p.Character:FindFirstChildOfClass("Tool")
	plInfo.tool.Text = tool and tool.Name or "None"
	plInfo.speed.Text = hum and tostring(math.floor(hum.WalkSpeed)) or "N/A"
	plInfo.status.Text = (hum and hum.Health > 0) and "Alive" or "No character"
end

function styleRows()
	for p, r in pairs(plRows) do
		local sel = p == plSelected
		r.row.BackgroundColor3 = sel and accent() or C.dim
		r.row.BackgroundTransparency = sel and 0.45 or 0.4
	end
end

local function selectPlayer(p)
	plSelected = p
	UI.plEmpty.Visible = p == nil
	UI.plContent.Visible = p ~= nil
	if p then
		UI.plAvatar.Image = string.format("rbxthumb://type=AvatarBust&id=%d&w=150&h=150", p.UserId)
		updatePanel()
	end
	updateActionStates()
	styleRows()
end

local function addAction(label, icon, fn, active)
	local b, ic = iconBtn(label, icon, 142, UI.plActions, 38, false, 13)
	b.LayoutOrder = #plActionButtons + 1
	local entry = { btn = b, icon = ic, active = active }
	table.insert(plActionButtons, entry)
	b.MouseButton1Click:Connect(function()
		if plSelected then
			fn(plSelected)
			updatePanel()
			updateActionStates()
		end
	end)
end

addAction("Teleport", { "person-teleport" }, function(p)
	if not needOther(p) then
		return
	end
	local me, them = rootOf(localPlayer), rootOf(p)
	if not me or not them then
		notify("One of you has no character", "warn")
		return
	end
	me.CFrame = them.CFrame * CFrame.new(0, 0, settings.tpOffset)
end)
addAction("Spectate", { "video-camera" }, function(p)
	if not needOther(p) then
		return
	end
	if plSpectating == p then
		stopSpectate()
	else
		startSpectate(p)
	end
end, function(p)
	return plSpectating == p
end)
addAction("Follow", { "person-walking" }, function(p)
	if not needOther(p) then
		return
	end
	if plFollowing == p then
		stopFollow()
	else
		startFollow(p)
	end
end, function(p)
	return plFollowing == p
end)
addAction("Highlight", { "paint-brush" }, function(p)
	setHighlight(p, plHighlights[p] == nil)
end, function(p)
	return plHighlights[p] ~= nil
end)
addAction("Inspect", { "person-magnifying-glass" }, function(p)
	local ok = pcall(function()
		guiService:InspectPlayerFromUserId(p.UserId)
	end)
	if not ok then
		notify("Could not open the inspect menu", "error")
	end
end)
addAction("Add Friend", { "person-plus" }, function(p)
	if not needOther(p) then
		return
	end
	local ok = pcall(function()
		starterGui:SetCore("PromptSendFriendRequest", p)
	end)
	if not ok then
		notify("Could not open the friend request prompt", "error")
	end
end)
addAction("Block", { "person-circle-slash" }, function(p)
	if not needOther(p) then
		return
	end
	local ok = pcall(function()
		starterGui:SetCore("PromptBlockPlayer", p)
	end)
	if not ok then
		notify("Could not open the block prompt", "error")
	end
end)
addAction("Copy Username", { "at-sign" }, function(p)
	copyText(p.Name, "username")
end)
addAction("Copy Display", { "person" }, function(p)
	copyText(p.DisplayName, "display name")
end)
addAction("Copy User ID", { "hashtag" }, function(p)
	copyText(p.UserId, "user ID")
end)
addAction("Copy Profile", { "chain-link" }, function(p)
	copyText("https://www.roblox.com/users/" .. p.UserId .. "/profile", "profile link")
end)
addAction("Copy Position", { "location-pin" }, function(p)
	local r = rootOf(p)
	if not r then
		notify("No character to read a position from", "warn")
		return
	end
	local v = r.Position
	copyText(string.format("%.1f, %.1f, %.1f", v.X, v.Y, v.Z), "position")
end)
addAction("Equipped Tool", { "backpack" }, function(p)
	local tool = p.Character and p.Character:FindFirstChildOfClass("Tool")
	notify(p.DisplayName .. ": " .. (tool and tool.Name or "no tool equipped"), "info", "backpack")
end)

local function makeRow(p)
	local row = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundColor3 = C.dim,
		BackgroundTransparency = 0.4,
		AutoButtonColor = false,
		Text = "",
	}, UI.plList)
	corner(row, 8)
	local avatar = new("ImageLabel", {
		Size = UDim2.fromOffset(40, 40),
		Position = UDim2.new(0, 6, 0.5, -20),
		BackgroundColor3 = C.dark,
		BorderSizePixel = 0,
		Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=48&h=48", p.UserId),
	}, row)
	corner(avatar, 20)
	local nameL = new("TextLabel", {
		Position = UDim2.new(0, 54, 0, 8),
		Size = UDim2.new(1, -124, 0, 18),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = C.text,
		TextSize = 14,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	local userL = new("TextLabel", {
		Position = UDim2.new(0, 54, 0, 27),
		Size = UDim2.new(1, -124, 0, 16),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = C.sub,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Medium),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	local distL = new("TextLabel", {
		Position = UDim2.new(1, -68, 0, 0),
		Size = UDim2.new(0, 62, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = C.sub,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Medium),
		TextXAlignment = Enum.TextXAlignment.Right,
	}, row)
	row.MouseButton1Click:Connect(function()
		selectPlayer(p)
	end)
	plRows[p] = { row = row, avatar = avatar, name = nameL, user = userL, dist = distL }
end

updatePlayers = function()
	local list = players:GetPlayers()
	local present = {}
	for _, p in ipairs(list) do
		present[p] = true
		if not plRows[p] then
			makeRow(p)
		end
	end
	for p, r in pairs(plRows) do
		if not present[p] then
			r.row:Destroy()
			plRows[p] = nil
			if plSelected == p then
				selectPlayer(nil)
			end
		end
	end
	local query = UI.plSearch.Text:lower()
	local entries = {}
	for _, p in ipairs(list) do
		local r = plRows[p]
		local dist = distanceTo(p)
		local suffix = p == localPlayer and " (You)" or ""
		r.name.Text = UI.stream.player(p, (settings.playerDisplayNames and p.DisplayName or p.Name) .. suffix)
		r.user.Text = UI.stream.player(p, settings.playerDisplayNames and ("@" .. p.Name) or ("ID " .. p.UserId))
		r.avatar.ImageTransparency = UI.stream.hides(p) and 1 or 0
		r.dist.Text = (settings.playerDistance and dist) and (math.floor(dist) .. " studs") or ""
		local match = query == "" or p.Name:lower():find(query, 1, true) or p.DisplayName:lower():find(query, 1, true)
		r.row.Visible = match and true or false
		entries[#entries + 1] = { p = p, dist = dist or math.huge }
	end
	local mode = settings.playerSort
	table.sort(entries, function(a, b)
		local aSelf, bSelf = a.p == localPlayer, b.p == localPlayer
		if aSelf ~= bSelf then
			return aSelf
		end
		if mode == 3 and a.dist ~= b.dist then
			return a.dist < b.dist
		end
		if mode == 2 then
			local x, y = a.p.DisplayName:lower(), b.p.DisplayName:lower()
			if x ~= y then
				return x < y
			end
		end
		return a.p.Name:lower() < b.p.Name:lower()
	end)
	for i, e in ipairs(entries) do
		plRows[e.p].row.LayoutOrder = i
	end
	if plSelected then
		updatePanel()
	end
	updateActionStates()
	styleRows()
end

end)()
local musicTracks, musicVisible, musicQueue, musicHistory, musicCurrent, musicFilter, musicLoadToken, musicAssets, musicRows, musicChips, musicSleepAt, musicSleepSong, musicSleepChoice, musicFavSet, musicAcc, musicSound, musicSpeeds, musicSleeps, musicPresets, fmtTime, targetVolume, rebuildFavSet, applyEffects, makeSlider, musicRefreshBtn, musicAddBtn, artTint, musicHeartBtn, musicHeartIcon, musicSeek, musicShuffleBtn, musicShuffleIcon, musicPrevBtn, musicBackBtn, musicFwdBtn, musicNextBtn, musicRepeatBtn, musicRepeatIcon, musicRepeatBadge, musicMuteBtn, musicMuteIcon
;(function()
UI.plSearch:GetPropertyChangedSignal("Text"):Connect(function()
	updatePlayers()
end)
plRefreshBtn.MouseButton1Click:Connect(function()
	updatePlayers()
	notify("Player list refreshed", "success")
end)
plEspBtn.MouseButton1Click:Connect(function()
	setAllHighlights(not plAllHighlight)
end)
UI.stream.hooks[#UI.stream.hooks + 1] = function()
	updatePlayers()
end

track(players.PlayerAdded:Connect(function(p)
	if plAllHighlight then
		task.defer(setHighlight, p, true)
	end
	task.delay(0.2, updatePlayers)
end))
track(players.PlayerRemoving:Connect(function(p)
	setHighlight(p, false)
	if plSpectating == p then
		stopSpectate()
	end
	if plFollowing == p then
		stopFollow()
	end
	task.delay(0.2, updatePlayers)
end))
task.spawn(function()
	while running do
		task.wait(math.max(0.25, settings.playerRefresh))
		if running and UI.playersPage.Visible and UI.content.Visible then
			updatePlayers()
		end
	end
end)
bind("accent", function()
	styleRows()
	updateActionStates()
	plEspBtn.BackgroundColor3 = plAllHighlight and accent() or C.card
end, true)

UI.workspacePage = new("Frame", { Name = "WorkspacePage", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false }, UI.pageContainer)

local wsPath = type(settings.wsLast) == "string" and settings.wsLast or ""
UI.wsNav = { back = {}, order = {}, top = false }
local wsSelected = nil
local wsRows = {}
local wsLastClick = { path = nil, t = 0 }
local wsActionButtons = {}
local wsCache = { path = nil, entries = nil }
local wsRefreshToken, wsSelToken = 0, 0

local function wsJoin(dir, name)
	return fsJoin(dir, name)
end
local function wsExt(name)
	return fsExt(name)
end
local function wsSize(n)
	if n < 1024 then
		return n .. " B"
	end
	if n < 1048576 then
		return string.format("%.1f KB", n / 1024)
	end
	return string.format("%.2f MB", n / 1048576)
end
local function wsSafeName(name)
	name = tostring(name or "")
	name = name:gsub('[\\/:*?"<>|]', "")
	return name:match("^%s*(.-)%s*$")
end
local function wsStripExt(name)
	return fsStripExt(name)
end
local function wsIconFor(name, isDir)
	if isDir then
		return "folder"
	end
	local e = wsExt(name)
	if e == "lua" or e == "luau" then
		return "luau"
	elseif e == "txt" or e == "md" or e == "log" then
		return "page"
	elseif e == "json" then
		return "rectangle-list"
	elseif e == "png" or e == "jpg" or e == "jpeg" or e == "webp" or e == "gif" then
		return "image"
	elseif e == "mp3" or e == "ogg" then
		return "music-note"
	end
	return "file-box"
end
local function wsUnique(dir, name)
	return fsUnique(dir, name)
end
local function wsList(dir)
	return fsList(dir)
end
local function wsRead(path)
	return fsRead(path)
end
local function wsCopy(text, what)
	if setclipboard then
		pcall(setclipboard, tostring(text))
		notify("Copied " .. what, "success")
	else
		notify("setclipboard is not supported by your executor", "warn")
	end
end

local wsSearchFrame = new("Frame", {
	Position = UDim2.new(0, 24, 0, 16),
	Size = UDim2.new(0, 304, 0, 40),
	BackgroundColor3 = C.card,
}, UI.workspacePage)
corner(wsSearchFrame, 8)
local wsSearchIcon = newIcon(wsSearchFrame, { "magnifying-glass" }, false, 18, C.sub)
wsSearchIcon.Position = UDim2.new(0, 10, 0.5, -11)
UI.wsSearch = new("TextBox", {
	Position = UDim2.new(0, 38, 0, 0),
	Size = UDim2.new(1, -46, 1, 0),
	BackgroundTransparency = 1,
	Text = "",
	PlaceholderText = "Search files...",
	PlaceholderColor3 = C.sub,
	TextColor3 = C.text,
	TextSize = 15,
	FontFace = sans(Enum.FontWeight.Regular),
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
}, wsSearchFrame)

local function wsToolbarBtn(icon, index)
	local b = iconBtn("", icon, 38, UI.workspacePage, 36, false)
	b.Position = UDim2.new(0, 24 + (index - 1) * 42, 0, 64)
	return b
end
local wsBackBtn = wsToolbarBtn({ "arrow-medium-left", "chevron-small-left", "arrow-left" }, 1)
local wsRootBtn = wsToolbarBtn({ "house" }, 2)
local wsUpBtn = wsToolbarBtn({ "arrow-medium-up" }, 3)
local wsRefreshBtn = wsToolbarBtn({ "arrow-rotate-right" }, 4)
local wsNewFolderBtn = wsToolbarBtn({ "folder" }, 5)
local wsNewFileBtn = wsToolbarBtn({ "page" }, 6)
local wsSaveHereBtn = wsToolbarBtn({ "floppy-disk" }, 7)

UI.wsCrumbs = new("ScrollingFrame", {
	Name = "WorkspaceCrumbs",
	Position = UDim2.new(0, 24, 0, 106),
	Size = UDim2.new(0, 304, 0, 22),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 0,
	ScrollingDirection = Enum.ScrollingDirection.X,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	ElasticBehavior = Enum.ElasticBehavior.Never,
}, UI.workspacePage)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 0) }, UI.wsCrumbs)

UI.wsList = new("ScrollingFrame", {
	Position = UDim2.new(0, 24, 0, 132),
	Size = UDim2.new(0, 304, 1, -156),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, UI.workspacePage)
corner(UI.wsList, 8)
padding(UI.wsList, 6, 6, 6, 6)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, UI.wsList)

UI.wsCount = new("TextLabel", {
	Position = UDim2.new(0, 24, 1, -22),
	Size = UDim2.new(0, 304, 0, 18),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = C.sub,
	TextSize = 12,
	FontFace = sans(Enum.FontWeight.Medium),
	TextXAlignment = Enum.TextXAlignment.Left,
}, UI.workspacePage)

UI.wsPanel = new("Frame", {
	Position = UDim2.new(0, 344, 0, 16),
	Size = UDim2.new(1, -368, 1, -40),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
}, UI.workspacePage)
corner(UI.wsPanel, 8)
UI.wsEmpty = new("TextLabel", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "Select a file or folder",
	TextColor3 = C.sub,
	TextSize = 16,
	FontFace = sans(),
}, UI.wsPanel)
UI.wsContent = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false }, UI.wsPanel)
UI.wsIcon = newIcon(UI.wsContent, { "folder" }, true, 36, C.text)
UI.wsIcon.Position = UDim2.new(0, 16, 0, 14)
UI.wsName = new("TextLabel", {
	Position = UDim2.new(0, 68, 0, 12),
	Size = UDim2.new(1, -84, 0, 28),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = C.text,
	TextSize = 20,
	FontFace = sans(),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, UI.wsContent)
UI.wsMeta = new("TextLabel", {
	Position = UDim2.new(0, 68, 0, 42),
	Size = UDim2.new(1, -84, 0, 18),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = C.sub,
	TextSize = 14,
	FontFace = sans(Enum.FontWeight.Medium),
	TextXAlignment = Enum.TextXAlignment.Left,
}, UI.wsContent)
UI.wsFullPath = new("TextLabel", {
	Position = UDim2.new(0, 16, 0, 72),
	Size = UDim2.new(1, -32, 0, 18),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = C.sub,
	TextSize = 12,
	FontFace = sans(Enum.FontWeight.Regular),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, UI.wsContent)
UI.wsPreviewScroll = new("ScrollingFrame", {
	Position = UDim2.new(0, 16, 0, 98),
	Size = UDim2.new(1, -32, 0, 152),
	BackgroundColor3 = C.dark,
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollingDirection = Enum.ScrollingDirection.XY,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.XY,
}, UI.wsContent)
corner(UI.wsPreviewScroll, 8)
padding(UI.wsPreviewScroll, 8, 8, 8, 8)
UI.wsPreview = new("TextLabel", {
	Size = UDim2.new(0, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = Color3.new(0.9, 0.9, 0.9),
	TextSize = 12,
	FontFace = MONO,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
}, UI.wsPreviewScroll)
UI.wsActions = new("ScrollingFrame", {
	Position = UDim2.new(0, 16, 0, 262),
	Size = UDim2.new(1, -32, 1, -274),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 0,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, UI.wsContent)
new("UIGridLayout", {
	CellSize = UDim2.fromOffset(142, 38),
	CellPadding = UDim2.fromOffset(8, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, UI.wsActions)

local function wsAskName(title, default, callback)
	ov.modal({
		title = title,
		fields = { { key = "name", placeholder = "Name...", text = default or "" } },
		onSubmit = function(values, api)
			local text = wsSafeName(values.name)
			if text == "" then
				api.status("Enter a name first", C.red)
				return false
			end
			callback(text)
			return true
		end,
	})
end

local function wsStyleRows()
	for path, r in pairs(wsRows) do
		local sel = wsSelected ~= nil and wsSelected.path == path
		r.row.BackgroundColor3 = sel and accent() or C.dim
		r.row.BackgroundTransparency = sel and 0.45 or 0.4
	end
end

local function wsShowSelection()
	wsSelToken += 1
	local mine = wsSelToken
	local e = wsSelected
	UI.wsEmpty.Visible = e == nil
	UI.wsContent.Visible = e ~= nil
	if not hasFS then
		UI.wsEmpty.Text = "Your executor does not support file system functions"
		return
	end
	UI.wsEmpty.Text = "Select a file or folder"
	if not e then
		return
	end
	UI.wsIcon.Text = wsIconFor(e.name, e.isDir)
	UI.wsIcon.FontFace = iconFont(e.isDir)
	UI.wsName.Text = e.name
	UI.wsFullPath.Text = "workspace/" .. e.path
	if e.isDir then
		UI.wsMeta.Text = "Folder"
		UI.wsPreview.Text = ""
		task.spawn(function()
			local count = #wsList(e.path)
			if mine == wsSelToken then
				UI.wsMeta.Text = "Folder | " .. count .. " items"
			end
		end)
		return
	end
	UI.wsMeta.Text = "File"
	UI.wsPreview.Text = "Loading..."
	task.spawn(function()
		local data = wsRead(e.path)
		if mine ~= wsSelToken then
			return
		end
		if not data then
			UI.wsMeta.Text = "File"
			UI.wsPreview.Text = "Could not read this file"
			return
		end
		UI.wsMeta.Text = (wsExt(e.name) ~= "" and (wsExt(e.name):upper() .. " file") or "File") .. " | " .. wsSize(#data)
		if not settings.wsPreview then
			UI.wsPreview.Text = "Previews are turned off in Settings"
		elseif data:sub(1, 512):find("[\0-\8\14-\31]") or wsIconFor(e.name, false) == "music-note" then
			UI.wsPreview.Text = "Binary file, no preview available"
		elseif #data > 4000 then
			UI.wsPreview.Text = data:sub(1, 4000) .. "\n..."
		else
			UI.wsPreview.Text = data
		end
	end)
end

function UI.wsNav.go(path, fromHistory)
	path = path or ""
	if path == wsPath then
		refreshWorkspace()
		return
	end
	local nav = UI.wsNav
	if not fromHistory then
		nav.back[#nav.back + 1] = wsPath
		if #nav.back > 60 then
			table.remove(nav.back, 1)
		end
	end
	wsPath = path
	wsSelected = nil
	nav.top = true
	setSetting("wsLast", wsPath)
	if UI.wsSearch.Text ~= "" then
		UI.wsSearch.Text = ""
	else
		refreshWorkspace()
	end
end
function UI.wsNav.goBack()
	local nav = UI.wsNav
	local prev = table.remove(nav.back)
	if prev ~= nil then
		nav.go(prev, true)
	end
end
function UI.wsNav.goUp()
	UI.wsNav.go(fsParent(wsPath))
end
function UI.wsNav.drawCrumbs()
	for _, child in ipairs(UI.wsCrumbs:GetChildren()) do
		if child:IsA("TextButton") or child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	local parts = { { "workspace", "" } }
	local acc = ""
	for seg in wsPath:gmatch("[^/]+") do
		acc = acc == "" and seg or (acc .. "/" .. seg)
		parts[#parts + 1] = { seg, acc }
	end
	for i, part in ipairs(parts) do
		local last = i == #parts
		if i > 1 then
			new("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.new(0, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "/",
				TextColor3 = C.sub,
				TextSize = 12,
				FontFace = sans(Enum.FontWeight.Medium),
				LayoutOrder = i * 2 - 1,
			}, UI.wsCrumbs)
		end
		local btn = new("TextButton", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = part[1],
			TextColor3 = last and C.text or C.sub,
			TextSize = 12,
			FontFace = sans(Enum.FontWeight.Medium),
			LayoutOrder = i * 2,
		}, UI.wsCrumbs)
		padding(btn, 0, 3, 0, 3)
		local target = part[2]
		btn.MouseButton1Click:Connect(function()
			UI.wsNav.go(target)
		end)
	end
	task.defer(function()
		UI.wsCrumbs.CanvasPosition = Vector2.new(100000, 0)
	end)
end
function UI.wsNav.move(delta)
	local nav = UI.wsNav
	local count = #nav.order
	if count == 0 then
		return
	end
	local idx = 0
	for i, e in ipairs(nav.order) do
		if wsSelected and e.path == wsSelected.path then
			idx = i
			break
		end
	end
	idx = math.clamp(idx + delta, 1, count)
	wsSelected = nav.order[idx]
	wsShowSelection()
	wsStyleRows()
	local viewH = UI.wsList.AbsoluteSize.Y / (UI.scaleValue or 1)
	if type(viewH) ~= "number" or viewH < 40 then
		viewH = 400
	end
	local rowTop = 6 + (idx - 1 + (wsPath ~= "" and 1 or 0)) * 46
	local pos = UI.wsList.CanvasPosition.Y
	if rowTop < pos then
		UI.wsList.CanvasPosition = Vector2.new(0, math.max(0, rowTop - 6))
	elseif rowTop + 42 > pos + viewH then
		UI.wsList.CanvasPosition = Vector2.new(0, rowTop + 48 - viewH)
	end
end

local function wsOpen(e)
	if e.isDir then
		UI.wsNav.go(e.path)
		return
	end
	if fsParent(e.path) == FOLDER and wsExt(e.name) == "lua" then
		local tabName = wsStripExt(e.name)
		for i, d in ipairs(scriptData) do
			if d.name == tabName then
				loadTab(i)
				goToPage("Executor")
				return
			end
		end
	end
	local data = wsRead(e.path)
	if not data then
		notify("Could not read " .. e.name, "error")
		return
	end
	addTab(wsStripExt(e.name), data)
	if goToPage then
		goToPage("Executor")
	end
end

local function wsMakeRow(entry)
	local row = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = C.dim,
		BackgroundTransparency = 0.4,
		AutoButtonColor = false,
		Text = "",
	}, UI.wsList)
	corner(row, 8)
	local ic = newIcon(row, { wsIconFor(entry.name, entry.isDir) }, entry.isDir, 20, entry.isDir and C.text or C.sub)
	ic.Position = UDim2.new(0, 12, 0.5, -12)
	new("TextLabel", {
		Position = UDim2.new(0, 46, 0, 0),
		Size = UDim2.new(1, -110, 1, 0),
		BackgroundTransparency = 1,
		Text = entry.name,
		TextColor3 = C.text,
		TextSize = 14,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	new("TextLabel", {
		Position = UDim2.new(1, -60, 0, 0),
		Size = UDim2.new(0, 52, 1, 0),
		BackgroundTransparency = 1,
		Text = entry.isDir and "" or wsExt(entry.name):upper(),
		TextColor3 = C.sub,
		TextSize = 11,
		FontFace = sans(Enum.FontWeight.Medium),
		TextXAlignment = Enum.TextXAlignment.Right,
	}, row)
	if entry.isDir then
		local enter = new("TextButton", { Position = UDim2.new(1, -38, 0.5, -16), Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 1, Text = "" }, row)
		local chev = newIcon(enter, { "chevron-small-right" }, false, 18, C.sub)
		chev.Position = UDim2.new(0.5, -11, 0.5, -11)
		enter.MouseButton1Click:Connect(function()
			UI.wsNav.go(entry.path)
		end)
	end
	row.MouseButton1Click:Connect(function()
		local now = os.clock()
		if wsLastClick.path == entry.path and now - wsLastClick.t < 0.4 then
			wsLastClick.path = nil
			wsOpen(entry)
			return
		end
		wsLastClick.path, wsLastClick.t = entry.path, now
		wsSelected = entry
		wsShowSelection()
		wsStyleRows()
	end)
	return row
end

refreshWorkspace = function(useCache)
	wsRefreshToken += 1
	local mine = wsRefreshToken
	local prevScroll = UI.wsList.CanvasPosition.Y
	if type(prevScroll) ~= "number" then
		prevScroll = 0
	end
	if not hasFS then
		for _, child in ipairs(UI.wsList:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		wsRows = {}
		wsSelected = nil
		wsShowSelection()
		return
	end
	local path = wsPath
	local entries
	if useCache and wsCache.path == path and wsCache.entries then
		entries = wsCache.entries
	else
		if path ~= "" and not fsIsDir(path) then
			if mine ~= wsRefreshToken then
				return
			end
			wsPath = fsParent(path)
			wsSelected = nil
			refreshWorkspace()
			return
		end
		entries = wsList(path)
		if mine ~= wsRefreshToken then
			return
		end
		wsCache.path, wsCache.entries = path, entries
	end
	for _, child in ipairs(UI.wsList:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	wsRows = {}
	UI.wsNav.order = {}
	if wsPath ~= "" then
		local up = new("TextButton", {
			Size = UDim2.new(1, 0, 0, 42),
			BackgroundColor3 = C.dim,
			BackgroundTransparency = 0.4,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = 0,
		}, UI.wsList)
		corner(up, 8)
		local upIcon = newIcon(up, { "arrow-medium-up" }, false, 20, C.sub)
		upIcon.Position = UDim2.new(0, 12, 0.5, -12)
		new("TextLabel", {
			Position = UDim2.new(0, 46, 0, 0),
			Size = UDim2.new(1, -60, 1, 0),
			BackgroundTransparency = 1,
			Text = ".. parent folder",
			TextColor3 = C.sub,
			TextSize = 14,
			FontFace = sans(),
			TextXAlignment = Enum.TextXAlignment.Left,
		}, up)
		up.MouseButton1Click:Connect(UI.wsNav.goUp)
	end
	local query = UI.wsSearch.Text:lower()
	local mode = settings.wsSort
	table.sort(entries, function(a, b)
		if a.isDir ~= b.isDir then
			return a.isDir
		end
		local la, lb = a.name:lower(), b.name:lower()
		if mode == 2 then
			local ea, eb = wsExt(a.name), wsExt(b.name)
			if ea ~= eb then
				return ea < eb
			end
		end
		if la ~= lb then
			if mode == 3 then
				return la > lb
			end
			return la < lb
		end
		return a.name < b.name
	end)
	local folders, files, shown = 0, 0, 0
	local keep
	for _, e in ipairs(entries) do
		if e.isDir then
			folders += 1
		else
			files += 1
		end
		if (query == "" or e.name:lower():find(query, 1, true)) and shown < 400 then
			shown += 1
			local row = wsMakeRow(e)
			row.LayoutOrder = shown
			UI.wsNav.order[shown] = e
			wsRows[e.path] = { row = row, entry = e }
			if wsSelected and wsSelected.path == e.path then
				keep = e
			end
		end
	end
	wsSelected = keep
	UI.wsNav.drawCrumbs()
	local hidden = query == "" and (#entries - shown) or 0
	UI.wsCount.Text = string.format("%d folders, %d files", folders, files) .. (hidden > 0 and (" | showing the first " .. shown) or "")
	wsBackBtn.BackgroundTransparency = #UI.wsNav.back > 0 and 0.3 or 0.75
	wsShowSelection()
	wsStyleRows()
	local scrollY = UI.wsNav.top and 0 or prevScroll
	UI.wsNav.top = false
	task.defer(function()
		if mine == wsRefreshToken then
			UI.wsList.CanvasPosition = Vector2.new(0, scrollY)
		end
	end)
end

local function wsAddAction(label, icon, fn)
	local b = iconBtn(label, icon, 142, UI.wsActions, 38, false, 13)
	b.LayoutOrder = #wsActionButtons + 1
	table.insert(wsActionButtons, b)
	b.MouseButton1Click:Connect(function()
		if wsSelected then
			fn(wsSelected)
		end
	end)
	return b
end
local function needFile(e)
	if e.isDir then
		notify("That's a folder", "warn")
		return false
	end
	return true
end

wsAddAction("Open", { "arrow-up-right-from-square" }, wsOpen)
wsAddAction("Run", { "play-small" }, function(e)
	if not needFile(e) then
		return
	end
	local data = wsRead(e.path)
	if data then
		runSource(data, e.name)
	else
		notify("Could not read " .. e.name, "error")
	end
end)
wsAddAction("Pin Quick", { "pin" }, function(e)
	if not needFile(e) then
		return
	end
	local data = wsRead(e.path)
	if not data then
		notify("Could not read " .. e.name, "error")
		return
	end
	local list = settings.pinned
	table.insert(list, { name = wsStripExt(e.name), source = data })
	setSetting("pinned", list)
	rebuildQuick()
	notify("Pinned '" .. e.name .. "' to Quick Scripts", "success")
end)
wsAddAction("Copy Path", { "chain-link" }, function(e)
	wsCopy(e.path, "path")
end)
wsAddAction("Copy Contents", { "two-stacked-squares" }, function(e)
	if not needFile(e) then
		return
	end
	local data = wsRead(e.path)
	if data then
		wsCopy(data, "file contents")
	else
		notify("Could not read " .. e.name, "error")
	end
end)
wsAddAction("Copy Loader", { "code" }, function(e)
	if not needFile(e) then
		return
	end
	wsCopy('loadstring(readfile("' .. e.path .. '"))()', "loader snippet")
end)
wsAddAction("Rename", { "pencil-square" }, function(e)
	wsAskName("Rename " .. (e.isDir and "folder" or "file"), e.name, function(newName)
		if newName == e.name then
			return
		end
		local newPath = wsJoin(fsParent(e.path), newName)
		if fsIsFile(newPath) or fsIsDir(newPath) then
			notify("That name already exists", "warn")
			return
		end
		local _, failed = fsCopyTree(e.path, newPath, true)
		if failed == 0 then
			wsSelected = { name = newName, path = newPath, isDir = e.isDir }
			refreshWorkspace()
			notify("Renamed to " .. newName, "success")
		else
			refreshWorkspace()
			notify("Could not rename " .. e.name, "error")
		end
	end)
end)
wsAddAction("Duplicate", { "stacked-squares-plus" }, function(e)
	local base, ext = e.name:match("^(.*)(%.[^%.]+)$")
	if not base or e.isDir then
		base, ext = e.name, ""
	end
	local newName = wsUnique(fsParent(e.path), base .. " copy" .. ext)
	local _, failed = fsCopyTree(e.path, wsJoin(fsParent(e.path), newName), false)
	refreshWorkspace()
	if failed == 0 then
		notify("Created " .. newName, "success")
	else
		notify("Could not duplicate " .. e.name, "error")
	end
end)
wsAddAction("Add To Music", { "music-note" }, function(e)
	if e.isDir or (wsExt(e.name) ~= "mp3" and wsExt(e.name) ~= "ogg") then
		notify("Pick an .mp3 or .ogg file", "warn")
		return
	end
	local target = wsJoin(MUSIC_DIR, wsUnique(MUSIC_DIR, e.name))
	if fsCopyFile(e.path, target, false) then
		if rescanMusic then
			rescanMusic()
		end
		notify("Copied " .. e.name .. " to your music library", "success")
	else
		notify("Could not copy " .. e.name, "error")
	end
end)

local function wsDoDelete(e)
	local ok = fsDeleteTree(e.path)
	if ok then
		notify("Deleted " .. e.name, "success")
	else
		notify("Could not delete " .. e.name, "error")
	end
	wsSelected = nil
	refreshWorkspace()
end
local wsDeleteBtn = wsAddAction("Delete", { "trash-can" }, function(e)
	if not settings.wsConfirm then
		wsDoDelete(e)
		return
	end
	ov.modal({
		title = "Delete " .. e.name .. "?",
		desc = e.isDir and "The folder and everything inside it will be removed permanently." or "This file will be removed permanently.",
		okText = "Delete",
		okIcon = "trash-can",
		danger = true,
		onSubmit = function()
			wsDoDelete(e)
			return true
		end,
	})
end)

wsBackBtn.MouseButton1Click:Connect(UI.wsNav.goBack)
wsRootBtn.MouseButton1Click:Connect(function()
	UI.wsNav.go("")
end)
wsUpBtn.MouseButton1Click:Connect(UI.wsNav.goUp)
wsRefreshBtn.MouseButton1Click:Connect(function()
	refreshWorkspace()
end)
wsNewFolderBtn.MouseButton1Click:Connect(function()
	if not hasFS then
		notify("Your executor has no file system support", "warn")
		return
	end
	wsAskName("New folder", "", function(name)
		if isfolder(wsJoin(wsPath, name)) or isfile(wsJoin(wsPath, name)) then
			notify("That name already exists", "warn")
			return
		end
		if pcall(makefolder, wsJoin(wsPath, name)) then
			refreshWorkspace()
		else
			notify("Could not create the folder", "error")
		end
	end)
end)
wsNewFileBtn.MouseButton1Click:Connect(function()
	if not hasFS then
		notify("Your executor has no file system support", "warn")
		return
	end
	wsAskName("New file", "script.lua", function(name)
		local final = wsUnique(wsPath, name)
		if pcall(writefile, wsJoin(wsPath, final), "") then
			wsSelected = { name = final, path = wsJoin(wsPath, final), isDir = false }
			refreshWorkspace()
		else
			notify("Could not create the file", "error")
		end
	end)
end)
wsSaveHereBtn.MouseButton1Click:Connect(function()
	if not hasFS then
		notify("Your executor has no file system support", "warn")
		return
	end
	local d = currentData()
	if not d then
		return
	end
	local final = wsUnique(wsPath, d.name .. ".lua")
	if pcall(writefile, wsJoin(wsPath, final), lastText) then
		wsSelected = { name = final, path = wsJoin(wsPath, final), isDir = false }
		refreshWorkspace()
		notify("Saved the editor script as " .. final, "success")
	else
		notify("Could not save the script here", "error")
	end
end)
UI.wsSearch:GetPropertyChangedSignal("Text"):Connect(function()
	refreshWorkspace(true)
end)
track(userInputService.InputBegan:Connect(function(input, processed)
	if processed or input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	if not (UI.workspacePage.Visible and UI.content.Visible) or userInputService:GetFocusedTextBox() ~= nil then
		return
	end
	local key = input.KeyCode
	if key == Enum.KeyCode.Backspace then
		UI.wsNav.goUp()
	elseif key == Enum.KeyCode.Return or key == Enum.KeyCode.KeypadEnter then
		if wsSelected then
			wsOpen(wsSelected)
		end
	elseif key == Enum.KeyCode.Down or key == Enum.KeyCode.Up then
		UI.wsNav.move(key == Enum.KeyCode.Down and 1 or -1)
	end
end))
bind("wsSort", function()
	if UI.workspacePage.Visible then
		refreshWorkspace(true)
	end
end, true)
bind("wsPreview", function()
	if wsSelected then
		wsShowSelection()
	end
end, true)
bind("accent", wsStyleRows, true)

UI.musicPage = new("Frame", { Name = "MusicPage", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false }, UI.pageContainer)

musicTracks, musicVisible, musicQueue, musicHistory = {}, {}, {}, {}
musicCurrent, musicFilter, musicLoadToken = nil, "all", 0
musicAssets, musicRows, musicChips = {}, {}, {}
musicSleepAt, musicSleepSong, musicSleepChoice, musicFavSet = nil, false, 0, {}
musicAcc = 0
musicSound = new("Sound", { Name = "EchelonOSMusic", Volume = 0.6, Looped = false }, game:GetService("SoundService"))

musicSpeeds = { 0.25, 0.5, 0.75, 0.9, 1, 1.1, 1.25, 1.5, 1.75, 2, 2.5, 3 }
musicSleeps = { 5, 10, 15, 20, 30, 45, 60, 90, 120 }
musicPresets = {
	{ name = "Normal" },
	{ name = "Bass Boost", eq = { LowGain = 8, MidGain = 0, HighGain = 0 } },
	{ name = "Treble Boost", eq = { LowGain = -2, MidGain = 0, HighGain = 6 } },
	{ name = "Vocal Boost", eq = { LowGain = -5, MidGain = 5, HighGain = 1 } },
	{ name = "Muffled", eq = { LowGain = 3, MidGain = -12, HighGain = -40 } },
	{ name = "Hall Reverb", reverb = { DecayTime = 3.5, Density = 1, Diffusion = 1, DryLevel = -2, WetLevel = -4 } },
	{ name = "Echo", echo = { Delay = 0.3, Feedback = 0.4, DryLevel = 0, WetLevel = -6 } },
}

function fmtTime(s)
	s = math.max(0, s or 0)
	return string.format("%d:%02d", math.floor(s / 60), math.floor(s % 60))
end
function targetVolume()
	return settings.musicMuted and 0 or settings.musicVolume
end
function rebuildFavSet()
	musicFavSet = {}
	for _, p in ipairs(settings.musicFavorites) do
		musicFavSet[p] = true
	end
end
rebuildFavSet()

function applyEffects()
	for _, c in ipairs(musicSound:GetChildren()) do
		if c.Name == "EchelonOSFx" then
			c:Destroy()
		end
	end
	local preset = musicPresets[settings.musicPreset] or musicPresets[1]
	local function addFx(class, props)
		local fx = Instance.new(class)
		fx.Name = "EchelonOSFx"
		for k, v in pairs(props) do
			fx[k] = v
		end
		fx.Parent = musicSound
	end
	if settings.musicKeepPitch and settings.musicSpeed ~= 1 then
		addFx("PitchShiftSoundEffect", { Octave = math.clamp(1 / settings.musicSpeed, 0.5, 2) })
	end
	if preset.eq then
		addFx("EqualizerSoundEffect", preset.eq)
	end
	if preset.reverb then
		addFx("ReverbSoundEffect", preset.reverb)
	end
	if preset.echo then
		addFx("EchoSoundEffect", preset.echo)
	end
end

function makeSlider(parent, position, size, onChange, onCommit)
	local holder = new("Frame", { Position = position, Size = size, BackgroundTransparency = 1 }, parent)
	local bar = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = Color3.new(0.2, 0.2, 0.25),
		BorderSizePixel = 0,
	}, holder)
	corner(bar, 3)
	local fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = accent(), BorderSizePixel = 0 }, bar)
	corner(fill, 3)
	local knob = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = C.text,
		BorderSizePixel = 0,
	}, bar)
	corner(knob, 7)
	local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0) }, holder)
	local obj = { dragging = false, alpha = 0, fill = fill }
	function obj.set(a)
		a = math.clamp(a, 0, 1)
		obj.alpha = a
		fill.Size = UDim2.new(a, 0, 1, 0)
		knob.Position = UDim2.new(a, 0, 0.5, 0)
	end
	local function fromX(x)
		obj.set((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1))
		if onChange then
			onChange(obj.alpha)
		end
	end
	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			obj.dragging = true
			env.EchelonOSSliderDrag = fromX
			env.EchelonOSSliderDragType = input.UserInputType
			fromX(input.Position.X)
		end
	end)
	function obj.finish()
		if obj.dragging then
			obj.dragging = false
			if onCommit then
				onCommit(obj.alpha)
			end
		end
	end
	return obj
end

local musicSearchFrame = new("Frame", {
	Position = UDim2.new(0, 24, 0, 16),
	Size = UDim2.new(0, 198, 0, 40),
	BackgroundColor3 = C.card,
}, UI.musicPage)
corner(musicSearchFrame, 8)
local musicSearchIcon = newIcon(musicSearchFrame, { "magnifying-glass" }, false, 18, C.sub)
musicSearchIcon.Position = UDim2.new(0, 10, 0.5, -11)
UI.musicSearch = new("TextBox", {
	Position = UDim2.new(0, 38, 0, 0),
	Size = UDim2.new(1, -46, 1, 0),
	BackgroundTransparency = 1,
	Text = "",
	PlaceholderText = "Search songs...",
	PlaceholderColor3 = C.sub,
	TextColor3 = C.text,
	TextSize = 15,
	FontFace = sans(Enum.FontWeight.Regular),
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
}, musicSearchFrame)
musicRefreshBtn = iconBtn("", { "arrow-rotate-right" }, 40, UI.musicPage, 40, false)
musicRefreshBtn.Position = UDim2.new(0, 230, 0, 16)
musicAddBtn = iconBtn("", { "cloud-arrow-down" }, 40, UI.musicPage, 40, true)
musicAddBtn.Position = UDim2.new(0, 276, 0, 16)
UI.musicYtBtn = iconBtn("", { "youtube" }, 40, UI.musicPage, 40, false)
UI.musicYtBtn.Position = UDim2.new(0, 322, 0, 16)

UI.musicChips = new("ScrollingFrame", {
	Position = UDim2.new(0, 24, 0, 64),
	Size = UDim2.new(0, 340, 0, 34),
	BackgroundTransparency = 1,
	ScrollingDirection = Enum.ScrollingDirection.X,
	ScrollBarThickness = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
}, UI.musicPage)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, UI.musicChips)

UI.musicList = new("ScrollingFrame", {
	Position = UDim2.new(0, 24, 0, 106),
	Size = UDim2.new(0, 340, 1, -130),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, UI.musicPage)
corner(UI.musicList, 8)
padding(UI.musicList, 6, 6, 6, 6)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, UI.musicList)
UI.musicEmpty = new("TextLabel", {
	Position = UDim2.new(0, 24, 0, 150),
	Size = UDim2.new(0, 340, 0, 80),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = C.sub,
	TextSize = 14,
	FontFace = sans(),
	TextWrapped = true,
	Visible = false,
}, UI.musicPage)
UI.musicFooter = new("TextLabel", {
	Position = UDim2.new(0, 24, 1, -22),
	Size = UDim2.new(0, 340, 0, 18),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = C.sub,
	TextSize = 12,
	FontFace = sans(Enum.FontWeight.Medium),
	TextXAlignment = Enum.TextXAlignment.Left,
}, UI.musicPage)

UI.musicPanel = new("Frame", {
	Position = UDim2.new(0, 380, 0, 16),
	Size = UDim2.new(1, -404, 1, -40),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
}, UI.musicPage)
corner(UI.musicPanel, 8)

function artTint(amount)
	return accent():Lerp(Color3.fromRGB(24, 24, 30), amount)
end
UI.musicArt = new("Frame", {
	Position = UDim2.new(0, 20, 0, 20),
	Size = UDim2.fromOffset(150, 150),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BorderSizePixel = 0,
}, UI.musicPanel)
corner(UI.musicArt, 16)
UI.musicArtGradient = new("UIGradient", {
	Color = ColorSequence.new(artTint(0.66), artTint(0.9)),
	Rotation = 55,
}, UI.musicArt)
new("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.92, Thickness = 1 }, UI.musicArt)
for _, ringInfo in ipairs({ { 120, 0.94 }, { 84, 0.9 } }) do
	local ring = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromOffset(ringInfo[1], ringInfo[1]),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, UI.musicArt)
	corner(ring, ringInfo[1] / 2)
	new("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = ringInfo[2], Thickness = 2 }, ring)
end
UI.musicArtIcon = newIcon(UI.musicArt, { "music-note" }, true, 52, C.text)
UI.musicArtIcon.AnchorPoint = Vector2.new(0.5, 0.5)
UI.musicArtIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
UI.musicArtIcon.Size = UDim2.fromOffset(60, 60)
UI.musicArtIcon.TextTransparency = 0.2

UI.musicTitle = new("TextLabel", {
	Position = UDim2.new(0, 190, 0, 20),
	Size = UDim2.new(1, -210, 0, 54),
	BackgroundTransparency = 1,
	Text = "Nothing playing",
	TextColor3 = C.text,
	TextSize = 20,
	FontFace = sans(),
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, UI.musicPanel)
UI.musicSub = new("TextLabel", {
	Position = UDim2.new(0, 190, 0, 78),
	Size = UDim2.new(1, -210, 0, 18),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = C.sub,
	TextSize = 14,
	FontFace = sans(Enum.FontWeight.Medium),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, UI.musicPanel)
UI.musicMeta = new("TextLabel", {
	Position = UDim2.new(0, 190, 0, 100),
	Size = UDim2.new(1, -210, 0, 16),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = C.sub,
	TextSize = 12,
	FontFace = sans(Enum.FontWeight.Regular),
	TextXAlignment = Enum.TextXAlignment.Left,
}, UI.musicPanel)
musicHeartBtn, musicHeartIcon = iconBtn("", { "heart" }, 36, UI.musicPanel, 36, false)
musicHeartBtn.Position = UDim2.new(0, 190, 0, 130)

UI.musicCur = new("TextLabel", {
	Position = UDim2.new(0, 20, 0, 184),
	Size = UDim2.new(0, 48, 0, 24),
	BackgroundTransparency = 1,
	Text = "0:00",
	TextColor3 = C.sub,
	TextSize = 12,
	FontFace = sans(Enum.FontWeight.Medium),
	TextXAlignment = Enum.TextXAlignment.Left,
}, UI.musicPanel)
UI.musicTotal = new("TextLabel", {
	Position = UDim2.new(1, -68, 0, 184),
	Size = UDim2.new(0, 48, 0, 24),
	BackgroundTransparency = 1,
	Text = "0:00",
	TextColor3 = C.sub,
	TextSize = 12,
	FontFace = sans(Enum.FontWeight.Medium),
	TextXAlignment = Enum.TextXAlignment.Right,
}, UI.musicPanel)
musicSeek = makeSlider(UI.musicPanel, UDim2.new(0, 76, 0, 184), UDim2.new(1, -152, 0, 24), function(a)
	UI.musicCur.Text = fmtTime(a * musicSound.TimeLength)
end, function(a)
	if musicSound.TimeLength > 0 then
		musicSound.TimePosition = a * musicSound.TimeLength
	end
end)

UI.musicTransport = new("Frame", {
	Position = UDim2.new(0, 0, 0, 220),
	Size = UDim2.new(1, 0, 0, 58),
	BackgroundTransparency = 1,
}, UI.musicPanel)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 10),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, UI.musicTransport)
local function transportBtn(text, icon, w, order)
	local b, ic = iconBtn(text, icon, w, UI.musicTransport, 40, false)
	b.LayoutOrder = order
	return b, ic
end
musicShuffleBtn, musicShuffleIcon = transportBtn("", { "two-arrows-switch-right" }, 40, 1)
musicPrevBtn = transportBtn("", { "skip-previous-small" }, 40, 2)
musicBackBtn = transportBtn("10", { "arrow-curved-path-left" }, 54, 3)
UI.musicPlayBtn = new("TextButton", { Size = UDim2.fromOffset(56, 56), Text = "", AutoButtonColor = false, LayoutOrder = 4 }, UI.musicTransport)
corner(UI.musicPlayBtn, 28)
accentize(UI.musicPlayBtn)
UI.musicPlayIcon = newIcon(UI.musicPlayBtn, { "play-large" }, true, 26, Color3.new(1, 1, 1))
UI.musicPlayIcon.AnchorPoint = Vector2.new(0.5, 0.5)
UI.musicPlayIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
musicFwdBtn = transportBtn("10", { "arrow-curved-path-right" }, 54, 5)
musicNextBtn = transportBtn("", { "skip-next-small" }, 40, 6)
musicRepeatBtn, musicRepeatIcon = transportBtn("", { "two-arrows-loop-clockwise" }, 40, 7)
musicRepeatBadge = new("TextLabel", {
	Position = UDim2.new(1, -14, 1, -16),
	Size = UDim2.fromOffset(12, 12),
	BackgroundTransparency = 1,
	Text = "1",
	TextColor3 = C.text,
	TextSize = 11,
	FontFace = sans(),
	Visible = false,
	ZIndex = 3,
}, musicRepeatBtn)

musicMuteBtn, musicMuteIcon = iconBtn("", { "speaker" }, 36, UI.musicPanel, 36, false)
end)()
;(function()
musicMuteBtn.Position = UDim2.new(0, 20, 0, 290)
UI.musicVolLabel = new("TextLabel", {
	Position = UDim2.new(1, -72, 0, 290),
	Size = UDim2.new(0, 52, 0, 36),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = C.sub,
	TextSize = 13,
	FontFace = sans(),
	TextXAlignment = Enum.TextXAlignment.Right,
}, UI.musicPanel)
local musicVol = makeSlider(UI.musicPanel, UDim2.new(0, 68, 0, 290), UDim2.new(1, -148, 0, 36), function(a)
	setSetting("musicVolume", tonumber(string.format("%.2f", a)))
	if settings.musicMuted and a > 0 then
		setSetting("musicMuted", false)
	end
end, nil)

UI.musicChoices = new("Frame", { Position = UDim2.new(0, 20, 0, 338), Size = UDim2.new(1, -40, 0, 36), BackgroundTransparency = 1 }, UI.musicPanel)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, UI.musicChoices)
local function choiceBtn(icon, order)
	local b, ic, lbl = iconBtn("-", icon, 128, UI.musicChoices, 36, false, 13)
	b.LayoutOrder = order
	return b, ic, lbl
end
local musicSpeedBtn, musicSpeedIc, musicSpeedLbl = choiceBtn({ "speedometer" }, 1)
local musicPresetBtn, musicPresetIc, musicPresetLbl = choiceBtn({ "three-sliders-horizontal" }, 2)
local musicSleepBtn, musicSleepIc, musicSleepLbl = choiceBtn({ "moon" }, 3)
musicSpeedBtn.Size = UDim2.new(0, 112, 0, 36)
musicPresetBtn.Size = UDim2.new(0, 160, 0, 36)
musicSleepBtn.Size = UDim2.new(0, 112, 0, 36)
musicSleepLbl.Text = "Sleep: Off"

UI.musicNext = new("TextLabel", {
	Position = UDim2.new(0, 20, 0, 388),
	Size = UDim2.new(1, -40, 0, 18),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = C.sub,
	TextSize = 13,
	FontFace = sans(Enum.FontWeight.Medium),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, UI.musicPanel)
UI.musicTip = new("TextLabel", {
	Position = UDim2.new(0, 20, 0, 410),
	Size = UDim2.new(1, -40, 0, 28),
	BackgroundTransparency = 1,
	Text = "Put .mp3 or .ogg files in workspace/" .. MUSIC_DIR .. " (subfolders become playlists), then press Refresh.",
	TextColor3 = C.sub,
	TextSize = 11,
	FontFace = sans(Enum.FontWeight.Regular),
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
}, UI.musicPanel)

do
	local M = {}
	local GENRES = {
		[0] = "Blues", "Classic Rock", "Country", "Dance", "Disco", "Funk", "Grunge", "Hip-Hop", "Jazz", "Metal",
		"New Age", "Oldies", "Other", "Pop", "R&B", "Rap", "Reggae", "Rock", "Techno", "Industrial",
		"Alternative", "Ska", "Death Metal", "Pranks", "Soundtrack", "Euro-Techno", "Ambient", "Trip-Hop", "Vocal", "Jazz+Funk",
		"Fusion", "Trance", "Classical", "Instrumental", "Acid", "House", "Game", "Sound Clip", "Gospel", "Noise",
		"Alt Rock", "Bass", "Soul", "Punk", "Space", "Meditative", "Instrumental Pop", "Instrumental Rock", "Ethnic", "Gothic",
		"Darkwave", "Techno-Industrial", "Electronic", "Pop-Folk", "Eurodance", "Dream", "Southern Rock", "Comedy", "Cult", "Gangsta",
		"Top 40", "Christian Rap", "Pop/Funk", "Jungle", "Native American", "Cabaret", "New Wave", "Psychedelic", "Rave", "Showtunes",
		"Trailer", "Lo-Fi", "Tribal", "Acid Punk", "Acid Jazz", "Polka", "Retro", "Musical", "Rock & Roll", "Hard Rock",
	}

	local V2_NAMES = { TT2 = "TIT2", TP1 = "TPE1", TP2 = "TPE2", TAL = "TALB", TYE = "TYER", TRK = "TRCK", TCO = "TCON", PIC = "APIC", TLE = "TLEN", ULT = "USLT", SLT = "SYLT" }

	local function u32be(s, i)
		local a, b, c, d = s:byte(i, i + 3)
		return ((a * 256 + b) * 256 + c) * 256 + d
	end

	local function u32le(s, i)
		local a, b, c, d = s:byte(i, i + 3)
		return ((d * 256 + c) * 256 + b) * 256 + a
	end

	local function u24be(s, i)
		local a, b, c = s:byte(i, i + 2)
		return (a * 256 + b) * 256 + c
	end

	local function syncsafe(s, i)
		local a, b, c, d = s:byte(i, i + 3)
		return ((a * 128 + b) * 128 + c) * 128 + d
	end

	local function bitAt(value, bit)
		return math.floor(value / 2 ^ bit) % 2 == 1
	end

	local function latin1ToUtf8(s)
		return (s:gsub("[\128-\255]", function(ch)
			return utf8.char(ch:byte())
		end))
	end

	local function utf16ToUtf8(s, bigEndian)
		local i = 1
		if s:sub(1, 2) == "\255\254" then
			bigEndian = false
			i = 3
		elseif s:sub(1, 2) == "\254\255" then
			bigEndian = true
			i = 3
		end
		local out = {}
		while i + 1 <= #s do
			local a, b = s:byte(i, i + 1)
			local unit = bigEndian and (a * 256 + b) or (b * 256 + a)
			i = i + 2
			if unit >= 0xD800 and unit < 0xDC00 and i + 1 <= #s then
				local c, d = s:byte(i, i + 1)
				local low = bigEndian and (c * 256 + d) or (d * 256 + c)
				if low >= 0xDC00 and low < 0xE000 then
					unit = 0x10000 + (unit - 0xD800) * 1024 + (low - 0xDC00)
					i = i + 2
				end
			end
			if unit >= 0xD800 and unit < 0xE000 then
				out[#out + 1] = "?"
			else
				out[#out + 1] = utf8.char(unit)
			end
		end
		return table.concat(out)
	end

	local function decodeText(encoding, data)
		local text
		if encoding == 1 then
			text = utf16ToUtf8(data, false)
		elseif encoding == 2 then
			text = utf16ToUtf8(data, true)
		elseif encoding == 3 and utf8.len(data) then
			text = data
		else
			text = latin1ToUtf8(data)
		end
		local parts = {}
		for piece in text:gmatch("[^%z]+") do
			piece = piece:match("^%s*(.-)%s*$")
			if piece ~= "" then
				parts[#parts + 1] = piece
			end
		end
		return table.concat(parts, ", ")
	end

	local function terminatorEnd(data, start, encoding)
		if encoding == 1 or encoding == 2 then
			local i = start
			while i + 1 <= #data do
				if data:byte(i) == 0 and data:byte(i + 1) == 0 and (i - start) % 2 == 0 then
					return i + 2
				end
				i = i + 1
			end
			return #data + 1
		end
		local z = data:find("\0", start, true)
		return z and (z + 1) or (#data + 1)
	end

	local LYRICS_MAX = 100000

	local function lyricsDecode(encoding, data)
		local text
		if encoding == 1 then
			text = utf16ToUtf8(data, false)
		elseif encoding == 2 then
			text = utf16ToUtf8(data, true)
		elseif (encoding == 3 or encoding == 0) and utf8.len(data) then
			text = data
		else
			text = latin1ToUtf8(data)
		end
		return (text:gsub("%z", ""))
	end

	local function lyricsText(payload)
		if #payload < 5 then
			return nil
		end
		local encoding = payload:byte(1)
		local pos = terminatorEnd(payload, 5, encoding)
		local text = lyricsDecode(encoding, payload:sub(pos, pos + LYRICS_MAX - 1))
		if text:match("^%s*$") then
			return nil
		end
		return text
	end

	local function lrcStamp(ms)
		local total = math.floor(ms / 10 + 0.5)
		return string.format("%02d:%02d.%02d", math.floor(total / 6000), math.floor(total / 100) % 60, total % 100)
	end

	local function syncedLyricsText(payload)
		if #payload < 8 or payload:byte(5) ~= 2 then
			return nil
		end
		local encoding = payload:byte(1)
		local pos = terminatorEnd(payload, 7, encoding)
		local wide = encoding == 1 or encoding == 2
		local rows, current = {}, nil
		local guard = 0
		while pos <= #payload and guard < 20000 do
			guard = guard + 1
			local stop = terminatorEnd(payload, pos, encoding)
			local rawEnd = stop - (wide and 2 or 1)
			local raw = payload:sub(pos, rawEnd - 1)
			if stop + 3 > #payload then
				break
			end
			local ms = u32be(payload, stop)
			pos = stop + 4
			local text = lyricsDecode(encoding, raw)
			local lead = text:match("^[\r\n]+") ~= nil
			local trail = text:match("[\r\n]+$") ~= nil
			text = text:gsub("[\r\n]+", "")
			if lead or not current then
				current = { start = ms, parts = {} }
				rows[#rows + 1] = current
			end
			if text ~= "" then
				current.parts[#current.parts + 1] = { ms = ms, text = text }
			end
			if trail then
				current = nil
			end
		end
		local out = {}
		for _, row in ipairs(rows) do
			if #row.parts == 1 then
				out[#out + 1] = "[" .. lrcStamp(row.parts[1].ms) .. "]" .. row.parts[1].text
			elseif #row.parts > 1 then
				local pieces = { "[" .. lrcStamp(row.parts[1].ms) .. "]" }
				for _, part in ipairs(row.parts) do
					pieces[#pieces + 1] = "<" .. lrcStamp(part.ms) .. ">" .. part.text
				end
				out[#out + 1] = table.concat(pieces)
			end
		end
		if #out == 0 then
			return nil
		end
		return table.concat(out, "\n")
	end

	local function genreName(text)
		local n = tonumber(text:match("^%(?(%d+)%)?$"))
		if n and GENRES[n] then
			return GENRES[n]
		end
		local rest = text:match("^%(%d+%)(.+)$")
		return rest or text
	end

	local function pictureFromApic(payload, v22)
		local encoding = payload:byte(1) or 0
		local pos = 2
		local mime
		if v22 then
			mime = (payload:sub(pos, pos + 2) == "PNG") and "image/png" or "image/jpeg"
			pos = pos + 3
		else
			local z = payload:find("\0", pos, true)
			if not z then
				return nil
			end
			mime = payload:sub(pos, z - 1):lower()
			pos = z + 1
		end
		local kind = payload:byte(pos) or 0
		pos = pos + 1
		pos = terminatorEnd(payload, pos, encoding)
		local data = payload:sub(pos)
		if #data < 16 then
			return nil
		end
		return { data = data, mime = mime, kind = kind }
	end

	local function parseId3v2(data)
		if data:sub(1, 3) ~= "ID3" then
			return nil
		end
		local major = data:byte(4)
		local flags = data:byte(6)
		if major < 2 or major > 4 then
			return nil
		end
		local size = syncsafe(data, 7)
		local body = data:sub(11, 10 + size)
		if bitAt(flags, 7) then
			body = body:gsub("\255%z", "\255")
		end
		local pos = 1
		if bitAt(flags, 6) and major >= 3 and #body >= 4 then
			local extSize = major == 4 and syncsafe(body, 1) or (u32be(body, 1) + 4)
			pos = 1 + extSize
		end
		local tag = { version = "ID3v2." .. major, text = {}, pictures = {} }
		local idLen = major == 2 and 3 or 4
		local headLen = major == 2 and 6 or 10
		while pos + headLen - 1 <= #body do
			local id = body:sub(pos, pos + idLen - 1)
			if id:byte(1) == 0 then
				break
			end
			local frameSize
			if major == 2 then
				frameSize = u24be(body, pos + 3)
			elseif major == 3 then
				frameSize = u32be(body, pos + 4)
			else
				frameSize = syncsafe(body, pos + 4)
			end
			local payload = body:sub(pos + headLen, pos + headLen + frameSize - 1)
			pos = pos + headLen + frameSize
			if major == 2 then
				id = V2_NAMES[id] or id
			end
			if id == "USLT" then
				if not tag.lyrics then
					tag.lyrics = lyricsText(payload)
				end
			elseif id == "SYLT" then
				if not tag.syncLyrics then
					tag.syncLyrics = syncedLyricsText(payload)
				end
			elseif id == "APIC" then
				local pic = pictureFromApic(payload, major == 2)
				if pic then
					tag.pictures[#tag.pictures + 1] = pic
				end
			elseif id:sub(1, 1) == "T" and id ~= "TXXX" and #payload >= 2 then
				if not tag.text[id] then
					tag.text[id] = decodeText(payload:byte(1), payload:sub(2))
				end
			end
		end
		tag.audioStart = 10 + size + 1
		return tag
	end

	local function parseId3v1(data)
		if #data < 128 or data:sub(-128, -126) ~= "TAG" then
			return nil
		end
		local function field(a, b)
			local s = data:sub(#data - 128 + a, #data - 128 + b)
			s = s:gsub("%z.*$", "")
			return latin1ToUtf8(s:match("^%s*(.-)%s*$"))
		end
		local tag = { title = field(4, 33), artist = field(34, 63), album = field(64, 93), year = field(94, 97) }
		local genre = data:byte(#data)
		if data:byte(#data - 2) == 0 and (data:byte(#data - 1) or 0) ~= 0 then
			tag.track = tostring(data:byte(#data - 1))
		end
		if genre and GENRES[genre] then
			tag.genre = GENRES[genre]
		end
		return tag
	end

	local MPEG_BITRATES = {
		[1] = {
			[1] = { 32, 64, 96, 128, 160, 192, 224, 256, 288, 320, 352, 384, 416, 448 },
			[2] = { 32, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 384 },
			[3] = { 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320 },
		},
		[2] = {
			[1] = { 32, 48, 56, 64, 80, 96, 112, 128, 144, 160, 176, 192, 224, 256 },
			[2] = { 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160 },
			[3] = { 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160 },
		},
	}
	local MPEG_RATES = { [1] = { 44100, 48000, 32000 }, [2] = { 22050, 24000, 16000 }, [25] = { 11025, 12000, 8000 } }

	local function frameAt(data, pos)
		local b1, b2, b3, b4 = data:byte(pos, pos + 3)
		if not b4 or b1 ~= 255 or b2 < 224 then
			return nil
		end
		local versionBits = math.floor(b2 / 8) % 4
		local layerBits = math.floor(b2 / 2) % 4
		local bitrateIndex = math.floor(b3 / 16)
		local rateIndex = math.floor(b3 / 4) % 4
		if versionBits == 1 or layerBits == 0 or bitrateIndex == 0 or bitrateIndex == 15 or rateIndex == 3 then
			return nil
		end
		local version = versionBits == 3 and 1 or (versionBits == 2 and 2 or 25)
		local layer = 4 - layerBits
		local table1 = MPEG_BITRATES[version == 1 and 1 or 2][layer]
		local bitrate = table1[bitrateIndex]
		local rate = MPEG_RATES[version][rateIndex + 1]
		local padding = math.floor(b3 / 2) % 2
		local length
		if layer == 1 then
			length = (math.floor(12000 * bitrate / rate) + padding) * 4
		elseif layer == 3 and version ~= 1 then
			length = math.floor(72000 * bitrate / rate) + padding
		else
			length = math.floor(144000 * bitrate / rate) + padding
		end
		local samples = layer == 1 and 384 or ((layer == 3 and version ~= 1) and 576 or 1152)
		return {
			version = version,
			layer = layer,
			bitrate = bitrate,
			rate = rate,
			length = length,
			samples = samples,
			mono = math.floor(b4 / 64) == 3,
			crc = b2 % 2 == 0,
			joint = math.floor(b4 / 64) == 1,
		}
	end

	local function parseMpeg(data, startPos, endPos)
		local limit = math.min(#data, startPos + 65536)
		local pos = startPos
		while pos < limit do
			local at = data:find("\255", pos, true)
			if not at or at >= limit then
				return nil
			end
			local f = frameAt(data, at)
			if f and f.length > 0 and (at + f.length > #data or data:byte(at + f.length) == 255) then
				local info = { version = f.version, layer = f.layer, rate = f.rate, mono = f.mono, bitrate = f.bitrate, vbr = false, mode = f.mono and "Mono" or (f.joint and "Joint stereo" or "Stereo") }
				local side
				if f.version == 1 then
					side = f.mono and 17 or 32
				else
					side = f.mono and 9 or 17
				end
				local xingAt = at + 4 + (f.crc and 2 or 0) + side
				local mark = data:sub(xingAt, xingAt + 3)
				if mark == "Xing" or mark == "Info" then
					local flags = data:byte(xingAt + 7)
					if flags and bitAt(flags, 0) then
						local frames = u32be(data, xingAt + 8)
						if frames > 0 then
							local seconds = frames * f.samples / f.rate
							local bytes = (endPos or #data) - at + 1
							if seconds > 0 then
								info.duration = seconds
								info.vbr = mark == "Xing"
								if info.vbr then
									info.bitrate = math.floor(bytes * 8 / seconds / 1000 + 0.5)
								end
							end
						end
					end
				end
				if not info.duration then
					info.duration = ((endPos or #data) - at + 1) * 8 / (f.bitrate * 1000)
				end
				return info
			end
			pos = at + 1
		end
		return nil
	end

	local function parseVorbisComments(data, pos)
		local out = {}
		local vendorLen = u32le(data, pos)
		pos = pos + 4 + vendorLen
		local count = u32le(data, pos)
		pos = pos + 4
		for _ = 1, math.min(count, 500) do
			if pos + 3 > #data then
				break
			end
			local len = u32le(data, pos)
			pos = pos + 4
			local entry = data:sub(pos, pos + len - 1)
			pos = pos + len
			local key, value = entry:match("^([^=]+)=(.*)$")
			if key then
				key = key:upper()
				if out[key] == nil then
					out[key] = value
				elseif key == "ARTIST" or key == "GENRE" then
					out[key] = out[key] .. ", " .. value
				end
			end
		end
		return out
	end

	local B64 = {}
	do
		local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
		for i = 1, 64 do
			B64[alphabet:byte(i)] = i - 1
		end
	end

	local function base64Decode(text)
		text = text:gsub("[^%w%+/]", "")
		local out = {}
		local full = #text - (#text % 4)
		for i = 1, full, 4 do
			local a, b, c, d = text:byte(i, i + 3)
			local n = ((B64[a] * 64 + B64[b]) * 64 + B64[c]) * 64 + B64[d]
			out[#out + 1] = string.char(math.floor(n / 65536), math.floor(n / 256) % 256, n % 256)
		end
		local rest = #text - full
		if rest == 2 then
			local a, b = text:byte(full + 1, full + 2)
			local n = B64[a] * 64 + B64[b]
			out[#out + 1] = string.char(math.floor(n / 16))
		elseif rest == 3 then
			local a, b, c = text:byte(full + 1, full + 3)
			local n = (B64[a] * 64 + B64[b]) * 64 + B64[c]
			out[#out + 1] = string.char(math.floor(n / 1024), math.floor(n / 4) % 256)
		end
		return table.concat(out)
	end

	local function pictureFromFlac(block)
		local kind = u32be(block, 1)
		local mimeLen = u32be(block, 5)
		local mime = block:sub(9, 8 + mimeLen):lower()
		local pos = 9 + mimeLen
		local descLen = u32be(block, pos)
		pos = pos + 4 + descLen + 16
		local dataLen = u32be(block, pos)
		local data = block:sub(pos + 4, pos + 3 + dataLen)
		if #data < 16 then
			return nil
		end
		return { data = data, mime = mime, kind = kind }
	end

	local function oggPackets(data, wanted)
		local packets, current = {}, {}
		local pos = 1
		while pos + 26 <= #data and #packets < wanted do
			if data:sub(pos, pos + 3) ~= "OggS" then
				break
			end
			local segments = data:byte(pos + 26)
			local lacing = { data:byte(pos + 27, pos + 26 + segments) }
			local offset = pos + 27 + segments
			for _, len in ipairs(lacing) do
				current[#current + 1] = data:sub(offset, offset + len - 1)
				offset = offset + len
				if len < 255 then
					packets[#packets + 1] = table.concat(current)
					current = {}
					if #packets >= wanted then
						break
					end
				end
			end
			pos = offset
		end
		return packets
	end

	local function oggLastGranule(data)
		local last
		local init = math.max(1, #data - 70000)
		while true do
			local at = data:find("OggS", init, true)
			if not at then
				break
			end
			last = at
			init = at + 1
		end
		if not last or last + 13 > #data then
			return nil
		end
		return u32le(data, last + 6) + u32le(data, last + 10) * 4294967296
	end

	local function parseOgg(data)
		local packets = oggPackets(data, 2)
		local head, comments = packets[1], packets[2]
		if not head or not comments then
			return nil
		end
		local meta = { format = "OGG" }
		local tags
		if head:sub(1, 7) == "\1vorbis" then
			meta.codec = "Vorbis"
			meta.channels = head:byte(12)
			meta.rate = u32le(head, 13)
			local nominal = u32le(head, 21)
			if nominal > 0 and nominal < 4000000000 then
				meta.bitrate = math.floor(nominal / 1000 + 0.5)
			end
			if comments:sub(1, 7) == "\3vorbis" then
				tags = parseVorbisComments(comments, 8)
			end
		elseif head:sub(1, 8) == "OpusHead" then
			meta.codec = "Opus"
			meta.channels = head:byte(10)
			meta.rate = u32le(head, 13)
			if comments:sub(1, 8) == "OpusTags" then
				tags = parseVorbisComments(comments, 9)
			end
		else
			return nil
		end
		local granule = oggLastGranule(data)
		if granule and meta.rate and meta.rate > 0 then
			local rate = meta.codec == "Opus" and 48000 or meta.rate
			local seconds = granule / rate
			if seconds > 0 then
				meta.duration = seconds
				meta.bitrate = math.floor(#data * 8 / seconds / 1000 + 0.5)
				meta.vbr = true
			end
		end
		if tags then
			meta.title = tags.TITLE
			meta.artist = tags.ARTIST
			meta.albumArtist = tags.ALBUMARTIST
			meta.album = tags.ALBUM
			meta.year = tags.DATE or tags.YEAR
			meta.track = tags.TRACKNUMBER
			meta.genre = tags.GENRE
			meta.lyrics = tags.SYNCEDLYRICS or tags.LYRICS or tags.UNSYNCEDLYRICS
			meta.tags = "Vorbis comments"
			if tags.METADATA_BLOCK_PICTURE then
				local ok, pic = pcall(function()
					return pictureFromFlac(base64Decode(tags.METADATA_BLOCK_PICTURE))
				end)
				if ok then
					meta.picture = pic
				end
			end
		end
		return meta
	end

	local function clean(value)
		if type(value) ~= "string" then
			return nil
		end
		value = value:gsub("%c", " "):match("^%s*(.-)%s*$")
		if value == "" then
			return nil
		end
		if not utf8.len(value) then
			value = latin1ToUtf8(value)
		end
		return value
	end

	local function parseMp3(data)
		local meta = { format = "MP3" }
		local id3Two = parseId3v2(data)
		local v1 = parseId3v1(data)
		local tagNames = {}
		local audioStart = 1
		if id3Two then
			tagNames[#tagNames + 1] = id3Two.version
			audioStart = id3Two.audioStart
			local t = id3Two.text
			meta.title = t.TIT2
			meta.artist = t.TPE1
			meta.albumArtist = t.TPE2
			meta.album = t.TALB
			meta.year = t.TDRC or t.TYER
			meta.track = t.TRCK
			meta.genre = t.TCON and genreName(t.TCON) or nil
			meta.lyrics = id3Two.syncLyrics or id3Two.lyrics
			local best
			for _, pic in ipairs(id3Two.pictures) do
				if not best or pic.kind == 3 then
					best = pic
				end
			end
			meta.picture = best
		end
		local audioEnd = #data
		if v1 then
			tagNames[#tagNames + 1] = "ID3v1"
			audioEnd = #data - 128
			meta.title = meta.title or v1.title
			meta.artist = meta.artist or v1.artist
			meta.album = meta.album or v1.album
			meta.year = meta.year or v1.year
			meta.track = meta.track or v1.track
			meta.genre = meta.genre or v1.genre
		end
		if #tagNames > 0 then
			meta.tags = table.concat(tagNames, " + ")
		end
		local info = parseMpeg(data, audioStart, audioEnd)
		if info then
			meta.mpeg = "MPEG " .. (info.version == 25 and "2.5" or info.version) .. " Layer " .. string.rep("I", info.layer)
			meta.bitrate = info.bitrate
			meta.vbr = info.vbr
			meta.rate = info.rate
			meta.channels = info.mono and 1 or 2
			meta.mode = info.mode
			meta.duration = info.duration
		end
		return meta
	end

	local function pictureExtension(pic)
		local head = pic.data:sub(1, 4)
		if head:sub(1, 3) == "\255\216\255" then
			return "jpg"
		elseif head == "\137PNG" then
			return "png"
		end
		return nil
	end

	function M.parse(data, ext)
		local ok, meta = pcall(function()
			if data:sub(1, 4) == "OggS" then
				return parseOgg(data)
			end
			return parseMp3(data)
		end)
		if not ok or type(meta) ~= "table" then
			return nil
		end
		meta.title = clean(meta.title)
		meta.artist = clean(meta.artist)
		meta.albumArtist = clean(meta.albumArtist)
		meta.album = clean(meta.album)
		meta.year = clean(meta.year)
		if meta.year then
			meta.year = meta.year:match("^(%d%d%d%d)") or meta.year
		end
		meta.track = clean(meta.track)
		meta.genre = clean(meta.genre)
		if type(meta.lyrics) ~= "string" or #meta.lyrics > LYRICS_MAX or meta.lyrics:match("^%s*$") then
			meta.lyrics = nil
		end
		meta.size = #data
		if meta.picture then
			meta.pictureExt = pictureExtension(meta.picture)
			if not meta.pictureExt then
				meta.picture = nil
			end
		end
		return meta
	end

	M.pictureExtension = pictureExtension

	local ART_DIR = ROOT .. "/Music Art"
	local cache, pending, waiters = {}, {}, {}
	local inGet = false

	local function hashText(s)
		local h = 5381
		for i = 1, #s do
			h = (h * 33 + s:byte(i)) % 4294967296
		end
		return string.format("%08x", h)
	end

	local function extract(track)
		local data = hasFS and fsRead(track.path) or nil
		if not data or #data == 0 then
			return false
		end
		local ok, meta = pcall(M.parse, data, track.ext)
		if not ok or type(meta) ~= "table" then
			return false
		end
		local pic = meta.picture
		meta.picture = nil
		if pic and type(pic.data) == "string" and #pic.data > 0 then
			meta.hasCover = true
			meta.coverMime = pic.mime
			meta.coverBytes = #pic.data
			if settings.musicCover then
				meta.coverTried = true
				if getcustomasset and meta.pictureExt then
					fsEnsure(ART_DIR)
					local file = ART_DIR .. "/" .. hashText(track.path) .. string.format("%x", #data) .. "." .. meta.pictureExt
					if fsIsFile(file) or fsWrite(file, pic.data) then
						local made, asset = pcall(getcustomasset, file)
						if made and asset then
							meta.coverAsset = asset
						end
					end
				end
			end
		end
		return meta
	end

	local function finish(path, result)
		pending[path] = nil
		cache[path] = result
		local list = waiters[path]
		waiters[path] = nil
		if list then
			for _, cb in ipairs(list) do
				pcall(cb, result or false)
			end
		end
		M.decorateRow(path)
		if not inGet and musicCurrent and musicCurrent.path == path then
			refreshNowPlaying()
		end
	end

	local function start(track, cb)
		local path = track.path
		if cb then
			waiters[path] = waiters[path] or {}
			table.insert(waiters[path], cb)
		end
		if pending[path] then
			return
		end
		pending[path] = true
		task.spawn(function()
			local ok, result = pcall(extract, track)
			finish(path, ok and result or false)
		end)
	end

	function M.get(track)
		if not track or not settings.musicTags then
			return nil
		end
		local meta = cache[track.path]
		if meta == nil then
			inGet = true
			start(track)
			inGet = false
			return cache[track.path] or nil
		end
		if meta and settings.musicCover and meta.hasCover and not meta.coverTried and not pending[track.path] then
			inGet = true
			start(track)
			inGet = false
			return cache[track.path] or meta
		end
		return meta or nil
	end

	function M.request(track, cb)
		local meta = cache[track.path]
		if meta ~= nil then
			cb(meta)
			return
		end
		start(track, cb)
	end

	function M.clearCovers()
		if hasFS and fsIsDir(ART_DIR) then
			fsDeleteTree(ART_DIR)
		end
		for _, meta in pairs(cache) do
			if meta then
				meta.coverAsset = nil
				meta.coverTried = nil
			end
		end
	end

	function M.title(track, meta)
		return meta and meta.title or track.name
	end

	function M.sub(track, meta)
		if meta and (meta.artist or meta.album) then
			if meta.artist and meta.album then
				return meta.artist .. " - " .. meta.album
			end
			return meta.artist or meta.album
		end
		return track.folder ~= "" and track.folder or "Library"
	end

	function M.line(track, meta, length)
		local parts = { meta and meta.codec and (meta.format .. " " .. meta.codec) or (meta and meta.format) or track.ext:upper() }
		parts[#parts + 1] = fmtTime(length)
		if meta and meta.bitrate and meta.bitrate > 0 then
			parts[#parts + 1] = (meta.vbr and "~" or "") .. meta.bitrate .. " kbps"
		end
		if meta and meta.rate and meta.rate > 0 then
			parts[#parts + 1] = string.format("%g kHz", math.floor(meta.rate / 100 + 0.5) / 10)
		end
		local year = meta and meta.year and tostring(meta.year):match("%d%d%d%d")
		if year then
			parts[#parts + 1] = year
		end
		return table.concat(parts, " | ")
	end

	function M.decorateRow(path)
		local entry = musicRows[path]
		if not entry or not entry.name then
			return
		end
		local track = entry.track
		local meta = settings.musicTags and cache[path] or nil
		entry.name.Text = meta and meta.title or track.name
		entry.sub.Text = ((meta and meta.artist) or (track.folder ~= "" and track.folder or "Library")) .. " | " .. track.ext:upper()
	end

	function M.refreshRows()
		for path in pairs(musicRows) do
			M.decorateRow(path)
		end
	end

	function M.matches(track, query)
		local meta = settings.musicTags and cache[track.path] or nil
		if not meta then
			return false
		end
		for _, field in ipairs({ meta.title, meta.artist, meta.album, meta.albumArtist }) do
			if field and field:lower():find(query, 1, true) then
				return true
			end
		end
		return false
	end

	local ROW_STEP = 50
	local queue, working = {}, false

	function M.scan()
		if not settings.musicTags then
			return
		end
		local listH = UI.musicList.AbsoluteSize.Y / (UI.scaleValue or 1)
		if type(listH) ~= "number" or listH < 40 then
			listH = 420
		end
		local top = UI.musicList.CanvasPosition.Y
		if type(top) ~= "number" then
			top = 0
		end
		local first = math.max(1, math.floor(top / ROW_STEP) - 2)
		local last = math.min(#musicVisible, math.ceil((top + listH) / ROW_STEP) + 4)
		local fresh = {}
		for i = first, last do
			local track = musicVisible[i]
			if track and musicRows[track.path] and cache[track.path] == nil and not pending[track.path] then
				fresh[#fresh + 1] = track
			end
		end
		queue = fresh
		if working or #queue == 0 then
			return
		end
		working = true
		task.spawn(function()
			while running do
				local track = table.remove(queue, 1)
				if not track then
					break
				end
				if cache[track.path] == nil and not pending[track.path] and settings.musicTags then
					local finished = false
					start(track, function()
						finished = true
					end)
					local waited = 0
					while not finished and waited < 5 and running do
						task.wait(0.03)
						waited = waited + 0.03
					end
					task.wait(0.03)
				end
			end
			working = false
		end)
	end

	local scanToken = 0
	function M.scanSoon()
		scanToken = scanToken + 1
		local mine = scanToken
		task.delay(0.2, function()
			if running and mine == scanToken then
				M.scan()
			end
		end)
	end

	UI.musicList:GetPropertyChangedSignal("CanvasPosition"):Connect(M.scanSoon)
	UI.musicList:GetPropertyChangedSignal("AbsoluteSize"):Connect(M.scanSoon)

	UI.musicCover = new("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		ScaleType = Enum.ScaleType.Crop,
		Visible = false,
		ZIndex = 4,
	}, UI.musicArt)
	corner(UI.musicCover, 16)
	UI.musicMeta.TextTruncate = Enum.TextTruncate.AtEnd

	function M.applyCover(meta)
		local asset = meta and settings.musicCover and meta.coverAsset or nil
		if asset then
			if UI.musicCover.Image ~= asset then
				UI.musicCover.Image = asset
			end
			UI.musicCover.Visible = true
		else
			UI.musicCover.Visible = false
		end
		UI.musicArtIcon.Visible = not UI.musicCover.Visible
	end

	local function sizeText(bytes)
		if bytes >= 1048576 then
			return string.format("%.1f MB", bytes / 1048576)
		end
		return string.format("%d KB", math.max(1, math.floor(bytes / 1024 + 0.5)))
	end

	local function escapeRich(s)
		return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"):gsub("'", "&apos;"))
	end

	local function hexColor(c)
		return string.format("#%02x%02x%02x", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
	end

	function M.infoRows(track, meta)
		local rows = {}
		local function add(label, value)
			if value ~= nil and tostring(value) ~= "" then
				rows[#rows + 1] = { label, tostring(value) }
			end
		end
		add("Title", meta.title)
		add("Artist", meta.artist)
		add("Album Artist", meta.albumArtist)
		add("Album", meta.album)
		add("Year", meta.year)
		add("Track", meta.track)
		add("Genre", meta.genre)
		local format = meta.format
		local detail = meta.mpeg or meta.codec
		if format and detail then
			format = format .. " (" .. detail .. ")"
		end
		add("Format", format)
		if meta.bitrate and meta.bitrate > 0 then
			add("Bitrate", (meta.vbr and "~" or "") .. meta.bitrate .. " kbps" .. (meta.vbr and " (variable)" or ""))
		end
		if meta.rate and meta.rate > 0 then
			add("Sample Rate", string.format("%d Hz", meta.rate))
		end
		local channels = meta.mode
		if not channels and meta.channels then
			channels = meta.channels == 1 and "Mono" or meta.channels == 2 and "Stereo" or (meta.channels .. " channels")
		end
		add("Channels", channels)
		if meta.duration and meta.duration > 0 then
			add("Duration", fmtTime(meta.duration))
		end
		if meta.size then
			add("File Size", sizeText(meta.size))
		end
		add("Tags", meta.tags)
		if meta.lyrics then
			add("Lyrics", "embedded (" .. (meta.lyrics:find("%[%d+:%d+") and "synced" or "plain") .. ")")
		end
		if meta.hasCover then
			add("Cover", tostring(meta.coverMime or "image") .. ", " .. sizeText(meta.coverBytes or 0))
		end
		add("File", track.path)
		return rows
	end

	function M.showInfo(track)
		if not track then
			return
		end
		M.request(track, function(meta)
			if not meta then
				notify("Could not read this file", "error")
				return
			end
			local rows = M.infoRows(track, meta)
			local rich, plain = {}, {}
			local labelColor, valueColor = hexColor(C.sub), hexColor(C.text)
			for _, row in ipairs(rows) do
				rich[#rich + 1] = '<font color="' .. labelColor .. '">' .. escapeRich(row[1]) .. '</font>   <font color="' .. valueColor .. '">' .. escapeRich(row[2]) .. "</font>"
				plain[#plain + 1] = row[1] .. ": " .. row[2]
			end
			ov.modal({
				title = "Song Info",
				desc = table.concat(rich, "\n"),
				descRich = true,
				descHeight = math.min(60 + #rows * 19, 360),
				width = 500,
				okText = "Copy",
				okIcon = "two-stacked-squares",
				cancelText = "Close",
				onSubmit = function()
					if setclipboard then
						pcall(setclipboard, table.concat(plain, "\n"))
						notify("Copied song info", "success")
					else
						notify("setclipboard is not supported by your executor", "warn")
					end
					return false
				end,
			})
		end)
	end

	local infoBtn = iconBtn("", { "circle-i" }, 36, UI.musicPanel, 36, false)
	infoBtn.Position = UDim2.new(0, 234, 0, 130)
	infoBtn.Visible = false
	UI.musicInfoBtn = infoBtn
	infoBtn.MouseButton1Click:Connect(function()
		M.showInfo(musicCurrent)
	end)

	bind("musicTags", function()
		M.refreshRows()
		M.scanSoon()
		refreshNowPlaying()
	end, true)
	bind("musicCover", function()
		refreshNowPlaying()
	end, true)

	UI.meta = M
end

local function musicSanitize(name)
	name = tostring(name or ""):gsub('[\\/:*?"<>|]', "")
	name = name:match("^%s*(.-)%s*$")
	if name == "" then
		name = "Downloaded song"
	end
	return name:sub(1, 60)
end

local musicScanToken = 0
local scanMusic = function()
	musicScanToken += 1
	local mine = musicScanToken
	local tracks = {}
	if hasFS then
		fsEnsure(MUSIC_DIR)
		local function scan(dir, tag, depth)
			for _, e in ipairs(fsList(dir)) do
				if e.isDir then
					if depth < 3 then
						scan(e.path, e.name, depth + 1)
					end
				else
					local ext = fsExt(e.name)
					if ext == "mp3" or ext == "ogg" then
						tracks[#tracks + 1] = { name = fsStripExt(e.name), path = e.path, folder = tag, ext = ext }
					end
				end
			end
		end
		scan(MUSIC_DIR, "", 1)
	end
	if mine ~= musicScanToken then
		return false
	end
	musicTracks = tracks
	return true
end

function UI.musicTrackList()
	return musicTracks
end

local function getVisibleTracks()
	local q = UI.musicSearch.Text:lower()
	local out = {}
	local recentOrder = {}
	if musicFilter == "recent" then
		for i, p in ipairs(settings.musicRecent) do
			recentOrder[p] = i
		end
	end
	for _, t in ipairs(musicTracks) do
		local ok = true
		if musicFilter == "fav" then
			ok = musicFavSet[t.path] == true
		elseif musicFilter == "recent" then
			ok = recentOrder[t.path] ~= nil
		elseif musicFilter:sub(1, 7) == "folder:" then
			ok = t.folder == musicFilter:sub(8)
		end
		if ok and q ~= "" then
			ok = t.name:lower():find(q, 1, true) ~= nil or t.folder:lower():find(q, 1, true) ~= nil or UI.meta.matches(t, q)
		end
		if ok then
			out[#out + 1] = t
		end
	end
	if musicFilter == "recent" then
		table.sort(out, function(a, b)
			return recentOrder[a.path] < recentOrder[b.path]
		end)
	else
		local mode = settings.musicSort
		table.sort(out, function(a, b)
			if mode == 3 and a.folder ~= b.folder then
				return a.folder:lower() < b.folder:lower()
			end
			if mode == 2 then
				return a.name:lower() > b.name:lower()
			end
			return a.name:lower() < b.name:lower()
		end)
	end
	return out
end

local function restyleMusicRows()
	for path, r in pairs(musicRows) do
		local cur = musicCurrent ~= nil and musicCurrent.path == path
		local fav = musicFavSet[path] == true
		r.row.BackgroundColor3 = cur and accent() or C.dim
		r.row.BackgroundTransparency = cur and 0.45 or 0.4
		r.icon.FontFace = iconFont(cur)
		r.icon.TextColor3 = cur and C.text or C.sub
		r.heart.FontFace = iconFont(fav)
		r.heart.TextColor3 = fav and C.red or C.sub
	end
end

local function styleMusicChips()
	for _, chip in ipairs(musicChips) do
		local sel = chip.key == musicFilter or (chip.key == "folders" and musicFilter:sub(1, 7) == "folder:")
		chip.btn.BackgroundColor3 = sel and accent() or C.card
		chip.btn.BackgroundTransparency = sel and 0.2 or 0.4
		chip.icon.FontFace = iconFont(sel)
	end
end

local function rebuildMusicChips()
	for _, c in ipairs(UI.musicChips:GetChildren()) do
		if c:IsA("TextButton") then
			c:Destroy()
		end
	end
	musicChips = {}
	local counts, folders = {}, {}
	for _, t in ipairs(musicTracks) do
		if t.folder ~= "" then
			if not counts[t.folder] then
				folders[#folders + 1] = t.folder
				counts[t.folder] = 0
			end
			counts[t.folder] += 1
		end
	end
	table.sort(folders, function(a, b)
		return a:lower() < b:lower()
	end)
	if musicFilter:sub(1, 7) == "folder:" and not counts[musicFilter:sub(8)] then
		musicFilter = "all"
	end
	local defs = {
		{ key = "all", label = "All", icon = "grid" },
		{ key = "fav", label = "Favorites", icon = "heart" },
		{ key = "recent", label = "Recent", icon = "clock" },
	}
	if #folders > 0 then
		local current = musicFilter:sub(1, 7) == "folder:" and musicFilter:sub(8) or "Folders"
		defs[#defs + 1] = { key = "folders", label = current, icon = "folder", menu = true }
	end
	for i, d in ipairs(defs) do
		local btn = new("TextButton", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 0, 34),
			BackgroundColor3 = C.card,
			BackgroundTransparency = 0.4,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = i,
		}, UI.musicChips)
		corner(btn, 17)
		local holder = new("Frame", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), BackgroundTransparency = 1 }, btn)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, holder)
		padding(holder, 0, 14, 0, 14)
		local ic = newIcon(holder, { d.icon }, false, 16, C.text)
		ic.LayoutOrder = 1
		new("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = d.label,
			TextColor3 = C.text,
			TextSize = 14,
			FontFace = sans(),
			LayoutOrder = 2,
		}, holder)
		if d.menu then
			local chev = newIcon(holder, { "chevron-small-down" }, false, 16, C.sub)
			chev.LayoutOrder = 3
		end
		btn.MouseButton1Click:Connect(function()
			if d.menu then
				local opts = { { label = "All songs", value = "all", icon = "grid" } }
				for _, f in ipairs(folders) do
					opts[#opts + 1] = { label = f, value = "folder:" .. f, icon = "folder", desc = counts[f] .. " songs" }
				end
				ov.dropdown(btn, opts, musicFilter, function(value)
					musicFilter = value
					rebuildMusicChips()
					refreshMusicList()
				end, { minWidth = 240 })
				return
			end
			musicFilter = d.key
			styleMusicChips()
			refreshMusicList()
		end)
		musicChips[i] = { btn = btn, icon = ic, key = d.key }
	end
	styleMusicChips()
end

local function toggleFavorite(track)
	if not track then
		return
	end
	local list = settings.musicFavorites
	if musicFavSet[track.path] then
		for i, p in ipairs(list) do
			if p == track.path then
				table.remove(list, i)
				break
			end
		end
	else
		table.insert(list, track.path)
	end
	setSetting("musicFavorites", list)
	rebuildFavSet()
	if musicFilter == "fav" then
		refreshMusicList()
	else
		restyleMusicRows()
	end
	refreshNowPlaying()
end

local function recordRecent(track)
	local list = settings.musicRecent
	for i = #list, 1, -1 do
		if list[i] == track.path then
			table.remove(list, i)
		end
	end
	table.insert(list, 1, track.path)
	while #list > 25 do
		table.remove(list)
	end
	setSetting("musicRecent", list)
	setSetting("musicLast", track.path)
end

local function makeMusicRow(track)
	local row = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundColor3 = C.dim,
		BackgroundTransparency = 0.4,
		AutoButtonColor = false,
		Text = "",
	}, UI.musicList)
	corner(row, 8)
	local ic = newIcon(row, { "music-note" }, false, 20, C.sub)
	ic.Position = UDim2.new(0, 12, 0.5, -12)
	local nameLbl = new("TextLabel", {
		Position = UDim2.new(0, 46, 0, 6),
		Size = UDim2.new(1, -96, 0, 20),
		BackgroundTransparency = 1,
		Text = track.name,
		TextColor3 = C.text,
		TextSize = 14,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	local subLbl = new("TextLabel", {
		Position = UDim2.new(0, 46, 0, 26),
		Size = UDim2.new(1, -96, 0, 14),
		BackgroundTransparency = 1,
		Text = (track.folder ~= "" and track.folder or "Library") .. " | " .. track.ext:upper(),
		TextColor3 = C.sub,
		TextSize = 11,
		FontFace = sans(Enum.FontWeight.Medium),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	local heartBtn = new("TextButton", { Position = UDim2.new(1, -40, 0.5, -16), Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 1, Text = "" }, row)
	local heart = newIcon(heartBtn, { "heart" }, false, 18, C.sub)
	heart.Position = UDim2.new(0.5, -11, 0.5, -11)
	heartBtn.MouseButton1Click:Connect(function()
		toggleFavorite(track)
	end)
	row.MouseButton1Click:Connect(function()
		musicQueue = musicVisible
		playTrack(track)
	end)
	musicRows[track.path] = { row = row, icon = ic, heart = heart, name = nameLbl, sub = subLbl, track = track }
	UI.meta.decorateRow(track.path)
end

refreshMusicList = function()
	for _, r in pairs(musicRows) do
		r.row:Destroy()
	end
	musicRows = {}
	musicVisible = getVisibleTracks()
	for i, t in ipairs(musicVisible) do
		if i > 500 then
			break
		end
		makeMusicRow(t)
	end
	for i, t in ipairs(musicVisible) do
		if musicRows[t.path] then
			musicRows[t.path].row.LayoutOrder = i
		end
	end
	if not hasFS then
		UI.musicEmpty.Text = "Your executor does not support file system functions"
	elseif #musicTracks == 0 then
		UI.musicEmpty.Text = "No songs yet. Add .mp3 or .ogg files to workspace/" .. MUSIC_DIR .. " or use the download button."
	elseif #musicVisible == 0 then
		UI.musicEmpty.Text = musicFilter == "fav" and "No favorite songs yet. Tap the heart on a song." or "No songs match this view."
	else
		UI.musicEmpty.Text = ""
	end
	UI.musicEmpty.Visible = UI.musicEmpty.Text ~= ""
	UI.musicFooter.Text = string.format("%d of %d songs", #musicVisible, #musicTracks)
	restyleMusicRows()
	UI.meta.scanSoon()
end

rescanMusic = function()
	if not scanMusic() then
		return
	end
	rebuildMusicChips()
	refreshMusicList()
	refreshNowPlaying()
end

local function pickNextTrack(auto)
	if #musicQueue == 0 then
		musicQueue = musicVisible
	end
	if #musicQueue == 0 then
		return nil
	end
	if auto and settings.musicRepeat == 3 and musicCurrent then
		return musicCurrent
	end
	if settings.musicShuffle and #musicQueue > 1 then
		local cand
		repeat
			cand = musicQueue[math.random(#musicQueue)]
		until not musicCurrent or cand.path ~= musicCurrent.path
		return cand
	end
	local idx = 0
	for i, t in ipairs(musicQueue) do
		if musicCurrent and t.path == musicCurrent.path then
			idx = i
			break
		end
	end
	local nextIdx = idx + 1
	if nextIdx > #musicQueue then
		if auto and settings.musicRepeat ~= 2 then
			return nil
		end
		nextIdx = 1
	end
	return musicQueue[nextIdx]
end

local function pickPrevTrack()
	if #musicHistory > 0 then
		return table.remove(musicHistory), true
	end
	if #musicQueue == 0 then
		musicQueue = musicVisible
	end
	if #musicQueue == 0 then
		return nil
	end
	local idx = 1
	for i, t in ipairs(musicQueue) do
		if musicCurrent and t.path == musicCurrent.path then
			idx = i
			break
		end
	end
	return musicQueue[idx - 1 >= 1 and idx - 1 or #musicQueue], false
end

local function loadMusicAsset(path)
	if musicAssets[path] then
		return musicAssets[path]
	end
	if not getcustomasset then
		return nil
	end
	local ok, asset = pcall(getcustomasset, path)
	if ok and asset then
		musicAssets[path] = asset
		return asset
	end
	return nil
end

playTrack = function(track, noHistory, startPos)
	if not track then
		return
	end
	if not getcustomasset then
		notify("getcustomasset is not supported by your executor", "error")
		return
	end
	local asset = loadMusicAsset(track.path)
	if not asset then
		notify("Could not load " .. track.name, "error")
		return
	end
	if musicCurrent and not noHistory and musicCurrent.path ~= track.path then
		table.insert(musicHistory, musicCurrent)
		while #musicHistory > 50 do
			table.remove(musicHistory, 1)
		end
	end
	musicCurrent = track
	musicLoadToken += 1
	local mine = musicLoadToken
	musicSound:Stop()
	musicSound.SoundId = asset
	UI.musicMeta.Text = "Loading..."
	refreshNowPlaying()
	task.spawn(function()
		local waited = 0
		while not musicSound.IsLoaded and waited < 12 and mine == musicLoadToken do
			task.wait(0.1)
			waited += 0.1
		end
		if mine ~= musicLoadToken then
			return
		end
		if not musicSound.IsLoaded or musicSound.TimeLength <= 0 then
			notify("Could not play " .. track.name .. " (unsupported or corrupt file)", "error")
			UI.musicMeta.Text = "Could not play this file"
			return
		end
		musicSound.PlaybackSpeed = settings.musicSpeed
		if settings.musicFade > 0 then
			musicSound.Volume = 0
			tweenService:Create(musicSound, TweenInfo.new(settings.musicFade), { Volume = targetVolume() }):Play()
		else
			musicSound.Volume = targetVolume()
		end
		local from = tonumber(startPos) or 0
		if from < 0 or from > musicSound.TimeLength - 1.5 then
			from = 0
		end
		musicSound.TimePosition = from
		musicSound:Play()
		recordRecent(track)
		settings.musicPos = from
		settings.musicWasPlaying = true
		if musicFilter == "recent" then
			refreshMusicList()
		end
		refreshNowPlaying()
		if settings.musicNotify then
			notify((from > 0 and "Continuing: " or "Now playing: ") .. UI.meta.title(track, UI.meta.get(track)), "info")
		end
	end)
end

local function musicTogglePlay()
	if musicSound.IsPlaying then
		musicSound:Pause()
	elseif musicCurrent and musicSound.IsLoaded and musicSound.TimeLength > 0 and musicSound.SoundId ~= "" then
		musicSound:Resume()
	elseif musicCurrent then
		playTrack(musicCurrent, true)
	else
		if #musicVisible > 0 then
			musicQueue = musicVisible
			playTrack(settings.musicShuffle and musicVisible[math.random(#musicVisible)] or musicVisible[1])
		else
			notify("No songs in your library yet", "warn")
		end
	end
	refreshNowPlaying()
end
local function musicNext()
	local nxt = pickNextTrack(false)
	if nxt then
		playTrack(nxt)
	else
		notify("No songs in your library yet", "warn")
	end
end
local function musicPrev()
	if musicSound.IsPlaying and musicSound.TimePosition > 3 then
		musicSound.TimePosition = 0
		return
	end
	local prev, fromHistory = pickPrevTrack()
	if prev then
		playTrack(prev, fromHistory)
	end
end
local function musicSkip(seconds)
	if musicSound.TimeLength > 0 then
		musicSound.TimePosition = math.clamp(musicSound.TimePosition + seconds, 0, musicSound.TimeLength - 0.05)
	end
end

local function updateSleepLabel()
	if musicSleepAt then
		musicSleepLbl.Text = "Sleep: " .. math.max(0, math.ceil((musicSleepAt - os.clock()) / 60)) .. "m"
	elseif musicSleepSong then
		musicSleepLbl.Text = "Sleep: Song"
	else
		musicSleepLbl.Text = "Sleep: Off"
	end
end
local function musicSleepStop()
	if musicSound.IsPlaying then
		if settings.musicSleepFade then
			tweenService:Create(musicSound, TweenInfo.new(3), { Volume = 0 }):Play()
			task.delay(3.1, function()
				musicSound:Pause()
				musicSound.Volume = targetVolume()
				refreshNowPlaying()
			end)
		else
			musicSound:Pause()
			refreshNowPlaying()
		end
	end
	notify("Sleep timer finished, music stopped", "info")
end
local function musicSleepFire()
	musicSleepAt, musicSleepSong, musicSleepChoice = nil, false, 0
	updateSleepLabel()
	musicSleepStop()
end
local function setSleep(choice)
	musicSleepChoice = choice
	musicSleepAt, musicSleepSong = nil, false
	if choice == "song" then
		musicSleepSong = true
		notify("Music will stop when this song ends", "info")
	elseif type(choice) == "number" and choice > 0 then
		musicSleepAt = os.clock() + choice * 60
		notify("Sleep timer set for " .. choice .. " minute(s)", "info")
	else
		musicSleepChoice = 0
		notify("Sleep timer is off", "info")
	end
	updateSleepLabel()
end

UI.musicFinished = false
musicSound.Played:Connect(function()
	UI.musicFinished = false
end)
musicSound.DidLoop:Connect(function()
	if musicSleepSong then
		musicSleepSong, musicSleepChoice = false, 0
		musicSound:Pause()
		musicSound.TimePosition = 0
		updateSleepLabel()
		notify("Sleep timer finished, music stopped", "info")
		refreshNowPlaying()
	end
end)
musicSound.Ended:Connect(function()
	UI.musicFinished = true
	if musicSleepSong then
		musicSleepSong, musicSleepChoice = false, 0
		updateSleepLabel()
		notify("Sleep timer finished, music stopped", "info")
		refreshNowPlaying()
		return
	end
	if not settings.musicAutoNext and settings.musicRepeat ~= 3 then
		refreshNowPlaying()
		return
	end
	local nxt = pickNextTrack(true)
	if nxt and musicCurrent and nxt.path == musicCurrent.path then
		musicSound.TimePosition = 0
		musicSound:Play()
	elseif nxt then
		playTrack(nxt)
	else
		refreshNowPlaying()
	end
end)

refreshNowPlaying = function()
	local t = musicCurrent
	local tagMeta = t and UI.meta.get(t) or nil
	UI.musicTitle.Text = t and UI.meta.title(t, tagMeta) or "Nothing playing"
	UI.musicSub.Text = t and UI.meta.sub(t, tagMeta) or "Pick a song from your library"
	if t and musicSound.TimeLength > 0 then
		UI.musicMeta.Text = UI.meta.line(t, tagMeta, musicSound.TimeLength)
	elseif not t then
		UI.musicMeta.Text = ""
	end
	UI.meta.applyCover(tagMeta)
	UI.musicInfoBtn.Visible = t ~= nil
	if UI.lyrics.view.btn then
		UI.lyrics.view.btn.Visible = t ~= nil
	end
	UI.musicPlayIcon.Text = musicSound.IsPlaying and "pause-large" or "play-large"
	local fav = t ~= nil and musicFavSet[t.path] == true
	musicHeartIcon.FontFace = iconFont(fav)
	musicHeartIcon.TextColor3 = fav and C.red or C.text
	musicShuffleBtn.BackgroundColor3 = settings.musicShuffle and accent() or C.card
	musicShuffleIcon.FontFace = iconFont(settings.musicShuffle)
	musicRepeatBtn.BackgroundColor3 = settings.musicRepeat > 1 and accent() or C.card
	musicRepeatIcon.FontFace = iconFont(settings.musicRepeat > 1)
	musicRepeatBadge.Visible = settings.musicRepeat == 3
	if settings.musicShuffle then
		UI.musicNext.Text = "Up next: shuffle"
	else
		local nxt = t and pickNextTrack(true) or nil
		UI.musicNext.Text = nxt and ("Up next: " .. nxt.name) or "Up next: nothing"
	end
	restyleMusicRows()
end

local function updateMusicUI()
	if UI.musicPage.Visible and UI.content.Visible then
		local len = musicSound.TimeLength
		if not musicSeek.dragging then
			musicSeek.set(len > 0 and musicSound.TimePosition / len or 0)
			UI.musicCur.Text = fmtTime(musicSound.TimePosition)
		end
		UI.musicTotal.Text = fmtTime(len)
		local icon = musicSound.IsPlaying and "pause-large" or "play-large"
		if UI.musicPlayIcon.Text ~= icon then
			UI.musicPlayIcon.Text = icon
		end
		if musicSleepAt then
			updateSleepLabel()
		end
	end
end

track(runService.Heartbeat:Connect(function(dt)
	musicAcc += dt
	if musicAcc < 0.1 then
		return
	end
	musicAcc = 0
	if musicSleepAt and os.clock() >= musicSleepAt then
		musicSleepFire()
	end
	updateMusicUI()
	if UI.musicPersist then
		UI.musicPersist()
	end
end))
track(userInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		musicSeek.finish()
		musicVol.finish()
		local full = UI.lyrics and UI.lyrics.view and UI.lyrics.view.fullSeek
		if full then
			full.finish()
		end
	end
end))

UI.musicPlayBtn.MouseButton1Click:Connect(musicTogglePlay)
musicNextBtn.MouseButton1Click:Connect(musicNext)
musicPrevBtn.MouseButton1Click:Connect(musicPrev)
musicBackBtn.MouseButton1Click:Connect(function()
	musicSkip(-10)
end)
musicFwdBtn.MouseButton1Click:Connect(function()
	musicSkip(10)
end)
musicShuffleBtn.MouseButton1Click:Connect(function()
	setSetting("musicShuffle", not settings.musicShuffle)
end)
musicRepeatBtn.MouseButton1Click:Connect(function()
	setSetting("musicRepeat", (settings.musicRepeat % 3) + 1)
end)
musicHeartBtn.MouseButton1Click:Connect(function()
	toggleFavorite(musicCurrent)
end)
musicMuteBtn.MouseButton1Click:Connect(function()
	setSetting("musicMuted", not settings.musicMuted)
end)
musicSpeedBtn.MouseButton1Click:Connect(function()
	local opts = {}
	for _, v in ipairs(musicSpeeds) do
		opts[#opts + 1] = { label = string.format("%gx", v), value = v, desc = v == 1 and "Normal" or nil }
	end
	opts[#opts + 1] = { label = "Custom...", value = "custom", icon = "pencil-square" }
	ov.dropdown(musicSpeedBtn, opts, settings.musicSpeed, function(value)
		if value ~= "custom" then
			setSetting("musicSpeed", value)
			return
		end
		ov.modal({
			title = "Custom playback speed",
			desc = "Enter a value from 0.1 to 5. A value of 1 is normal speed.",
			fields = { { key = "speed", placeholder = "For example 1.35", text = string.format("%g", settings.musicSpeed) } },
			onSubmit = function(values, api)
				local n = tonumber(values.speed)
				if not n or n < 0.1 or n > 5 then
					api.status("Enter a number from 0.1 to 5", C.red)
					return false
				end
				setSetting("musicSpeed", tonumber(string.format("%.2f", n)))
				return true
			end,
		})
	end, { search = false })
end)
musicPresetBtn.MouseButton1Click:Connect(function()
	local opts = {}
	for i, preset in ipairs(musicPresets) do
		opts[i] = { label = preset.name, value = i, icon = "three-sliders-horizontal" }
	end
	ov.dropdown(musicPresetBtn, opts, settings.musicPreset, function(value)
		setSetting("musicPreset", value)
	end)
end)
musicSleepBtn.MouseButton1Click:Connect(function()
	local opts = { { label = "Off", value = 0, icon = "moon" } }
	for _, m in ipairs(musicSleeps) do
		opts[#opts + 1] = { label = m .. " minutes", value = m }
	end
	opts[#opts + 1] = { label = "End of this song", value = "song", icon = "music-note" }
	opts[#opts + 1] = { label = "Custom...", value = "custom", icon = "pencil-square" }
	ov.dropdown(musicSleepBtn, opts, musicSleepChoice, function(value)
		if value ~= "custom" then
			setSleep(value)
			return
		end
		ov.modal({
			title = "Custom sleep timer",
			desc = "Enter how many minutes of music you want, from 1 to 600.",
			fields = { { key = "minutes", placeholder = "Minutes", text = tostring(settings.musicSleepDefault) } },
			onSubmit = function(values, api)
				local n = tonumber(values.minutes)
				if not n or n < 1 or n > 600 then
					api.status("Enter a number from 1 to 600", C.red)
					return false
				end
				setSleep(math.floor(n + 0.5))
				return true
			end,
		})
	end, { search = false })
end)
musicRefreshBtn.MouseButton1Click:Connect(function()
	rescanMusic()
	notify("Found " .. #musicTracks .. " song(s)", "success")
end)
UI.musicSearch:GetPropertyChangedSignal("Text"):Connect(function()
	refreshMusicList()
end)

local function downloadSong(urlText, customName, api)
	local url = urlText:match("^%s*(.-)%s*$")
	if url == "" then
		api.status("Enter a direct link to an .mp3 or .ogg file", C.red)
		return
	end
	if not url:match("^https?://") then
		url = "https://" .. url
	end
	api.busy(true)
	api.status("Downloading...", C.sub)
	task.spawn(function()
		local ok, data = pcall(function()
			return game:HttpGet(url)
		end)
		if not ok or type(data) ~= "string" or #data < 1000 then
			api.busy(false)
			api.status("Download failed. Check the link and try again.", C.red)
			return
		end
		local ext
		if data:sub(1, 4) == "OggS" then
			ext = "ogg"
		elseif data:sub(1, 3) == "ID3" or (data:byte(1) == 255 and (data:byte(2) or 0) >= 224) then
			ext = "mp3"
		end
		if not ext then
			api.busy(false)
			api.status("That link is not an .mp3 or .ogg file", C.red)
			return
		end
		local fileName = (url:gsub("[?#].*$", "")):match("([^/]+)$") or "song"
		fileName = fileName:gsub("%.%w+$", "")
		fileName = fileName:gsub("%%(%x%x)", function(h)
			return string.char(tonumber(h, 16))
		end)
		local base = musicSanitize(customName ~= "" and customName or fileName)
		fsEnsure(MUSIC_DIR)
		local final = fsUnique(MUSIC_DIR, base .. "." .. ext)
		if fsWrite(MUSIC_DIR .. "/" .. final, data) then
			api.close()
			rescanMusic()
			notify("Saved " .. final .. " to your music library", "success")
		else
			api.busy(false)
			api.status("Could not save the file", C.red)
		end
	end)
end

musicAddBtn.MouseButton1Click:Connect(function()
	if not hasFS then
		notify("Your executor has no file system support", "warn")
		return
	end
	ov.modal({
		title = "Add song from URL",
		desc = "Paste a direct link to an .mp3 or .ogg file. It is saved to your music library.",
		fields = {
			{ key = "url", placeholder = "Direct link to an .mp3 or .ogg file..." },
			{ key = "name", placeholder = "Song name (optional)" },
		},
		okText = "Enter",
		okIcon = "cloud-arrow-down",
		onSubmit = function(values, api)
			downloadSong(values.url, values.name, api)
			return false
		end,
	})
end)

bind("musicVolume", function(v)
	musicVol.set(v)
	UI.musicVolLabel.Text = string.format("%d%%", math.floor(v * 100 + 0.5))
	if not settings.musicMuted then
		musicSound.Volume = v
	end
end)
bind("musicMuted", function(m)
	musicSound.Volume = m and 0 or settings.musicVolume
	musicMuteIcon.Text = m and "speaker-slash" or "speaker"
	musicMuteIcon.FontFace = iconFont(m)
end)
bind("musicSpeed", function(v)
	musicSound.PlaybackSpeed = v
	musicSpeedLbl.Text = string.format("%gx", v)
	applyEffects()
end)
bind("musicKeepPitch", function()
	applyEffects()
end, true)
bind("musicPreset", function(v)
	local preset = musicPresets[v] or musicPresets[1]
	musicPresetLbl.Text = preset.name
	applyEffects()
end)
bind("musicShuffle", function()
	refreshNowPlaying()
end)
bind("musicRepeat", function(v)
	musicSound.Looped = v == 3
	if v == 3 and UI.musicFinished and musicCurrent and musicSound.IsLoaded and musicSound.TimeLength > 0 and not musicSound.IsPlaying then
		UI.musicFinished = false
		musicSound.TimePosition = 0
		musicSound:Play()
	end
	refreshNowPlaying()
end)
bind("musicSort", function()
	refreshMusicList()
end, true)
bind("accent", function()
	musicSeek.fill.BackgroundColor3 = accent()
	musicVol.fill.BackgroundColor3 = accent()
	UI.musicArtGradient.Color = ColorSequence.new(artTint(0.66), artTint(0.9))
	styleMusicChips()
	refreshNowPlaying()
end, true)

UI.musicPersistAt = 0

function UI.musicPersist(force)
	local t = musicCurrent
	if not t or not settings.musicContinue then
		return
	end
	if not (musicSound.IsLoaded and musicSound.TimeLength > 0) then
		return
	end
	local playing = musicSound.IsPlaying == true
	local pos = musicSound.TimePosition
	local now = os.clock()
	local changed = playing ~= settings.musicWasPlaying
	if not changed and not force then
		if now - UI.musicPersistAt < 4 or math.abs(pos - settings.musicPos) < 0.5 then
			return
		end
	end
	UI.musicPersistAt = now
	settings.musicPos = pos
	settings.musicWasPlaying = playing
	saveSettings()
end

onCleanup(function()
	UI.musicPersist(true)
	musicSound:Stop()
	musicSound:Destroy()
end)

local function startupMusic()
	rescanMusic()
	if settings.musicContinue and settings.musicWasPlaying and settings.musicLast ~= "" and not musicCurrent then
		for _, t in ipairs(musicTracks) do
			if t.path == settings.musicLast then
				playTrack(t, true, settings.musicPos)
				return
			end
		end
	end
	if settings.musicResume and settings.musicLast ~= "" and not musicCurrent then
		for _, t in ipairs(musicTracks) do
			if t.path == settings.musicLast then
				musicCurrent = t
				refreshNowPlaying()
				break
			end
		end
	end
end

UI.lyrics = { dir = ROOT .. "/Lyrics", cache = {}, view = {} }

function UI.lyrics.clock(text)
	text = tostring(text or ""):match("^%s*(.-)%s*$")
	local n = text:match("^([%d%.]+)ms$")
	if n then
		return (tonumber(n) or 0) / 1000
	end
	n = text:match("^([%d%.]+)s$")
	if n then
		return tonumber(n)
	end
	n = text:match("^([%d%.]+)m$")
	if n then
		return (tonumber(n) or 0) * 60
	end
	n = text:match("^([%d%.]+)h$")
	if n then
		return (tonumber(n) or 0) * 3600
	end
	if text == "" or text:find("[^%d%.:]") then
		return nil
	end
	local total = 0
	for piece in text:gmatch("[^:]+") do
		local v = tonumber(piece)
		if not v then
			return nil
		end
		total = total * 60 + v
	end
	return total
end

function UI.lyrics.lrcTime(text)
	local minutes, seconds, frac = text:match("^%s*(%d+):(%d%d?)[%.:](%d+)%s*$")
	if minutes then
		return tonumber(minutes) * 60 + tonumber(seconds) + tonumber(frac) / (10 ^ #frac)
	end
	minutes, seconds = text:match("^%s*(%d+):(%d%d?)%s*$")
	if minutes then
		return tonumber(minutes) * 60 + tonumber(seconds)
	end
	return nil
end

function UI.lyrics.unescape(s)
	s = s:gsub("&#[xX](%x+);", function(h)
		local ok, ch = pcall(utf8.char, tonumber(h, 16))
		return ok and ch or ""
	end)
	s = s:gsub("&#(%d+);", function(d)
		local ok, ch = pcall(utf8.char, tonumber(d))
		return ok and ch or ""
	end)
	return (s:gsub("&(%a+);", { amp = "&", lt = "<", gt = ">", quot = '"', apos = "'" }))
end

function UI.lyrics.voiceOf(text)
	local tag, rest = text:match("^%s*(%w+)%s*:%s*(.*)$")
	if tag then
		local low = tag:lower()
		local voice
		if low == "v1" or low == "m" or low == "male" then
			voice = 1
		elseif low == "v2" or low == "f" or low == "female" then
			voice = 2
		elseif low == "d" or low == "v1000" or low == "both" or low == "duet" or low == "all" then
			voice = 0
		end
		if voice ~= nil then
			return voice, rest
		end
	end
	return nil, text
end

function UI.lyrics.splitWords(text)
	local out = {}
	local buffer = ""
	local function flush(space)
		if buffer ~= "" then
			out[#out + 1] = { text = buffer, space = space }
			buffer = ""
		end
	end
	local ok = pcall(function()
		for _, code in utf8.codes(text) do
			local ch = utf8.char(code)
			if ch:match("%s") then
				flush(true)
			elseif (code >= 0x3040 and code <= 0x9FFF) or (code >= 0xAC00 and code <= 0xD7AF) or (code >= 0xFF00 and code <= 0xFFEF) then
				flush(false)
				out[#out + 1] = { text = ch, space = false }
			else
				buffer = buffer .. ch
			end
		end
	end)
	if not ok then
		out, buffer = {}, ""
		for piece in text:gmatch("%S+") do
			out[#out + 1] = { text = piece, space = true }
		end
	end
	flush(false)
	if #out > 0 then
		out[#out].space = false
	end
	return out
end

function UI.lyrics.parseWordTags(body, lineStart)
	local segments = {}
	local pos = 1
	local time = lineStart
	while true do
		local a, b, stamp = body:find("<(%d+:%d+[%.:]?%d*)>", pos)
		if not a then
			segments[#segments + 1] = { t = time, text = body:sub(pos) }
			break
		end
		segments[#segments + 1] = { t = time, text = body:sub(pos, a - 1) }
		time = UI.lyrics.lrcTime(stamp) or time
		pos = b + 1
	end
	local words = {}
	for i, seg in ipairs(segments) do
		local raw = seg.text
		local trimmed = raw:match("^%s*(.-)%s*$")
		if trimmed ~= "" then
			if raw:match("^%s") and #words > 0 then
				words[#words].space = true
			end
			local nextT = segments[i + 1] and segments[i + 1].t or nil
			words[#words + 1] = { t = seg.t, e = nextT, text = trimmed, space = raw:match("%s$") ~= nil }
		end
	end
	local lastEnd = segments[#segments] and segments[#segments].t or nil
	return words, lastEnd
end

function UI.lyrics.joinWords(words)
	local parts = {}
	for i, w in ipairs(words) do
		parts[#parts + 1] = w.text
		if w.space and i < #words then
			parts[#parts + 1] = " "
		end
	end
	return table.concat(parts)
end

function UI.lyrics.finish(doc, plainLines)
	local lines = doc.lines
	for i, line in ipairs(lines) do
		line.order = i
	end
	table.sort(lines, function(a, b)
		if a.t ~= b.t then
			return a.t < b.t
		end
		return a.order < b.order
	end)
	local voices = {}
	for _, line in ipairs(lines) do
		if line.voice ~= nil and not line.bg then
			voices[line.voice] = true
		end
	end
	local count = 0
	for voice in pairs(voices) do
		if voice ~= 0 then
			count += 1
		end
	end
	doc.duet = count > 1 or (voices[0] == true and count > 0)
	local total = #lines
	for i, line in ipairs(lines) do
		local nextStart
		for j = i + 1, total do
			if lines[j].t > line.t + 0.02 then
				nextStart = lines[j].t
				break
			end
		end
		line.n = nextStart or (line.t + 6)
		local chars = utf8.len(line.text) or #line.text
		if line.words and #line.words > 0 and line.timed then
			local last = line.words[#line.words]
			for k, w in ipairs(line.words) do
				if not w.e then
					w.e = line.words[k + 1] and line.words[k + 1].t or nil
				end
			end
			if not last.e then
				last.e = math.min(line.n, last.t + 0.6 + 0.05 * (utf8.len(last.text) or 1))
			end
			line.e = math.max(last.e, line.t + 0.1)
			doc.wordSynced = true
		else
			local window = math.max(0.3, line.n - line.t)
			local dur = math.min(window, 0.35 + chars * 0.075)
			if line.text == "" then
				dur = window
			end
			line.e = line.t + dur
			line.words = UI.lyrics.splitWords(line.text)
			local weight = 0
			for _, w in ipairs(line.words) do
				w.weight = (utf8.len(w.text) or #w.text) + 0.6
				weight += w.weight
			end
			local acc = 0
			for _, w in ipairs(line.words) do
				w.t = line.t + dur * acc / math.max(weight, 0.01)
				acc += w.weight
				w.e = line.t + dur * acc / math.max(weight, 0.01)
			end
			line.estimated = true
		end
		line.rest = line.text == ""
	end
	doc.synced = total > 0
	return doc
end

function UI.lyrics.parseLrc(text)
	local doc = { kind = "lrc", lines = {}, wordSynced = false, duet = false, meta = {} }
	local offset = 0
	local voice = 1
	text = text:gsub("^\239\187\191", "")
	for row in (text .. "\n"):gmatch("(.-)\r?\n") do
		local times = {}
		local bg = false
		local body = row
		local skip = false
		while true do
			local tag, rest = body:match("^%s*%[([^%]]*)%](.*)$")
			if not tag then
				break
			end
			local stamp = UI.lyrics.lrcTime(tag)
			if stamp then
				times[#times + 1] = stamp
				body = rest
			else
				local key, value = tag:match("^%s*(%a+)%s*:%s*(.-)%s*$")
				key = key and key:lower()
				if key == "bg" then
					bg = true
					body = value .. rest
				elseif key then
					if key == "offset" then
						offset = tonumber(value) or 0
					else
						doc.meta[key] = value
					end
					if #times == 0 then
						skip = true
					end
					body = rest
					break
				else
					break
				end
			end
		end
		if not skip then
			local explicit
			explicit, body = UI.lyrics.voiceOf(body)
			if explicit ~= nil then
				voice = explicit
			end
			local trimmed = body:match("^%s*(.-)%s*$")
			local hasWords = trimmed:find("<%d+:%d+[%.:]?%d*>") ~= nil
			if #times == 0 and hasWords then
				local first = trimmed:match("<(%d+:%d+[%.:]?%d*)>")
				times[1] = UI.lyrics.lrcTime(first)
			end
			if trimmed:match("^%b()$") and not hasWords then
				bg = true
			end
			for _, stamp in ipairs(times) do
				if stamp then
					local line = { t = stamp, voice = voice, bg = bg }
					if hasWords then
						local words = UI.lyrics.parseWordTags(trimmed, stamp)
						line.words = words
						line.timed = #words > 0
						line.text = UI.lyrics.joinWords(words)
					else
						line.text = trimmed
					end
					doc.lines[#doc.lines + 1] = line
				end
			end
		end
	end
	if offset ~= 0 then
		for _, line in ipairs(doc.lines) do
			line.t = math.max(0, line.t - offset / 1000)
			for _, w in ipairs(line.words or {}) do
				w.t = math.max(0, w.t - offset / 1000)
				if w.e then
					w.e = math.max(0, w.e - offset / 1000)
				end
			end
		end
	end
	doc.title, doc.artist = doc.meta.ti, doc.meta.ar
	return UI.lyrics.finish(doc)
end

function UI.lyrics.attrs(text)
	local out = {}
	for key, value in text:gmatch('([%w:_%-]+)%s*=%s*"([^"]*)"') do
		out[key] = value
	end
	for key, value in text:gmatch("([%w:_%-]+)%s*=%s*'([^']*)'") do
		if out[key] == nil then
			out[key] = value
		end
	end
	return out
end

function UI.lyrics.parseTtml(text)
	local doc = { kind = "ttml", lines = {}, wordSynced = false, duet = false, meta = {} }
	local agentOrder, agentKind = {}, {}
	local function agentIndex(id)
		if not id or id == "" then
			return 1
		end
		for i, known in ipairs(agentOrder) do
			if known == id then
				return i
			end
		end
		agentOrder[#agentOrder + 1] = id
		return #agentOrder
	end
	local function voiceFor(id)
		if not id then
			return 1
		end
		local kind = agentKind[id]
		if id == "v1000" or kind == "group" or kind == "other" then
			return 0
		end
		return ((agentIndex(id) - 1) % 2) + 1
	end
	local pos = 1
	local p, stack = nil, {}
	local function addText(raw)
		if not p or raw == "" then
			return
		end
		raw = UI.lyrics.unescape((raw:gsub("[\r\n]+", " ")))
		local top = stack[#stack]
		if top and top.begin then
			local trimmed = raw:match("^%s*(.-)%s*$")
			if trimmed ~= "" then
				local target = top.bg and p.bgWords or p.words
				target[#target + 1] = { t = top.begin, e = top.finish, text = trimmed, space = raw:match("%s$") ~= nil }
				if raw:match("^%s") and #target > 1 then
					target[#target - 1].space = true
				end
			end
		else
			local trimmed = raw:match("^%s*(.-)%s*$")
			if trimmed ~= "" then
				if top and top.bg then
					p.bgPlain = (p.bgPlain or "") .. raw
				else
					p.plain = (p.plain or "") .. raw
				end
			elseif #stack == 0 or (top and not top.begin) then
				local target = (top and top.bg) and p.bgWords or p.words
				if #target > 0 then
					target[#target].space = true
				end
			end
		end
	end
	local function closeParagraph()
		if not p then
			return
		end
		local voice = voiceFor(p.agent)
		local function push(words, plain, bg)
			local line = { voice = voice, bg = bg }
			if #words > 0 then
				line.words = words
				line.timed = true
				line.t = p.begin and math.min(p.begin, words[1].t) or words[1].t
				if bg then
					line.t = words[1].t
				end
				line.text = UI.lyrics.joinWords(words)
			elseif plain and plain:match("%S") then
				line.t = p.begin
				line.text = (plain:gsub("%s+", " ")):match("^%s*(.-)%s*$")
			end
			if line.text and line.t then
				doc.lines[#doc.lines + 1] = line
			end
		end
		push(p.words, p.plain, false)
		push(p.bgWords, p.bgPlain, true)
		p = nil
	end
	while true do
		local a, b, closing, name, attrText = text:find("<(/?)([%w:_%-]+)([^>]*)>", pos)
		if not a then
			break
		end
		addText(text:sub(pos, a - 1))
		pos = b + 1
		local lower = name:lower()
		local selfClose = attrText:sub(-1) == "/"
		local attr = UI.lyrics.attrs(attrText)
		if closing == "" then
			if lower == "ttm:agent" or lower == "agent" then
				local id = attr["xml:id"] or attr.id
				if id then
					agentKind[id] = attr.type
					agentIndex(id)
				end
			elseif lower == "p" and not selfClose then
				closeParagraph()
				p = {
					begin = UI.lyrics.clock(attr.begin),
					finish = UI.lyrics.clock(attr["end"]),
					agent = attr["ttm:agent"] or attr.agent,
					words = {},
					bgWords = {},
				}
				stack = {}
			elseif lower == "span" and p and not selfClose then
				local role = attr["ttm:role"] or attr.role
				local parent = stack[#stack]
				stack[#stack + 1] = {
					begin = UI.lyrics.clock(attr.begin),
					finish = UI.lyrics.clock(attr["end"]),
					bg = role == "x-bg" or (parent and parent.bg) or false,
				}
			elseif lower == "br" and p then
				addText(" ")
			end
		else
			if lower == "span" then
				stack[#stack] = nil
			elseif lower == "p" then
				closeParagraph()
				stack = {}
			end
		end
	end
	closeParagraph()
	doc.title = nil
	return UI.lyrics.finish(doc)
end

function UI.lyrics.parsePlain(text)
	local doc = { kind = "plain", lines = {}, wordSynced = false, duet = false, meta = {}, synced = false }
	text = text:gsub("^\239\187\191", "")
	for row in (text .. "\n"):gmatch("(.-)\r?\n") do
		local trimmed = row:match("^%s*(.-)%s*$")
		doc.lines[#doc.lines + 1] = { text = trimmed, voice = 1, words = {}, rest = trimmed == "" }
	end
	while #doc.lines > 0 and doc.lines[#doc.lines].text == "" do
		doc.lines[#doc.lines] = nil
	end
	while #doc.lines > 0 and doc.lines[1].text == "" do
		table.remove(doc.lines, 1)
	end
	return doc
end

function UI.lyrics.parse(text)
	if type(text) ~= "string" or text:match("^%s*$") then
		return nil
	end
	local doc
	if text:find("<tt[%s>]") or (text:find("<%?xml") and text:find("<p[%s>]")) then
		doc = UI.lyrics.parseTtml(text)
	elseif text:find("%[%d+:%d+[%.:]?%d*%]") or text:find("\n%s*<%d+:%d+[%.:]?%d*>") or text:find("^%s*%[bg:") then
		doc = UI.lyrics.parseLrc(text)
	end
	if not doc or #doc.lines == 0 then
		doc = UI.lyrics.parsePlain(text)
	end
	if #doc.lines == 0 then
		return nil
	end
	return doc
end

function UI.lyrics.cleanName(name)
	name = tostring(name or ""):gsub("_", " ")
	name = name:gsub("%s*[%(%[][^%)%]]*[Oo]fficial[^%)%]]*[%)%]]", "")
	name = name:gsub("%s*[%(%[][^%)%]]*[Ll]yric[^%)%]]*[%)%]]", "")
	name = name:gsub("%s*[%(%[][^%)%]]*[Aa]udio[^%)%]]*[%)%]]", "")
	name = name:gsub("^%s*%d+%s*[%.%-]%s*", "")
	return (name:gsub("%s+", " "):match("^%s*(.-)%s*$"))
end

function UI.lyrics.queryInfo(track, meta, length)
	local title = meta and meta.title or nil
	local artist = meta and meta.artist or nil
	if not title or title == "" then
		local cleaned = UI.lyrics.cleanName(track.name)
		local left, right = cleaned:match("^(.-)%s+%-%s+(.+)$")
		if left and (not artist or artist == "") then
			artist, title = left, right
		else
			title = cleaned
		end
	end
	local duration = meta and meta.duration or length
	return { title = title, artist = artist or "", album = meta and meta.album or nil, duration = duration }
end

function UI.lyrics.cacheKey(info)
	local text = (info.artist .. " " .. info.title):lower()
	local hash = 5381
	for i = 1, #text do
		hash = (hash * 33 + text:byte(i)) % 4294967296
	end
	local readable = string.sub((text:gsub("[^%w]+", "_")), 1, 40)
	return readable .. "_" .. string.format("%08x", hash)
end

function UI.lyrics.requestJson(url)
	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if not ok or type(body) ~= "string" or body == "" then
		return nil
	end
	local decoded, data = pcall(function()
		return httpService:JSONDecode(body)
	end)
	if decoded then
		return data
	end
	return nil
end

function UI.lyrics.firstArtist(artist)
	local first = tostring(artist or ""):gsub("%s+[Ff]e?a?t%.?%s.*$", ""):match("^([^,;&/]+)") or ""
	first = first:gsub("%s+[xX]%s+.*$", "")
	return (first:match("^%s*(.-)%s*$"))
end

function UI.lyrics.fetchOnline(info)
	local function enc(text)
		return httpService:UrlEncode(text)
	end
	local function usable(item)
		return type(item) == "table" and ((type(item.syncedLyrics) == "string" and item.syncedLyrics ~= "") or (type(item.plainLyrics) == "string" and item.plainLyrics ~= ""))
	end
	local first = UI.lyrics.firstArtist(info.artist)
	local title = info.title:gsub("%s*[%(%[][^%)%]]*[Ff]e?a?t[^%)%]]*[%)%]]", ""):match("^%s*(.-)%s*$")
	if title == "" then
		title = info.title
	end
	local hasDuration = type(info.duration) == "number" and info.duration > 0
	local pick
	local function exact(artist, withAlbum)
		if pick or artist == "" then
			return
		end
		local query = "track_name=" .. enc(title) .. "&artist_name=" .. enc(artist)
		if withAlbum and info.album and info.album ~= "" then
			query = query .. "&album_name=" .. enc(info.album)
		end
		if hasDuration then
			query = query .. "&duration=" .. math.floor(info.duration + 0.5)
		end
		local data = UI.lyrics.requestJson("https://lrclib.net/api/get?" .. query)
		if usable(data) then
			pick = data
		end
	end
	local function search(query)
		if pick then
			return
		end
		local list = UI.lyrics.requestJson("https://lrclib.net/api/search?" .. query)
		if type(list) ~= "table" then
			return
		end
		local bestScore = -1
		for _, item in ipairs(list) do
			if usable(item) then
				local score = 1
				if type(item.syncedLyrics) == "string" and item.syncedLyrics ~= "" then
					score += 4
				end
				local related = not hasDuration and first == ""
				if hasDuration and type(item.duration) == "number" and math.abs(item.duration - info.duration) <= 3 then
					score += 3
					related = true
				end
				if first ~= "" and type(item.artistName) == "string" and item.artistName:lower():find(first:lower(), 1, true) then
					score += 2
					related = true
				end
				if not related then
					score = -1
				end
				if type(item.trackName) == "string" and item.trackName:lower() == title:lower() then
					score += 1
				end
				if score > bestScore then
					bestScore, pick = score, item
				end
			end
		end
	end
	exact(info.artist, true)
	exact(first, false)
	if first ~= "" then
		search("track_name=" .. enc(title) .. "&artist_name=" .. enc(first))
		search("q=" .. enc(first .. " " .. title))
	end
	search("track_name=" .. enc(title))
	search("q=" .. enc(title))
	if not pick then
		return nil, nil
	end
	local synced = type(pick.syncedLyrics) == "string" and pick.syncedLyrics ~= "" and pick.syncedLyrics or nil
	local plain = type(pick.plainLyrics) == "string" and pick.plainLyrics ~= "" and pick.plainLyrics or nil
	return synced, plain
end

function UI.lyrics.resolve(track, cancelled)
	local L = UI.lyrics
	local fallback
	local function take(text, label)
		local doc = text and L.parse(text)
		if doc and doc.synced then
			return doc, label
		end
		if doc and not fallback then
			fallback = { doc = doc, label = label }
		end
		return nil
	end
	local base = track.path:gsub("%.[^%./\\]+$", "")
	local name = base:match("[^/\\]+$") or track.name
	if hasFS then
		for _, spot in ipairs({ base, L.dir .. "/" .. name }) do
			for _, ext in ipairs({ ".ttml", ".lrc", ".txt" }) do
				local data = fsRead(spot .. ext)
				if data and #data > 0 then
					local doc, label = take(data, "File " .. name .. ext)
					if doc then
						return doc, label
					end
				end
			end
		end
	end
	if cancelled() then
		return nil
	end
	local meta, done = nil, false
	UI.meta.request(track, function(result)
		meta = result or nil
		done = true
	end)
	local waited = 0
	while not done and waited < 6 and not cancelled() do
		task.wait(0.05)
		waited += 0.05
	end
	if cancelled() then
		return nil
	end
	if meta and meta.lyrics then
		local doc, label = take(meta.lyrics, "Song tag")
		if doc then
			return doc, label
		end
	end
	local length = musicSound.TimeLength
	local info = L.queryInfo(track, meta, length)
	local key = L.cacheKey(info)
	if hasFS then
		local cached = fsRead(L.dir .. "/" .. key .. ".lrc")
		if cached and #cached > 0 then
			local doc, label = take(cached, "Saved lyrics")
			if doc then
				return doc, label
			end
		end
		local plainCached = fsRead(L.dir .. "/" .. key .. ".txt")
		if plainCached and #plainCached > 0 then
			take(plainCached, "Saved lyrics")
		end
	end
	if settings.lyricsOnline and not cancelled() and info.title ~= "" then
		local synced, plain = L.fetchOnline(info)
		if cancelled() then
			return nil
		end
		if hasFS and (synced or plain) then
			pcall(function()
				fsEnsure(L.dir)
				if synced then
					fsWrite(L.dir .. "/" .. key .. ".lrc", synced)
				elseif plain then
					fsWrite(L.dir .. "/" .. key .. ".txt", plain)
				end
			end)
		end
		local doc, label = take(synced, "LRCLIB")
		if doc then
			return doc, label
		end
		take(plain, "LRCLIB")
	end
	if fallback then
		return fallback.doc, fallback.label
	end
	return nil
end

local V = UI.lyrics.view
V.mode = nil
V.token = 0
V.buildToken = 0
V.status = "idle"
V.trackPath = nil
V.doc = nil
V.label = ""
V.items = {}
V.rows = {}
V.cache = {}
V.cacheCount = 0
V.cur = 0
V.scrollY = 0
V.manualUntil = 0
V.snap = 0
V.builtSize = 0
V.padHeight = -1
V.hover = false
V.BG = Color3.new(0.085, 0.085, 0.1)
V.FULL_BG = Color3.new(0.045, 0.045, 0.06)
V.DIM = 0.55
V.GRADIENT = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.46, 0),
	NumberSequenceKeypoint.new(0.54, V.DIM),
	NumberSequenceKeypoint.new(1, V.DIM),
})

function V.baseSize()
	local size = tonumber(settings.lyricsSize) or 20
	size = math.clamp(size, 12, 40)
	if V.mode == "full" then
		return math.floor(size * 1.55 + 0.5)
	end
	return size
end

function V.animOn()
	return settings.lyricsAnim ~= false
end

function V.offsetSeconds()
	return (tonumber(settings.lyricsOffset) or 0) / 1000
end

function V.now()
	return musicSound.TimePosition + V.offsetSeconds()
end

function V.textBtn(text, width, parent)
	local b = new("TextButton", {
		Size = UDim2.fromOffset(width, 32),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.3,
		AutoButtonColor = false,
		Text = text,
		TextColor3 = C.text,
		TextSize = 16,
		FontFace = sans(),
	}, parent)
	corner(b, 6)
	b.MouseEnter:Connect(function()
		b.BackgroundTransparency = 0.05
	end)
	b.MouseLeave:Connect(function()
		b.BackgroundTransparency = 0.3
	end)
	return b
end

function V.header(parent, titleWidth)
	local title = new("TextLabel", {
		Position = UDim2.new(0, 16, 0, 8),
		Size = UDim2.new(1, -titleWidth, 0, 22),
		BackgroundTransparency = 1,
		Text = "Lyrics",
		TextColor3 = C.text,
		TextSize = 16,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, parent)
	local sub = new("TextLabel", {
		Position = UDim2.new(0, 16, 0, 30),
		Size = UDim2.new(1, -titleWidth, 0, 16),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = C.sub,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Medium),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, parent)
	return title, sub
end

function V.lift(root, base)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("GuiObject") then
			d.ZIndex = (tonumber(d.ZIndex) or 1) + base
		end
	end
end

function V.ensureUI()
	if V.panel then
		return
	end
	V.panel = new("Frame", {
		Name = "LyricsPanel",
		Position = UDim2.new(0, 16, 0, 16),
		Size = UDim2.new(0, 356, 1, -40),
		BackgroundColor3 = V.BG,
		BorderSizePixel = 0,
		Active = true,
		Visible = false,
		ZIndex = 40,
	}, UI.musicPage)
	corner(V.panel, 8)
	new("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.92, Thickness = 1 }, V.panel)
	V.panelTitle, V.panelSub = V.header(V.panel, 100)
	local fullBtn = iconBtn("", { "frame-expanded" }, 32, V.panel, 32, false)
	fullBtn.AnchorPoint = Vector2.new(1, 0)
	fullBtn.Position = UDim2.new(1, -52, 0, 8)
	fullBtn.MouseButton1Click:Connect(function()
		V.setMode("full")
	end)
	local closeBtn = iconBtn("", { "x" }, 32, V.panel, 32, false)
	closeBtn.AnchorPoint = Vector2.new(1, 0)
	closeBtn.Position = UDim2.new(1, -12, 0, 8)
	closeBtn.MouseButton1Click:Connect(function()
		V.close()
	end)
	V.panelHost = new("Frame", {
		Position = UDim2.new(0, 6, 0, 54),
		Size = UDim2.new(1, -12, 1, -60),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Active = true,
	}, V.panel)

	V.full = new("Frame", {
		Name = "LyricsFullscreen",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = V.FULL_BG,
		BackgroundTransparency = 0.02,
		BorderSizePixel = 0,
		Active = true,
		Visible = false,
		ZIndex = 60,
	}, UI.windowFrame)
	corner(V.full, 8)
	new("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.9, Thickness = 1 }, V.full)
	V.fullTitle, V.fullSub = V.header(V.full, 330)
	V.fullTitle.Position = UDim2.new(0, 24, 0, 10)
	V.fullSub.Position = UDim2.new(0, 24, 0, 32)
	V.fullTitle.TextSize = 18
	local exitBtn = iconBtn("", { "x" }, 32, V.full, 32, false)
	exitBtn.AnchorPoint = Vector2.new(1, 0)
	exitBtn.Position = UDim2.new(1, -16, 0, 12)
	exitBtn.MouseButton1Click:Connect(function()
		V.setMode("panel")
	end)
	local plus = V.textBtn("+", 32, V.full)
	plus.AnchorPoint = Vector2.new(1, 0)
	plus.Position = UDim2.new(1, -60, 0, 12)
	plus.MouseButton1Click:Connect(function()
		V.nudge(100)
	end)
	V.offsetLabel = new("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -98, 0, 12),
		Size = UDim2.fromOffset(74, 32),
		BackgroundTransparency = 1,
		Text = "Sync 0.0s",
		TextColor3 = C.sub,
		TextSize = 13,
		FontFace = sans(Enum.FontWeight.Medium),
	}, V.full)
	local minus = V.textBtn("-", 32, V.full)
	minus.AnchorPoint = Vector2.new(1, 0)
	minus.Position = UDim2.new(1, -176, 0, 12)
	minus.MouseButton1Click:Connect(function()
		V.nudge(-100)
	end)
	V.fullHost = new("Frame", {
		Position = UDim2.new(0, 40, 0, 62),
		Size = UDim2.new(1, -80, 1, -150),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, V.full)

	local bar = new("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -8),
		Size = UDim2.new(1, 0, 0, 76),
		BackgroundTransparency = 1,
	}, V.full)
	V.fullCur = new("TextLabel", {
		Position = UDim2.new(0, 40, 0, 0),
		Size = UDim2.fromOffset(48, 20),
		BackgroundTransparency = 1,
		Text = "0:00",
		TextColor3 = C.sub,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Medium),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, bar)
	V.fullTotal = new("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -40, 0, 0),
		Size = UDim2.fromOffset(48, 20),
		BackgroundTransparency = 1,
		Text = "0:00",
		TextColor3 = C.sub,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Medium),
		TextXAlignment = Enum.TextXAlignment.Right,
	}, bar)
	V.fullSeek = makeSlider(bar, UDim2.new(0, 96, 0, 0), UDim2.new(1, -192, 0, 20), function(a)
		V.fullCur.Text = fmtTime(a * musicSound.TimeLength)
	end, function(a)
		if musicSound.TimeLength > 0 then
			musicSound.TimePosition = a * musicSound.TimeLength
		end
	end)
	local controls = new("Frame", { Position = UDim2.new(0, 0, 0, 22), Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1 }, bar)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 14),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, controls)
	local prev = iconBtn("", { "skip-previous-small" }, 40, controls, 40, false)
	prev.LayoutOrder = 1
	prev.MouseButton1Click:Connect(musicPrev)
	V.playBtn = new("TextButton", { Size = UDim2.fromOffset(48, 48), Text = "", AutoButtonColor = false, LayoutOrder = 2 }, controls)
	corner(V.playBtn, 24)
	accentize(V.playBtn)
	V.playIcon = newIcon(V.playBtn, { "play-large" }, true, 22, Color3.new(1, 1, 1))
	V.playIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	V.playIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
	V.playBtn.MouseButton1Click:Connect(musicTogglePlay)
	local nxt = iconBtn("", { "skip-next-small" }, 40, controls, 40, false)
	nxt.LayoutOrder = 3
	nxt.MouseButton1Click:Connect(musicNext)

	V.lift(V.panel, 40)
	V.lift(V.full, 60)
	V.body = new("Frame", { Name = "LyricsBody", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Active = true }, V.panelHost)
	V.stage = new("ScrollingFrame", {
		Name = "LyricsStage",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		Active = true,
		Visible = false,
	}, V.body)
	V.list = new("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder }, V.stage)
	V.pad = padding(V.stage, 60, 0, 60, 0)
	V.fadeTop = new("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = V.BG, BorderSizePixel = 0, ZIndex = 3, Visible = false }, V.body)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 1) }, V.fadeTop)
	V.fadeBottom = new("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = V.BG,
		BorderSizePixel = 0,
		ZIndex = 3,
		Visible = false,
	}, V.body)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, V.fadeBottom)
	V.msg = new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0.8, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = C.sub,
		TextSize = 15,
		TextWrapped = true,
		FontFace = sans(Enum.FontWeight.Medium),
		ZIndex = 4,
	}, V.body)

	V.lift(V.body, 60)

	V.stage.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			V.manualUntil = os.clock() + 3.2
		end
	end)
	V.stage.MouseEnter:Connect(function()
		V.hover = true
	end)
	V.stage.MouseLeave:Connect(function()
		V.hover = false
	end)
	track(userInputService.InputChanged:Connect(function(input)
		if V.hover and input.UserInputType == Enum.UserInputType.MouseWheel then
			V.manualUntil = os.clock() + 3.2
		end
	end))
end

function V.nudge(delta)
	local value = math.clamp((tonumber(settings.lyricsOffset) or 0) + delta, -2000, 2000)
	setSetting("lyricsOffset", value)
end

function V.updateOffsetLabel()
	if V.offsetLabel then
		V.offsetLabel.Text = string.format("Sync %+.1fs", V.offsetSeconds())
	end
end

function V.refreshHeader()
	if not V.panel then
		return
	end
	local title, sub = "Lyrics", ""
	local trackNow = musicCurrent
	if trackNow then
		title = UI.meta.title(trackNow, UI.meta.get(trackNow))
	end
	if V.status == "ready" and V.doc then
		local parts = {}
		if V.label ~= "" then
			parts[#parts + 1] = V.label
		end
		if V.doc.wordSynced then
			parts[#parts + 1] = V.doc.estimated and "Word timing estimated" or "Synced by word"
		elseif V.doc.synced then
			parts[#parts + 1] = "Words estimated from line timing"
		else
			parts[#parts + 1] = "Not synced"
		end
		if V.doc.duet then
			parts[#parts + 1] = "Duet"
		end
		sub = table.concat(parts, "  -  ")
	elseif V.status == "loading" then
		sub = "Looking for lyrics..."
	elseif V.status == "none" then
		sub = "No lyrics found"
	end
	V.panelTitle.Text = title
	V.panelSub.Text = sub
	V.fullTitle.Text = title
	V.fullSub.Text = sub
end

function V.showMessage(text)
	if not V.msg then
		return
	end
	V.msg.Text = text or ""
	V.msg.Visible = text ~= nil and text ~= ""
	V.stage.Visible = false
	V.fadeTop.Visible = false
	V.fadeBottom.Visible = false
end

function V.clearRows()
	for _, row in ipairs(V.rows) do
		row:Destroy()
	end
	V.rows = {}
	V.items = {}
end

function V.makeItems(doc)
	local list = {}
	if not doc.synced then
		for _, line in ipairs(doc.lines) do
			list[#list + 1] = { line = line, plain = true, rest = line.text == "", voice = 1 }
		end
		return list
	end
	local lines = doc.lines
	local total = #lines
	if lines[1] and lines[1].t >= 4 then
		list[#list + 1] = { rest = true, dots = true, t = 0.2, e = lines[1].t, voice = 1 }
	end
	local maxEnd = 0
	for i, line in ipairs(lines) do
		if line.rest then
			if i < total and line.n - line.t >= 4 then
				list[#list + 1] = { rest = true, dots = true, t = line.t, e = line.n, voice = 1 }
			end
		else
			list[#list + 1] = {
				line = line,
				t = line.t,
				e = line.e,
				n = line.n,
				voice = line.voice,
				bg = line.bg,
			}
			maxEnd = math.max(maxEnd, line.e)
			local nextLine = lines[i + 1]
			if nextLine and not nextLine.rest and nextLine.t - maxEnd >= 6 then
				list[#list + 1] = { rest = true, dots = true, t = maxEnd + 0.4, e = nextLine.t - 0.1, voice = 1 }
			end
		end
	end
	return list
end

function V.wordColor(item)
	if V.doc and V.doc.duet and item.voice == 2 then
		return accent():Lerp(Color3.new(1, 1, 1), 0.55)
	end
	return C.text
end

function V.alignment(item)
	if not (V.doc and V.doc.duet) then
		return Enum.HorizontalAlignment.Left, 0
	end
	if item.voice == 2 then
		return Enum.HorizontalAlignment.Right, 1
	elseif item.voice == 0 then
		return Enum.HorizontalAlignment.Center, 0.5
	end
	return Enum.HorizontalAlignment.Left, 0
end

function V.makeRow(item, index, size)
	local align, anchorX = V.alignment(item)
	local row = new("Frame", {
		Name = "Line" .. index,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = index,
	}, V.stage)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, HorizontalAlignment = align, SortOrder = Enum.SortOrder.LayoutOrder }, row)
	local gap = item.bg and size * 0.08 or size * 0.3
	padding(row, gap, size * 0.5, gap, size * 0.5)
	item.row = row
	if item.plain then
		if item.rest then
			new("Frame", { Size = UDim2.new(1, 0, 0, size * 0.5), BackgroundTransparency = 1 }, row)
			return row
		end
		new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Text = item.line.text,
			TextColor3 = C.text,
			TextTransparency = 0.08,
			TextSize = math.floor(size * 0.85 + 0.5),
			TextWrapped = true,
			FontFace = sans(Enum.FontWeight.Medium),
			TextXAlignment = Enum.TextXAlignment.Left,
		}, row)
		return row
	end
	if item.dots then
		local holder = new("Frame", {
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.new(0, 0, 0, size * 0.8),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
		}, row)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, math.floor(size * 0.45)),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, holder)
		padding(holder, 0, 0, 0, size * 0.25)
		item.dotFrames = {}
		for k = 1, 3 do
			local dot = new("Frame", {
				Size = UDim2.fromOffset(math.floor(size * 0.42), math.floor(size * 0.42)),
				BackgroundColor3 = C.text,
				BackgroundTransparency = 0.78,
				BorderSizePixel = 0,
				LayoutOrder = k,
			}, holder)
			corner(dot, 100)
			item.dotFrames[k] = dot
		end
		item.dotScale = new("UIScale", { Scale = 1 }, holder)
		item.dotState = -1
		return row
	end

	local textSize = item.bg and math.max(11, math.floor(size * 0.72 + 0.5)) or size
	local font = item.bg and sans(Enum.FontWeight.Medium) or sans(Enum.FontWeight.Bold)
	local color = V.wordColor(item)
	local wrap = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, row)
	local flow = new("Frame", {
		AnchorPoint = Vector2.new(anchorX, 0),
		Position = UDim2.new(anchorX, 0, 0, 0),
		Size = UDim2.new(0.9, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, wrap)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = align,
		Wraps = true,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, flow)
	item.flow = flow
	item.textSize = textSize
	item.words = {}
	local spacePad = math.floor(textSize * 0.3 + 0.5)
	for k, word in ipairs(item.line.words) do
		local holder = new("Frame", {
			Size = UDim2.new(0, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			LayoutOrder = k,
		}, flow)
		local sizer = new("TextLabel", {
			Size = UDim2.new(0, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			Text = word.text,
			TextTransparency = 1,
			TextSize = textSize,
			FontFace = font,
		}, holder)
		local label = new("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = word.text,
			TextColor3 = color,
			TextTransparency = 0.6,
			TextSize = textSize,
			FontFace = font,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, holder)
		if word.space then
			padding(sizer, 0, spacePad, 0, 0)
			padding(label, 0, spacePad, 0, 0)
		end
		local gradient = new("UIGradient", { Transparency = V.GRADIENT, Enabled = false }, label)
		item.words[k] = {
			t = word.t,
			e = word.e,
			holder = holder,
			sizer = sizer,
			label = label,
			gradient = gradient,
			ratio = nil,
			key = nil,
		}
	end
	local hit = new("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 5 }, wrap)
	hit.MouseButton1Click:Connect(function()
		V.seek(item)
	end)
	item.scale = new("UIScale", { Scale = 1 }, flow)
	return row
end

function V.seek(item)
	if not (V.doc and V.doc.synced and item.t) then
		return
	end
	local length = musicSound.TimeLength
	if length <= 0 then
		return
	end
	musicSound.TimePosition = math.clamp(item.t - V.offsetSeconds(), 0, length)
	V.manualUntil = 0
end

function V.build()
	V.buildToken += 1
	local token = V.buildToken
	V.clearRows()
	V.status = "building"
	V.cur = 0
	local doc = V.doc
	if not doc then
		return
	end
	local size = V.baseSize()
	V.builtSize = size
	local items = V.makeItems(doc)
	V.items = items
	V.showMessage("")
	for index, item in ipairs(items) do
		local ok = pcall(function()
			V.rows[#V.rows + 1] = V.makeRow(item, index, size)
			V.lift(item.row, 60)
		end)
		if not ok then
			item.broken = true
		end
		if index % 12 == 0 then
			task.wait()
			if token ~= V.buildToken then
				return
			end
		end
	end
	if token ~= V.buildToken then
		return
	end
	V.stage.Visible = true
	V.fadeTop.Visible = doc.synced
	V.fadeBottom.Visible = doc.synced
	V.fadeTop.BackgroundColor3 = V.mode == "full" and V.FULL_BG or V.BG
	V.fadeBottom.BackgroundColor3 = V.fadeTop.BackgroundColor3
	V.msg.Visible = false
	V.snap = 4
	V.padHeight = -1
	V.stage.CanvasPosition = Vector2.new(0, 0)
	V.scrollY = 0
	V.status = "ready"
	V.refreshHeader()
end

V.rebuildToken = 0
function V.rebuildSoon()
	V.rebuildToken += 1
	local token = V.rebuildToken
	task.delay(0.45, function()
		if token == V.rebuildToken and V.mode and V.doc and (V.status == "ready" or V.status == "building") and V.baseSize() ~= V.builtSize then
			task.spawn(V.build)
		end
	end)
end

function V.finishLoad(token, path, doc, label)
	if token ~= V.token then
		return
	end
	if not doc then
		V.status = "none"
		V.doc = nil
		V.showMessage("No lyrics found for this song.\nPut a .lrc or .ttml file next to it, or turn on online lookup in Settings.")
		V.refreshHeader()
		return
	end
	V.doc = doc
	V.label = label or ""
	if V.cacheCount >= 8 then
		V.cache, V.cacheCount = {}, 0
	end
	if not V.cache[path] then
		V.cacheCount += 1
	end
	V.cache[path] = { doc = doc, label = V.label }
	V.build()
end

function V.load(trackNow)
	V.token += 1
	local token = V.token
	V.buildToken += 1
	V.trackPath = trackNow.path
	V.doc = nil
	V.clearRows()
	local cached = V.cache[trackNow.path]
	if cached then
		V.finishLoad(token, trackNow.path, cached.doc, cached.label)
		return
	end
	V.status = "loading"
	V.showMessage("Looking for lyrics...")
	V.refreshHeader()
	task.spawn(function()
		local ok, doc, label = pcall(UI.lyrics.resolve, trackNow, function()
			return token ~= V.token or not V.mode
		end)
		if token ~= V.token then
			return
		end
		if not V.mode then
			return
		end
		if not ok then
			doc, label = nil, nil
		end
		V.finishLoad(token, trackNow.path, doc, label)
	end)
end

function V.setMode(mode)
	V.ensureUI()
	local before = V.mode
	V.mode = mode
	if mode == nil then
		V.panel.Visible = false
		V.full.Visible = false
		return
	end
	V.panel.Visible = mode == "panel"
	V.full.Visible = mode == "full" and UI.content.Visible
	V.body.Parent = mode == "full" and V.fullHost or V.panelHost
	V.fadeTop.BackgroundColor3 = mode == "full" and V.FULL_BG or V.BG
	V.fadeBottom.BackgroundColor3 = V.fadeTop.BackgroundColor3
	V.updateOffsetLabel()
	V.padHeight = -1
	if before ~= nil and before ~= mode and V.doc and V.status == "ready" and V.baseSize() ~= V.builtSize then
		task.spawn(V.build)
	end
end

function V.open(mode)
	V.setMode(mode or "panel")
	if not musicCurrent then
		V.status = "idle"
		V.trackPath = nil
		V.showMessage("Play a song to see its lyrics.")
		V.refreshHeader()
		return
	end
	if V.trackPath ~= musicCurrent.path or V.status == "none" or V.status == "idle" then
		V.load(musicCurrent)
	elseif V.status == "ready" then
		if V.baseSize() ~= V.builtSize then
			task.spawn(V.build)
		else
			V.snap = 4
		end
		V.refreshHeader()
	end
end

function V.close()
	if not V.mode then
		return
	end
	V.setMode(nil)
	V.token += 1
	if V.status ~= "ready" then
		V.buildToken += 1
		V.status = "idle"
		V.trackPath = nil
	end
end

function V.toggle()
	if V.mode then
		V.close()
	else
		V.open("panel")
	end
end

function V.targetFor(item)
	local row = item.row
	if not row or not V.stage then
		return nil
	end
	local scale = math.max(UI.scaleValue or 1, 0.05)
	local rowY = row.AbsolutePosition.Y - V.stage.AbsolutePosition.Y + V.stage.CanvasPosition.Y * scale
	return (rowY + row.AbsoluteSize.Y / 2 - V.stage.AbsoluteSize.Y / 2) / scale
end

function V.tint(item, level, dclass)
	local base
	if level == "past" then
		base = 0.55 + math.min(dclass, 4) * 0.07
	elseif level == "future" then
		base = V.DIM + math.min(math.max(dclass - 1, 0), 4) * 0.08
	else
		base = 0.08
	end
	if item.bg then
		base = math.min(base + 0.14, 0.92)
	end
	return base
end

function V.applyStatic(item, level, dclass, fade)
	local tt = V.tint(item, level, dclass)
	if fade and fade > 0 then
		tt = tt * (1 - fade)
	end
	if item.plain then
		return
	end
	if item.dots then
		return
	end
	for _, w in ipairs(item.words) do
		if w.gradient.Enabled then
			w.gradient.Enabled = false
		end
		if w.label.TextTransparency ~= tt then
			w.label.TextTransparency = tt
		end
		if w.dy and w.dy ~= 0 then
			w.dy = 0
			w.label.Position = UDim2.new(0.5, 0, 0.5, 0)
		end
		if w.us and w.us.Scale ~= 1 then
			w.us.Scale = 1
		end
		w.key = nil
	end
	if item.scale and item.scale.Scale ~= 1 then
		item.scale.Scale = 1
	end
end

function V.updateActive(item, now, animated)
	local size = item.textSize
	local sinceEnter = os.clock() - (item.enterAt or 0)
	local pulse = 1
	if animated then
		local progress = math.clamp((now - item.t) / 0.35, 0, 1)
		pulse = 1 + 0.035 * math.sin(math.pi * progress * 0.5)
	end
	if item.scale and math.abs(item.scale.Scale - pulse) > 0.002 then
		item.scale.Scale = pulse
	end
	for k, w in ipairs(item.words) do
		local p
		if now >= w.e then
			p = 1
		elseif now <= w.t then
			p = 0
		else
			p = (now - w.t) / math.max(w.e - w.t, 0.05)
		end
		local q = math.floor(p * 60 + 0.5)
		local y = 0
		local grow = 1
		if animated then
			if p > 0 and p < 1 then
				local wave = math.sin(math.pi * p)
				y = y - size * 0.1 * wave
				grow = 1 + 0.05 * wave
			end
			local age = sinceEnter - (k - 1) * 0.04
			if age < 0.4 then
				local ep = math.clamp(age / 0.4, 0, 1)
				local ease = 1 - (1 - ep) ^ 3
				y = y + (1 - ease) * size * 0.42
			end
		end
		local key = q * 1000 + math.floor(y * 4 + 0.5) * 3 + math.floor((grow - 1) * 200)
		if w.key ~= key then
			w.key = key
			if not w.gradient.Enabled then
				w.gradient.Enabled = true
			end
			if w.label.TextTransparency ~= 0 then
				w.label.TextTransparency = 0
			end
			if not w.ratio then
				local full = w.holder.AbsoluteSize.X
				local text = w.sizer.TextBounds.X
				w.ratio = (full > 0 and text > 0) and math.clamp(text / full, 0.4, 1) or 1
			end
			w.gradient.Offset = Vector2.new(-0.05 + p * (w.ratio + 0.1) - 0.5, 0)
			local yi = math.floor(y * 2 + 0.5) / 2
			if yi ~= (w.dy or 0) then
				w.dy = yi
				w.label.Position = UDim2.new(0.5, 0, 0.5, yi)
			end
			if grow ~= 1 or w.us then
				if not w.us then
					w.us = new("UIScale", { Scale = 1 }, w.label)
				end
				w.us.Scale = grow
			end
		end
	end
end

function V.updateDots(item, now, active)
	local state
	local p = 0
	if active then
		p = math.clamp((now - item.t) / math.max(item.e - item.t, 0.1), 0, 1)
		state = math.floor(p * 90)
	else
		state = now < item.t and -1 or -2
	end
	local breath = 1
	if active then
		breath = 1 + 0.08 * math.sin(os.clock() * 3.2)
		local left = item.e - now
		if left < 0.5 then
			breath = breath * (0.65 + 0.35 * math.max(left, 0) / 0.5)
		end
	end
	if item.dotScale and math.abs(item.dotScale.Scale - breath) > 0.004 then
		item.dotScale.Scale = breath
	end
	if item.dotState == state then
		return
	end
	item.dotState = state
	for k, dot in ipairs(item.dotFrames) do
		local lit = active and math.clamp(p * 3 - (k - 1), 0, 1) or 0
		dot.BackgroundTransparency = 0.8 - 0.78 * lit
	end
end

function V.step(dt)
	if V.full then
		local show = V.mode == "full" and UI.content.Visible
		if V.full.Visible ~= show then
			V.full.Visible = show
		end
	end
	if not V.mode or not UI.content.Visible then
		return
	end
	if V.mode == "panel" and not UI.musicPage.Visible then
		return
	end
	if musicCurrent then
		if V.trackPath ~= musicCurrent.path then
			V.load(musicCurrent)
			return
		end
	elseif V.trackPath ~= nil then
		V.token += 1
		V.buildToken += 1
		V.trackPath, V.doc, V.status = nil, nil, "idle"
		V.clearRows()
		V.showMessage("Play a song to see its lyrics.")
		V.refreshHeader()
		return
	end
	if V.mode == "full" then
		if not V.fullSeek.dragging then
			local length = musicSound.TimeLength
			V.fullSeek.set(length > 0 and musicSound.TimePosition / length or 0)
			V.fullCur.Text = fmtTime(musicSound.TimePosition)
		end
		V.fullTotal.Text = fmtTime(musicSound.TimeLength)
		local icon = musicSound.IsPlaying and "pause-large" or "play-large"
		if V.playIcon.Text ~= icon then
			V.playIcon.Text = icon
		end
	end
	if V.status ~= "ready" or not V.doc then
		return
	end
	local items = V.items
	local count = #items
	if count == 0 then
		return
	end
	local stage = V.stage
	local height = stage.AbsoluteSize.Y / math.max(UI.scaleValue or 1, 0.05)
	if math.abs(height - V.padHeight) > 2 then
		V.padHeight = height
		local half = math.max(30, math.floor(height / 2))
		V.pad.PaddingTop = UDim.new(0, half)
		V.pad.PaddingBottom = UDim.new(0, half)
		V.canvasY = nil
		V.snap = math.max(V.snap, 3)
	end
	local content = V.list.AbsoluteContentSize
	local contentY = type(content.Y) == "number" and content.Y or 0
	if contentY > 0 and math.abs(contentY - (V.canvasY or 0)) > 1 then
		V.canvasY = contentY
		stage.CanvasSize = UDim2.new(0, 0, 0, math.ceil(contentY / math.max(UI.scaleValue or 1, 0.05) + V.pad.PaddingTop.Offset + V.pad.PaddingBottom.Offset) + 4)
	end
	if not V.doc.synced then
		return
	end

	local now = V.now()
	local animated = V.animOn()
	local cur = 0
	for i = 1, count do
		local item = items[i]
		if item.t > now then
			break
		end
		if not item.bg then
			cur = i
		end
	end
	local changed = cur ~= V.cur
	for i = 1, count do
		local item = items[i]
		if not item.broken then
			local active = item.t <= now and (now < item.e + 0.35 or i == cur)
			if item.dots then
				active = item.t <= now and now < item.e
				V.updateDots(item, now, active)
			elseif active then
				if item.mode ~= "active" then
					item.mode = "active"
					item.enterAt = os.clock()
					item.fade = 0
					item.restKey = nil
				end
				V.updateActive(item, now, animated)
			else
				local level = now < item.t and "future" or "past"
				local dclass = math.abs(i - cur)
				if item.mode == "active" then
					item.mode = level
					item.fade = (level == "past" and animated and now - item.e < 1) and 1 or 0
					item.restKey = nil
				elseif item.mode ~= level then
					item.mode = level
					item.fade = 0
					item.restKey = nil
				end
				if item.fade and item.fade > 0 then
					item.fade = math.max(0, item.fade - dt * 5)
					V.applyStatic(item, level, dclass, item.fade)
					item.restKey = nil
				else
					local key = (level == "past" and 10 or 20) + math.min(dclass, 5)
					if item.restKey ~= key then
						item.restKey = key
						V.applyStatic(item, level, dclass, 0)
					end
				end
			end
		end
	end
	V.cur = cur

	local clock = os.clock()
	local manual = clock < V.manualUntil
	if manual then
		V.wasManual = true
		return
	end
	if V.wasManual then
		V.wasManual = false
		V.scrollY = stage.CanvasPosition.Y
	end
	local focus = items[cur]
	if cur == 0 then
		focus = items[1]
	end
	if not focus then
		return
	end
	local target = V.targetFor(focus)
	if not target then
		return
	end
	if V.snap > 0 then
		V.snap -= 1
		V.scrollY = target
	else
		local rate = animated and 9 or 22
		V.scrollY = V.scrollY + (target - V.scrollY) * (1 - math.exp(-dt * rate))
	end
	if math.abs(stage.CanvasPosition.Y - V.scrollY) > 0.25 then
		stage.CanvasPosition = Vector2.new(0, V.scrollY)
	end
end

function V.resetStates()
	for _, item in ipairs(V.items) do
		item.mode, item.restKey, item.fade = nil, nil, nil
		for _, w in ipairs(item.words or {}) do
			w.key = nil
		end
	end
end

do
	local lyricsBtn = iconBtn("", { "four-bars-horizontal-left-aligned", "music-note" }, 36, UI.musicPanel, 36, false)
	lyricsBtn.Position = UDim2.new(0, 278, 0, 130)
	lyricsBtn.Visible = musicCurrent ~= nil
	lyricsBtn.MouseButton1Click:Connect(V.toggle)
	V.btn = lyricsBtn
end

track(runService.Heartbeat:Connect(function(dt)
	if V.mode or V.full then
		V.step(dt)
	end
end))

bind("lyricsSize", function()
	if V.mode and V.doc then
		V.rebuildSoon()
	end
end, true)
bind("lyricsOffset", function()
	V.updateOffsetLabel()
end, true)
bind("lyricsAnim", function()
	V.resetStates()
end, true)
onCleanup(function()
	V.buildToken += 1
	V.token += 1
	V.mode = nil
end)

UI.consolePage = new("Frame", { Name = "ConsolePage", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false }, UI.pageContainer)
UI.consoleBar = new("Frame", { Size = UDim2.new(1, -48, 0, 32), Position = UDim2.new(0, 24, 0, 16), BackgroundTransparency = 1 }, UI.consolePage)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }, UI.consoleBar)
UI.consoleClearBtn = iconBtn("Clear", { "trash-can" }, 96, UI.consoleBar, 32, false)
UI.consoleCopyBtn = iconBtn("Copy", { "two-stacked-squares" }, 96, UI.consoleBar, 32, false)

do
	local ROW_BUFFER = 6
	local MAX_ROWS = 50000
	local MAX_CHARS = 100000
	local PAD = 8
	local STAMP_COLOR = "#6B6B78"
	local logColors = {
		[Enum.MessageType.MessageOutput] = Color3.fromHex("#E6E6E6"),
		[Enum.MessageType.MessageInfo] = Color3.fromHex("#61AFEF"),
		[Enum.MessageType.MessageWarning] = Color3.fromHex("#E5C07B"),
		[Enum.MessageType.MessageError] = Color3.fromHex("#E06C75"),
	}
	local defaultColor = Color3.fromHex("#E6E6E6")
	local view = { rowH = 17, charW = 8, cols = 80, entries = {}, rowText = {}, rowKind = {}, rows = 0, pool = {}, poolRow = {}, poolSize = 0, canvasH = 16, stick = true, resizeToken = 0 }
	local dirty = false

	UI.consoleScroll = new("ScrollingFrame", {
		Name = "ConsoleOutput",
		Position = UDim2.new(0, 24, 0, 60),
		Size = UDim2.new(1, -48, 1, -84),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.6,
		ScrollBarThickness = 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		CanvasSize = UDim2.new(0, 0, 0, 0),
	}, UI.consolePage)
	corner(UI.consoleScroll, 8)
	UI.consoleJump = iconBtn("", { "arrow-down-to-line" }, 34, UI.consolePage, 34, true)
	UI.consoleJump.Position = UDim2.new(1, -70, 1, -68)
	UI.consoleJump.Visible = false

	local function num(value, fallback)
		return type(value) == "number" and value or fallback
	end

	local function fontSize()
		return math.clamp(math.floor(num(settings.consoleFontSize, 13)), 9, 24)
	end

	local function viewSize()
		local size = UI.consoleScroll.AbsoluteSize
		local scale = UI.scaleValue or 1
		local w, h = num(size.X, 700) / scale, num(size.Y, 320) / scale
		if w < 120 then
			w = 700
		end
		if h < 40 then
			h = 320
		end
		return w, h
	end

	local function calcCols()
		local width = viewSize()
		return math.max(20, math.floor((width - PAD * 2 - 8) / view.charW) - 1)
	end

	local function cleanText(text)
		text = tostring(text):gsub("\r\n", "\n"):gsub("\r", "\n"):gsub("\t", "    "):gsub("[%c]", function(c)
			return c == "\n" and c or ""
		end)
		text = text:gsub("\n+$", "")
		if not utf8.len(text) then
			text = text:gsub("[\128-\255]", "?")
		end
		local cut = utf8.offset(text, MAX_CHARS + 1)
		if cut then
			text = text:sub(1, cut - 1) .. "..."
		end
		return text
	end

	local function addRow(kind, text)
		local n = view.rows + 1
		view.rows = n
		view.rowText[n] = text
		view.rowKind[n] = kind
	end

	local function wrapEntry(entry)
		entry[4] = view.rows + 1
		local kind, text, stamp = entry[1], UI.stream.mask(entry[2]), entry[3]
		local indent = string.rep(" ", #stamp + 1)
		local cols = math.max(10, view.cols - #stamp - 1)
		local first = true
		for line in (text .. "\n"):gmatch("(.-)\n") do
			local pos, total = 1, #line
			repeat
				local nextPos = utf8.offset(line, cols + 1, pos)
				local piece
				if not nextPos or nextPos > total then
					piece = line:sub(pos)
					pos = total + 1
				else
					piece = line:sub(pos, nextPos - 1)
					pos = nextPos
				end
				if first then
					addRow(kind, '<font color="' .. STAMP_COLOR .. '">' .. stamp .. "</font> " .. esc(piece))
					first = false
				else
					addRow(kind, indent .. esc(piece))
				end
			until pos > total
		end
	end

	local function resetPool()
		view.poolRow = {}
		for i = 1, view.poolSize do
			local lbl = view.pool[i]
			if lbl then
				lbl.Visible = false
			end
		end
	end

	local function rebuildRows()
		view.rows = 0
		view.rowText, view.rowKind = {}, {}
		for _, e in ipairs(view.entries) do
			wrapEntry(e)
		end
		resetPool()
	end

	local function poolLabel(i)
		local lbl = view.pool[i]
		if not lbl then
			lbl = new("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -PAD * 2, 0, view.rowH),
				Text = "",
				TextColor3 = defaultColor,
				TextSize = fontSize(),
				FontFace = MONO,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextWrapped = false,
				RichText = true,
				Visible = false,
			}, UI.consoleScroll)
			view.pool[i] = lbl
		end
		return lbl
	end

	local function atBottom()
		local _, viewH = viewSize()
		return num(UI.consoleScroll.CanvasPosition.Y, 0) >= view.canvasH - viewH - view.rowH * 1.5
	end

	local function updateJump()
		UI.consoleJump.Visible = UI.consolePage.Visible and view.rows > 0 and not atBottom()
	end

	local function render()
		local _, viewH = viewSize()
		local rowH = view.rowH
		local top = num(UI.consoleScroll.CanvasPosition.Y, 0)
		local visibleRows = math.ceil(viewH / rowH) + 1
		local first = math.max(1, math.floor((top - PAD) / rowH) + 1 - ROW_BUFFER)
		local last = math.min(view.rows, first + visibleRows + ROW_BUFFER * 2)
		local wanted = visibleRows + ROW_BUFFER * 2 + 2
		if wanted > view.poolSize then
			view.poolSize = wanted
			view.poolRow = {}
		end
		local size = view.poolSize
		for i = 1, size do
			local lbl = view.pool[i]
			local r = view.poolRow[i]
			if lbl and r and (r < first or r > last) then
				lbl.Visible = false
				view.poolRow[i] = nil
			end
		end
		for r = first, last do
			local i = (r - 1) % size + 1
			local lbl = poolLabel(i)
			if view.poolRow[i] ~= r then
				view.poolRow[i] = r
				lbl.Text = view.rowText[r]
				lbl.TextColor3 = logColors[view.rowKind[r]] or defaultColor
				lbl.Position = UDim2.new(0, PAD, 0, PAD + (r - 1) * rowH)
				lbl.Visible = true
			end
		end
	end

	local function setCanvas()
		view.canvasH = view.rows * view.rowH + PAD * 2
		UI.consoleScroll.CanvasSize = UDim2.new(0, 0, 0, view.canvasH)
	end

	local function scrollToBottom()
		local _, viewH = viewSize()
		UI.consoleScroll.CanvasPosition = Vector2.new(0, math.max(0, view.canvasH - viewH))
	end

	local function dropOldest(count)
		local entries = view.entries
		local total = #entries
		count = math.min(count, total)
		if count <= 0 then
			return
		end
		table.move(entries, count + 1, total, 1)
		for i = total - count + 1, total do
			entries[i] = nil
		end
		rebuildRows()
	end

	local function enforceLimits()
		local max = math.max(50, num(settings.consoleMax, 300))
		local count = #view.entries
		if count > max + math.max(50, math.floor(max * 0.1)) then
			dropOldest(count - max)
		end
		local guard = 0
		while view.rows > MAX_ROWS and #view.entries > 1 and guard < 8 do
			dropOldest(math.max(1, math.floor(#view.entries * 0.2)))
			guard = guard + 1
		end
	end

	local function flush()
		dirty = false
		local follow = view.stick or (settings.consoleAutoscroll and atBottom())
		view.stick = false
		local rowsBefore = view.rows
		enforceLimits()
		local removed = rowsBefore - view.rows
		local top = num(UI.consoleScroll.CanvasPosition.Y, 0)
		setCanvas()
		if removed > 0 and not follow then
			UI.consoleScroll.CanvasPosition = Vector2.new(0, math.max(0, top - removed * view.rowH))
		end
		render()
		if follow then
			task.defer(function()
				scrollToBottom()
				render()
				updateJump()
			end)
		end
		updateJump()
	end

	local function pushLog(msg, mtype)
		local entry = { mtype, cleanText(msg), os.date("%H:%M:%S"), 1 }
		local entries = view.entries
		entries[#entries + 1] = entry
		wrapEntry(entry)
		if not dirty then
			dirty = true
			task.delay(0.1, function()
				if running then
					flush()
				end
			end)
		end
	end

	local function clearLog()
		view.entries = {}
		view.stick = true
		rebuildRows()
		flush()
	end

	local function rawText()
		local out = {}
		for i, e in ipairs(view.entries) do
			out[i] = "[" .. e[3] .. "] " .. e[2]
		end
		return table.concat(out, "\n")
	end

	local function relayout(force)
		local cols = calcCols()
		local follow = atBottom()
		if cols ~= view.cols or force then
			view.cols = cols
			rebuildRows()
		end
		setCanvas()
		render()
		if follow then
			task.defer(function()
				scrollToBottom()
				render()
				updateJump()
			end)
		end
		updateJump()
	end

	local function applyFontSetting()
		local size = fontSize()
		view.rowH = size + 4
		view.charW = size * 0.6
		for i = 1, view.poolSize do
			local lbl = view.pool[i]
			if lbl then
				lbl.TextSize = size
				lbl.Size = UDim2.new(1, -PAD * 2, 0, view.rowH)
			end
		end
		view.cols = calcCols()
		rebuildRows()
		setCanvas()
		render()
		task.spawn(function()
			local measured
			pcall(function()
				local p = Instance.new("GetTextBoundsParams")
				p.Font = MONO
				p.Size = size
				p.Width = 100000
				p.Text = string.rep("M", 100)
				measured = textService:GetTextBoundsAsync(p).X / 100
			end)
			if fontSize() == size and type(measured) == "number" and measured >= 3 and math.abs(measured - view.charW) > 0.05 then
				view.charW = measured
				relayout(true)
			end
		end)
	end

	pcall(function()
		local history = logService:GetLogHistory()
		for i = math.max(1, #history - 200), #history do
			pushLog(history[i].message, history[i].messageType)
		end
	end)
	track(logService.MessageOut:Connect(function(msg, mtype)
		if settings.consoleCapture then
			pcall(pushLog, msg, mtype)
		end
	end))

	UI.consoleClearBtn.MouseButton1Click:Connect(clearLog)
	UI.consoleCopyBtn.MouseButton1Click:Connect(function()
		if setclipboard then
			pcall(setclipboard, rawText())
			notify("Console copied", "success")
		else
			notify("setclipboard is not supported by your executor", "warn")
		end
	end)
	UI.consoleJump.MouseButton1Click:Connect(function()
		scrollToBottom()
		render()
		updateJump()
	end)
	UI.consoleScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		render()
		updateJump()
	end)
	UI.consoleScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		view.resizeToken = view.resizeToken + 1
		local mine = view.resizeToken
		task.delay(0.15, function()
			if running and mine == view.resizeToken then
				relayout()
			end
		end)
	end)
	UI.consolePage:GetPropertyChangedSignal("Visible"):Connect(function()
		if UI.consolePage.Visible then
			task.defer(function()
				relayout()
			end)
		else
			UI.consoleJump.Visible = false
		end
	end)

	UI.stream.hooks[#UI.stream.hooks + 1] = function()
		relayout(true)
	end
	UI.consoleApi = { push = pushLog, clear = clearLog, flush = flush, relayout = relayout, view = view, text = rawText }

	bind("consoleFontSize", applyFontSetting)
	bind("consoleMax", function()
		flush()
	end, true)
	bind("consoleAutoscroll", function(on)
		if on then
			view.stick = false
		end
	end, true)
end

UI.spy = { kinds = {}, current = nil, selected = nil }

function UI.spy.num(n)
	if n ~= n then
		return "0/0"
	elseif n == math.huge then
		return "math.huge"
	elseif n == -math.huge then
		return "-math.huge"
	end
	return tostring(n)
end

function UI.spy.path(inst)
	local lp = players.LocalPlayer
	if lp and inst == lp then
		return 'game:GetService("Players").LocalPlayer'
	end
	local chain = {}
	local cur = inst
	while cur and cur ~= game do
		table.insert(chain, 1, cur)
		cur = cur.Parent
	end
	if cur ~= game then
		return "game:FindFirstChild(" .. string.format("%q", inst.Name) .. ", true)"
	end
	local out = "game"
	for i, part in ipairs(chain) do
		local name = part.Name
		if i == 1 then
			out = out .. ":GetService(" .. string.format("%q", name) .. ")"
		elseif name:match("^[%a_][%w_]*$") then
			out = out .. "." .. name
		else
			out = out .. "[" .. string.format("%q", name) .. "]"
		end
	end
	return out
end

function UI.spy.ser(v, depth, seen)
	local S = UI.spy
	local t = typeof(v)
	if t == "string" then
		return (string.format("%q", v):gsub("\\\n", "\\n"))
	elseif t == "number" then
		return S.num(v)
	elseif t == "boolean" or t == "nil" then
		return tostring(v)
	elseif t == "Instance" then
		return S.path(v)
	elseif t == "Vector3" then
		return "Vector3.new(" .. S.num(v.X) .. ", " .. S.num(v.Y) .. ", " .. S.num(v.Z) .. ")"
	elseif t == "Vector2" then
		return "Vector2.new(" .. S.num(v.X) .. ", " .. S.num(v.Y) .. ")"
	elseif t == "Color3" then
		return "Color3.new(" .. S.num(v.R) .. ", " .. S.num(v.G) .. ", " .. S.num(v.B) .. ")"
	elseif t == "UDim2" then
		return "UDim2.new(" .. S.num(v.X.Scale) .. ", " .. S.num(v.X.Offset) .. ", " .. S.num(v.Y.Scale) .. ", " .. S.num(v.Y.Offset) .. ")"
	elseif t == "UDim" then
		return "UDim.new(" .. S.num(v.Scale) .. ", " .. S.num(v.Offset) .. ")"
	elseif t == "CFrame" then
		local parts = {}
		for i, n in ipairs({ v:GetComponents() }) do
			parts[i] = S.num(n)
		end
		return "CFrame.new(" .. table.concat(parts, ", ") .. ")"
	elseif t == "BrickColor" then
		return "BrickColor.new(" .. string.format("%q", v.Name) .. ")"
	elseif t == "EnumItem" or t == "Enum" then
		return tostring(v)
	elseif t == "table" then
		if depth > 4 or seen[v] then
			return "{}"
		end
		seen[v] = true
		local count = 0
		for _ in pairs(v) do
			count += 1
		end
		local out = {}
		if #v == count then
			for i = 1, math.min(count, 60) do
				out[i] = S.ser(v[i], depth + 1, seen)
			end
		else
			local shown = 0
			for k, val in pairs(v) do
				shown += 1
				if shown > 60 then
					break
				end
				local key = (type(k) == "string" and k:match("^[%a_][%w_]*$")) and k or ("[" .. S.ser(k, depth + 1, seen) .. "]")
				out[#out + 1] = key .. " = " .. S.ser(val, depth + 1, seen)
			end
		end
		seen[v] = nil
		return "{" .. table.concat(out, ", ") .. "}"
	end
	return "nil"
end

function UI.spy.host(url)
	return tostring(url):match("^%a+://([^/%?]+)") or tostring(url)
end

function UI.spy.buildRemote(item)
	local S = UI.spy
	local remote, method, args = item[1], item[2], item[3]
	local list = {}
	for i = 1, args.n do
		list[i] = S.ser(args[i], 1, {})
	end
	local path = S.path(remote)
	local lines = {}
	if args.n > 0 then
		lines[1] = "local args = {"
		for i, text in ipairs(list) do
			lines[#lines + 1] = "\t[" .. i .. "] = " .. text .. ","
		end
		lines[#lines + 1] = "}"
	end
	local call = method == "InvokeServer" and "local result = " or ""
	local tail = args.n > 0 and ("unpack(args, 1, " .. args.n .. ")") or ""
	lines[#lines + 1] = call .. path .. ":" .. method .. "(" .. tail .. ")"
	local summary = table.concat(list, ", ")
	if #summary > 80 then
		summary = summary:sub(1, 80) .. "..."
	end
	return {
		remote = remote,
		args = args,
		name = remote.Name,
		method = method,
		tag = method == "InvokeServer" and "Invoke" or "Fire",
		summary = summary,
		code = table.concat(lines, "\n"),
		key = path .. method .. table.concat(list, ","),
		ignoreKey = remote,
		count = 1,
	}
end

function UI.spy.buildHttp(item)
	local S = UI.spy
	local kind, method, args = item[1], item[2], item[3]
	local url, verb, body, headers
	if kind == "request" then
		url, verb, body, headers = args.Url, args.Method or "GET", args.Body, args.Headers
	else
		local first = args[1]
		if method == "RequestAsync" and type(first) == "table" then
			url, verb, body, headers = first.Url, first.Method or "GET", first.Body, first.Headers
		elseif method == "HttpPost" or method == "HttpPostAsync" or method == "PostAsync" then
			url, verb, body = first, "POST", args[2]
		else
			url, verb = first, "GET"
		end
	end
	url = tostring(url)
	verb = tostring(verb):upper()
	local code
	if verb == "GET" and not headers and body == nil then
		code = "game:HttpGet(" .. S.ser(url, 1, {}) .. ")"
	else
		local lines = { "request({", "\tUrl = " .. S.ser(url, 1, {}) .. ",", "\tMethod = " .. S.ser(verb, 1, {}) .. "," }
		if headers then
			lines[#lines + 1] = "\tHeaders = " .. S.ser(headers, 1, {}) .. ","
		end
		if body ~= nil then
			lines[#lines + 1] = "\tBody = " .. S.ser(body, 1, {}) .. ","
		end
		lines[#lines + 1] = "})"
		code = table.concat(lines, "\n")
	end
	local host = S.host(url)
	local rest = url:sub(#(url:match("^%a+://[^/%?]+") or "") + 1)
	if #rest > 70 then
		rest = rest:sub(1, 70) .. "..."
	end
	return {
		name = host,
		tag = verb,
		summary = rest,
		code = code,
		key = verb .. url .. tostring(body),
		ignoreKey = host,
		count = 1,
		opts = { Url = url, Method = verb, Headers = headers, Body = body },
	}
end

function UI.spy.rowText(entry)
	local text = "<b>" .. esc(entry.tag) .. "</b>  " .. esc(entry.name)
	if entry.remote and env.EchelonOSSpyBlock and env.EchelonOSSpyBlock[entry.remote] then
		text = text .. '  <font color="#E06C75">blocked</font>'
	end
	if entry.summary ~= "" then
		text = text .. '  <font color="#8E8E9A">' .. esc(entry.summary) .. "</font>"
	end
	if entry.count > 1 then
		text = text .. '  <font color="#61AFEF">x' .. entry.count .. "</font>"
	end
	return text
end

function UI.spy.refresh()
	local S = UI.spy
	for _, T in pairs(S.kinds) do
		local active = S.current == T
		T.list.Visible = active
		T.empty.Visible = active and #T.entries == 0
	end
end

function UI.spy.select(entry)
	local S = UI.spy
	if S.selected and S.selected.row then
		S.selected.row.BackgroundTransparency = 0.7
	end
	S.selected = entry
	if entry then
		if entry.row then
			entry.row.BackgroundTransparency = 0.25
		end
		S.codeLabel.Text = entry.code
	else
		S.codeLabel.Text = "Select a call to see the script."
	end
	local blocked = entry and entry.remote and env.EchelonOSSpyBlock and env.EchelonOSSpyBlock[entry.remote]
	S.blockLabel.Text = blocked and "Unblock" or "Block"
end

function UI.spy.newKind(name, build, emptyText)
	local S = UI.spy
	local T = { name = name, build = build, on = false, entries = {}, ignore = {}, max = 200, order = 0 }
	T.list = new("ScrollingFrame", {
		Position = UDim2.new(0, 6, 0, 6),
		Size = UDim2.new(1, -12, 1, -12),
		BackgroundTransparency = 1,
		ScrollBarThickness = 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		Visible = false,
		ZIndex = 5,
	}, S.listHolder)
	new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, T.list)
	T.empty = new("TextLabel", {
		Size = UDim2.new(1, -24, 1, 0),
		Position = UDim2.new(0, 12, 0, 0),
		BackgroundTransparency = 1,
		Text = emptyText,
		TextColor3 = C.sub,
		TextSize = 13,
		FontFace = sans(Enum.FontWeight.Medium),
		Visible = false,
		ZIndex = 6,
	}, S.listHolder)

	function T.add(item)
		if not T.on then
			return
		end
		local ok, entry = pcall(T.build, item)
		if not ok or not entry or T.ignore[entry.ignoreKey] then
			return
		end
		entry.kind = T
		local last = T.entries[#T.entries]
		if last and last.key == entry.key then
			last.count += 1
			if last.row then
				last.row.Text = S.rowText(last)
			end
			return
		end
		T.entries[#T.entries + 1] = entry
		if #T.entries > T.max then
			local old = table.remove(T.entries, 1)
			if old.row then
				old.row:Destroy()
			end
			if S.selected == old then
				S.select(nil)
			end
		end
		T.order += 1
		local atBottom = T.list.CanvasPosition.Y >= T.list.AbsoluteCanvasSize.Y - T.list.AbsoluteSize.Y - 40
		local row = new("TextButton", {
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundColor3 = C.card,
			BackgroundTransparency = 0.7,
			AutoButtonColor = false,
			Text = S.rowText(entry),
			RichText = true,
			TextColor3 = C.text,
			TextSize = 13,
			FontFace = sans(Enum.FontWeight.Medium),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = T.order,
			ZIndex = 5,
		}, T.list)
		corner(row, 5)
		padding(row, 0, 8, 0, 10)
		entry.row = row
		row.MouseButton1Click:Connect(function()
			S.select(entry)
		end)
		S.refresh()
		if atBottom then
			task.defer(function()
				if T.list.Parent then
					T.list.CanvasPosition = Vector2.new(0, math.max(T.list.AbsoluteCanvasSize.Y, 0))
				end
			end)
		end
	end

	function T.clear()
		for _, entry in ipairs(T.entries) do
			if entry.row then
				entry.row:Destroy()
			end
		end
		T.entries = {}
		if S.selected and S.selected.kind == T then
			S.select(nil)
		end
		S.refresh()
	end

	S.kinds[name] = T
	return T
end

function UI.spy.install()
	local S = UI.spy
	if env.EchelonOSSpyHooked then
		return true
	end
	if not (hookmetamethod and getnamecallmethod) then
		return false
	end
	local wrap = newcclosure or function(f)
		return f
	end
	local isOurs = checkcaller or function()
		return false
	end
	local webMethods = { HttpGet = true, HttpGetAsync = true, HttpPost = true, HttpPostAsync = true, GetAsync = true, PostAsync = true, RequestAsync = true }
	local old
	local ok = pcall(function()
		old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
			local method = getnamecallmethod()
			local queue, webQueue, block = env.EchelonOSSpyQueue, env.EchelonOSHttpQueue, env.EchelonOSSpyBlock
			if (queue or webQueue or block) and not isOurs() then
				if method == "FireServer" or method == "InvokeServer" then
					if typeof(self) == "Instance" then
						local class = self.ClassName
						if class == "RemoteEvent" or class == "RemoteFunction" or class == "UnreliableRemoteEvent" then
							if block and block[self] then
								return
							end
							if queue and #queue < 400 then
								queue[#queue + 1] = { self, method, table.pack(...) }
							end
						end
					end
				elseif webQueue and webMethods[method] and #webQueue < 200 then
					webQueue[#webQueue + 1] = { "call", method, table.pack(...) }
				end
			end
			return old(self, ...)
		end))
	end)
	if ok then
		env.EchelonOSSpyHooked = true
	end
	return ok
end

function UI.spy.installHttp()
	local S = UI.spy
	local viaCall = S.install()
	if not env.EchelonOSReqHooked and hookfunction then
		local wrap = newcclosure or function(f)
			return f
		end
		local isOurs = checkcaller or function()
			return false
		end
		local targets, seen = {}, {}
		for _, fn in ipairs({ request or false, http_request or false, (syn and syn.request) or false }) do
			if type(fn) == "function" and not seen[fn] then
				seen[fn] = true
				targets[#targets + 1] = fn
			end
		end
		for _, fn in ipairs(targets) do
			local old
			local ok = pcall(function()
				old = hookfunction(fn, wrap(function(opts, ...)
					local queue = env.EchelonOSHttpQueue
					if queue and type(opts) == "table" and #queue < 200 and not isOurs() then
						queue[#queue + 1] = { "request", nil, { Url = opts.Url or opts.url, Method = opts.Method or opts.method, Body = opts.Body or opts.body, Headers = opts.Headers or opts.headers } }
					end
					return old(opts, ...)
				end))
			end)
			if ok then
				env.EchelonOSReqHooked = true
			end
		end
	end
	return viaCall or env.EchelonOSReqHooked == true
end

function UI.spy.drain(queue, T)
	for _ = 1, math.min(#queue, 40) do
		local item = table.remove(queue, 1)
		if item then
			pcall(T.add, item)
		end
	end
end

function UI.spy.pump()
	local remoteQueue, webQueue = env.EchelonOSSpyQueue, env.EchelonOSHttpQueue
	if remoteQueue and #remoteQueue > 0 then
		UI.spy.drain(remoteQueue, UI.spy.kinds.remote)
	end
	if webQueue and #webQueue > 0 then
		UI.spy.drain(webQueue, UI.spy.kinds.http)
	end
end

function UI.spy.styleRecord()
	local S = UI.spy
	local T = S.current
	local on = T and T.on
	S.recordBtn.BackgroundColor3 = on and C.red or C.card
	S.recordLabel.Text = on and "Stop" or "Record"
end

function UI.spy.setOn(T, value)
	local S = UI.spy
	if value then
		local ok
		if T.name == "remote" then
			ok = S.install()
		else
			ok = S.installHttp()
		end
		if not ok then
			notify("Remote Spy is not supported by your executor (it needs hookmetamethod)", "warn", "rectangle-list")
			return
		end
	end
	T.on = value
	if T.name == "remote" then
		env.EchelonOSSpyQueue = value and {} or nil
	else
		env.EchelonOSHttpQueue = value and {} or nil
	end
	S.styleRecord()
	if value then
		notify(T.name == "remote" and "Recording remote calls. Use the game and they will show up here" or "Recording web requests. Run a script and they will show up here", "info", "circle-play")
	end
end

function UI.spy.replay()
	local S = UI.spy
	local entry = S.selected
	if not entry then
		notify("Select a call first", "warn")
		return
	end
	task.spawn(function()
		local ok
		if entry.remote then
			local args = entry.args
			ok = pcall(function()
				entry.remote[entry.method](entry.remote, table.unpack(args, 1, args.n))
			end)
		else
			local send = request or http_request or (syn and syn.request)
			if not send then
				notify("request is not supported by your executor", "warn")
				return
			end
			ok = pcall(send, entry.opts)
		end
		notify(ok and ("Replayed " .. entry.name) or ("Could not replay " .. entry.name), ok and "success" or "error", "arrow-spin-clockwise")
	end)
end

function UI.spy.toggleBlock()
	local S = UI.spy
	local entry = S.selected
	if not entry or not entry.remote then
		notify("Select a remote call first", "warn")
		return
	end
	if not S.install() then
		notify("Remote Spy is not supported by your executor (it needs hookmetamethod)", "warn", "rectangle-list")
		return
	end
	local set = env.EchelonOSSpyBlock or {}
	local now = not set[entry.remote]
	set[entry.remote] = now or nil
	env.EchelonOSSpyBlock = next(set) ~= nil and set or nil
	for _, item in ipairs(S.kinds.remote.entries) do
		if item.remote == entry.remote and item.row then
			item.row.Text = S.rowText(item)
		end
	end
	S.select(entry)
	notify(now and ("Blocking " .. entry.name .. ". Press Unblock to allow it again") or ("Unblocked " .. entry.name), "info", now and "circle-slash" or "circle-check")
end

UI.spyBar = new("Frame", { Size = UDim2.new(1, -48, 0, 32), Position = UDim2.new(0, 24, 0, 16), BackgroundTransparency = 1, Visible = false }, UI.consolePage)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, UI.spyBar)
do
	local S = UI.spy
	local order = 0
	local function bar(text, icon, width)
		local b, _, label = iconBtn(text, icon, width, UI.spyBar, 32, false)
		order += 1
		b.LayoutOrder = order
		return b, label
	end
	S.backBtn = bar("Console", { "teletype" }, 96)
	S.recordBtn, S.recordLabel = bar("Record", { "circle-play" }, 96)
	S.clearBtn = bar("Clear", { "trash-can" }, 76)
	S.copyBtn = bar("Copy", { "two-stacked-squares" }, 76)
	S.ignoreBtn = bar("Ignore", { "eye-slash" }, 84)
	S.replayBtn = bar("Replay", { "arrow-spin-clockwise" }, 84)
	S.blockBtn, S.blockLabel = bar("Block", { "circle-slash" }, 84)
	S.modeLabel = new("TextLabel", {
		Size = UDim2.new(0, 100, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = C.sub,
		TextSize = 13,
		FontFace = sans(Enum.FontWeight.Medium),
		TextXAlignment = Enum.TextXAlignment.Right,
		LayoutOrder = 20,
	}, UI.spyBar)
	local consoleLayout = UI.consoleBar:FindFirstChildOfClass("UIListLayout")
	if consoleLayout then
		consoleLayout.SortOrder = Enum.SortOrder.LayoutOrder
	end
	S.remotesBtn = iconBtn("Remotes", { "rectangle-list" }, 110, UI.consoleBar, 32, false)
	S.remotesBtn.LayoutOrder = 10
	S.httpBtn = iconBtn("HTTP", { "cloud-arrow-down" }, 90, UI.consoleBar, 32, false)
	S.httpBtn.LayoutOrder = 11
end

UI.spy.panel = new("Frame", {
	Name = "RemoteSpy",
	Position = UDim2.new(0, 24, 0, 60),
	Size = UDim2.new(1, -48, 1, -84),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 5,
}, UI.consolePage)
UI.spy.listHolder = new("Frame", {
	Size = UDim2.new(1, 0, 0.56, -4),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.6,
	ZIndex = 5,
}, UI.spy.panel)
corner(UI.spy.listHolder, 8)
UI.spy.codeHolder = new("ScrollingFrame", {
	Position = UDim2.new(0, 0, 0.56, 4),
	Size = UDim2.new(1, 0, 0.44, -4),
	BackgroundColor3 = C.dark,
	BackgroundTransparency = 0.3,
	ScrollBarThickness = 4,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ZIndex = 5,
}, UI.spy.panel)
corner(UI.spy.codeHolder, 8)
padding(UI.spy.codeHolder, 8, 12, 8, 12)
UI.spy.codeLabel = new("TextLabel", {
	AutomaticSize = Enum.AutomaticSize.Y,
	Size = UDim2.new(1, 0, 0, 0),
	BackgroundTransparency = 1,
	Text = "Select a call to see the script.",
	TextColor3 = C.text,
	TextSize = 13,
	FontFace = MONO,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	TextWrapped = true,
	ZIndex = 5,
}, UI.spy.codeHolder)

UI.spy.newKind("remote", UI.spy.buildRemote, "No calls yet. Press Record, then play the game.")
UI.spy.newKind("http", UI.spy.buildHttp, "No requests yet. Press Record, then run a script.")

function UI.spy.show(open, kind)
	local S = UI.spy
	UI.consoleBar.Visible = not open
	UI.consoleScroll.Visible = not open
	UI.spyBar.Visible = open
	UI.spy.panel.Visible = open
	if open then
		local T = S.kinds[kind or "remote"]
		if S.current ~= T then
			S.select(nil)
		end
		S.current = T
		S.modeLabel.Text = T.name == "remote" and "Remote Spy" or "HTTP Spy"
		S.blockBtn.Visible = T.name == "remote"
		S.styleRecord()
		S.refresh()
	end
end

UI.spy.remotesBtn.MouseButton1Click:Connect(function()
	UI.spy.show(true, "remote")
end)
UI.spy.httpBtn.MouseButton1Click:Connect(function()
	UI.spy.show(true, "http")
end)
UI.spy.backBtn.MouseButton1Click:Connect(function()
	UI.spy.show(false)
end)
UI.spy.recordBtn.MouseButton1Click:Connect(function()
	local T = UI.spy.current
	UI.spy.setOn(T, not T.on)
end)
UI.spy.clearBtn.MouseButton1Click:Connect(function()
	UI.spy.current.clear()
end)
UI.spy.replayBtn.MouseButton1Click:Connect(UI.spy.replay)
UI.spy.blockBtn.MouseButton1Click:Connect(UI.spy.toggleBlock)
UI.spy.copyBtn.MouseButton1Click:Connect(function()
	local entry = UI.spy.selected
	if not entry then
		notify("Select a call first", "warn")
		return
	end
	if setclipboard then
		pcall(setclipboard, entry.code)
		notify("Copied call script", "success")
	else
		notify("setclipboard is not supported by your executor", "warn")
	end
end)
UI.spy.ignoreBtn.MouseButton1Click:Connect(function()
	local S = UI.spy
	local entry = S.selected
	local T = S.current
	if not entry then
		notify("Select a call first", "warn")
		return
	end
	T.ignore[entry.ignoreKey] = true
	local kept = {}
	for _, item in ipairs(T.entries) do
		if item.ignoreKey == entry.ignoreKey then
			if item.row then
				item.row:Destroy()
			end
		else
			kept[#kept + 1] = item
		end
	end
	T.entries = kept
	S.select(nil)
	S.refresh()
	notify("Ignoring " .. entry.name, "info")
end)

track(runService.Heartbeat:Connect(UI.spy.pump))
onCleanup(function()
	for _, T in pairs(UI.spy.kinds) do
		T.on = false
	end
	env.EchelonOSSpyQueue = nil
	env.EchelonOSHttpQueue = nil
	env.EchelonOSSpyBlock = nil
end)
do
	local TERMINAL_JS_URL = ""
	local TERM_DIR = ROOT .. "/Terminal"
	local TERMINAL_JS = table.concat({
		"'use strict';",
		"",
		"const http = require('http');",
		"const crypto = require('crypto');",
		"const path = require('path');",
		"const readline = require('readline');",
		"const fs = require('fs');",
		"const os = require('os');",
		"const { spawn } = require('child_process');",
		"",
		"const HOST = '127.0.0.1';",
		"const argv = process.argv.slice(2);",
		"",
		"function argValue(name) {",
		"\tconst i = argv.indexOf(name);",
		"\treturn i >= 0 ? argv[i + 1] : undefined;",
		"}",
		"",
		"const PORT = Number(argValue('--port') || process.env.PORT || 8765);",
		"const AUTO_APPROVE = argv.includes('--auto-approve') || process.env.BASES_AUTO_APPROVE === '1';",
		"const SHELL = process.env.BASES_SHELL || (process.platform === 'win32' ? 'powershell.exe' : 'pwsh');",
		"const IS_PS = /pwsh|powershell/i.test(path.basename(SHELL));",
		"const MAX_MESSAGE = 1024 * 1024;",
		"const MAX_COMMAND = 20000;",
		"const MAX_LINE = 4000;",
		"const MAX_LINES_PER_JOB = 20000;",
		"const YTDLP = process.env.BASES_YTDLP || 'yt-dlp';",
		"const FFMPEG = process.env.BASES_FFMPEG || 'ffmpeg';",
		"const WINGET = process.env.BASES_WINGET || 'winget';",
		"const SEARCH_BUDGET_MS = Number(process.env.BASES_SEARCH_MS || 25000);",
		"const SEARCH_MAX_DEPTH = 7;",
		"const extraRoots = [];",
		"for (let i = 0; i < argv.length; i++) {",
		"\tif (argv[i] === '--search' && argv[i + 1]) {",
		"\t\textraRoots.push(argv[i + 1]);",
		"\t}",
		"}",
		"for (const p of String(process.env.BASES_SEARCH || '').split(path.delimiter)) {",
		"\tif (p) {",
		"\t\textraRoots.push(p);",
		"\t}",
		"}",
		"const ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';",
		"",
		"function makeToken() {",
		"\tlet token = '';",
		"\tfor (let i = 0; i < 8; i++) {",
		"\t\ttoken = token + ALPHABET[crypto.randomInt(ALPHABET.length)];",
		"\t}",
		"\treturn token;",
		"}",
		"",
		"const TOKEN = process.env.BASES_TOKEN || makeToken();",
		"const tty = process.stdout.isTTY;",
		"const paint = (code, text) => (tty ? '\\x1b[' + code + 'm' + text + '\\x1b[0m' : text);",
		"",
		"function log(text) {",
		"\tconsole.log(text);",
		"}",
		"",
		"function safeEqual(a, b) {",
		"\tconst x = Buffer.from(a);",
		"\tconst y = Buffer.from(b);",
		"\treturn x.length === y.length && crypto.timingSafeEqual(x, y);",
		"}",
		"",
		"function encodeFrame(opcode, payload) {",
		"\tconst body = Buffer.isBuffer(payload) ? payload : Buffer.from(payload, 'utf8');",
		"\tconst len = body.length;",
		"\tlet header;",
		"\tif (len < 126) {",
		"\t\theader = Buffer.from([0x80 | opcode, len]);",
		"\t} else if (len < 65536) {",
		"\t\theader = Buffer.alloc(4);",
		"\t\theader[0] = 0x80 | opcode;",
		"\t\theader[1] = 126;",
		"\t\theader.writeUInt16BE(len, 2);",
		"\t} else {",
		"\t\theader = Buffer.alloc(10);",
		"\t\theader[0] = 0x80 | opcode;",
		"\t\theader[1] = 127;",
		"\t\theader.writeBigUInt64BE(BigInt(len), 2);",
		"\t}",
		"\treturn Buffer.concat([header, body]);",
		"}",
		"",
		"class Connection {",
		"\tconstructor(socket) {",
		"\t\tthis.socket = socket;",
		"\t\tthis.buffer = Buffer.alloc(0);",
		"\t\tthis.fragments = [];",
		"\t\tthis.fragmentOpcode = 0;",
		"\t\tthis.fragmentSize = 0;",
		"\t\tthis.closed = false;",
		"\t\tthis.onMessage = () => {};",
		"\t\tthis.onClose = () => {};",
		"\t\tsocket.on('data', (chunk) => this.onData(chunk));",
		"\t\tsocket.on('close', () => this.finish());",
		"\t\tsocket.on('error', () => this.finish());",
		"\t}",
		"",
		"\tonData(chunk) {",
		"\t\tthis.buffer = Buffer.concat([this.buffer, chunk]);",
		"\t\twhile (!this.closed) {",
		"\t\t\tconst frame = this.readFrame();",
		"\t\t\tif (!frame) {",
		"\t\t\t\treturn;",
		"\t\t\t}",
		"\t\t\tthis.handleFrame(frame);",
		"\t\t}",
		"\t}",
		"",
		"\treadFrame() {",
		"\t\tconst b = this.buffer;",
		"\t\tif (b.length < 2) {",
		"\t\t\treturn null;",
		"\t\t}",
		"\t\tconst fin = (b[0] & 0x80) !== 0;",
		"\t\tconst opcode = b[0] & 0x0f;",
		"\t\tconst masked = (b[1] & 0x80) !== 0;",
		"\t\tlet len = b[1] & 0x7f;",
		"\t\tlet offset = 2;",
		"\t\tif (len === 126) {",
		"\t\t\tif (b.length < 4) {",
		"\t\t\t\treturn null;",
		"\t\t\t}",
		"\t\t\tlen = b.readUInt16BE(2);",
		"\t\t\toffset = 4;",
		"\t\t} else if (len === 127) {",
		"\t\t\tif (b.length < 10) {",
		"\t\t\t\treturn null;",
		"\t\t\t}",
		"\t\t\tconst big = b.readBigUInt64BE(2);",
		"\t\t\tif (big > BigInt(MAX_MESSAGE)) {",
		"\t\t\t\tthis.close(1009);",
		"\t\t\t\treturn null;",
		"\t\t\t}",
		"\t\t\tlen = Number(big);",
		"\t\t\toffset = 10;",
		"\t\t}",
		"\t\tif (len > MAX_MESSAGE || !masked) {",
		"\t\t\tthis.close(len > MAX_MESSAGE ? 1009 : 1002);",
		"\t\t\treturn null;",
		"\t\t}",
		"\t\tif (b.length < offset + 4 + len) {",
		"\t\t\treturn null;",
		"\t\t}",
		"\t\tconst mask = b.subarray(offset, offset + 4);",
		"\t\tconst payload = Buffer.from(b.subarray(offset + 4, offset + 4 + len));",
		"\t\tfor (let i = 0; i < payload.length; i++) {",
		"\t\t\tpayload[i] = payload[i] ^ mask[i % 4];",
		"\t\t}",
		"\t\tthis.buffer = b.subarray(offset + 4 + len);",
		"\t\treturn { fin, opcode, payload };",
		"\t}",
		"",
		"\thandleFrame(frame) {",
		"\t\tconst { fin, opcode, payload } = frame;",
		"\t\tif (opcode === 0x8) {",
		"\t\t\tthis.close(1000);",
		"\t\t} else if (opcode === 0x9) {",
		"\t\t\tthis.write(encodeFrame(0xa, payload));",
		"\t\t} else if (opcode === 0x1 || opcode === 0x2 || opcode === 0x0) {",
		"\t\t\tif (opcode !== 0x0) {",
		"\t\t\t\tthis.fragments = [];",
		"\t\t\t\tthis.fragmentSize = 0;",
		"\t\t\t\tthis.fragmentOpcode = opcode;",
		"\t\t\t}",
		"\t\t\tthis.fragments.push(payload);",
		"\t\t\tthis.fragmentSize = this.fragmentSize + payload.length;",
		"\t\t\tif (this.fragmentSize > MAX_MESSAGE) {",
		"\t\t\t\tthis.close(1009);",
		"\t\t\t\treturn;",
		"\t\t\t}",
		"\t\t\tif (fin) {",
		"\t\t\t\tconst message = Buffer.concat(this.fragments);",
		"\t\t\t\tconst kind = this.fragmentOpcode;",
		"\t\t\t\tthis.fragments = [];",
		"\t\t\t\tthis.fragmentSize = 0;",
		"\t\t\t\tif (kind === 0x1) {",
		"\t\t\t\t\tthis.onMessage(message.toString('utf8'));",
		"\t\t\t\t}",
		"\t\t\t}",
		"\t\t}",
		"\t}",
		"",
		"\twrite(data) {",
		"\t\tif (!this.closed && this.socket.writable) {",
		"\t\t\tthis.socket.write(data);",
		"\t\t}",
		"\t}",
		"",
		"\tsend(text) {",
		"\t\tthis.write(encodeFrame(0x1, text));",
		"\t}",
		"",
		"\tclose(code) {",
		"\t\tif (this.closed) {",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tconst body = Buffer.alloc(2);",
		"\t\tbody.writeUInt16BE(code || 1000, 0);",
		"\t\tthis.write(encodeFrame(0x8, body));",
		"\t\tthis.socket.end();",
		"\t\tthis.finish();",
		"\t}",
		"",
		"\tfinish() {",
		"\t\tif (this.closed) {",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tthis.closed = true;",
		"\t\tthis.socket.destroy();",
		"\t\tthis.onClose();",
		"\t}",
		"}",
		"",
		"let client = null;",
		"let failures = 0;",
		"let lockedUntil = 0;",
		"let approveAll = AUTO_APPROVE;",
		"let cwd = process.cwd();",
		"let locatedRoot = null;",
		"let locating = false;",
		"let approveDownloads = false;",
		"let curDl = null;",
		"let curInstall = null;",
		"let toolsOk = false;",
		"",
		"function send(message) {",
		"\tif (client && !client.closed) {",
		"\t\tclient.send(JSON.stringify(message));",
		"\t}",
		"}",
		"",
		"const outQueue = [];",
		"let outTimer = null;",
		"let jobLines = 0;",
		"let jobTruncated = false;",
		"",
		"function flushOut() {",
		"\tclearTimeout(outTimer);",
		"\toutTimer = null;",
		"\tif (outQueue.length === 0) {",
		"\t\treturn;",
		"\t}",
		"\tsend({ type: 'out', items: outQueue.splice(0, outQueue.length) });",
		"}",
		"",
		"function emit(stream, line, mode) {",
		"\tconst kind = stream === 'stderr' ? 'err' : 'out';",
		"\tif (mode === 3) {",
		"\t\tconst tail = outQueue[outQueue.length - 1];",
		"\t\tif (tail && tail.s === kind && tail.r === 1) {",
		"\t\t\ttail.r = 2;",
		"\t\t} else {",
		"\t\t\toutQueue.push({ s: kind, t: '', r: 3 });",
		"\t\t}",
		"\t} else {",
		"\t\tconst text = line.length > MAX_LINE ? line.slice(0, MAX_LINE) + '...' : line;",
		"\t\tif (mode === 1) {",
		"\t\t\tconst tail = outQueue[outQueue.length - 1];",
		"\t\t\tif (tail && tail.s === kind && tail.r === 1) {",
		"\t\t\t\ttail.t = text;",
		"\t\t\t} else {",
		"\t\t\t\toutQueue.push({ s: kind, t: text, r: 1 });",
		"\t\t\t}",
		"\t\t} else {",
		"\t\t\tif (jobLines >= MAX_LINES_PER_JOB) {",
		"\t\t\t\tif (!jobTruncated) {",
		"\t\t\t\t\tjobTruncated = true;",
		"\t\t\t\t\toutQueue.push({ s: 'err', t: '[output truncated after ' + MAX_LINES_PER_JOB + ' lines]' });",
		"\t\t\t\t}",
		"\t\t\t\treturn;",
		"\t\t\t}",
		"\t\t\tjobLines++;",
		"\t\t\tconst tail = outQueue[outQueue.length - 1];",
		"\t\t\tif (mode === 2 && tail && tail.s === kind && tail.r === 1) {",
		"\t\t\t\ttail.t = text;",
		"\t\t\t\ttail.r = 2;",
		"\t\t\t} else {",
		"\t\t\t\tconst item = { s: kind, t: text };",
		"\t\t\t\tif (mode === 2) {",
		"\t\t\t\t\titem.r = 2;",
		"\t\t\t\t}",
		"\t\t\t\toutQueue.push(item);",
		"\t\t\t}",
		"\t\t}",
		"\t}",
		"\tif (outQueue.length >= 200) {",
		"\t\tflushOut();",
		"\t} else if (!outTimer) {",
		"\t\toutTimer = setTimeout(flushOut, 40);",
		"\t}",
		"}",
		"",
		"const ANSI = /\\x1b\\[[0-9;?]*[ -\\/]*[@-~]|\\x1b\\][^\\x07]*\\x07/g;",
		"",
		"function decodeXml(text) {",
		"\treturn text",
		"\t\t.replace(/_x([0-9A-Fa-f]{4})_/g, (m, hex) => String.fromCharCode(parseInt(hex, 16)))",
		"\t\t.replace(/&lt;/g, '<')",
		"\t\t.replace(/&gt;/g, '>')",
		"\t\t.replace(/&quot;/g, '\"')",
		"\t\t.replace(/&apos;/g, \"'\")",
		"\t\t.replace(/&amp;/g, '&');",
		"}",
		"",
		"function cleanErrorText(text) {",
		"\tif (text.indexOf('#< CLIXML') === -1) {",
		"\t\treturn text;",
		"\t}",
		"\tconst parts = [];",
		"\tconst re = /<S S=\"Error\">([\\s\\S]*?)<\\/S>/g;",
		"\tlet m;",
		"\twhile ((m = re.exec(text)) !== null) {",
		"\t\tparts.push(decodeXml(m[1]));",
		"\t}",
		"\treturn parts.join('');",
		"}",
		"",
		"let shell = null;",
		"let current = null;",
		"const buf = { stdout: '', stderr: '' };",
		"let idleTimer = null;",
		"const MARK = /<<BASES_DONE:(\\d+):([^\\r\\n]*?)>>/;",
		"",
		"const liveOpen = { stdout: false, stderr: false };",
		"",
		"function emitLive(stream, text) {",
		"\tif (text === '') {",
		"\t\treturn;",
		"\t}",
		"\tliveOpen[stream] = true;",
		"\temit(stream, text, 1);",
		"}",
		"",
		"function emitFinal(stream, text) {",
		"\tif (liveOpen[stream]) {",
		"\t\tliveOpen[stream] = false;",
		"\t\temit(stream, text, text === '' ? 3 : 2);",
		"\t} else {",
		"\t\temit(stream, text, 0);",
		"\t}",
		"}",
		"",
		"function drain(stream, final) {",
		"\tconst b = buf[stream];",
		"\tlet pos = 0;",
		"\tfor (;;) {",
		"\t\tconst nl = b.indexOf('\\n', pos);",
		"\t\tconst cr = b.indexOf('\\r', pos);",
		"\t\tif (nl === -1 && cr === -1) {",
		"\t\t\tbreak;",
		"\t\t}",
		"\t\tif (cr !== -1 && (nl === -1 || cr < nl)) {",
		"\t\t\tif (b[cr + 1] === '\\n') {",
		"\t\t\t\temitFinal(stream, b.slice(pos, cr));",
		"\t\t\t\tpos = cr + 2;",
		"\t\t\t\tcontinue;",
		"\t\t\t}",
		"\t\t\tif (cr + 1 >= b.length && !final) {",
		"\t\t\t\tbreak;",
		"\t\t\t}",
		"\t\t\temitLive(stream, b.slice(pos, cr));",
		"\t\t\tpos = cr + 1;",
		"\t\t\tcontinue;",
		"\t\t}",
		"\t\temitFinal(stream, b.slice(pos, nl));",
		"\t\tpos = nl + 1;",
		"\t}",
		"\tlet rest = b.slice(pos);",
		"\tif (final) {",
		"\t\tif (rest !== '') {",
		"\t\t\temitFinal(stream, rest.replace(/\\r$/, ''));",
		"\t\t} else if (liveOpen[stream]) {",
		"\t\t\temitFinal(stream, '');",
		"\t\t}",
		"\t\trest = '';",
		"\t\tliveOpen[stream] = false;",
		"\t}",
		"\tbuf[stream] = rest;",
		"}",
		"",
		"function scheduleIdle() {",
		"\tclearTimeout(idleTimer);",
		"\tidleTimer = setTimeout(() => {",
		"\t\tfor (const stream of ['stdout', 'stderr']) {",
		"\t\t\tif (buf[stream].length > 0 && buf[stream].indexOf('<<BASES') === -1) {",
		"\t\t\t\tconst text = buf[stream].replace(/\\r$/, '');",
		"\t\t\t\tif (liveOpen[stream]) {",
		"\t\t\t\t\temitLive(stream, text);",
		"\t\t\t\t} else {",
		"\t\t\t\t\temit(stream, text, 0);",
		"\t\t\t\t}",
		"\t\t\t\tbuf[stream] = '';",
		"\t\t\t}",
		"\t\t}",
		"\t}, 150);",
		"}",
		"",
		"function finishJob(extra) {",
		"\tif (!current) {",
		"\t\treturn;",
		"\t}",
		"\tconst job = current;",
		"\tcurrent = null;",
		"\tclearTimeout(idleTimer);",
		"\tdrain('stdout', true);",
		"\tdrain('stderr', true);",
		"\tflushOut();",
		"\tsend(Object.assign({ type: 'done', id: job.id, cwd }, extra || {}));",
		"\tjob.resolve();",
		"}",
		"",
		"function onData(stream, raw) {",
		"\tif (!current) {",
		"\t\treturn;",
		"\t}",
		"\tlet text = raw.replace(ANSI, '');",
		"\tif (stream === 'stderr') {",
		"\t\ttext = cleanErrorText(text);",
		"\t}",
		"\tbuf[stream] = buf[stream] + text;",
		"\tif (stream === 'stdout' && !current.finishing) {",
		"\t\tconst m = MARK.exec(buf.stdout);",
		"\t\tif (m && Number(m[1]) === current.id) {",
		"\t\t\tconst before = buf.stdout.slice(0, m.index);",
		"\t\t\tbuf.stdout = before;",
		"\t\t\tcwd = m[2];",
		"\t\t\tcurrent.finishing = true;",
		"\t\t\tdrain('stdout', true);",
		"\t\t\tsetTimeout(() => finishJob(), 40);",
		"\t\t\treturn;",
		"\t\t}",
		"\t}",
		"\tif (current.finishing && stream === 'stdout') {",
		"\t\tbuf.stdout = '';",
		"\t\treturn;",
		"\t}",
		"\tdrain(stream, false);",
		"\tscheduleIdle();",
		"}",
		"",
		"function startShell() {",
		"\tconst args = IS_PS ? ['-NoLogo', '-NoProfile', '-NoExit', '-OutputFormat', 'Text', '-Command', '-'] : [];",
		"\tconst proc = spawn(SHELL, args, { cwd, windowsHide: true, stdio: ['pipe', 'pipe', 'pipe'] });",
		"\tshell = proc;",
		"\tproc.stdout.setEncoding('utf8');",
		"\tproc.stderr.setEncoding('utf8');",
		"\tproc.stdout.on('data', (d) => onData('stdout', d));",
		"\tproc.stderr.on('data', (d) => onData('stderr', d));",
		"\tproc.stdin.on('error', () => {});",
		"\tproc.on('error', (err) => {",
		"\t\tlog(paint('31', 'Could not start ' + SHELL + ': ' + err.message));",
		"\t\tsend({ type: 'info', level: 'error', message: 'Could not start ' + SHELL + ': ' + err.message });",
		"\t\tif (shell === proc) {",
		"\t\t\tshell = null;",
		"\t\t}",
		"\t\tfinishJob({ exited: true });",
		"\t});",
		"\tproc.on('close', () => {",
		"\t\tif (shell === proc) {",
		"\t\t\tshell = null;",
		"\t\t\tif (current) {",
		"\t\t\t\tsend({ type: 'info', level: 'warn', message: 'The shell exited. A fresh shell will start on the next command.' });",
		"\t\t\t\tfinishJob({ exited: true });",
		"\t\t\t}",
		"\t\t}",
		"\t});",
		"\tif (IS_PS) {",
		"\t\tproc.stdin.write(",
		"\t\t\t\"try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}\\n\" +",
		"\t\t\t\t\"$OutputEncoding = [System.Text.Encoding]::UTF8\\n\" +",
		"\t\t\t\t\"$ProgressPreference = 'SilentlyContinue'\\n\"",
		"\t\t);",
		"\t}",
		"\treturn proc;",
		"}",
		"",
		"function markerCommand(id) {",
		"\tif (IS_PS) {",
		"\t\treturn 'Write-Output (\"<<BASES_DONE:' + id + ':\" + (Get-Location).Path + \">>\")';",
		"\t}",
		"\treturn 'echo \"<<BASES_DONE:' + id + ':$(pwd)>>\"';",
		"}",
		"",
		"function runJob(job) {",
		"\treturn new Promise((resolve) => {",
		"\t\tjobLines = 0;",
		"\t\tjobTruncated = false;",
		"\t\tbuf.stdout = '';",
		"\t\tbuf.stderr = '';",
		"\t\tcurrent = { id: job.id, resolve, finishing: false };",
		"\t\tconst proc = shell || startShell();",
		"\t\tproc.stdin.write(job.command + '\\n' + markerCommand(job.id) + '\\n');",
		"\t});",
		"}",
		"",
		"function killShell() {",
		"\tconst proc = shell;",
		"\tshell = null;",
		"\tif (!proc) {",
		"\t\treturn;",
		"\t}",
		"\tif (process.platform === 'win32') {",
		"\t\tspawn('taskkill', ['/pid', String(proc.pid), '/T', '/F'], { windowsHide: true, stdio: 'ignore' });",
		"\t} else {",
		"\t\tproc.kill('SIGKILL');",
		"\t}",
		"}",
		"",
		"const queue = [];",
		"let busy = false;",
		"let rl = null;",
		"let pendingAnswer = null;",
		"",
		"function getReadline() {",
		"\tif (!rl) {",
		"\t\trl = readline.createInterface({ input: process.stdin, output: process.stdout });",
		"\t\trl.on('close', () => {",
		"\t\t\tif (pendingAnswer) {",
		"\t\t\t\tpendingAnswer('n');",
		"\t\t\t\tpendingAnswer = null;",
		"\t\t\t}",
		"\t\t});",
		"\t}",
		"\treturn rl;",
		"}",
		"",
		"function ask(title, command, noAlways) {",
		"\treturn new Promise((resolve) => {",
		"\t\tlog('');",
		"\t\tlog(paint('33', title));",
		"\t\tlog(command);",
		"\t\tpendingAnswer = resolve;",
		"\t\tconst prompt = noAlways ? 'Allow? [y] yes  [n] deny > ' : 'Allow? [y] once  [a] always this session  [n] deny > ';",
		"\t\tgetReadline().question(paint('36', prompt), (answer) => {",
		"\t\t\tpendingAnswer = null;",
		"\t\t\tconst a = String(answer).trim().toLowerCase();",
		"\t\t\tresolve(a === 'y' || (a === 'a' && !noAlways) ? a : 'n');",
		"\t\t});",
		"\t});",
		"}",
		"",
		"async function pump() {",
		"\tif (busy || queue.length === 0) {",
		"\t\treturn;",
		"\t}",
		"\tbusy = true;",
		"\tconst job = queue.shift();",
		"\ttry {",
		"\t\tconst isDownload = job.kind === 'download';",
		"\t\tconst isUpdate = job.kind === 'update';",
		"\t\tconst isInstall = job.kind === 'install' || isUpdate;",
		"\t\tlet allowed = true;",
		"\t\tif (!(approveAll || (isDownload && approveDownloads))) {",
		"\t\t\tif (isDownload) {",
		"\t\t\t\tsend({ type: 'dlstatus', id: job.id, stage: 'waiting' });",
		"\t\t\t} else if (isInstall) {",
		"\t\t\t\tsend({ type: isUpdate ? 'updstatus' : 'inststatus', id: job.id, stage: 'waiting', text: 'Waiting for your approval in the PowerShell window (y / n)...' });",
		"\t\t\t} else {",
		"\t\t\t\tsend({ type: 'pending', id: job.id });",
		"\t\t\t}",
		"\t\t\tconst answer = isDownload",
		"\t\t\t\t? await ask('[EchelonOS] Roblox wants to download audio with yt-dlp:', job.query + '\\n  into: ' + job.dir)",
		"\t\t\t\t: isUpdate",
		"\t\t\t\t\t? await ask('[EchelonOS] Roblox wants to update yt-dlp:', 'winget upgrade yt-dlp.yt-dlp (or yt-dlp -U if winget cannot)', true)",
		"\t\t\t\t\t: isInstall",
		"\t\t\t\t\t\t? await ask('[EchelonOS] Roblox wants to install the missing tools with winget:', 'yt-dlp.yt-dlp and Gyan.FFmpeg (only the ones that are missing)', true)",
		"\t\t\t\t\t\t: await ask('[EchelonOS] Roblox wants to run:', job.command);",
		"\t\t\tif (answer === 'a') {",
		"\t\t\t\tif (isDownload) {",
		"\t\t\t\t\tapproveDownloads = true;",
		"\t\t\t\t\tlog(paint('33', 'Downloads are auto-approved for this session.'));",
		"\t\t\t\t} else {",
		"\t\t\t\t\tapproveAll = true;",
		"\t\t\t\t\tlog(paint('33', 'Auto-approve is on for this session.'));",
		"\t\t\t\t}",
		"\t\t\t}",
		"\t\t\tallowed = answer === 'y' || answer === 'a';",
		"\t\t}",
		"\t\tif (!client || client.closed) {",
		"\t\t\tallowed = false;",
		"\t\t}",
		"\t\tif (allowed && isDownload) {",
		"\t\t\tlog(paint('90', '> yt-dlp ' + job.query));",
		"\t\t\tawait runDownload(job);",
		"\t\t} else if (allowed && isUpdate) {",
		"\t\t\tlog(paint('90', '> winget upgrade yt-dlp.yt-dlp'));",
		"\t\t\tawait runUpdate(job);",
		"\t\t} else if (allowed && isInstall) {",
		"\t\t\tlog(paint('90', '> winget install yt-dlp.yt-dlp / Gyan.FFmpeg'));",
		"\t\t\tawait runInstall(job);",
		"\t\t} else if (allowed) {",
		"\t\t\tlog(paint('90', '> ' + job.command.split('\\n')[0] + (job.command.indexOf('\\n') >= 0 ? ' ...' : '')));",
		"\t\t\tawait runJob(job);",
		"\t\t} else if (isDownload) {",
		"\t\t\tsend({ type: 'dlerror', id: job.id, message: 'Denied on your PC.' });",
		"\t\t} else if (isUpdate) {",
		"\t\t\tsend({ type: 'upderror', id: job.id, message: 'Denied on your PC.' });",
		"\t\t} else if (isInstall) {",
		"\t\t\tsend({ type: 'insterror', id: job.id, message: 'Denied on your PC.' });",
		"\t\t} else {",
		"\t\t\tsend({ type: 'denied', id: job.id });",
		"\t\t}",
		"\t} finally {",
		"\t\tbusy = false;",
		"\t}",
		"\tpump();",
		"}",
		"",
		"function interrupt() {",
		"\tfor (const job of queue.splice(0, queue.length)) {",
		"\t\tif (job.kind === 'download') {",
		"\t\t\tsend({ type: 'dlerror', id: job.id, message: 'Cancelled.' });",
		"\t\t} else if (job.kind === 'update') {",
		"\t\t\tsend({ type: 'upderror', id: job.id, message: 'Cancelled.' });",
		"\t\t} else if (job.kind === 'install') {",
		"\t\t\tsend({ type: 'insterror', id: job.id, message: 'Cancelled.' });",
		"\t\t} else {",
		"\t\t\tsend({ type: 'done', id: job.id, cwd, interrupted: true });",
		"\t\t}",
		"\t}",
		"\tcancelDownload();",
		"\tif (pendingAnswer) {",
		"\t\tpendingAnswer('n');",
		"\t\tpendingAnswer = null;",
		"\t}",
		"\tif (current) {",
		"\t\tkillShell();",
		"\t\tfinishJob({ interrupted: true });",
		"\t} else {",
		"\t\tkillShell();",
		"\t}",
		"\tsend({ type: 'info', level: 'info', message: 'Shell stopped. A fresh shell starts on the next command.' });",
		"}",
		"",
		"function handleClientMessage(msg) {",
		"\tif (msg.type === 'run') {",
		"\t\tconst id = Number(msg.id);",
		"\t\tconst command = String(msg.command === undefined ? '' : msg.command);",
		"\t\tif (!Number.isInteger(id)) {",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tif (command.trim() === '' || command.length > MAX_COMMAND || command.indexOf('\\0') >= 0) {",
		"\t\t\tsend({ type: 'done', id, cwd, error: 'Invalid command' });",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tqueue.push({ id, command, kind: 'run' });",
		"\t\tpump();",
		"\t} else if (msg.type === 'locate') {",
		"\t\tstartLocate(msg);",
		"\t} else if (msg.type === 'download') {",
		"\t\tstartDownload(msg);",
		"\t} else if (msg.type === 'update') {",
		"\t\tconst id = Number(msg.id);",
		"\t\tif (Number.isInteger(id)) {",
		"\t\t\tqueue.push({ kind: 'update', id });",
		"\t\t\tpump();",
		"\t\t}",
		"\t} else if (msg.type === 'install') {",
		"\t\tconst id = Number(msg.id);",
		"\t\tif (Number.isInteger(id)) {",
		"\t\t\tqueue.push({ kind: 'install', id });",
		"\t\t\tpump();",
		"\t\t}",
		"\t} else if (msg.type === 'interrupt') {",
		"\t\tinterrupt();",
		"\t} else if (msg.type === 'ping') {",
		"\t\tsend({ type: 'pong' });",
		"\t}",
		"}",
		"",
		"function handleConnection(conn) {",
		"\tlet authed = false;",
		"\tconst authTimer = setTimeout(() => {",
		"\t\tif (!authed) {",
		"\t\t\tconn.close(1008);",
		"\t\t}",
		"\t}, 10000);",
		"\tconn.onMessage = (text) => {",
		"\t\tlet msg;",
		"\t\ttry {",
		"\t\t\tmsg = JSON.parse(text);",
		"\t\t} catch (e) {",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tif (typeof msg !== 'object' || msg === null) {",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tif (authed) {",
		"\t\t\thandleClientMessage(msg);",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tif (Date.now() < lockedUntil) {",
		"\t\t\tconn.send(JSON.stringify({ type: 'authfail', message: 'Too many wrong tokens. Wait a few seconds.' }));",
		"\t\t\tconn.close(1008);",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tif (msg.type === 'auth' && typeof msg.token === 'string' && safeEqual(msg.token.trim(), TOKEN)) {",
		"\t\t\tif (client && !client.closed) {",
		"\t\t\t\tconn.send(JSON.stringify({ type: 'error', message: 'Another Roblox client is already connected.' }));",
		"\t\t\t\tconn.close(1008);",
		"\t\t\t\treturn;",
		"\t\t\t}",
		"\t\t\tauthed = true;",
		"\t\t\tlocatedRoot = null;",
		"\t\t\tfailures = 0;",
		"\t\t\tclearTimeout(authTimer);",
		"\t\t\tclient = conn;",
		"\t\t\tlog(paint('32', '[EchelonOS] Roblox client connected.'));",
		"\t\t\tconn.send(JSON.stringify({ type: 'ready', shell: SHELL, cwd, auto: approveAll, version: 1 }));",
		"\t\t} else {",
		"\t\t\tfailures++;",
		"\t\t\tif (failures >= 3) {",
		"\t\t\t\tfailures = 0;",
		"\t\t\t\tlockedUntil = Date.now() + 10000;",
		"\t\t\t}",
		"\t\t\tlog(paint('31', '[EchelonOS] A client tried to connect with a wrong token.'));",
		"\t\t\tconn.send(JSON.stringify({ type: 'authfail', message: 'Wrong token.' }));",
		"\t\t\tconn.close(1008);",
		"\t\t}",
		"\t};",
		"\tconn.onClose = () => {",
		"\t\tclearTimeout(authTimer);",
		"\t\tif (client === conn) {",
		"\t\t\tclient = null;",
		"\t\t\tlog(paint('33', '[EchelonOS] Roblox client disconnected.'));",
		"\t\t\tqueue.splice(0, queue.length);",
		"\t\t\tcancelDownload();",
		"\t\t\tlocatedRoot = null;",
		"\t\t\tif (pendingAnswer) {",
		"\t\t\t\tpendingAnswer('n');",
		"\t\t\t\tpendingAnswer = null;",
		"\t\t\t}",
		"\t\t}",
		"\t};",
		"}",
		"",
		"const MARKER_NAME = /^echelon_[a-z0-9]{6,40}\\.tmp$/;",
		"const NONCE = /^[A-Za-z0-9]{8,64}$/;",
		"const SKIP_DIRS = new Set([",
		"\t'node_modules', '.git', 'windows', '$recycle.bin', 'system volume information', 'windowsapps',",
		"\t'winsxs', 'cache', 'code cache', 'gpucache', 'crashpad', 'service worker'",
		"]);",
		"",
		"function defaultRoots() {",
		"\tconst roots = [];",
		"\tconst add = (p) => {",
		"\t\tif (p && roots.indexOf(p) === -1 && fs.existsSync(p)) {",
		"\t\t\troots.push(p);",
		"\t\t}",
		"\t};",
		"\textraRoots.forEach(add);",
		"\tconst home = os.homedir();",
		"\t['Desktop', 'Downloads', 'Documents'].forEach((n) => add(path.join(home, n)));",
		"\tadd(process.env.LOCALAPPDATA);",
		"\tadd(process.env.APPDATA);",
		"\tadd(home);",
		"\tadd(process.env.ProgramData);",
		"\tadd(process.env.ProgramFiles);",
		"\tadd(process.env['ProgramFiles(x86)']);",
		"\tadd(process.cwd());",
		"\tif (process.platform === 'win32') {",
		"\t\tfor (const letter of 'CDEFGH') {",
		"\t\t\tadd(letter + ':\\\\');",
		"\t\t}",
		"\t}",
		"\treturn roots;",
		"}",
		"",
		"function checkMarker(dir, name, nonce) {",
		"\ttry {",
		"\t\tconst text = fs.readFileSync(path.join(dir, name), 'utf8');",
		"\t\treturn text.trim() === nonce;",
		"\t} catch (e) {",
		"\t\treturn false;",
		"\t}",
		"}",
		"",
		"async function findMarker(name, nonce, hint, isCancelled) {",
		"\tif (typeof hint === 'string' && hint.length > 0 && hint.length < 600 && path.isAbsolute(hint) && checkMarker(hint, name, nonce)) {",
		"\t\treturn hint;",
		"\t}",
		"\tconst visited = new Set();",
		"\tlet level = defaultRoots();",
		"\tconst deadline = Date.now() + SEARCH_BUDGET_MS;",
		"\tfor (let depth = 0; depth <= SEARCH_MAX_DEPTH && level.length > 0; depth++) {",
		"\t\tconst next = [];",
		"\t\tfor (let i = 0; i < level.length; i = i + 24) {",
		"\t\t\tif (Date.now() > deadline || isCancelled()) {",
		"\t\t\t\treturn null;",
		"\t\t\t}",
		"\t\t\tconst chunk = level.slice(i, i + 24);",
		"\t\t\tconst results = await Promise.all(chunk.map(async (dir) => {",
		"\t\t\t\tconst key = dir.toLowerCase();",
		"\t\t\t\tif (visited.has(key)) {",
		"\t\t\t\t\treturn null;",
		"\t\t\t\t}",
		"\t\t\t\tvisited.add(key);",
		"\t\t\t\tlet entries;",
		"\t\t\t\ttry {",
		"\t\t\t\t\tentries = await fs.promises.readdir(dir, { withFileTypes: true });",
		"\t\t\t\t} catch (e) {",
		"\t\t\t\t\treturn null;",
		"\t\t\t\t}",
		"\t\t\t\tlet hit = null;",
		"\t\t\t\tconst subs = [];",
		"\t\t\t\tfor (const entry of entries) {",
		"\t\t\t\t\tif (entry.isFile() && entry.name.toLowerCase() === name) {",
		"\t\t\t\t\t\thit = dir;",
		"\t\t\t\t\t} else if (entry.isDirectory() && !entry.isSymbolicLink() && !SKIP_DIRS.has(entry.name.toLowerCase())) {",
		"\t\t\t\t\t\tsubs.push(path.join(dir, entry.name));",
		"\t\t\t\t\t}",
		"\t\t\t\t}",
		"\t\t\t\treturn { hit, subs };",
		"\t\t\t}));",
		"\t\t\tfor (const r of results) {",
		"\t\t\t\tif (!r) {",
		"\t\t\t\t\tcontinue;",
		"\t\t\t\t}",
		"\t\t\t\tif (r.hit && checkMarker(r.hit, name, nonce)) {",
		"\t\t\t\t\treturn r.hit;",
		"\t\t\t\t}",
		"\t\t\t\tfor (const sub of r.subs) {",
		"\t\t\t\t\tnext.push(sub);",
		"\t\t\t\t}",
		"\t\t\t}",
		"\t\t}",
		"\t\tlevel = next;",
		"\t}",
		"\treturn null;",
		"}",
		"",
		"async function startLocate(msg) {",
		"\tconst id = Number(msg.id);",
		"\tconst name = typeof msg.name === 'string' ? msg.name.toLowerCase() : '';",
		"\tconst nonce = typeof msg.nonce === 'string' ? msg.nonce : '';",
		"\tif (!Number.isInteger(id) || !MARKER_NAME.test(name) || !NONCE.test(nonce)) {",
		"\t\tsend({ type: 'locfail', id, message: 'Invalid locate request.' });",
		"\t\treturn;",
		"\t}",
		"\tif (locating) {",
		"\t\tsend({ type: 'locfail', id, message: 'Already looking for the workspace.' });",
		"\t\treturn;",
		"\t}",
		"\tlocating = true;",
		"\tconst owner = client;",
		"\tlog(paint('90', '[EchelonOS] Looking for the workspace marker file...'));",
		"\tlet root = null;",
		"\ttry {",
		"\t\troot = await findMarker(name, nonce, msg.hint, () => client !== owner || !client || client.closed);",
		"\t} catch (e) {",
		"\t\troot = null;",
		"\t}",
		"\tlocating = false;",
		"\tif (client !== owner) {",
		"\t\treturn;",
		"\t}",
		"\tif (!root) {",
		"\t\tsend({ type: 'locfail', id, message: 'Could not find the workspace folder. Start index.js with --search \"C:\\\\path\\\\to\\\\executor\" to point it at your executor folder.' });",
		"\t\tlog(paint('33', '[EchelonOS] Workspace marker not found.'));",
		"\t\treturn;",
		"\t}",
		"\ttry {",
		"\t\tfs.unlinkSync(path.join(root, name));",
		"\t} catch (e) {",
		"\t\tlog(paint('33', '[EchelonOS] Could not delete the marker file ' + name + ' in ' + root));",
		"\t}",
		"\tlocatedRoot = root;",
		"\tlog(paint('32', '[EchelonOS] Workspace found: ' + root));",
		"\tsend({ type: 'located', id, root });",
		"}",
		"",
		"function validRelativeDir(rel) {",
		"\tif (typeof rel !== 'string') {",
		"\t\treturn null;",
		"\t}",
		"\tconst parts = rel.split('/');",
		"\tif (parts.length < 1 || parts.length > 4) {",
		"\t\treturn null;",
		"\t}",
		"\tfor (const part of parts) {",
		"\t\tif (!/^[A-Za-z0-9 _-]{1,40}$/.test(part) || part.trim() === '') {",
		"\t\t\treturn null;",
		"\t\t}",
		"\t}",
		"\treturn parts;",
		"}",
		"",
		"function cleanSongName(raw) {",
		"\tif (typeof raw !== 'string') {",
		"\t\treturn '';",
		"\t}",
		"\treturn raw",
		"\t\t.replace(/[^A-Za-z0-9 ._()-]/g, '')",
		"\t\t.replace(/\\s+/g, ' ')",
		"\t\t.replace(/^[.\\s]+/, '')",
		"\t\t.trim()",
		"\t\t.slice(0, 60)",
		"\t\t.trim();",
		"}",
		"",
		"function prettifySongName(base) {",
		"\treturn cleanSongName(base.replace(/_+/g, ' '));",
		"}",
		"",
		"function uniqueFile(dir, base) {",
		"\tlet name = base + '.mp3';",
		"\tlet n = 2;",
		"\twhile (fs.existsSync(path.join(dir, name))) {",
		"\t\tname = base + ' ' + n + '.mp3';",
		"\t\tn++;",
		"\t}",
		"\treturn name;",
		"}",
		"",
		"function startDownload(msg) {",
		"\tconst id = Number(msg.id);",
		"\tif (!Number.isInteger(id)) {",
		"\t\treturn;",
		"\t}",
		"\tconst fail = (message, code) => send({ type: 'dlerror', id, message, code });",
		"\tif (!locatedRoot) {",
		"\t\tfail('The workspace has not been located yet.', 'noroot');",
		"\t\treturn;",
		"\t}",
		"\tconst query = typeof msg.query === 'string' ? msg.query.trim() : '';",
		"\tif (query === '' || query.length > 500 || /[\\0\\r\\n]/.test(query) || query.charAt(0) === '-') {",
		"\t\tfail('Enter a song name or a link.');",
		"\t\treturn;",
		"\t}",
		"\tif (/^[a-z][a-z0-9+.-]*:\\/\\//i.test(query) && !/^https?:\\/\\//i.test(query)) {",
		"\t\tfail('Only http and https links are allowed.');",
		"\t\treturn;",
		"\t}",
		"\tconst parts = validRelativeDir(msg.dir);",
		"\tif (!parts) {",
		"\t\tfail('Invalid music folder.');",
		"\t\treturn;",
		"\t}",
		"\tconst dir = path.join(locatedRoot, ...parts);",
		"\tconst cookies = typeof msg.cookies === 'string' && COOKIE_BROWSERS.indexOf(msg.cookies) >= 0 ? msg.cookies : '';",
		"\tqueue.push({ kind: 'download', id, query, dir, name: cleanSongName(msg.name), cookies });",
		"\tpump();",
		"}",
		"",
		"function killTree(proc) {",
		"\tif (!proc) {",
		"\t\treturn;",
		"\t}",
		"\tif (process.platform === 'win32') {",
		"\t\tspawn('taskkill', ['/pid', String(proc.pid), '/T', '/F'], { windowsHide: true, stdio: 'ignore' });",
		"\t} else {",
		"\t\tproc.kill('SIGKILL');",
		"\t}",
		"}",
		"",
		"function cancelDownload() {",
		"\tconst dl = curDl;",
		"\tif (dl) {",
		"\t\tdl.cancelled = true;",
		"\t\tkillTree(dl.proc);",
		"\t}",
		"\tconst inst = curInstall;",
		"\tif (inst) {",
		"\t\tinst.cancelled = true;",
		"\t\tkillTree(inst.proc);",
		"\t}",
		"}",
		"",
		"function refreshPath() {",
		"\tif (process.platform !== 'win32') {",
		"\t\treturn;",
		"\t}",
		"\tconst local = process.env.LOCALAPPDATA;",
		"\tif (!local) {",
		"\t\treturn;",
		"\t}",
		"\tconst links = path.join(local, 'Microsoft', 'WinGet', 'Links');",
		"\tconst current = String(process.env.PATH || '');",
		"\tconst has = current.split(path.delimiter).some((p) => p.toLowerCase() === links.toLowerCase());",
		"\tif (!has && fs.existsSync(links)) {",
		"\t\tprocess.env.PATH = links + path.delimiter + current;",
		"\t}",
		"}",
		"refreshPath();",
		"",
		"function toolPresent(cmd, args) {",
		"\treturn new Promise((resolve) => {",
		"\t\tlet proc;",
		"\t\ttry {",
		"\t\t\tproc = spawn(cmd, args, { windowsHide: true, stdio: 'ignore' });",
		"\t\t} catch (e) {",
		"\t\t\tresolve(false);",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tproc.on('error', () => resolve(false));",
		"\t\tproc.on('close', (code) => resolve(code === 0));",
		"\t});",
		"}",
		"",
		"async function missingTools() {",
		"\tif (toolsOk) {",
		"\t\treturn [];",
		"\t}",
		"\tconst results = await Promise.all([toolPresent(YTDLP, ['--version']), toolPresent(FFMPEG, ['-version'])]);",
		"\tconst missing = [];",
		"\tif (!results[0]) {",
		"\t\tmissing.push('yt-dlp');",
		"\t}",
		"\tif (!results[1]) {",
		"\t\tmissing.push('ffmpeg');",
		"\t}",
		"\tif (missing.length === 0) {",
		"\t\ttoolsOk = true;",
		"\t}",
		"\treturn missing;",
		"}",
		"",
		"function runStreaming(cmd, args, onLine, inst) {",
		"\treturn new Promise((resolve) => {",
		"\t\tlet proc;",
		"\t\ttry {",
		"\t\t\tproc = spawn(cmd, args, { windowsHide: true, stdio: ['ignore', 'pipe', 'pipe'] });",
		"\t\t} catch (e) {",
		"\t\t\tresolve({ spawnError: true });",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tinst.proc = proc;",
		"\t\tlet tail = '';",
		"\t\tlet last = '';",
		"\t\tlet all = '';",
		"\t\tlet lastSent = 0;",
		"\t\tconst feedText = (chunk) => {",
		"\t\t\tconst parts = (tail + chunk).split(/[\\r\\n]+/);",
		"\t\t\ttail = parts.pop();",
		"\t\t\tfor (const part of parts) {",
		"\t\t\t\tconst text = part.replace(ANSI, '').replace(/[▀-▟⠀-⣿]/g, '').replace(/\\s+/g, ' ').trim();",
		"\t\t\t\tif (text.length < 3 || /^[-\\\\|/]+$/.test(text)) {",
		"\t\t\t\t\tcontinue;",
		"\t\t\t\t}",
		"\t\t\t\tlast = text.slice(0, 120);",
		"\t\t\t\tif (all.length < 4000) {",
		"\t\t\t\t\tall = all + ' ' + text.toLowerCase();",
		"\t\t\t\t}",
		"\t\t\t\tconst now = Date.now();",
		"\t\t\t\tif (now - lastSent > 300) {",
		"\t\t\t\t\tlastSent = now;",
		"\t\t\t\t\tonLine(last);",
		"\t\t\t\t}",
		"\t\t\t}",
		"\t\t};",
		"\t\tproc.stdout.setEncoding('utf8');",
		"\t\tproc.stderr.setEncoding('utf8');",
		"\t\tproc.stdout.on('data', feedText);",
		"\t\tproc.stderr.on('data', feedText);",
		"\t\tproc.on('error', (err) => resolve({ spawnError: true, message: err.message }));",
		"\t\tproc.on('close', (code) => resolve({ code, last, all, cancelled: inst.cancelled }));",
		"\t});",
		"}",
		"",
		"function wingetArgs(verb, packageId) {",
		"\treturn [verb, '--id', packageId, '--exact', '--accept-source-agreements', '--accept-package-agreements', '--disable-interactivity'];",
		"}",
		"",
		"function runWinget(packageId, onLine, inst) {",
		"\treturn runStreaming(WINGET, wingetArgs('install', packageId), onLine, inst);",
		"}",
		"",
		"function toolVersion(cmd) {",
		"\treturn new Promise((resolve) => {",
		"\t\tlet proc;",
		"\t\ttry {",
		"\t\t\tproc = spawn(cmd, ['--version'], { windowsHide: true, stdio: ['ignore', 'pipe', 'ignore'] });",
		"\t\t} catch (e) {",
		"\t\t\tresolve(null);",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tlet out = '';",
		"\t\tproc.stdout.setEncoding('utf8');",
		"\t\tproc.stdout.on('data', (d) => { out = out + d; });",
		"\t\tproc.on('error', () => resolve(null));",
		"\t\tproc.on('close', (code) => resolve(code === 0 ? (out.split(/\\r?\\n/)[0].trim() || 'unknown') : null));",
		"\t});",
		"}",
		"",
		"const NO_UPGRADE = /no (available|applicable)|no newer|up.?to.?date|already (installed|the latest)|latest version/;",
		"",
		"async function runUpdate(job) {",
		"\tconst inst = { proc: null, cancelled: false };",
		"\tcurInstall = inst;",
		"\tconst status = (text) => send({ type: 'updstatus', id: job.id, stage: 'working', text });",
		"\tconst fail = (message, code) => {",
		"\t\tcurInstall = null;",
		"\t\tsend({ type: 'upderror', id: job.id, message, code });",
		"\t\tlog(paint('31', '[EchelonOS] Update failed: ' + message));",
		"\t};",
		"\tconst before = await toolVersion(YTDLP);",
		"\tif (!before) {",
		"\t\tfail('yt-dlp is not installed on your PC yet.', 'notools');",
		"\t\treturn;",
		"\t}",
		"\tstatus('Current version: ' + before);",
		"\tstatus('Updating yt-dlp with winget...');",
		"\tconst viaWinget = await runStreaming(WINGET, wingetArgs('upgrade', 'yt-dlp.yt-dlp'), (line) => status(line), inst);",
		"\trefreshPath();",
		"\tif (inst.cancelled) {",
		"\t\tfail('Cancelled.');",
		"\t\treturn;",
		"\t}",
		"\tlet method = 'winget';",
		"\tlet after = await toolVersion(YTDLP);",
		"\tconst upToDate = !viaWinget.spawnError && NO_UPGRADE.test(viaWinget.all || '');",
		"\tif (viaWinget.spawnError || (viaWinget.code !== 0 && after === before && !upToDate)) {",
		"\t\tmethod = 'self';",
		"\t\tstatus('winget could not update it. Trying yt-dlp -U...');",
		"\t\tconst self = await runStreaming(YTDLP, ['-U'], (line) => status(line), inst);",
		"\t\tif (inst.cancelled) {",
		"\t\t\tfail('Cancelled.');",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tafter = await toolVersion(YTDLP);",
		"\t\tif (self.spawnError || (self.code !== 0 && after === before)) {",
		"\t\t\tfail('Could not update yt-dlp.' + (self.last ? ' (' + self.last + ')' : ''));",
		"\t\t\treturn;",
		"\t\t}",
		"\t}",
		"\tcurInstall = null;",
		"\ttoolsOk = false;",
		"\tlog(paint('32', '[EchelonOS] yt-dlp: ' + before + (after !== before ? ' -> ' + after : ' (already up to date)')));",
		"\tsend({ type: 'updone', id: job.id, before, after: after || before, changed: after !== before && !!after, method });",
		"}",
		"",
		"async function runInstall(job) {",
		"\tconst inst = { proc: null, cancelled: false };",
		"\tcurInstall = inst;",
		"\tconst status = (text, tool) => send({ type: 'inststatus', id: job.id, stage: 'working', tool, text });",
		"\tconst wanted = [",
		"\t\t{ name: 'yt-dlp', id: 'yt-dlp.yt-dlp', present: () => toolPresent(YTDLP, ['--version']) },",
		"\t\t{ name: 'ffmpeg', id: 'Gyan.FFmpeg', present: () => toolPresent(FFMPEG, ['-version']) }",
		"\t];",
		"\tconst installed = [];",
		"\tconst skipped = [];",
		"\tconst fail = (message) => {",
		"\t\tcurInstall = null;",
		"\t\tsend({ type: 'insterror', id: job.id, message });",
		"\t\tlog(paint('31', '[EchelonOS] Install failed: ' + message));",
		"\t};",
		"\tfor (const tool of wanted) {",
		"\t\tif (inst.cancelled) {",
		"\t\t\tfail('Cancelled.');",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tif (await tool.present()) {",
		"\t\t\tskipped.push(tool.name);",
		"\t\t\tcontinue;",
		"\t\t}",
		"\t\tstatus('Installing ' + tool.name + ' with winget...', tool.name);",
		"\t\tconst result = await runWinget(tool.id, (line) => status(tool.name + ': ' + line, tool.name), inst);",
		"\t\trefreshPath();",
		"\t\tif (result.cancelled || inst.cancelled) {",
		"\t\t\tfail('Cancelled.');",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tif (result.spawnError) {",
		"\t\t\tfail('winget was not found. Install \"App Installer\" from the Microsoft Store, or install ' + tool.name + ' yourself and start index.js again.');",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tif (!(await tool.present())) {",
		"\t\t\tfail(tool.name + ' was installed but is not visible yet. Close and reopen PowerShell, then start index.js again.' + (result.code !== 0 && result.last ? ' (winget: ' + result.last + ')' : ''));",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tinstalled.push(tool.name);",
		"\t}",
		"\tcurInstall = null;",
		"\ttoolsOk = true;",
		"\tlog(paint('32', '[EchelonOS] Tools ready. Installed: ' + (installed.join(', ') || 'nothing') + '. Already there: ' + (skipped.join(', ') || 'nothing')));",
		"\tsend({ type: 'instdone', id: job.id, installed, skipped });",
		"}",
		"",
		"async function runDownload(job) {",
		"\tconst missing = await missingTools();",
		"\tif (missing.length > 0) {",
		"\t\tsend({ type: 'dlerror', id: job.id, code: 'notools', missing, message: 'Missing on your PC: ' + missing.join(' and ') + '.' });",
		"\t\tlog(paint('33', '[EchelonOS] Missing tools: ' + missing.join(', ')));",
		"\t\treturn;",
		"\t}",
		"\treturn runDownloadProcess(job);",
		"}",
		"",
		"const KNOWN_GOOD_YTDLP = [2026, 8, 19];",
		"const COOKIE_BROWSERS = ['chrome', 'edge', 'firefox', 'brave', 'opera', 'vivaldi', 'chromium'];",
		"const RETRYABLE = /HTTP Error (403|404|429|5\\d\\d)|Forbidden|nsig|Sign in to confirm|not a bot|Requested format is not available|unable to extract|unable to download|timed out|temporar|connection (reset|aborted)|Remote end closed/i;",
		"const OPTIONAL_FLAGS = new Set(['--embed-metadata', '--embed-thumbnail', '--no-embed-thumbnail', '--convert-thumbnails', '--js-runtimes', '--retries', '--fragment-retries', '--extractor-args', '--cookies-from-browser']);",
		"const FLAG_VALUES = { '--convert-thumbnails': 1, '--js-runtimes': 1, '--retries': 1, '--fragment-retries': 1, '--extractor-args': 1, '--cookies-from-browser': 1 };",
		"",
		"function versionOlderThan(version, good) {",
		"\tconst m = /^(\\d{4})\\.(\\d{1,2})\\.(\\d{1,2})/.exec(String(version || ''));",
		"\tif (!m) {",
		"\t\treturn null;",
		"\t}",
		"\tconst parts = [Number(m[1]), Number(m[2]), Number(m[3])];",
		"\tfor (let i = 0; i < 3; i++) {",
		"\t\tif (parts[i] !== good[i]) {",
		"\t\t\treturn parts[i] < good[i];",
		"\t\t}",
		"\t}",
		"\treturn false;",
		"}",
		"",
		"function withoutFlags(args, dropped) {",
		"\tconst out = [];",
		"\tfor (let i = 0; i < args.length; i++) {",
		"\t\tif (args[i] === '--') {",
		"\t\t\treturn out.concat(args.slice(i));",
		"\t\t}",
		"\t\tif (dropped.has(args[i])) {",
		"\t\t\ti = i + (FLAG_VALUES[args[i]] || 0);",
		"\t\t\tcontinue;",
		"\t\t}",
		"\t\tout.push(args[i]);",
		"\t}",
		"\treturn out;",
		"}",
		"",
		"function downloadAttempts() {",
		"\treturn [",
		"\t\t{ label: 'the embedded, web and TV clients', extra: ['--extractor-args', 'youtube:player_client=web_embedded,web,tv'] },",
		"\t\t{ label: 'the default client', extra: [] },",
		"\t\t{ label: 'the Android client and more', extra: ['--extractor-args', 'youtube:player_client=web_embedded,web,tv,android', '--no-embed-thumbnail'] }",
		"\t];",
		"}",
		"",
		"function runDownloadAttempt(job, ctl, spec, dropped, state) {",
		"\treturn new Promise((resolve) => {",
		"\t\tconst target = /^https?:\\/\\//i.test(job.query) ? job.query : 'ytsearch1:' + job.query;",
		"\t\tlet args = [",
		"\t\t\t'--no-playlist', '-x', '--audio-format', 'mp3', '--audio-quality', '0',",
		"\t\t\t'--embed-metadata', '--embed-thumbnail', '--convert-thumbnails', 'jpg',",
		"\t\t\t'--retries', '5', '--fragment-retries', '5',",
		"\t\t\t'--js-runtimes', 'node:' + process.execPath,",
		"\t\t\t'--restrict-filenames', '--newline', '--no-colors'",
		"\t\t].concat(spec.extra);",
		"\t\tif (job.cookies) {",
		"\t\t\targs.push('--cookies-from-browser', job.cookies);",
		"\t\t}",
		"\t\targs = withoutFlags(args, dropped).concat(['-o', path.join(job.dir, '%(title).80s.%(ext)s'), '--', target]);",
		"\t\tlet proc;",
		"\t\ttry {",
		"\t\t\tproc = spawn(YTDLP, args, { windowsHide: true, stdio: ['ignore', 'pipe', 'pipe'] });",
		"\t\t} catch (e) {",
		"\t\t\tresolve({ ok: false, code: 'notools', missing: ['yt-dlp'], message: 'Missing on your PC: yt-dlp.', detail: [] });",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tctl.proc = proc;",
		"\t\tlet destName = null;",
		"\t\tlet lastError = '';",
		"\t\tlet lastPercent = -1;",
		"\t\tlet lastSent = 0;",
		"\t\tlet spawnFailed = false;",
		"\t\tconst detail = [];",
		"\t\tconst status = (extra) => send(Object.assign({ type: 'dlstatus', id: job.id, attempt: state.attempt, attempts: state.total }, extra));",
		"\t\tconst note = (text) => {",
		"\t\t\tconst clipped = text.slice(0, 220);",
		"\t\t\tif (detail.length < 12 && detail.indexOf(clipped) < 0) {",
		"\t\t\t\tdetail.push(clipped);",
		"\t\t\t}",
		"\t\t};",
		"\t\tconst handleLine = (line, isErr) => {",
		"\t\t\tconst text = line.replace(ANSI, '').trim();",
		"\t\t\tif (text === '') {",
		"\t\t\t\treturn;",
		"\t\t\t}",
		"\t\t\tif (/^(ERROR|WARNING):/i.test(text)) {",
		"\t\t\t\tnote(text);",
		"\t\t\t}",
		"\t\t\tif (isErr || /^ERROR:/i.test(text)) {",
		"\t\t\t\tif (/^ERROR:/i.test(text) || lastError === '') {",
		"\t\t\t\t\tlastError = text.replace(/^ERROR:\\s*/i, '');",
		"\t\t\t\t}",
		"\t\t\t}",
		"\t\t\tlet m = /^\\[download\\]\\s+([\\d.]+)%/.exec(text);",
		"\t\t\tif (m) {",
		"\t\t\t\tconst pct = Math.min(100, Math.floor(Number(m[1])));",
		"\t\t\t\tconst now = Date.now();",
		"\t\t\t\tif (pct !== lastPercent && (now - lastSent > 250 || pct === 100)) {",
		"\t\t\t\t\tlastPercent = pct;",
		"\t\t\t\t\tlastSent = now;",
		"\t\t\t\t\tconst size = /of\\s+~?\\s*([\\d.]+\\s?[KMGT]?i?B)/.exec(text);",
		"\t\t\t\t\tconst speed = /at\\s+([\\d.]+\\s?[KMGT]?i?B\\/s)/.exec(text);",
		"\t\t\t\t\tconst eta = /ETA\\s+(\\S+)/.exec(text);",
		"\t\t\t\t\tstatus({ stage: 'downloading', percent: pct, title: destName || undefined, size: size ? size[1] : undefined, speed: speed ? speed[1] : undefined, eta: eta ? eta[1] : undefined });",
		"\t\t\t\t}",
		"\t\t\t\treturn;",
		"\t\t\t}",
		"\t\t\tm = /^\\[ExtractAudio\\] Destination:\\s*(.+)$/.exec(text);",
		"\t\t\tif (m) {",
		"\t\t\t\tdestName = path.basename(m[1].trim());",
		"\t\t\t\tstatus({ stage: 'converting', title: destName });",
		"\t\t\t\treturn;",
		"\t\t\t}",
		"\t\t\tif (/^\\[(Metadata|EmbedThumbnail|ThumbnailsConvertor|FFmpegMetadata)\\]/.test(text)) {",
		"\t\t\t\tstatus({ stage: 'tagging' });",
		"\t\t\t\treturn;",
		"\t\t\t}",
		"\t\t\tm = /^\\[download\\] Destination:\\s*(.+)$/.exec(text);",
		"\t\t\tif (m) {",
		"\t\t\t\tdestName = path.basename(m[1].trim());",
		"\t\t\t\treturn;",
		"\t\t\t}",
		"\t\t\tm = /^\\[download\\]\\s+(.+) has already been downloaded/.exec(text);",
		"\t\t\tif (m) {",
		"\t\t\t\tdestName = path.basename(m[1].trim());",
		"\t\t\t}",
		"\t\t};",
		"\t\tconst readers = { stdout: '', stderr: '' };",
		"\t\tconst feed = (stream, chunk) => {",
		"\t\t\treaders[stream] = readers[stream] + chunk;",
		"\t\t\tconst lines = readers[stream].split(/\\r?\\n/);",
		"\t\t\treaders[stream] = lines.pop();",
		"\t\t\tfor (const line of lines) {",
		"\t\t\t\thandleLine(line, stream === 'stderr');",
		"\t\t\t}",
		"\t\t};",
		"\t\tproc.stdout.setEncoding('utf8');",
		"\t\tproc.stderr.setEncoding('utf8');",
		"\t\tproc.stdout.on('data', (d) => feed('stdout', d));",
		"\t\tproc.stderr.on('data', (d) => feed('stderr', d));",
		"\t\tproc.on('error', (err) => {",
		"\t\t\tspawnFailed = true;",
		"\t\t\tif (err.code === 'ENOENT') {",
		"\t\t\t\ttoolsOk = false;",
		"\t\t\t\tresolve({ ok: false, code: 'notools', missing: ['yt-dlp'], message: 'Missing on your PC: yt-dlp.', detail });",
		"\t\t\t} else {",
		"\t\t\t\tresolve({ ok: false, message: 'Could not start yt-dlp: ' + err.message, detail });",
		"\t\t\t}",
		"\t\t});",
		"\t\tproc.on('close', (code) => {",
		"\t\t\tif (spawnFailed) {",
		"\t\t\t\treturn;",
		"\t\t\t}",
		"\t\t\thandleLine(readers.stdout, false);",
		"\t\t\thandleLine(readers.stderr, true);",
		"\t\t\tif (ctl.cancelled) {",
		"\t\t\t\tresolve({ ok: false, cancelled: true, message: 'Cancelled.', detail });",
		"\t\t\t\treturn;",
		"\t\t\t}",
		"\t\t\tconst mp3Exists = destName !== null && /\\.mp3$/i.test(destName) && fs.existsSync(path.join(job.dir, destName));",
		"\t\t\tconst softFail = code !== 0 && mp3Exists && /thumbnail|embed|postprocess|metadata|mutagen|atomicparsley/i.test(lastError);",
		"\t\t\tif (softFail) {",
		"\t\t\t\tlog(paint('33', '[EchelonOS] Saved without embedded tags: ' + lastError.slice(0, 120)));",
		"\t\t\t}",
		"\t\t\tif (code !== 0 && !softFail) {",
		"\t\t\t\tconst bad = /no such option:\\s*(--[a-z0-9-]+)/i.exec(lastError) || /no such option:\\s*(--[a-z0-9-]+)/i.exec(detail.join('\\n'));",
		"\t\t\t\tif (bad) {",
		"\t\t\t\t\tresolve({ ok: false, badOption: bad[1], message: lastError, detail });",
		"\t\t\t\t} else if (/ffmpeg|ffprobe/i.test(lastError)) {",
		"\t\t\t\t\ttoolsOk = false;",
		"\t\t\t\t\tresolve({ ok: false, code: 'notools', missing: ['ffmpeg'], message: 'Missing on your PC: ffmpeg.', detail });",
		"\t\t\t\t} else {",
		"\t\t\t\t\tresolve({ ok: false, retryable: RETRYABLE.test(lastError), message: lastError || 'yt-dlp exited with code ' + code, detail });",
		"\t\t\t\t}",
		"\t\t\t\treturn;",
		"\t\t\t}",
		"\t\t\tlet produced = null;",
		"\t\t\tif (mp3Exists) {",
		"\t\t\t\tproduced = destName;",
		"\t\t\t} else {",
		"\t\t\t\tlet after = [];",
		"\t\t\t\ttry {",
		"\t\t\t\t\tafter = fs.readdirSync(job.dir);",
		"\t\t\t\t} catch (e) {",
		"\t\t\t\t\tafter = [];",
		"\t\t\t\t}",
		"\t\t\t\tconst fresh = after.filter((f) => !state.before.has(f) && /\\.mp3$/i.test(f));",
		"\t\t\t\tproduced = fresh.length > 0 ? fresh[0] : null;",
		"\t\t\t}",
		"\t\t\tif (!produced) {",
		"\t\t\t\tresolve({ ok: false, message: 'yt-dlp finished but no mp3 file was found.', detail });",
		"\t\t\t\treturn;",
		"\t\t\t}",
		"\t\t\tresolve({ ok: true, produced, detail });",
		"\t\t});",
		"\t});",
		"}",
		"",
		"async function runDownloadProcess(job) {",
		"\tconst ctl = { proc: null, id: job.id, cancelled: false };",
		"\tcurDl = ctl;",
		"\tconst timer = setTimeout(() => cancelDownload(), 20 * 60 * 1000);",
		"\tconst end = () => {",
		"\t\tcurDl = null;",
		"\t\tclearTimeout(timer);",
		"\t};",
		"\tconst failWith = (message, code, extra) => {",
		"\t\tend();",
		"\t\tsend(Object.assign({ type: 'dlerror', id: job.id, message, code }, extra || {}));",
		"\t\tlog(paint('31', '[EchelonOS] Download failed: ' + message));",
		"\t};",
		"\tlet before;",
		"\ttry {",
		"\t\tfs.mkdirSync(job.dir, { recursive: true });",
		"\t\tbefore = new Set(fs.readdirSync(job.dir));",
		"\t} catch (e) {",
		"\t\tfailWith('Could not open the music folder: ' + e.message);",
		"\t\treturn;",
		"\t}",
		"\tconst version = await toolVersion(YTDLP);",
		"\tconst specs = downloadAttempts();",
		"\tconst state = { before, attempt: 1, total: specs.length };",
		"\tconst dropped = new Set();",
		"\tconst detail = [];",
		"\tlet last = null;",
		"\tlet tried = 0;",
		"\tfor (let i = 0; i < specs.length; i++) {",
		"\t\tif (ctl.cancelled) {",
		"\t\t\tbreak;",
		"\t\t}",
		"\t\tstate.attempt = i + 1;",
		"\t\ttried = i + 1;",
		"\t\tif (i === 0) {",
		"\t\t\tsend({ type: 'dlstatus', id: job.id, stage: 'starting', attempt: 1, attempts: specs.length });",
		"\t\t} else {",
		"\t\t\tsend({ type: 'dlstatus', id: job.id, stage: 'retry', attempt: i + 1, attempts: specs.length, text: 'Blocked. Trying ' + specs[i].label + ' (' + (i + 1) + '/' + specs.length + ')...' });",
		"\t\t\tlog(paint('33', '[EchelonOS] Retrying with ' + specs[i].label + ': ' + (last && last.message ? last.message.slice(0, 120) : '')));",
		"\t\t}",
		"\t\tlet r = await runDownloadAttempt(job, ctl, specs[i], dropped, state);",
		"\t\tfor (let k = 0; k < 6 && r.badOption && OPTIONAL_FLAGS.has(r.badOption) && !dropped.has(r.badOption); k++) {",
		"\t\t\tdropped.add(r.badOption);",
		"\t\t\tr = await runDownloadAttempt(job, ctl, specs[i], dropped, state);",
		"\t\t}",
		"\t\tfor (const d of r.detail || []) {",
		"\t\t\tif (detail.indexOf(d) < 0 && detail.length < 14) {",
		"\t\t\t\tdetail.push(d);",
		"\t\t\t}",
		"\t\t}",
		"\t\tif (r.ok) {",
		"\t\t\tlet finalName = r.produced;",
		"\t\t\tconst wanted = job.name || prettifySongName(r.produced.replace(/\\.mp3$/i, ''));",
		"\t\t\tif (wanted !== '' && wanted + '.mp3' !== r.produced) {",
		"\t\t\t\ttry {",
		"\t\t\t\t\tfinalName = uniqueFile(job.dir, wanted);",
		"\t\t\t\t\tfs.renameSync(path.join(job.dir, r.produced), path.join(job.dir, finalName));",
		"\t\t\t\t} catch (e) {",
		"\t\t\t\t\tfinalName = r.produced;",
		"\t\t\t\t}",
		"\t\t\t}",
		"\t\t\tend();",
		"\t\t\tlog(paint('32', '[EchelonOS] Saved ' + finalName));",
		"\t\t\tsend({ type: 'dldone', id: job.id, file: finalName, attempt: i + 1 });",
		"\t\t\treturn;",
		"\t\t}",
		"\t\tlast = r;",
		"\t\tif (!r.retryable || ctl.cancelled) {",
		"\t\t\tbreak;",
		"\t\t}",
		"\t}",
		"\tif (ctl.cancelled || (last && last.cancelled)) {",
		"\t\tfailWith('Cancelled.');",
		"\t\treturn;",
		"\t}",
		"\tif (!last) {",
		"\t\tfailWith('The download did not start.');",
		"\t\treturn;",
		"\t}",
		"\tif (last.code === 'notools') {",
		"\t\tend();",
		"\t\tsend({ type: 'dlerror', id: job.id, message: last.message, code: 'notools', missing: last.missing });",
		"\t\tlog(paint('33', '[EchelonOS] Missing tools: ' + (last.missing || []).join(', ')));",
		"\t\treturn;",
		"\t}",
		"\tconst reason = String(last.message || 'yt-dlp failed').slice(0, 180);",
		"\tif (last.retryable) {",
		"\t\tconst old = versionOlderThan(version, KNOWN_GOOD_YTDLP);",
		"\t\tconst vtext = version ? 'yt-dlp ' + version : 'Your yt-dlp';",
		"\t\tif (old === false) {",
		"\t\t\tfailWith(reason + ' (' + vtext + ' is up to date, so YouTube is blocking this request after ' + tried + ' methods. Try again later, another video, or turn on Browser Cookies in Settings.)', 'blocked', { detail, version });",
		"\t\t} else {",
		"\t\t\tfailWith(reason + ' (' + vtext + ' may be outdated: use Update)', 'outdated', { detail, version });",
		"\t\t}",
		"\t\treturn;",
		"\t}",
		"\tfailWith(reason, undefined, { detail, version });",
		"}",
		"",
		"const allowedHostNames = ['127.0.0.1', 'localhost', '[::1]'];",
		"",
		"const server = http.createServer((req, res) => {",
		"\tres.writeHead(426, { 'Content-Type': 'text/plain' });",
		"\tres.end('Echelon OS Terminal: WebSocket only.');",
		"});",
		"",
		"function reject(socket, code, text, reason, req) {",
		"\tsocket.end('HTTP/1.1 ' + code + ' ' + text + '\\r\\nConnection: close\\r\\n\\r\\n');",
		"\tlog(paint('33', 'Rejected a connection (' + reason + '). Headers: ' + JSON.stringify(req.headers)));",
		"}",
		"",
		"server.on('upgrade', (req, socket) => {",
		"\tconst key = req.headers['sec-websocket-key'];",
		"\tconst upgrade = String(req.headers.upgrade || '').toLowerCase();",
		"\tconst host = String(req.headers.host || '').toLowerCase().replace(/:\\d+$/, '');",
		"\tif (allowedHostNames.indexOf(host) === -1) {",
		"\t\treject(socket, 403, 'Forbidden', 'unexpected Host', req);",
		"\t\treturn;",
		"\t}",
		"\tif (req.headers.origin && req.headers['sec-fetch-site']) {",
		"\t\treject(socket, 403, 'Forbidden', 'request came from a web page', req);",
		"\t\treturn;",
		"\t}",
		"\tif (upgrade !== 'websocket' || !key) {",
		"\t\treject(socket, 400, 'Bad Request', 'not a WebSocket handshake', req);",
		"\t\treturn;",
		"\t}",
		"\tconst version = req.headers['sec-websocket-version'];",
		"\tif (version && version !== '13') {",
		"\t\treject(socket, 400, 'Bad Request', 'unsupported WebSocket version', req);",
		"\t\treturn;",
		"\t}",
		"\tconst accept = crypto",
		"\t\t.createHash('sha1')",
		"\t\t.update(key + '258EAFA5-E914-47DA-95CA-C5AB0DC85B11')",
		"\t\t.digest('base64');",
		"\tsocket.write(",
		"\t\t'HTTP/1.1 101 Switching Protocols\\r\\n' +",
		"\t\t\t'Upgrade: websocket\\r\\n' +",
		"\t\t\t'Connection: Upgrade\\r\\n' +",
		"\t\t\t'Sec-WebSocket-Accept: ' + accept + '\\r\\n\\r\\n'",
		"\t);",
		"\tsocket.setNoDelay(true);",
		"\thandleConnection(new Connection(socket));",
		"});",
		"",
		"server.on('error', (err) => {",
		"\tif (err.code === 'EADDRINUSE') {",
		"\t\tlog(paint('31', 'Port ' + PORT + ' is already in use. Close the other window or run: node index.js --port 9000'));",
		"\t} else {",
		"\t\tlog(paint('31', 'Server error: ' + err.message));",
		"\t}",
		"\tprocess.exit(1);",
		"});",
		"",
		"server.listen(PORT, HOST, () => {",
		"\tlog('');",
		"\tlog(paint('1', 'Echelon OS Terminal'));",
		"\tlog('Shell      : ' + SHELL);",
		"\tlog('Listening  : ws://' + HOST + ':' + PORT);",
		"\tlog('Token      : ' + paint('1;36', TOKEN));",
		"\tlog('');",
		"\tlog('Open the Terminal tab in Echelon OS, enter the token and press Connect.');",
		"\tlog(approveAll ? paint('33', 'Auto-approve is ON: every command from Roblox runs without asking.') : 'Each command from Roblox needs your approval here: y (once), a (always this session), n (deny).');",
		"\tlog('Press Ctrl+C to stop.');",
		"});",
		"",
		"process.on('SIGINT', () => {",
		"\tkillShell();",
		"\tprocess.exit(0);",
		"});",
		"process.on('exit', () => {",
		"\tkillShell();",
		"});",
	}, "\n")

	local term = { sock = nil, session = 0, state = "disconnected", cwd = "", pending = 0, awaiting = false, nextId = 0, history = {}, histPos = 1 }
	local dirty = false
	local colors = {
		out = Color3.fromHex("#E6E6E6"),
		err = Color3.fromHex("#E06C75"),
		info = Color3.fromHex("#61AFEF"),
		warn = Color3.fromHex("#E5C07B"),
		cmd = Color3.fromHex("#98C379"),
		ok = Color3.fromHex("#98C379"),
	}
	local view = { rowH = 17, charW = 8, cols = 80, entries = {}, rowText = {}, rowKind = {}, rows = 0, pool = {}, poolRow = {}, poolSize = 0, canvasH = 16, stick = true, resizeToken = 0 }

	UI.terminalPage = new("Frame", { Name = "TerminalPage", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false }, UI.pageContainer)

	UI.termBar = new("Frame", { Name = "TerminalBar", Size = UDim2.new(1, -48, 0, 32), Position = UDim2.new(0, 24, 0, 16), BackgroundTransparency = 1 }, UI.terminalPage)
	UI.termBarLeft = new("Frame", { Size = UDim2.new(0.55, 0, 1, 0), BackgroundTransparency = 1 }, UI.termBar)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, UI.termBarLeft)
	UI.termClearBtn = iconBtn("Clear", { "trash-can" }, 96, UI.termBarLeft, 32, false)
	UI.termClearBtn.LayoutOrder = 1
	UI.termCopyBtn = iconBtn("Copy", { "two-stacked-squares" }, 96, UI.termBarLeft, 32, false)
	UI.termCopyBtn.LayoutOrder = 2
	UI.termStopBtn = iconBtn("Stop", { "stop-small" }, 96, UI.termBarLeft, 32, false)
	UI.termStopBtn.LayoutOrder = 3

	UI.termBarRight = new("Frame", { Size = UDim2.new(0.45, 0, 1, 0), Position = UDim2.new(0.55, 0, 0, 0), BackgroundTransparency = 1 }, UI.termBar)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, UI.termBarRight)
	UI.termStatus = new("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "Disconnected",
		TextColor3 = C.sub,
		TextSize = 14,
		FontFace = sans(),
		LayoutOrder = 1,
	}, UI.termBarRight)
	UI.termDisconnectBtn = iconBtn("Disconnect", { "chain-link-slash" }, 130, UI.termBarRight, 32, false)
	UI.termDisconnectBtn.LayoutOrder = 2

	UI.termScroll = new("ScrollingFrame", {
		Name = "TerminalOutput",
		Position = UDim2.new(0, 24, 0, 60),
		Size = UDim2.new(1, -48, 1, -132),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.6,
		ScrollBarThickness = 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		Visible = false,
	}, UI.terminalPage)
	corner(UI.termScroll, 8)
	UI.termJump = iconBtn("", { "arrow-down-to-line" }, 34, UI.terminalPage, 34, true)
	UI.termJump.Position = UDim2.new(1, -70, 1, -116)
	UI.termJump.Visible = false

	UI.termRow = new("Frame", { Name = "TerminalInputRow", Position = UDim2.new(0, 24, 1, -60), Size = UDim2.new(1, -48, 0, 36), BackgroundTransparency = 1, Visible = false }, UI.terminalPage)
	UI.termInputHolder = new("Frame", { Size = UDim2.new(1, -52, 1, 0), BackgroundColor3 = C.card, BackgroundTransparency = 0.3 }, UI.termRow)
	corner(UI.termInputHolder, 8)
	UI.termPrompt = new("TextLabel", {
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(0, 40, 1, 0),
		BackgroundTransparency = 1,
		Text = "PS>",
		TextColor3 = Color3.fromHex("#98C379"),
		TextSize = 13,
		FontFace = MONO,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, UI.termInputHolder)
	UI.termInput = new("TextBox", {
		Position = UDim2.new(0, 56, 0, 0),
		Size = UDim2.new(1, -68, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = "Type a PowerShell command and press Enter",
		PlaceholderColor3 = C.sub,
		TextColor3 = C.text,
		TextSize = 13,
		FontFace = MONO,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
	}, UI.termInputHolder)
	UI.termRunBtn = iconBtn("", { "paper-airplane" }, 44, UI.termRow, 36, true)
	UI.termRunBtn.Position = UDim2.new(1, -44, 0, 0)

	UI.termSetup = new("ScrollingFrame", {
		Name = "TerminalSetup",
		Position = UDim2.new(0, 24, 0, 60),
		Size = UDim2.new(1, -48, 1, -84),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.6,
		ScrollBarThickness = 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
	}, UI.terminalPage)
	corner(UI.termSetup, 8)
	padding(UI.termSetup, 16, 18, 16, 18)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12) }, UI.termSetup)

	local function setupLabel(order, text, size, color, font)
		return new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			RichText = true,
			Text = text,
			TextWrapped = true,
			TextColor3 = color or C.text,
			TextSize = size or 14,
			FontFace = font or sans(Enum.FontWeight.Regular),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			LayoutOrder = order,
		}, UI.termSetup)
	end

	setupLabel(1, "Connect Windows PowerShell", 20, C.text, sans())
	UI.brand.bind(setupLabel(2, "", 13, C.sub), function(name)
		return "Run PowerShell commands on your PC from inside " .. esc(name) .. ". A small Node.js helper (index.js) sits between this tab and PowerShell over a local WebSocket. It only listens on 127.0.0.1 and needs a token."
	end)

	local linkLine = ""
	if TERMINAL_JS_URL ~= "" then
		linkLine = '\n      Direct download link: <font color="#61AFEF">' .. esc(TERMINAL_JS_URL) .. "</font>"
	end
	setupLabel(
		3,
		'<b>1.</b>  Install Node.js 18 or newer from <font color="#61AFEF">https://nodejs.org</font> if you do not have it yet.\n'
			.. "<b>2.</b>  Get index.js: press <b>Save index.js</b> below. It is written to "
			.. '<font color="#E5C07B">'
			.. esc(TERM_DIR)
			.. "/index.js</font> inside your executor's workspace folder."
			.. linkLine
			.. "\n<b>3.</b>  Open that folder in File Explorer, click the address bar, type <b>powershell</b> and press Enter.\n"
			.. '<b>4.</b>  In the PowerShell window run:  <font color="#98C379">node index.js</font>\n'
			.. "<b>5.</b>  The window prints a token. Type it below, keep the port the same and press <b>Connect</b>.\n"
			.. "<b>6.</b>  Every command you send needs your approval in that PowerShell window:  <b>y</b> once,  <b>a</b> always this session,  <b>n</b> deny.\n\n"
			.. "No npm install is needed. index.js has no dependencies. To use another port run  node index.js --port 9000  and change the port below.\n\n"
			.. "<b>Song downloads:</b>  once connected, the Music tab has a download button. It needs yt-dlp and ffmpeg. If they are missing it offers to install them with winget (you approve it in the PowerShell window); anything already installed is skipped.  index.js finds your workspace folder by itself using a temporary marker file. If it cannot, start it with  node index.js --search \"C:\\path\\to\\your\\executor\"."
	)

	UI.termSetupButtons = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 4 }, UI.termSetup)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, UI.termSetupButtons)
	UI.termSaveBtn = iconBtn("Save index.js", { "floppy-disk" }, 140, UI.termSetupButtons, 34, false)
	UI.termSaveBtn.LayoutOrder = 1
	UI.termCopySrcBtn = iconBtn("Copy Source", { "two-stacked-squares" }, 128, UI.termSetupButtons, 34, false)
	UI.termCopySrcBtn.LayoutOrder = 2
	UI.termCopyCmdBtn = iconBtn("Copy Command", { "key-return" }, 152, UI.termSetupButtons, 34, false)
	UI.termCopyCmdBtn.LayoutOrder = 3
	UI.termCopyLinkBtn = iconBtn("Copy Link", { "chain-link" }, 118, UI.termSetupButtons, 34, false)
	UI.termCopyLinkBtn.LayoutOrder = 4
	UI.termCopyLinkBtn.Visible = TERMINAL_JS_URL ~= ""

	UI.termConnectRow = new("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, LayoutOrder = 5 }, UI.termSetup)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, UI.termConnectRow)
	UI.termPort = inputBox("Port", UI.termConnectRow)
	UI.termPort.Size = UDim2.new(0, 84, 1, 0)
	UI.termPort.Text = tostring(settings.terminalPort)
	UI.termPort.LayoutOrder = 1
	UI.termToken = inputBox("Token from the PowerShell window", UI.termConnectRow)
	UI.termToken.Size = UDim2.new(0, 260, 1, 0)
	UI.termToken.LayoutOrder = 2
	UI.termConnectBtn = iconBtn("Connect", { "chain-link" }, 130, UI.termConnectRow, 36, true)
	UI.termConnectBtn.LayoutOrder = 3

	UI.termMessage = setupLabel(6, "", 13, C.sub)
	setupLabel(7, "Security: only run index.js on your own PC. Any script you execute in Roblox can reach the helper, so keep the token private and never answer y or a to a command you did not send yourself.", 12, C.sub)

	local function showMessage(text, kind)
		local color = { err = C.red, warn = C.yellow, ok = C.green }
		UI.termMessage.Text = esc(text)
		UI.termMessage.TextColor3 = color[kind] or C.sub
	end

	local ROW_BUFFER = 6
	local MAX_ROWS = 50000
	local PAD = 8

	local function num(value, fallback)
		return type(value) == "number" and value or fallback
	end

	local function fontSize()
		return math.clamp(math.floor(num(settings.terminalFontSize, 13)), 9, 24)
	end

	local function viewSize()
		local size = UI.termScroll.AbsoluteSize
		local scale = UI.scaleValue or 1
		local w, h = num(size.X, 700) / scale, num(size.Y, 320) / scale
		if w < 120 then
			w = 700
		end
		if h < 40 then
			h = 320
		end
		return w, h
	end

	local function calcCols()
		local width = viewSize()
		return math.max(20, math.floor((width - PAD * 2 - 8) / view.charW) - 1)
	end

	local function cleanLine(text)
		text = tostring(text):gsub("\t", "    ")
		text = text:gsub("%c", "")
		if not utf8.len(text) then
			text = text:gsub("[\128-\255]", "?")
		end
		local cut = utf8.offset(text, 4001)
		if cut then
			text = text:sub(1, cut - 1) .. "..."
		end
		return text
	end

	local function addRow(kind, text)
		local n = view.rows + 1
		view.rows = n
		view.rowText[n] = text
		view.rowKind[n] = kind
	end

	local function wrapInto(kind, text)
		text = UI.stream.mask(text)
		local cols = view.cols
		if (utf8.len(text) or #text) <= cols then
			addRow(kind, text)
			return
		end
		local pos = 1
		local total = #text
		while pos <= total do
			local nextPos = utf8.offset(text, cols + 1, pos)
			if not nextPos or nextPos > total then
				addRow(kind, text:sub(pos))
				break
			end
			addRow(kind, text:sub(pos, nextPos - 1))
			pos = nextPos
		end
	end

	local function resetPool()
		view.poolRow = {}
		for i = 1, view.poolSize do
			local lbl = view.pool[i]
			if lbl then
				lbl.Visible = false
			end
		end
	end

	local function rebuildRows()
		view.rows = 0
		view.rowText, view.rowKind = {}, {}
		for _, e in ipairs(view.entries) do
			e[4] = view.rows + 1
			wrapInto(e[1], e[2])
		end
		resetPool()
	end

	local function poolLabel(i)
		local lbl = view.pool[i]
		if not lbl then
			lbl = new("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -PAD * 2, 0, view.rowH),
				Text = "",
				TextColor3 = colors.out,
				TextSize = fontSize(),
				FontFace = MONO,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextWrapped = false,
				RichText = false,
				Visible = false,
			}, UI.termScroll)
			view.pool[i] = lbl
		end
		return lbl
	end

	local function atBottom()
		local _, viewH = viewSize()
		return num(UI.termScroll.CanvasPosition.Y, 0) >= view.canvasH - viewH - view.rowH * 1.5
	end

	local function updateJump()
		UI.termJump.Visible = UI.termScroll.Visible and view.rows > 0 and not atBottom()
	end

	local function render()
		local _, viewH = viewSize()
		local rowH = view.rowH
		local top = num(UI.termScroll.CanvasPosition.Y, 0)
		local visibleRows = math.ceil(viewH / rowH) + 1
		local first = math.max(1, math.floor((top - PAD) / rowH) + 1 - ROW_BUFFER)
		local last = math.min(view.rows, first + visibleRows + ROW_BUFFER * 2)
		local wanted = visibleRows + ROW_BUFFER * 2 + 2
		if wanted > view.poolSize then
			view.poolSize = wanted
			view.poolRow = {}
		end
		local size = view.poolSize
		for i = 1, size do
			local lbl = view.pool[i]
			local r = view.poolRow[i]
			if lbl and r and (r < first or r > last) then
				lbl.Visible = false
				view.poolRow[i] = nil
			end
		end
		for r = first, last do
			local i = (r - 1) % size + 1
			local lbl = poolLabel(i)
			if view.poolRow[i] ~= r then
				view.poolRow[i] = r
				lbl.Text = view.rowText[r]
				lbl.TextColor3 = colors[view.rowKind[r]] or colors.out
				lbl.Position = UDim2.new(0, PAD, 0, PAD + (r - 1) * rowH)
				lbl.Visible = true
			end
		end
	end

	local function setCanvas()
		view.canvasH = view.rows * view.rowH + PAD * 2
		UI.termScroll.CanvasSize = UDim2.new(0, 0, 0, view.canvasH)
	end

	local function scrollToBottom()
		local _, viewH = viewSize()
		UI.termScroll.CanvasPosition = Vector2.new(0, math.max(0, view.canvasH - viewH))
	end

	local function dropOldest(count)
		local entries = view.entries
		local total = #entries
		count = math.min(count, total)
		if count <= 0 then
			return
		end
		table.move(entries, count + 1, total, 1)
		for i = total - count + 1, total do
			entries[i] = nil
		end
		rebuildRows()
	end

	local function enforceLimits()
		local max = math.max(100, num(settings.terminalMaxLines, 5000))
		local count = #view.entries
		if count > max + math.max(100, math.floor(max * 0.1)) then
			dropOldest(count - max)
		end
		local guard = 0
		while view.rows > MAX_ROWS and #view.entries > 1 and guard < 8 do
			dropOldest(math.max(1, math.floor(#view.entries * 0.2)))
			guard = guard + 1
		end
	end

	local function flush()
		dirty = false
		local follow = view.stick or (settings.terminalAutoscroll and atBottom())
		view.stick = false
		local rowsBefore = view.rows
		enforceLimits()
		local removed = rowsBefore - view.rows
		local top = num(UI.termScroll.CanvasPosition.Y, 0)
		setCanvas()
		if removed > 0 and not follow then
			UI.termScroll.CanvasPosition = Vector2.new(0, math.max(0, top - removed * view.rowH))
		end
		render()
		if follow then
			task.defer(function()
				scrollToBottom()
				render()
				updateJump()
			end)
		end
		updateJump()
	end

	local function markDirty()
		if not dirty then
			dirty = true
			task.delay(0.1, function()
				if running then
					flush()
				end
			end)
		end
	end

	local function push(kind, text)
		text = cleanLine(text)
		local entries = view.entries
		entries[#entries + 1] = { kind, text, false, view.rows + 1 }
		wrapInto(kind, text)
		markDirty()
	end

	local function progressLine(text, kind, live)
		text = cleanLine(text)
		local entries = view.entries
		local last = entries[#entries]
		if last and last[3] == true then
			local start = last[4]
			for r = view.rows, start, -1 do
				view.rowText[r] = nil
				view.rowKind[r] = nil
			end
			view.rows = start - 1
			last[1], last[2], last[3] = kind, text, live == true
			wrapInto(kind, text)
			resetPool()
		else
			entries[#entries + 1] = { kind, text, live == true, view.rows + 1 }
			wrapInto(kind, text)
		end
		markDirty()
	end

	local function endLive()
		local entries = view.entries
		local last = entries[#entries]
		if last then
			last[3] = false
		end
	end

	local function clearOutput()
		view.entries = {}
		view.stick = true
		rebuildRows()
		flush()
	end

	local function outputText()
		local out = {}
		for i, e in ipairs(view.entries) do
			out[i] = e[2]
		end
		return table.concat(out, "\n")
	end

	local function relayout(force)
		local cols = calcCols()
		local follow = atBottom()
		if cols ~= view.cols or force then
			view.cols = cols
			rebuildRows()
		end
		setCanvas()
		render()
		if follow then
			task.defer(function()
				scrollToBottom()
				render()
				updateJump()
			end)
		end
		updateJump()
	end

	local function applyFontSetting()
		local size = fontSize()
		view.rowH = size + 4
		view.charW = size * 0.6
		for i = 1, view.poolSize do
			local lbl = view.pool[i]
			if lbl then
				lbl.TextSize = size
				lbl.Size = UDim2.new(1, -PAD * 2, 0, view.rowH)
			end
		end
		UI.termPrompt.TextSize = size
		UI.termInput.TextSize = size
		view.cols = calcCols()
		rebuildRows()
		setCanvas()
		render()
		task.spawn(function()
			local measured
			pcall(function()
				local p = Instance.new("GetTextBoundsParams")
				p.Font = MONO
				p.Size = size
				p.Width = 100000
				p.Text = string.rep("M", 100)
				measured = textService:GetTextBoundsAsync(p).X / 100
			end)
			if fontSize() == size and type(measured) == "number" and measured >= 3 and math.abs(measured - view.charW) > 0.05 then
				view.charW = measured
				relayout(true)
			end
		end)
	end

	local function updatePrompt()
		local cwd = term.cwd
		if #cwd > 30 then
			cwd = "..." .. cwd:sub(-27)
		end
		local text = cwd ~= "" and ("PS " .. cwd .. ">") or "PS>"
		UI.termPrompt.Text = text
		local w = math.clamp(math.floor(#text * view.charW) + 8, 36, 300)
		UI.termPrompt.Size = UDim2.new(0, w, 1, 0)
		UI.termInput.Position = UDim2.new(0, 12 + w + 8, 0, 0)
		UI.termInput.Size = UDim2.new(1, -(12 + w + 8 + 12), 1, 0)
	end

	local function applyView()
		local connected = term.state == "connected"
		UI.termSetup.Visible = not connected
		UI.termScroll.Visible = connected
		UI.termRow.Visible = connected
		if connected then
			task.defer(function()
				relayout()
			end)
		else
			UI.termJump.Visible = false
		end
		UI.termStopBtn.Visible = connected
		UI.termClearBtn.Visible = connected
		UI.termCopyBtn.Visible = connected
		UI.termDisconnectBtn.Visible = term.state ~= "disconnected"
		UI.termConnectBtn.Visible = term.state == "disconnected"
		if term.state == "connected" then
			if term.pending > 0 then
				UI.termStatus.Text = term.awaiting and "Waiting for approval on your PC" or "Running..."
				UI.termStatus.TextColor3 = C.yellow
			else
				UI.termStatus.Text = "Connected"
				UI.termStatus.TextColor3 = C.green
			end
		elseif term.state == "connecting" then
			UI.termStatus.Text = "Connecting..."
			UI.termStatus.TextColor3 = C.yellow
		else
			UI.termStatus.Text = "Disconnected"
			UI.termStatus.TextColor3 = C.sub
		end
	end

	local function sendMessage(tbl)
		local sock = term.sock
		if not sock then
			return false
		end
		local ok, payload = pcall(function()
			return httpService:JSONEncode(tbl)
		end)
		if not ok then
			return false
		end
		return (pcall(function()
			sock:Send(payload)
		end))
	end

	local dl = { busy = false, api = nil, id = 0, query = "", name = "", locName = nil, installing = false, updating = false, retryAfterUpdate = false }

	UI.dlBar = new("Frame", {
		Name = "DownloadProgress",
		Position = UDim2.new(0, 24, 0, 101),
		Size = UDim2.new(0, 340, 0, 3),
		BackgroundColor3 = C.dim,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Visible = false,
	}, UI.musicPage)
	corner(UI.dlBar, 2)
	UI.dlBarFill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, UI.dlBar)
	corner(UI.dlBarFill, 2)
	accentize(UI.dlBarFill)

	local function showProgress(frac)
		UI.dlBar.Visible = frac ~= nil
		if frac then
			UI.dlBarFill.Size = UDim2.new(math.clamp(frac, 0, 1), 0, 1, 0)
		end
		local api = dl.api
		if api and api.progress then
			pcall(api.progress, frac)
		end
	end

	local function barText(frac)
		local filled = math.clamp(math.floor(frac * 20 + 0.5), 0, 20)
		return "[" .. string.rep("#", filled) .. string.rep("-", 20 - filled) .. "]"
	end

	local function dlStatus(text, color)
		local api = dl.api
		if api then
			pcall(api.status, text, color)
		end
	end

	local function dlFail(text, label)
		local api = dl.api
		dl.busy = false
		dl.installing = false
		dl.updating = false
		dl.retryAfterUpdate = false
		showProgress(nil)
		dl.api = nil
		endLive()
		push("err", (label or "Download failed: ") .. tostring(text))
		if api then
			pcall(api.busy, false)
			pcall(api.status, tostring(text), C.red)
		else
			notify(tostring(text), "error")
		end
	end

	local function dropMarker()
		local name = dl.locName
		dl.locName = nil
		if name and delfile then
			task.spawn(function()
				pcall(delfile, name)
			end)
		end
	end

	local function sendDownload()
		term.nextId += 1
		dl.id = term.nextId
		dlStatus("Sending the download request...", C.sub)
		local cookies = settings.terminalCookies
		if type(cookies) ~= "string" or cookies == "" then
			cookies = nil
		end
		if not sendMessage({ type = "download", id = dl.id, query = dl.query, name = dl.name, dir = MUSIC_DIR, cookies = cookies }) then
			dlFail("Could not send the request.")
		end
	end

	local function randomText(alphabet, length)
		local out = {}
		for i = 1, length do
			local k = math.random(1, #alphabet)
			out[i] = alphabet:sub(k, k)
		end
		return table.concat(out)
	end

	local function startLocate()
		local name = "echelon_" .. randomText("abcdefghijklmnopqrstuvwxyz0123456789", 12) .. ".tmp"
		local nonce = randomText("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789", 24)
		if not fsWrite(name, nonce) then
			dlFail("Could not write a temporary file to your workspace.")
			return
		end
		dl.locName = name
		term.nextId += 1
		term.locId = term.nextId
		dlStatus("Looking for your workspace folder...", C.sub)
		local hint = settings.terminalRoot
		if not sendMessage({ type = "locate", id = term.locId, name = name, nonce = nonce, hint = hint ~= "" and hint or nil }) then
			dropMarker()
			dlFail("Could not send the request.")
		end
	end

	local function askInstall(missing)
		local api = dl.api
		dl.busy = false
		dl.updating = false
		dl.api = nil
		if api then
			pcall(api.busy, false)
			pcall(api.close)
		end
		local list = type(missing) == "table" and table.concat(missing, " and ") or "yt-dlp and ffmpeg"
		push("warn", "Missing on your PC: " .. list)
		ov.modal({
			title = "Install missing tools",
			desc = "Missing: " .. list .. ". Install it now with winget? You approve it in the PowerShell window, then the download continues by itself.",
			okText = "Install",
			okIcon = "arrow-down-to-line",
			onSubmit = function(_, installApi)
				if dl.busy then
					installApi.status("A download is already running", C.red)
					return false
				end
				dl.busy = true
				dl.installing = true
				dl.api = installApi
				installApi.busy(true)
				installApi.status("Sending the install request...", C.sub)
				term.nextId += 1
				if not sendMessage({ type = "install", id = term.nextId }) then
					dlFail("Could not send the request.")
				end
				return false
			end,
		})
	end

	local askUpdateRetry

	local function requestSong(query, name, api)
		query = tostring(query or ""):match("^%s*(.-)%s*$")
		if dl.busy then
			dl.api = api
			api.status("A download is already running", C.red)
			return
		end
		if query == "" then
			api.status("Type a song name or paste a link", C.red)
			return
		end
		if term.state ~= "connected" then
			api.status("Connect the Terminal tab first", C.red)
			return
		end
		dl.busy = true
		dl.api = api
		dl.query = query
		dl.name = tostring(name or ""):match("^%s*(.-)%s*$")
		api.busy(true)
		push("info", "Download: " .. query)
		if term.root then
			sendDownload()
		else
			startLocate()
		end
	end

	local function requestUpdate(api)
		if dl.busy then
			dl.api = api
			api.status("Another task is running", C.red)
			return
		end
		if term.state ~= "connected" then
			api.status("Connect the Terminal tab first", C.red)
			return
		end
		dl.busy = true
		dl.updating = true
		dl.api = api
		api.busy(true)
		api.status("Sending the update request...", C.sub)
		term.nextId += 1
		if not sendMessage({ type = "update", id = term.nextId }) then
			dlFail("Could not send the request.", "Update failed: ")
		end
	end

	askUpdateRetry = function()
		ov.modal({
			title = "Update yt-dlp and retry",
			desc = "YouTube blocked this download. A newer yt-dlp usually fixes it. Update it now and the download is retried by itself. You approve the update in the PowerShell window.",
			okText = "Update and retry",
			okIcon = "arrow-rotate-right",
			onSubmit = function(_, api)
				if dl.busy then
					api.status("Another task is running", C.red)
					return false
				end
				requestUpdate(api)
				if dl.updating then
					dl.retryAfterUpdate = true
				end
				return false
			end,
		})
	end

	local function dropSocket()
		term.session += 1
		local sock = term.sock
		term.sock = nil
		if sock then
			pcall(function()
				sock:Close()
			end)
		end
	end

	local function fail(text)
		local wasConnected = term.state == "connected"
		dropSocket()
		term.root = nil
		if dl.busy then
			dropMarker()
			dlFail("The terminal connection was lost.")
		end
		term.state = "disconnected"
		term.pending = 0
		term.awaiting = false
		if wasConnected then
			push("warn", text)
		end
		showMessage(text, "err")
		applyView()
	end

	local function handle(rawMessage)
		local ok, msg = pcall(function()
			return httpService:JSONDecode(rawMessage)
		end)
		if not ok or type(msg) ~= "table" then
			return
		end
		local kind = msg.type
		if kind == "ready" then
			term.root = nil
			term.state = "connected"
			term.pending = 0
			term.awaiting = false
			term.cwd = tostring(msg.cwd or "")
			showMessage("", "info")
			push("ok", "Connected to " .. tostring(msg.shell or "shell") .. ". Type a command below. Use the Up and Down arrows for history.")
			if msg.auto then
				push("warn", "Auto-approve is ON in your PowerShell window: commands run without asking.")
			end
			updatePrompt()
			applyView()
		elseif kind == "out" then
			if type(msg.items) == "table" then
				for _, item in ipairs(msg.items) do
					local kind = item.s == "err" and "err" or "out"
					if item.r == 1 then
						progressLine(item.t, kind, true)
					elseif item.r == 2 then
						progressLine(item.t, kind, false)
					elseif item.r == 3 then
						endLive()
					else
						push(kind, item.t)
					end
				end
			end
		elseif kind == "done" then
			term.pending = math.max(0, term.pending - 1)
			term.awaiting = false
			if type(msg.cwd) == "string" and msg.cwd ~= "" then
				term.cwd = msg.cwd
				updatePrompt()
			end
			if msg.error then
				push("err", msg.error)
			elseif msg.interrupted then
				push("warn", "Stopped.")
			end
			applyView()
		elseif kind == "pending" then
			term.awaiting = true
			push("info", "Waiting for your approval in the PowerShell window (y / a / n)...")
			applyView()
		elseif kind == "denied" then
			term.pending = math.max(0, term.pending - 1)
			term.awaiting = false
			push("warn", "Denied on your PC.")
			applyView()
		elseif kind == "info" then
			push(msg.level == "error" and "err" or (msg.level == "warn" and "warn" or "info"), msg.message)
		elseif kind == "located" then
			if type(msg.root) == "string" and msg.root ~= "" then
				term.root = msg.root
				setSetting("terminalRoot", msg.root)
				dropMarker()
				if dl.busy then
					sendDownload()
				end
			end
		elseif kind == "locfail" then
			dropMarker()
			if dl.busy then
				dlFail(tostring(msg.message or "Could not find the workspace folder."))
			end
		elseif kind == "dlstatus" then
			if not dl.busy then
				return
			end
			if msg.stage == "waiting" then
				dlStatus("Waiting for your approval in the PowerShell window (y / a / n)...", C.yellow)
			elseif msg.stage == "starting" then
				dlStatus("Starting yt-dlp...", C.sub)
				showProgress(0)
				progressLine("Starting yt-dlp...", "info", true)
			elseif msg.stage == "retry" then
				local text = tostring(msg.text or "Trying another method...")
				dlStatus(text, C.yellow)
				endLive()
				push("warn", text)
				showProgress(0)
			elseif msg.stage == "downloading" then
				local pct = math.clamp(math.floor(tonumber(msg.percent) or 0), 0, 100)
				local extra = {}
				if msg.size then
					extra[#extra + 1] = tostring(msg.size)
				end
				if msg.speed then
					extra[#extra + 1] = tostring(msg.speed)
				end
				if msg.eta then
					extra[#extra + 1] = "ETA " .. tostring(msg.eta)
				end
				local tail = #extra > 0 and ("  " .. table.concat(extra, "  ")) or ""
				dlStatus(string.format("Downloading... %d%%", pct) .. (#extra > 0 and (" (" .. table.concat(extra, ", ") .. ")") or ""), C.sub)
				showProgress(pct / 100)
				progressLine("Downloading " .. barText(pct / 100) .. string.format(" %d%%", pct) .. tail, "info", true)
			elseif msg.stage == "converting" then
				dlStatus("Converting to mp3...", C.sub)
				showProgress(1)
				progressLine("Converting to mp3...", "info", true)
			elseif msg.stage == "tagging" then
				dlStatus("Adding tags and cover art...", C.sub)
				showProgress(1)
				progressLine("Adding tags and cover art...", "info", true)
			end
		elseif kind == "dldone" then
			local api = dl.api
			dl.busy = false
			dl.api = nil
			local file = tostring(msg.file or "song.mp3")
			showProgress(nil)
			progressLine("Downloaded " .. file, "ok", false)
			if api then
				pcall(api.busy, false)
				pcall(api.close)
			end
			if rescanMusic then
				rescanMusic()
			end
			notify("Saved " .. file .. " to your music library", "success")
		elseif kind == "dlerror" then
			if dl.busy then
				if msg.code == "notools" then
					askInstall(msg.missing)
				else
					if type(msg.detail) == "table" then
						for _, line in ipairs(msg.detail) do
							push("warn", "yt-dlp: " .. tostring(line))
						end
					end
					dlFail(tostring(msg.message or "The download failed."))
					if msg.code == "outdated" then
						askUpdateRetry()
					end
				end
			end
		elseif kind == "inststatus" then
			if dl.busy and dl.installing then
				dlStatus(tostring(msg.text or "Installing..."), msg.stage == "waiting" and C.yellow or C.sub)
			end
		elseif kind == "instdone" then
			if dl.busy and dl.installing then
				dl.installing = false
				local installed = type(msg.installed) == "table" and #msg.installed or 0
				push("ok", installed > 0 and ("Installed: " .. table.concat(msg.installed, ", ")) or "The tools were already installed.")
				dlStatus("Tools ready. Downloading...", C.sub)
				if term.root then
					sendDownload()
				else
					startLocate()
				end
			end
		elseif kind == "updstatus" then
			if dl.busy and dl.updating then
				dlStatus(tostring(msg.text or "Updating..."), msg.stage == "waiting" and C.yellow or C.sub)
			end
		elseif kind == "updone" then
			if dl.busy and dl.updating then
				local api = dl.api
				dl.busy = false
				dl.updating = false
				dl.api = nil
				local after = tostring(msg.after or "unknown")
				local text = msg.changed and ("Updated yt-dlp from " .. tostring(msg.before) .. " to " .. after) or ("yt-dlp is already up to date (" .. after .. ")")
				push("ok", text)
				if dl.retryAfterUpdate then
					dl.retryAfterUpdate = false
					dl.busy = true
					dl.api = api
					if api then
						pcall(api.status, text .. ". Retrying the download...", C.sub)
					end
					push("info", "Retrying: " .. dl.query)
					if term.root then
						sendDownload()
					else
						startLocate()
					end
					return
				end
				if api then
					pcall(api.busy, false)
					pcall(api.status, text, C.green)
				end
				notify(text, "success")
			end
		elseif kind == "upderror" then
			if dl.busy and dl.updating then
				if msg.code == "notools" then
					askInstall({ "yt-dlp" })
				else
					dlFail(tostring(msg.message or "The update failed."), "Update failed: ")
				end
			end
		elseif kind == "insterror" then
			if dl.busy and dl.installing then
				dlFail(tostring(msg.message or "The install failed."))
			end
		elseif kind == "authfail" then
			fail(tostring(msg.message or "Wrong token."))
		elseif kind == "error" then
			fail(tostring(msg.message or "The server refused the connection."))
		end
	end

	local function connect()
		if term.state ~= "disconnected" then
			return
		end
		local connectFn = WebSocket and WebSocket.connect
		if not connectFn then
			showMessage("Your executor does not support WebSocket.connect.", "err")
			return
		end
		local port = tonumber(UI.termPort.Text)
		if not port or port < 1 or port > 65535 or port % 1 ~= 0 then
			showMessage("Enter a valid port between 1 and 65535.", "err")
			return
		end
		local token = UI.termToken.Text:match("^%s*(.-)%s*$")
		if token == "" then
			showMessage("Enter the token printed in the PowerShell window.", "err")
			return
		end
		setSetting("terminalPort", tostring(port))
		term.session += 1
		local session = term.session
		term.state = "connecting"
		showMessage("Connecting to 127.0.0.1:" .. port .. "...", "warn")
		applyView()
		task.spawn(function()
			local ok, sock = pcall(connectFn, "ws://127.0.0.1:" .. port)
			local firstError = (not ok) and tostring(sock) or nil
			if (not ok or not sock) and term.session == session then
				ok, sock = pcall(connectFn, "ws://localhost:" .. port)
			end
			if term.session ~= session then
				if ok and sock then
					pcall(function()
						sock:Close()
					end)
				end
				return
			end
			if not ok or not sock then
				local reason = firstError or (not ok and tostring(sock)) or "no socket returned"
				fail("Could not reach 127.0.0.1:" .. port .. " (" .. reason:sub(1, 160) .. "). Make sure node index.js is running in PowerShell and the port matches. Rejected connections are printed in the PowerShell window.")
				return
			end
			term.sock = sock
			pcall(function()
				sock.OnMessage:Connect(function(message)
					if term.session == session then
						handle(message)
					end
				end)
			end)
			pcall(function()
				sock.OnClose:Connect(function()
					if term.session == session and term.state ~= "disconnected" then
						fail("Connection closed.")
					end
				end)
			end)
			if not sendMessage({ type = "auth", token = token }) then
				fail("Could not send data to the server.")
				return
			end
			task.delay(8, function()
				if term.session == session and term.state == "connecting" then
					fail("The server did not answer. Check the port and the token.")
				end
			end)
		end)
	end

	local function disconnect()
		if term.state == "disconnected" then
			return
		end
		local wasConnected = term.state == "connected"
		dropSocket()
		term.root = nil
		if dl.busy then
			dropMarker()
			dlFail("The terminal was disconnected.")
		end
		term.state = "disconnected"
		term.pending = 0
		term.awaiting = false
		if wasConnected then
			push("info", "Disconnected.")
		end
		showMessage("", "info")
		applyView()
	end

	local function submit(text)
		text = tostring(text or ""):match("^%s*(.-)%s*$")
		if text == "" then
			return
		end
		local history = term.history
		if history[#history] ~= text then
			history[#history + 1] = text
			while #history > math.max(10, num(settings.terminalHistory, 100)) do
				table.remove(history, 1)
			end
		end
		term.histPos = #history + 1
		local lowered = text:lower()
		if lowered == "clear" or lowered == "cls" then
			clearOutput()
			return
		end
		if term.state ~= "connected" then
			notify("The terminal is not connected", "warn")
			return
		end
		term.nextId += 1
		view.stick = true
		if settings.terminalEcho then
			push("cmd", "PS " .. term.cwd .. "> " .. text)
		else
			flush()
		end
		if sendMessage({ type = "run", id = term.nextId, command = text }) then
			term.pending += 1
			applyView()
		else
			push("err", "Could not send the command.")
		end
	end

	local function takeInput()
		local text = UI.termInput.Text
		UI.termInput.Text = ""
		submit(text)
	end

	UI.termInput.FocusLost:Connect(function(enter)
		if enter then
			takeInput()
			task.defer(function()
				if term.state == "connected" and UI.terminalPage.Visible then
					UI.termInput:CaptureFocus()
				end
			end)
		end
	end)
	UI.termInput.InputBegan:Connect(function(input)
		local history = term.history
		if input.KeyCode == Enum.KeyCode.Up then
			if #history > 0 then
				term.histPos = math.max(1, term.histPos - 1)
				UI.termInput.Text = history[term.histPos]
				UI.termInput.CursorPosition = #UI.termInput.Text + 1
			end
		elseif input.KeyCode == Enum.KeyCode.Down then
			if term.histPos < #history then
				term.histPos += 1
				UI.termInput.Text = history[term.histPos]
			else
				term.histPos = #history + 1
				UI.termInput.Text = ""
			end
			UI.termInput.CursorPosition = #UI.termInput.Text + 1
		end
	end)
	UI.termRunBtn.MouseButton1Click:Connect(takeInput)
	UI.termConnectBtn.MouseButton1Click:Connect(connect)
	UI.termToken.FocusLost:Connect(function(enter)
		if enter then
			connect()
		end
	end)
	UI.termDisconnectBtn.MouseButton1Click:Connect(disconnect)
	UI.termStopBtn.MouseButton1Click:Connect(function()
		if term.state == "connected" then
			sendMessage({ type = "interrupt" })
		end
	end)
	UI.termClearBtn.MouseButton1Click:Connect(clearOutput)
	UI.termJump.MouseButton1Click:Connect(function()
		scrollToBottom()
		render()
		updateJump()
	end)
	UI.termCopyBtn.MouseButton1Click:Connect(function()
		if setclipboard then
			pcall(setclipboard, outputText())
			notify("Terminal output copied", "success")
		else
			notify("setclipboard is not supported by your executor", "warn")
		end
	end)

	local function copyText(text, label)
		if setclipboard then
			pcall(setclipboard, text)
			notify(label .. " copied", "success")
		else
			notify("setclipboard is not supported by your executor", "warn")
		end
	end
	UI.termCopySrcBtn.MouseButton1Click:Connect(function()
		copyText(TERMINAL_JS, "index.js source")
	end)
	UI.termCopyCmdBtn.MouseButton1Click:Connect(function()
		copyText("node index.js", "Command")
	end)
	UI.termCopyLinkBtn.MouseButton1Click:Connect(function()
		copyText(TERMINAL_JS_URL, "Download link")
	end)
	UI.termSaveBtn.MouseButton1Click:Connect(function()
		if not hasFS then
			notify("Your executor has no file system support", "warn")
			return
		end
		task.spawn(function()
			local source = TERMINAL_JS
			if TERMINAL_JS_URL ~= "" then
				local ok, data = pcall(function()
					return game:HttpGet(TERMINAL_JS_URL)
				end)
				if ok and type(data) == "string" and #data > 200 then
					source = data
				end
			end
			fsEnsure(TERM_DIR)
			if fsWrite(TERM_DIR .. "/index.js", source) then
				showMessage("Saved " .. TERM_DIR .. "/index.js in your executor's workspace folder.", "ok")
				notify("Saved " .. TERM_DIR .. "/index.js", "success")
			else
				showMessage("Could not save index.js. Use Copy Source and paste it into a new file named index.js.", "err")
				notify("Could not save index.js", "error")
			end
		end)
	end)

	UI.musicYtBtn.MouseButton1Click:Connect(function()
		if not hasFS then
			notify("Your executor has no file system support", "warn")
			return
		end
		if term.state ~= "connected" and not dl.busy then
			notify("Connect the Terminal tab first. It runs yt-dlp on your PC.", "warn")
			return
		end
		ov.modal({
			title = "Download song with yt-dlp",
			desc = "Paste a link or type a song name. Press Update if downloads stop working. The mp3 is saved to your music library.",
			fields = {
				{ key = "query", placeholder = "Link or song name..." },
				{ key = "name", placeholder = "Save as (optional)" },
			},
			okText = "Download",
			okIcon = "arrow-down-to-line",
			extraText = "Update",
			extraIcon = "arrow-rotate-right",
			onExtra = function(api)
				requestUpdate(api)
			end,
			onSubmit = function(values, api)
				requestSong(values.query, values.name, api)
				return false
			end,
		})
	end)

	UI.termScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		render()
		updateJump()
	end)
	UI.termScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		view.resizeToken = view.resizeToken + 1
		local mine = view.resizeToken
		task.delay(0.15, function()
			if running and mine == view.resizeToken then
				relayout()
			end
		end)
	end)

	UI.termApi = {
		clear = clearOutput,
		update = function()
			if term.state ~= "connected" then
				notify("Connect the Terminal tab first. It runs the update on your PC.", "warn")
				return
			end
			ov.modal({
				title = "Update yt-dlp",
				desc = "Updates yt-dlp with winget, or with yt-dlp -U if winget cannot. You approve it in the PowerShell window.",
				okText = "Update",
				okIcon = "arrow-rotate-right",
				onSubmit = function(_, api)
					requestUpdate(api)
					return false
				end,
			})
		end,
	}

	UI.stream.hooks[#UI.stream.hooks + 1] = function()
		relayout(true)
	end
	bind("terminalFontSize", applyFontSetting)
	bind("terminalMaxLines", function()
		flush()
	end, true)
	bind("terminalAutoscroll", function(on)
		if on then
			view.stick = false
		end
	end, true)

	onCleanup(function()
		dropSocket()
	end)

	applyView()
	updatePrompt()
end


UI.settingsPage = new("ScrollingFrame", {
	Name = "SettingsPage",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ScrollBarThickness = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	Visible = false,
}, UI.pageContainer)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0) }, UI.settingsPage)
padding(UI.settingsPage, 16, 24, 24, 24)

UI.rows = { page = UI.settingsPage, order = 0, group = "General Connection" }
local function nextOrder()
	UI.rows.order += 1
	return UI.rows.order
end

local function createSection(name)
	UI.rows.group = name
	local header = sectionHeader(name, UI.rows.page, nextOrder())
	header:SetAttribute("SettingsGroup", name)
	header.Size = UDim2.new(1, 0, 0, 52)
	padding(header, 22, 0, 0, 0)
end

UI.setStyle = { off = Color3.new(0.22, 0.22, 0.26), line = Color3.new(1, 1, 1) }

local function card(height)
	local f = new("Frame", { Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = nextOrder() }, UI.rows.page)
	f:SetAttribute("SettingsGroup", UI.rows.group or "General Connection")
	new("Frame", { Name = "Divider", Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = UI.setStyle.line, BackgroundTransparency = 0.92, BorderSizePixel = 0 }, f)
	return f
end

local function rowTitle(row, titleText, desc, rightPad, icon)
	row:SetAttribute("SearchTitle", titleText)
	if desc then
		row:SetAttribute("SearchDesc", desc)
	end
	local ic
	if type(icon) == "string" and icon:sub(1, 6) == "image:" then
		ic = new("ImageLabel", {
			Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1,
			Image = "rbxassetid://" .. icon:sub(7), ImageColor3 = C.sub,
			ScaleType = Enum.ScaleType.Fit,
		}, row)
	else
		ic = newIcon(row, icon or { "diamond-simplified" }, false, 22, C.sub)
	end
	ic.Position = UDim2.new(0, 0, 0.5, -13)
	local title = new("TextLabel", {
		Size = UDim2.new(1, -(rightPad + 44), 0, desc and 22 or row.Size.Y.Offset - 1),
		Position = UDim2.new(0, 44, 0, desc and 15 or 0),
		BackgroundTransparency = 1,
		Text = titleText,
		TextColor3 = C.text,
		TextSize = 16,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	if desc then
		new("TextLabel", {
			Size = UDim2.new(1, -(rightPad + 44), 0, 18),
			Position = UDim2.new(0, 44, 0, 39),
			BackgroundTransparency = 1,
			Text = desc,
			TextColor3 = C.sub,
			TextSize = 12,
			FontFace = sans(Enum.FontWeight.Regular),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
	end
	return title, ic
end

function UI.outlineButton(parent, w, h, text, leftAligned)
	local btn = new("TextButton", {
		Size = UDim2.new(0, w, 0, h),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = text or "",
		TextColor3 = C.text,
		TextSize = 15,
		FontFace = sans(),
		TextXAlignment = leftAligned and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, parent)
	corner(btn, 8)
	local stroke = new("UIStroke", { Color = UI.setStyle.line, Transparency = 0.72, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, btn)
	btn.MouseEnter:Connect(function()
		stroke.Transparency = 0.45
	end)
	btn.MouseLeave:Connect(function()
		stroke.Transparency = 0.72
	end)
	return btn, stroke
end

local capturingKey = nil
-- Independent Local Player keybinds and floating mobile controls.
local lpControlKeys = {
	lpFly = { bind = "lpFlyKey", icon = "paper-airplane" },
	lpEspName = { bind = "lpEspNameKey", icon = "user-round" },
	lpEspDistance = { bind = "lpEspDistanceKey", icon = "ruler" },
	lpEspHighlight = { bind = "lpEspHighlightKey", icon = "scan-eye" },
	lpSit = { bind = "lpSitKey", icon = "person" },
	lpEmote = { bind = "lpEmoteKey", icon = "play" },
	lpAimLock = { bind = "lpAimLockKey", icon = "camera" },
}
local lpMobileGui, lpMobileButtons = nil, {}
local lpEmoteToggleAction = nil
local lpEditPositions = false
local function ensureLPMobileGui()
	if lpMobileGui and lpMobileGui.Parent then return end
	lpMobileGui = Instance.new("ScreenGui")
	lpMobileGui.Name = "EchelonOSMobileControls"
	lpMobileGui.ResetOnSpawn = false
	lpMobileGui.IgnoreGuiInset = true
	lpMobileGui.Enabled = true
	lpMobileGui.DisplayOrder = 9999
	lpMobileGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- PlayerGui is the reliable container for touch controls; CoreGui parenting
	-- can silently fail or render underneath the game UI in some executors.
	lpMobileGui.Parent = players.LocalPlayer:WaitForChild("PlayerGui")
end
local function updateLPMobileVisibility()
	-- Floating controls are independent overlays: keep them visible even while
	-- the main Echelon window is open. The main GUI must not suppress touch buttons.
	if lpMobileGui then
		lpMobileGui.Enabled = true
		lpMobileGui.DisplayOrder = 9999
	end
	for _, item in pairs(lpMobileButtons) do
		if item.button then item.button.Visible = true end
	end
end
local function runLPControl(key)
	if key == "lpEmote" then
		if lpEmoteToggleAction then pcall(lpEmoteToggleAction) end
	elseif key == "lpSit" then
		local _, hum = UI.lp.need("move")
		if hum then hum.Sit = not hum.Sit end
	else
		setSetting(key, not settings[key])
	end
end
local function createLPControlButtons(row, settingKey, iconName, actionKey)
	local keySetting = lpControlKeys[settingKey] and lpControlKeys[settingKey].bind or (settingKey .. "Key")
	local keyBtn = UI.outlineButton(row, 42, 30, settings[keySetting] or "Key", false)
	keyBtn.AnchorPoint = Vector2.new(1, 0.5)
	keyBtn.Position = UDim2.new(1, -56, 0.5, 0)
	keyBtn.Size = UDim2.new(0, 54, 0, 30)
	keyBtn.TextSize = 11
	keyBtn.MouseButton1Click:Connect(function()
		keyBtn.Text = "Press key"
		capturingKey = function(kc)
			capturingKey = nil
			if kc then setSetting(keySetting, kc.Name) else keyBtn.Text = settings[keySetting] or "None" end
		end
	end)
	bind(keySetting, function(v) keyBtn.Text = v or "None" end)
	local mobileBtn, mobileStroke = UI.outlineButton(row, 58, 30, "Mobile", false)
	mobileBtn.Name = "AddFloatingControl"
	mobileBtn.Position = UDim2.new(1, -116, 0.5, 0)
	mobileBtn.TextSize = 11
	mobileBtn.TextColor3 = C.text
	-- outlineButton already supplies the GUI's transparent card treatment.
	-- UI.setStyle has no "card" member in this build, so do not assign nil.
	mobileBtn.BackgroundTransparency = 1
	mobileStroke.Color = UI.setStyle.line or Color3.fromRGB(90, 90, 100)
	mobileStroke.Transparency = 0.55
	mobileBtn.MouseButton1Click:Connect(function()
		ensureLPMobileGui()
		if lpMobileButtons[actionKey] then
			lpMobileButtons[actionKey].button:Destroy()
			lpMobileButtons[actionKey] = nil
			mobileBtn.TextColor3 = C.text
			mobileStroke.Color = UI.setStyle.line or Color3.fromRGB(90, 90, 100)
			return
		end
		local b = Instance.new("TextButton")
		b.Name = "Echelon_" .. actionKey
		b.Size = UDim2.fromOffset(tonumber(settings.lpMobileSize) or 54, tonumber(settings.lpMobileSize) or 54)
		b.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
		b.Text = ""
		b.AutoButtonColor = false
		b.Visible = true
		b.Active = true
		b.Selectable = true
		b.ZIndex = 100
		b.Parent = lpMobileGui
		corner(b, 100)
		local outer = Instance.new("UIStroke"); outer.Color = Color3.fromRGB(5, 5, 7); outer.Thickness = 5; outer.Parent = b
		local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(105, 105, 112); st.Thickness = 2.5; st.Parent = b
		local ico
		if type(iconName) == "string" and iconName:sub(1, 6) == "image:" then
			ico = Instance.new("ImageLabel"); ico.BackgroundTransparency = 1; ico.Image = "rbxassetid://" .. iconName:sub(7); ico.ScaleType = Enum.ScaleType.Fit; ico.Parent = b
		else
			ico = newIcon(b, { iconName }, true, 25, Color3.fromRGB(145, 145, 150))
		end
		ico.AnchorPoint = Vector2.new(.5,.5); ico.Position = UDim2.fromScale(.5,.5); ico.Size = UDim2.fromScale(.48,.48)
		ico.ZIndex = 102
		local saved = settings.lpMobilePositions and settings.lpMobilePositions[actionKey]
		b.Position = saved and UDim2.fromOffset(saved.x, saved.y) or UDim2.new(1, -80, 0.5, (#lpMobileButtons * 68) - 100)
		lpMobileButtons[actionKey] = { button = b, stroke = st, action = function() runLPControl(actionKey) end }
		b.Activated:Connect(function() if not lpEditPositions then runLPControl(actionKey) end end)
		b.InputBegan:Connect(function(input)
			if not lpEditPositions or (input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1) then return end
			local start = input.Position; local origin = b.Position
			local moveConn; moveConn = userInputService.InputChanged:Connect(function(changed)
				if changed.UserInputType == Enum.UserInputType.Touch or changed.UserInputType == Enum.UserInputType.MouseMovement then
					local d = changed.Position - start
					b.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
				end
			end)
			local endConn; endConn = userInputService.InputEnded:Connect(function(ended)
				if ended.UserInputType == Enum.UserInputType.Touch or ended.UserInputType == Enum.UserInputType.MouseButton1 then
					if moveConn then moveConn:Disconnect() end; if endConn then endConn:Disconnect() end
					local pos = b.AbsolutePosition
					local all = settings.lpMobilePositions or {}; all[actionKey] = { x = pos.X, y = pos.Y }; setSetting("lpMobilePositions", all)
				end
			end)
		end)
		updateLPMobileVisibility()
		mobileBtn.TextColor3 = Color3.fromRGB(75, 210, 130)
		mobileStroke.Color = Color3.fromRGB(75, 210, 130)
	end)
end
bind("lpMobileSize", function(v)
	for _, item in pairs(lpMobileButtons) do if item.button then item.button.Size = UDim2.fromOffset(v, v) end end
end)
local function setLPMobileEditMode(on)
	lpEditPositions = on
	for _, item in pairs(lpMobileButtons) do
		if item.button and item.stroke then
			item.stroke.Color = on and Color3.fromRGB(50, 220, 110) or accent()
			item.button.BackgroundColor3 = on and Color3.fromRGB(30, 105, 65) or Color3.fromRGB(8, 8, 10)
		end
	end
end

local function createToggle(titleText, key, desc, icon)
	local row = card(desc and 76 or 64)
	local _, ic = rowTitle(row, titleText, desc, 80, icon)
	local toggleBtn = new("ImageButton", {
		Size = UDim2.new(0, 46, 0, 26),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		BackgroundColor3 = UI.setStyle.off,
		AutoButtonColor = false,
	}, row)
	corner(toggleBtn, 13)
	local dot = new("Frame", { Size = UDim2.new(0, 20, 0, 20), Position = UDim2.new(0, 3, 0.5, -10), BackgroundColor3 = C.text, BorderSizePixel = 0 }, toggleBtn)
	corner(dot, 10)
	local check = newIcon(dot, { "check", "circle-check" }, true, 14, accent())
	check.AnchorPoint = Vector2.new(0.5, 0.5)
	check.Position = UDim2.new(0.5, 0, 0.5, 0)
	check.TextTransparency = 1

	local function paint(x, v)
		local p = math.clamp((x - 3) / 20, 0, 1)
		dot.Position = UDim2.new(0, x, 0.5, -10)
		dot.Size = UDim2.new(0, 20 + math.min(6, math.abs(v or 0) * 0.02), 0, 20)
		toggleBtn.BackgroundColor3 = UI.setStyle.off:Lerp(accent(), p)
		check.TextColor3 = accent()
		check.TextTransparency = 1 - p
	end
	local knob = UI.anim.spring(settings[key] and 23 or 3, paint, 30, 0.74, 0.02)
	local function visual(on, animate)
		local goalX = on and 23 or 3
		if ic:IsA("TextLabel") then
			ic.FontFace = iconFont(on)
			ic.TextColor3 = on and C.text or C.sub
		else
			ic.ImageColor3 = on and C.text or C.sub
		end
		if animate and UI.anim.enabled() then
			knob.to(goalX)
		elseif animate then
			knob.cancel(goalX)
			dot.Size = UDim2.new(0, 20, 0, 20)
			check.TextColor3 = accent()
			local info = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			tweenService:Create(toggleBtn, info, { BackgroundColor3 = on and accent() or UI.setStyle.off }):Play()
			tweenService:Create(dot, info, { Position = UDim2.new(0, goalX, 0.5, -10) }):Play()
			tweenService:Create(check, info, { TextTransparency = on and 0 or 1 }):Play()
		else
			knob.snap(goalX)
		end
	end
	local clicking = false
	toggleBtn.MouseButton1Click:Connect(function()
		clicking = true
		setSetting(key, not settings[key])
		clicking = false
		visual(settings[key], true)
	end)
	bind(key, function(v)
		if not clicking then
			visual(v, false)
		end
	end)
	bind("accent", function()
		visual(settings[key], false)
	end, true)
	if lpControlKeys[key] then createLPControlButtons(row, key, lpControlKeys[key].icon, key) end
end

local function createSlider(titleText, key, minV, maxV, step, fmt, icon)
	local row = card(92)
	rowTitle(row, titleText, nil, 270, icon)
	local valueLabel = new("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.new(0, 216, 0, 18),
		Position = UDim2.new(1, -12, 0, 12),
		BackgroundTransparency = 1,
		TextColor3 = C.text,
		TextSize = 14,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Right,
	}, row)
	local trackBar = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 40), Size = UDim2.new(0, 216, 0, 8), BackgroundColor3 = UI.setStyle.off, BorderSizePixel = 0 }, row)
	corner(trackBar, 4)
	local fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = accent(), BorderSizePixel = 0 }, trackBar)
	corner(fill, 4)
	local knob = new("Frame", { Size = UDim2.new(0, 22, 0, 22), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = C.text, BorderSizePixel = 0 }, trackBar)
	corner(knob, 11)
	new("TextLabel", {
		Name = "MinLabel",
		Size = UDim2.new(0, 100, 0, 16),
		Position = UDim2.new(1, -228, 0, 58),
		BackgroundTransparency = 1,
		Text = fmt(minV),
		TextColor3 = C.sub,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Regular),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	new("TextLabel", {
		Name = "MaxLabel",
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.new(0, 100, 0, 16),
		Position = UDim2.new(1, -12, 0, 58),
		BackgroundTransparency = 1,
		Text = fmt(maxV),
		TextColor3 = C.sub,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Regular),
		TextXAlignment = Enum.TextXAlignment.Right,
	}, row)
	local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 28), Size = UDim2.new(0, 240, 0, 32) }, row)

	local glide = UI.anim.spring(0, function(a)
		a = math.clamp(a, 0, 1)
		fill.Size = UDim2.new(a, 0, 1, 0)
		knob.Position = UDim2.new(a, 0, 0.5, 0)
	end, 46, 1, 0.0008)
	local function visual(v)
		local a = math.clamp((v - minV) / (maxV - minV), 0, 1)
		if UI.anim.enabled() then
			glide.to(a)
		else
			glide.snap(a)
		end
		fill.BackgroundColor3 = accent()
		valueLabel.Text = fmt(v)
	end
	local function setFromX(x)
		local a = math.clamp((x - trackBar.AbsolutePosition.X) / math.max(trackBar.AbsoluteSize.X, 1), 0, 1)
		local v = minV + a * (maxV - minV)
		v = math.floor(v / step + 0.5) * step
		v = tonumber(string.format("%.4f", math.clamp(v, minV, maxV)))
		if v ~= settings[key] then
			setSetting(key, v)
		end
	end
	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			env.EchelonOSSliderDrag = setFromX
			env.EchelonOSSliderDragType = input.UserInputType
			setFromX(input.Position.X)
		end
	end)
	bind(key, visual)
	bind("accent", function()
		visual(settings[key])
	end, true)
end

local function createChoice(titleText, key, options, icon)
	local row = card(68)
	rowTitle(row, titleText, nil, 250, icon)
	local menu = #options >= 3
	local btn = UI.outlineButton(row, 230, 44, "", menu)
	if menu then
		padding(btn, 0, 44, 0, 14)
		local chevron = newIcon(btn, { "chevron-large-down", "chevron-small-down" }, false, 18, C.text)
		chevron.AnchorPoint = Vector2.new(0, 0.5)
		chevron.Position = UDim2.new(1, 14, 0.5, 0)
	end
	local function labelFor(v)
		for _, o in ipairs(options) do
			if o.value == v then
				return o.label
			end
		end
		return tostring(v)
	end
	btn.MouseButton1Click:Connect(function()
		if menu then
			ov.dropdown(btn, options, settings[key], function(value)
				setSetting(key, value)
			end, { minWidth = 230 })
			return
		end
		local idx = 1
		for i, o in ipairs(options) do
			if o.value == settings[key] then
				idx = i
				break
			end
		end
		setSetting(key, options[(idx % #options) + 1].value)
	end)
	bind(key, function(v)
		btn.Text = labelFor(v)
	end)
end

local function createKeybind(titleText, key, icon)
	local row = card(68)
	rowTitle(row, titleText, nil, 170, icon)
	local btn = UI.outlineButton(row, 150, 40, "", false)
	btn.MouseButton1Click:Connect(function()
		btn.Text = "Press a key..."
		capturingKey = function(kc)
			capturingKey = nil
			if kc then
				setSetting(key, kc.Name)
			else
				btn.Text = settings[key]
			end
		end
	end)
	bind(key, function(v)
		btn.Text = v
	end)
end

local function createAction(titleText, btnText, callback, desc, icon)
	local row = card(desc and 76 or 64)
	rowTitle(row, titleText, desc, 170, icon)
	local btn = UI.outlineButton(row, 150, 40, btnText, false)
	btn.MouseButton1Click:Connect(callback)
	if titleText == "Sit Or Stand" then
		btn.AnchorPoint = Vector2.new(1, 0.5)
		btn.Position = UDim2.new(1, -176, 0.5, 0)
		createLPControlButtons(row, "lpSit", "person", "lpSit")
	end
end

UI.build = { toggle = createToggle, slider = createSlider, action = createAction, section = createSection, choice = createChoice }

local pctFmt = function(v)
	return string.format("%d%%", math.floor(v * 100 + 0.5))
end

createSection("General Connection")
createToggle("Anti Idle Protocol", "antiIdle", "Simulates input so you are not kicked for idling", { "moon" })
createToggle("Auto Rejoin", "autoRejoin", "Rejoins on its own after a kick or disconnect", { "arrow-spin-clockwise" })
createToggle("Save Power In Background", "lowPower", "Drops to 15 FPS while Roblox is not the active window", { "moon" })
createToggle("Unlock Frame Rate", "unlockFps", "Uses the FPS cap below (needs setfpscap support)", { "speedometer" })
createSlider("FPS Cap", "fpsCap", 30, 360, 10, function(v)
	return v .. " FPS"
end, { "speedometer" })
createChoice("Notification Duration", "notifyDuration", { { label = "3 seconds", value = 3 }, { label = "5 seconds", value = 5 }, { label = "8 seconds", value = 8 }, { label = "12 seconds", value = 12 } }, { "bell-clock" })
createToggle("Confirm Hub Executions", "confirmHub", "Asks for a second click before running a hub script", { "shield-check" })
createToggle("Script Safety Check", "safetyCheck", "Warns before a hub or URL script that touches your login cookie, a webhook or your IP", { "shield-lock" })
createToggle("Check Executor Support", "funcCheck", "Warns when a script needs a function your executor does not have", { "circle-slash" })
createToggle("Friendly Error Hints", "errorHints", "Explains common script errors in plain words", { "bug" })
createToggle("Streamer Mode", "streamerMode", "Hides your name, ID, avatar and server ID in the menu, console and notifications", { "lock-closed" })
createToggle("Hide Other Players", "streamerPlayers", "Streamer Mode also hides other players' names, IDs and avatars", { "person" })
createKeybind("Streamer Mode Key", "streamerKey", { "keyboard" })

createSection("Editor")
createToggle("Syntax Highlighting", "highlight", "Switches off automatically for very large scripts", { "code" })
createChoice("Color Theme", "theme", (function()
	local opts = {}
	for i, t in ipairs(themes) do
		opts[i] = { label = t.name, value = i }
	end
	return opts
end)(), { "paint-brush" })
createSlider("Font Size", "fontSize", 10, 24, 1, function(v)
	return v .. " px"
end, { "text-uppercase-a-lowercase-a" })
createSlider("Editor Height", "editorHeight", 200, 420, 10, function(v)
	return v .. " px"
end, { "dual-arrows-vertical" })
createChoice("Indent Size", "tabSize", { { label = "2 spaces", value = 2 }, { label = "4 spaces", value = 4 }, { label = "8 spaces", value = 8 } }, { "four-bars-horizontal-chevron-right" })
createToggle("Auto Indent", "autoIndent", "Keeps indentation on Enter and dedents end / else / }", { "four-bars-horizontal-chevron-left" })
createToggle("Auto Close Brackets & Quotes", "autoClose", nil, { "square-code" })
createToggle("Line Numbers", "lineNumbers", nil, { "list-numbered" })
createToggle("Highlight Current Line", "highlightLine", "Tints the active line and brightens its line number", { "line-horizontal" })
createToggle("Indent Guides", "indentGuides", "Thin vertical lines that show indentation levels", { "ruler" })
createToggle("Bracket Matching", "bracketMatch", "Highlights the bracket that pairs with the one next to your cursor", { "chain-link" })
createToggle("Error Indicators", "errorIndicators", "Underlines the line that fails to compile and shows the error in the status bar", { "triangle-exclamation" })
createToggle("Blinking Caret", "caretBlink", "Makes the text cursor blink while the editor is focused", { "cursor" })
createToggle("Status Bar", "statusBar", nil, { "frame-single-bar-horizontal" })
createToggle("Auto Save", "autoSave", "Writes changed scripts to " .. FOLDER, { "floppy-disk" })
createChoice("Auto Save Interval", "autoSaveInterval", { { label = "1 second", value = 1 }, { label = "3 seconds", value = 3 }, { label = "10 seconds", value = 10 }, { label = "30 seconds", value = 30 } }, { "clock" })
createToggle("Trim Whitespace On Save", "trimOnSave", "Removes trailing spaces in the saved file", { "eraser" })
createToggle("Confirm Before Deleting Tabs", "confirmDelete", nil, { "trash-can" })
createKeybind("Execute Keybind", "execKey", { "keyboard" })

createSection("Script Hub")
createChoice("Results Per Search", "hubMax", { { label = "20", value = 20 }, { label = "50", value = 50 }, { label = "100", value = 100 } }, { "list-bulleted" })
createToggle("Load Thumbnails", "hubThumbs", "Turn off to save bandwidth", { "image" })
createToggle("Hide Key-System Scripts", "hideKey", nil, { "lock-closed" })
createToggle("Hide Patched Scripts", "hidePatched", nil, { "bug" })
createToggle("Verified Scripts Only", "verifiedOnly", nil, { "verified-check" })
createAction("Thumbnail Cache", "Clear Cache", function()
	if not hasFS then
		notify("Your executor has no file system support", "warn")
		return
	end
	local count = 0
	pcall(function()
		for _, e in ipairs(fsList(THUMBS_DIR)) do
			if not e.isDir and pcall(delfile, e.path) then
				count += 1
			end
		end
	end)
	notify("Removed " .. count .. " cached thumbnail(s)", "success")
end, nil, { "trash-can" })

createSection("Workspace")
createChoice("Sort Files By", "wsSort", { { label = "Name A-Z", value = 1 }, { label = "Type", value = 2 }, { label = "Name Z-A", value = 3 } }, { "two-arrows-down-and-up" })
createToggle("Show File Previews", "wsPreview", "Reads the start of a file when you select it", { "eye" })
createToggle("Confirm Deletes", "wsConfirm", "Asks for a second click before deleting a file or folder", { "shield-check" })

createSection("Players")
createChoice("Refresh Rate", "playerRefresh", { { label = "0.5 seconds", value = 0.5 }, { label = "1 second", value = 1 }, { label = "2 seconds", value = 2 }, { label = "5 seconds", value = 5 } }, { "arrow-spin-clockwise" })
createChoice("Sort Players By", "playerSort", { { label = "Username", value = 1 }, { label = "Display Name", value = 2 }, { label = "Distance", value = 3 } }, { "two-arrows-down-and-up" })
createToggle("Show Display Names", "playerDisplayNames", nil, { "person" })
createToggle("Show Distance", "playerDistance", nil, { "ruler" })
createSlider("Teleport Offset", "tpOffset", 0, 15, 1, function(v)
	return v .. " studs"
end, { "person-teleport" })
createSlider("Follow Distance", "followDistance", 3, 30, 1, function(v)
	return v .. " studs"
end, { "person-walking" })
do
	local opts = {}
	for i, o in ipairs(hlColorOptions) do
		opts[i] = { label = o.label, value = o.value }
	end
	createChoice("Highlight Color", "hlColor", opts, { "paint-brush" })
end
createSlider("Highlight Fill Fade", "hlFill", 0, 1, 0.05, function(v)
	return pctFmt(v)
end, { "paint-bucket" })

createSection("Console")
createToggle("Capture Output", "consoleCapture", "Turn off to stop collecting log messages", { "teletype" })
createToggle("Auto Scroll", "consoleAutoscroll", nil, { "chevron-large-down" })
createChoice("History Size", "consoleMax", { { label = "100 lines", value = 100 }, { label = "300 lines", value = 300 }, { label = "600 lines", value = 600 }, { label = "2,000 lines", value = 2000 }, { label = "10,000 lines", value = 10000 } }, { "rectangle-list" })
createSlider("Font Size", "consoleFontSize", 10, 20, 1, function(v)
	return v .. " px"
end, { "text-uppercase-a-lowercase-a" })

createSection("Interface Preferences")
createSlider("Mobile Button Size", "lpMobileSize", 40, 90, 2, function(v) return v .. " px" end, { "maximize" })
createAction("Edit Mobile Button Positions", "Edit", function()
	setLPMobileEditMode(true)
	notify("Drag the green buttons, then press Save Positions", "info")
end, "Turns floating controls green and lets you drag them", { "move" })
createAction("Save Mobile Button Positions", "Save", function()
	local all = settings.lpMobilePositions or {}
	for key, item in pairs(lpMobileButtons) do
		if item.button then local p = item.button.AbsolutePosition; all[key] = { x = p.X, y = p.Y } end
	end
	setSetting("lpMobilePositions", all)
	setLPMobileEditMode(false)
	notify("Mobile button positions saved", "success")
end, "Saves the current layout and locks the floating buttons", { "save" })
createToggle("Notification Icons", "notifyIcons", "Downloads four small icons from GitHub once, then reads them from disk", { "circle-i" })
createToggle("Hide Executed Notifications", "hideNotifs", "Errors are always shown", { "bell-slash" })
createToggle("Topmost Hub Window", "topmost", "Draws the hub above other UI", { "stacked-squares-arrow-up-right" })
createToggle("Hide Sus Tab Images", "hideSusImages", "Hides the Preview image until you turn this off", { "image-off" })
createToggle("Smooth Animations", "smoothAnim", "Spring motion for dialogs, tabs, sliders, toggles and the hub window", { "stars", "four-point-star", "stacked-squares-arrow-up-right" })
createToggle("Window Open / Close Animation", "uiTransitions", "Adds a smooth scale and fade transition when the hub opens or closes", { "panels-top-left" })
createSlider("UI Scale", "uiScale", 0.5, 1.5, 0.05, function(v)
	return string.format("%d%%", math.floor(v * 100 + 0.5))
end, { "frame-expanded", "arrows-small-directional", "stacked-squares-arrow-up-right" })
createToggle("Modal Handler", "modalHandler", "Keeps your mouse free while the menu is open, even in first person games", { "arrows-small-directional" })
createAction("Reset Scale", "Reset Scale", function()
	setSetting("uiScale", 1)
	UI.applyScale()
	notify("UI scale reset to 100%", "success")
end, "Puts the menu size back to 100%", { "arrow-rotate-right" })
createToggle("Open Hub On Start", "openOnStart", nil, { "circle-play" })
createToggle("Remember Window Position", "rememberPos", nil, { "pin" })
createSlider("Window Transparency", "opacity", 0, 0.6, 0.02, function(v)
	return pctFmt(v)
end, { "eye" })
do
	local opts = {}
	for i, a in ipairs(accents) do
		opts[i] = { label = a.name, value = i }
	end
	createChoice("Accent Color", "accent", opts, { "paint-brush" })
end
createToggle("Esc Menu Background Image", "bgImage", "Needs sunrise-bali-jungle.jpg in your workspace folder", { "image" })
createSlider("Background Image Fade", "bgTransparency", 0.5, 0.95, 0.05, function(v)
	return pctFmt(1 - v)
end, { "image-stacked" })
createToggle("Custom Esc Menu Layout", "moveMenu", "Slides the Roblox menu to the side", { "sidebar" })
createKeybind("Toggle Hub Keybind", "toggleKey", { "keyboard" })
createAction("Window Position", "Reset", function()
	UI.windowFrame.Position = UI.WINDOW_DEFAULT_POS
	setSetting("winX", 0)
	setSetting("winY", 0)
end, nil, { "arrows-small-directional" })

createSection("Data")
createAction("Storage Folder", "Copy Path", function()
	if setclipboard then
		pcall(setclipboard, ROOT)
		notify("Copied " .. ROOT .. ". It holds Thumbs, Scripts and Settings.json", "success")
	else
		notify("setclipboard is not supported by your executor", "warn")
	end
end, "Everything is stored in workspace/" .. ROOT, { "folder" })
createAction("Export Settings", "Copy To Clipboard", function()
	if setclipboard then
		pcall(setclipboard, httpService:JSONEncode(settings))
		notify("Settings copied to clipboard", "success")
	else
		notify("setclipboard is not supported by your executor", "warn")
	end
end, nil, { "arrow-up-from-line" })
createAction("Import Settings", "Paste From Clipboard", function()
	if not getclipboard then
		notify("getclipboard is not supported by your executor", "warn")
		return
	end
	local ok, data = pcall(function()
		return httpService:JSONDecode(getclipboard())
	end)
	if not ok or type(data) ~= "table" then
		notify("Clipboard does not contain valid settings", "error")
		return
	end
	local n = 0
	for k, v in pairs(data) do
		if defaults[k] ~= nil and k ~= "configRev" and type(v) == type(defaults[k]) then
			setSetting(k, v)
			n += 1
		end
	end
	notify("Imported " .. n .. " setting(s)", "success")
end, nil, { "arrow-down-to-line" })
createAction("Reset All Settings", "Reset", function()
	for k, v in pairs(defaults) do
		if k ~= "configRev" then
			setSetting(k, type(v) == "table" and {} or v)
		end
	end
	if rebuildQuick then
		rebuildQuick()
	end
	notify("Settings reset to defaults", "success")
end, nil, { "arrow-spin-counter-clockwise" })
createAction("Unload Menu", "Unload", function()
	if type(env.EchelonOSCleanup) == "function" then
		env.EchelonOSCleanup()
	end
end, "Removes the hub, its button and all connections", { "circle-x" })

UI.version = "2026.12.20"
UI.dev = { name = "fyandevelopers" }

function UI.dev.isDeveloper(lp)
	return lp ~= nil and type(lp.Name) == "string" and lp.Name:lower() == UI.dev.name
end

function UI.dev.report()
	local lines = {}
	local function add(text)
		lines[#lines + 1] = text
	end
	add("Echelon OS debug report")
	add("Build: " .. UI.version)
	add("Menu name: " .. UI.brand.name)
	add("Time: " .. os.date("!%Y-%m-%d %H:%M:%S") .. " UTC")
	local exeName, exeVersion
	if identifyexecutor then
		local ok, a, b = pcall(identifyexecutor)
		if ok then
			exeName, exeVersion = a, b
		end
	end
	add("Executor: " .. tostring(exeName or "unknown") .. (exeVersion and (" " .. tostring(exeVersion)) or ""))
	add(UI.stream.mask("Place: " .. tostring(game.PlaceId) .. "  Game: " .. tostring(game.GameId) .. "  Job: " .. tostring(game.JobId)))
	local lp = players.LocalPlayer
	add(UI.stream.mask("Player: " .. tostring(lp and lp.Name) .. "  UserId: " .. tostring(lp and lp.UserId)))
	local yes, no = {}, {}
	for _, name in ipairs({
		"setclipboard", "getclipboard", "readfile", "writefile", "isfile", "isfolder", "listfiles", "makefolder", "delfile",
		"getcustomasset", "queue_on_teleport", "setfpscap", "request", "http_request", "loadstring", "hookfunction",
		"firesignal", "getconnections", "getgc", "fireclickdetector", "identifyexecutor",
	}) do
		if type(env[name]) == "function" then
			yes[#yes + 1] = name
		else
			no[#no + 1] = name
		end
	end
	add("Executor features: " .. table.concat(yes, ", "))
	add("Missing features: " .. (#no > 0 and table.concat(no, ", ") or "none"))
	add("File system: " .. (hasFS and "yes" or "no") .. "  Storage: " .. tostring(ROOT))
	local run = UI.run.last
	if run then
		add(string.format("Last run: %s, %d chars, queued %.0f ms, compiled in %.0f ms, ran %s", run.label, run.size, run.queued * 1000, run.compile * 1000, run.run and string.format("%.0f ms", run.run * 1000) or "still running"))
	else
		add("Last run: none yet")
	end
	local L = UI.session.labels
	add("Session: players " .. tostring(L.players.Text) .. ", ping " .. tostring(L.ping.Text) .. ", fps " .. tostring(L.fps.Text) .. ", memory " .. tostring(L.memory.Text) .. ", uptime " .. tostring(L.uptime.Text))
	local keys = {}
	for _, key in ipairs({
		"theme", "accent", "uiScale", "smoothAnim", "modalHandler", "toggleKey", "openOnStart", "confirmHub", "hubMax",
		"hideKey", "hidePatched", "verifiedOnly", "antiIdle", "unlockFps", "fpsCap", "terminalPort", "terminalCookies",
	}) do
		keys[#keys + 1] = key .. "=" .. tostring(settings[key])
	end
	add("Settings: " .. table.concat(keys, " "))
	add("Counts: pinned " .. #settings.pinned .. ", recent " .. #UI.history.list .. ", tabs " .. #settings.tabOrder)
	local failed = 0
	for _, e in ipairs(UI.history.list) do
		if e.ok ~= true and failed < 5 then
			failed += 1
			add("Failed run " .. failed .. ": " .. tostring(e.name) .. " - " .. tostring(e.err or "no message"))
		end
	end
	if failed == 0 then
		add("Failed runs: none")
	end
	return table.concat(lines, "\n")
end

function UI.dev.build()
	createSection("Developer")
	createAction("Opening Intro", "Replay", function()
		UI.intro.start(UI.hubOpen())
	end, "Plays the first-run intro animation again", { "circle-play" })
	createAction("Debug Report", "Copy Report", function()
		local ok, text = pcall(UI.dev.report)
		if not ok then
			notify("Could not build the report: " .. tostring(text), "error")
		elseif setclipboard then
			pcall(setclipboard, text)
			notify("Debug report copied", "success")
		else
			notify("setclipboard is not supported by your executor", "warn")
		end
	end, "Copies the build, executor features, settings and recent failed runs", { "clipboard-pencil", "code" })
end

if UI.dev.isDeveloper(players.LocalPlayer) then
	UI.dev.build()
end

-- Settings sub-navigation: each section is grouped without rebuilding its controls.
do
	UI.settingsSubBar = new("Frame", {
		Name = "SettingsSubTabs",
		Position = UDim2.new(0, 20, 0, 4),
		Size = UDim2.new(1, -40, 0, 34),
		BackgroundTransparency = 1,
		Visible = false,
	}, UI.pageContainer)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 7),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, UI.settingsSubBar)
	UI.settingsPage.Position = UDim2.new(0, 0, 0, 44)
	UI.settingsPage.Size = UDim2.new(1, 0, 1, -44)
	local groupMap = {
		["General Connection"] = "General",
		["Script Hub"] = "General",
		["Editor"] = "Editor",
		["Workspace"] = "Tools",
		["Players"] = "Tools",
		["Console"] = "Tools",
		["Interface Preferences"] = "Interface",
		["Data"] = "System",
		["Developer"] = "System",
	}
	local groups = { "General", "Editor", "Tools", "Interface", "System" }
	local function showGroup(group)
		for _, child in ipairs(UI.settingsPage:GetChildren()) do
			local section = child:GetAttribute("SettingsGroup")
			if section then
				child.Visible = (groupMap[section] or "General") == group
			end
		end
		UI.settingsPage.CanvasPosition = Vector2.new(0, 0)
		UI.settingsSubBar:SetAttribute("ActiveGroup", group)
		for _, btn in ipairs(UI.settingsSubBar:GetChildren()) do
			if btn:IsA("TextButton") then
				local active = btn.Name == group
				btn.BackgroundColor3 = active and accent() or C.card
				btn.BackgroundTransparency = active and 0 or 0.35
				btn.TextColor3 = C.text
			end
		end
	end
	for index, group in ipairs(groups) do
		local btn = new("TextButton", {
			Name = group,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 0, 30),
			BackgroundColor3 = group == "General" and accent() or C.card,
			BackgroundTransparency = group == "General" and 0 or 0.35,
			AutoButtonColor = false,
			Text = "  " .. group .. "  ",
			TextColor3 = C.text,
			TextSize = 12,
			FontFace = sans(),
			LayoutOrder = index,
		}, UI.settingsSubBar)
		corner(btn, 7)
		btn.MouseButton1Click:Connect(function() showGroup(group) end)
	end
	showGroup("General")
	bind("accent", function()
		local active = UI.settingsSubBar:GetAttribute("ActiveGroup") or "General"
		showGroup(active)
	end)
end

UI.extra = {}
UI.extra.green = Color3.fromRGB(90, 210, 130)
UI.extra.red = Color3.fromRGB(240, 95, 95)

function UI.extra.section(key, title, order)
	local header = sectionHeader(title, UI.executorPage, order)
	header.Name = "Header_" .. key
	local label
	for _, child in ipairs(header:GetChildren()) do
		if child:IsA("TextLabel") then
			label = child
			break
		end
	end
	local content = new("Frame", {
		Name = "Section_" .. key,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		LayoutOrder = order + 1,
	}, UI.executorPage)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }, content)
	local toggle = new("TextButton", {
		Name = "Collapse",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 2,
	}, header)
	local function apply()
		local closed = settings.collapsed[key] == true
		content.Visible = not closed
		if label then
			label.Text = title .. " <font color='rgb(213, 215, 221)'><font family='" .. ICON_PATH .. "'>" .. (closed and "chevron-small-right" or "chevron-small-down") .. "</font></font>"
		end
	end
	toggle.MouseButton1Click:Connect(function()
		settings.collapsed[key] = (settings.collapsed[key] ~= true) or nil
		setSetting("collapsed", settings.collapsed)
		apply()
	end)
	apply()
	return content, header
end

function UI.extra.statRow(parent, defs, order)
	local row = new("Frame", { Name = "StatRow", Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1, LayoutOrder = order }, parent)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, row)
	local count = #defs
	local values = {}
	for i, def in ipairs(defs) do
		local cell = new("Frame", {
			Name = "Stat_" .. def[1],
			Size = UDim2.new(1 / count, -8 * (count - 1) / count, 1, 0),
			BackgroundColor3 = C.card,
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			LayoutOrder = i,
		}, row)
		corner(cell, 8)
		values[def[1]] = new("TextLabel", {
			Name = "Value",
			Size = UDim2.new(1, 0, 0, 30),
			Position = UDim2.new(0, 0, 0, 8),
			BackgroundTransparency = 1,
			Text = def[3],
			TextColor3 = C.text,
			TextSize = 20,
			FontFace = sans(),
		}, cell)
		new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 16),
			Position = UDim2.new(0, 0, 0, 38),
			BackgroundTransparency = 1,
			Text = def[2],
			TextColor3 = C.sub,
			TextSize = 12,
			FontFace = sans(Enum.FontWeight.Regular),
		}, cell)
	end
	return values
end

function UI.extra.copy(value, what)
	if setclipboard then
		pcall(setclipboard, tostring(value))
		notify(what .. " copied", "success")
	else
		notify("setclipboard is not supported by your executor", "warn")
	end
end

function UI.extra.armed(btn, base, run)
	local token = 0
	btn.MouseButton1Click:Connect(function()
		token += 1
		local mine = token
		if btn.Text ~= "Confirm?" then
			btn.Text = "Confirm?"
			task.delay(2.5, function()
				if token == mine and btn.Parent then
					btn.Text = base
				end
			end)
			return
		end
		btn.Text = base
		run()
	end)
end

function UI.pinScript(name, source)
	for _, p in ipairs(settings.pinned) do
		if type(p) == "table" and p.name == name and p.source == source then
			notify("'" .. name .. "' is already pinned", "info")
			return false
		end
	end
	table.insert(settings.pinned, { name = name, source = source })
	setSetting("pinned", settings.pinned)
	rebuildQuick()
	notify("Pinned '" .. name .. "' to Quick Scripts", "success")
	return true
end

UI.session = { frames = 0, last = os.clock() }
do
	local content = UI.extra.section("session", "Session", 10)
	UI.session.labels = UI.extra.statRow(content, {
		{ "players", "Players", "-" },
		{ "ping", "Ping", "-" },
		{ "fps", "FPS", "-" },
		{ "memory", "Memory", "-" },
		{ "uptime", "Uptime", "-" },
	}, 1)
	UI.session.info = new("TextLabel", {
		Name = "Info",
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = C.sub,
		TextSize = 13,
		FontFace = sans(Enum.FontWeight.Regular),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = 2,
	}, content)
end

function UI.session.clock(seconds)
	seconds = math.floor(seconds)
	if seconds >= 3600 then
		return string.format("%dh %02dm", math.floor(seconds / 3600), math.floor((seconds % 3600) / 60))
	elseif seconds >= 60 then
		return string.format("%dm %02ds", math.floor(seconds / 60), seconds % 60)
	end
	return seconds .. "s"
end

function UI.session.update()
	local S = UI.session
	local L = S.labels
	local now = os.clock()
	local dt = now - S.last
	if dt > 0.2 then
		L.fps.Text = tostring(math.floor(S.frames / dt + 0.5))
		S.frames, S.last = 0, now
	end
	local okPlayers, count = pcall(function()
		return #players:GetPlayers()
	end)
	local okMax, max = pcall(function()
		return players.MaxPlayers
	end)
	L.players.Text = okPlayers and (okMax and type(max) == "number" and (count .. "/" .. max) or tostring(count)) or "-"
	local okPing, ping = pcall(function()
		return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	L.ping.Text = okPing and type(ping) == "number" and (math.floor(ping + 0.5) .. " ms") or "-"
	local okMem, mem = pcall(function()
		return game:GetService("Stats"):GetTotalMemoryUsageMb()
	end)
	L.memory.Text = okMem and type(mem) == "number" and (math.floor(mem + 0.5) .. " MB") or "-"
	local okUp, up = pcall(function()
		return workspace.DistributedGameTime
	end)
	L.uptime.Text = okUp and type(up) == "number" and S.clock(up) or "-"
end

function UI.session.describe()
	local S = UI.session
	local place = tostring(game.PlaceId)
	local job = tostring(game.JobId)
	S.base = UI.stream.mask("Place " .. place .. "  -  Job " .. (job:sub(1, 8) ~= "" and job:sub(1, 8) or "-"))
	S.info.Text = S.base
	task.spawn(function()
		local ok, product = pcall(function()
			return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
		end)
		if ok and type(product) == "table" and type(product.Name) == "string" and S.info.Parent then
			S.info.Text = product.Name .. "  -  " .. S.base
		end
	end)
end

track(runService.Heartbeat:Connect(function()
	UI.session.frames += 1
end))
UI.session.describe()
UI.session.update()
task.spawn(function()
	while running do
		task.wait(1)
		if running and UI.executorPage.Visible and UI.content.Visible then
			pcall(UI.session.update)
		end
	end
end)

UI.history = { list = {}, rows = {}, max = 15, shown = 5 }
for _, e in ipairs(settings.history) do
	if type(e) == "table" and type(e.source) == "string" then
		UI.history.list[#UI.history.list + 1] = { name = tostring(e.name or "Script"), source = e.source, ok = e.ok ~= false, at = tonumber(e.at) or 0 }
	end
end

function UI.history.ago(at)
	local diff = os.time() - (tonumber(at) or 0)
	if at == nil or at <= 0 then
		return "earlier"
	elseif diff < 45 then
		return "just now"
	elseif diff < 3600 then
		return math.max(1, math.floor(diff / 60 + 0.5)) .. "m ago"
	elseif diff < 86400 then
		return math.floor(diff / 3600 + 0.5) .. "h ago"
	end
	return math.floor(diff / 86400 + 0.5) .. "d ago"
end

do
	local content, header = UI.extra.section("recent", "Recent", 12)
	UI.history.content = content
	UI.history.clear = iconBtn("Clear", { "trash-can" }, 90, header, 24, false, 13)
	UI.history.clear.AnchorPoint = Vector2.new(1, 0)
	UI.history.clear.Position = UDim2.new(1, 0, 0, 0)
	UI.history.clear.ZIndex = 5
	for _, d in ipairs(UI.history.clear:GetDescendants()) do
		if d:IsA("GuiObject") then
			d.ZIndex = 6
		end
	end
	UI.history.empty = new("TextLabel", {
		Name = "Empty",
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		Text = "Nothing executed yet. Scripts you run show up here.",
		TextColor3 = C.sub,
		TextSize = 14,
		FontFace = sans(Enum.FontWeight.Regular),
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 1,
	}, content)
	UI.history.more = UI.outlineButton(content, 150, 34, "", false)
	UI.history.more.AnchorPoint = Vector2.new(0, 0)
	UI.history.more.Position = UDim2.new(0, 0, 0, 0)
	UI.history.more.LayoutOrder = 100
	UI.history.more.TextSize = 14
end

function UI.history.row(index, entry)
	local H = UI.history
	local row = new("Frame", {
		Name = "HistoryRow",
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		LayoutOrder = index + 1,
	}, H.content)
	corner(row, 8)
	local statusColor = entry.ok and UI.extra.green or UI.extra.red
	local icon = newIcon(row, entry.ok and { "circle-check" } or { "x" }, entry.ok, 18, statusColor)
	icon.Position = UDim2.new(0, 14, 0.5, -10)
	new("TextLabel", {
		Name = "Name",
		Size = UDim2.new(1, -220, 0, 20),
		Position = UDim2.new(0, 46, 0, 7),
		BackgroundTransparency = 1,
		Text = entry.name,
		TextColor3 = C.text,
		TextSize = 14,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	local detail = UI.history.ago(entry.at) .. "  -  " .. #entry.source .. " chars"
	if not entry.ok and entry.err then
		detail = tostring(entry.err):gsub("%s+", " ")
	end
	new("TextLabel", {
		Name = "Detail",
		Size = UDim2.new(1, -220, 0, 16),
		Position = UDim2.new(0, 46, 0, 28),
		BackgroundTransparency = 1,
		Text = detail,
		TextColor3 = (not entry.ok and entry.err) and UI.extra.red or C.sub,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Regular),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	local holder = new("Frame", { Name = "Buttons", Size = UDim2.new(0, 160, 1, 0), Position = UDim2.new(1, -168, 0, 0), BackgroundTransparency = 1 }, row)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, holder)
	local run = iconBtn("Run", { "play-small" }, 64, holder, 30, true)
	run.Name = "Run"
	run.LayoutOrder = 1
	accentize(run)
	local edit = iconBtn("", { "pencil" }, 32, holder, 30, false)
	edit.Name = "Edit"
	edit.LayoutOrder = 2
	local pin = iconBtn("", { "pin" }, 32, holder, 30, false)
	pin.Name = "Pin"
	pin.LayoutOrder = 3
	run.MouseButton1Click:Connect(function()
		runSource(entry.source, entry.name)
	end)
	edit.MouseButton1Click:Connect(function()
		addTab(entry.name, entry.source)
	end)
	pin.MouseButton1Click:Connect(function()
		UI.pinScript(entry.name, entry.source)
	end)
	return row
end

function UI.history.render()
	local H = UI.history
	for _, r in ipairs(H.rows) do
		pcall(function()
			r:Destroy()
		end)
	end
	H.rows = {}
	H.empty.Visible = #H.list == 0
	H.clear.Visible = #H.list > 0
	for i = 1, math.min(#H.list, H.shown) do
		H.rows[#H.rows + 1] = H.row(i, H.list[i])
	end
	H.more.Visible = #H.list > 5
	H.more.Text = H.shown > 5 and "Show less" or ("Show all " .. #H.list)
end

function UI.history.persist()
	local keep = {}
	for _, e in ipairs(UI.history.list) do
		if #keep >= 8 then
			break
		end
		if #e.source <= 20000 then
			keep[#keep + 1] = { name = e.name, source = e.source, ok = e.ok, at = e.at }
		end
	end
	setSetting("history", keep)
end

function UI.history.add(name, source, ok, err)
	local H = UI.history
	if type(source) ~= "string" or source:match("^%s*$") then
		return
	end
	for i = #H.list, 1, -1 do
		if H.list[i].source == source then
			table.remove(H.list, i)
		end
	end
	if UI.home then
		UI.home.recordRun(ok == true)
	end
	local entry = { name = tostring(name or "Script"), source = source, ok = ok == true, err = (ok ~= true and err ~= nil) and tostring(err):sub(1, 160) or nil, at = os.time() }
	table.insert(H.list, 1, entry)
	while #H.list > H.max do
		table.remove(H.list)
	end
	H.persist()
	H.render()
	return entry
end

function UI.history.fail(entry, err)
	if entry.ok and UI.home then
		UI.home.recordFail()
	end
	entry.ok = false
	entry.err = tostring(err):sub(1, 160)
	UI.history.persist()
	UI.history.render()
end

UI.history.clear.MouseButton1Click:Connect(function()
	UI.history.list = {}
	UI.history.shown = 5
	UI.history.persist()
	UI.history.render()
end)
UI.history.more.MouseButton1Click:Connect(function()
	UI.history.shown = UI.history.shown > 5 and 5 or UI.history.max
	UI.history.render()
end)
UI.history.render()

UI.snippets = {
	{
		"Infinite Jump",
		"Jump again while in the air. Run it twice to turn it off.",
		table.concat({
			"local env = getgenv()",
			"if env.EchelonOSInfiniteJump then",
			"\tenv.EchelonOSInfiniteJump:Disconnect()",
			"\tenv.EchelonOSInfiniteJump = nil",
			"\treturn",
			"end",
			"env.EchelonOSInfiniteJump = game:GetService(\"UserInputService\").JumpRequest:Connect(function()",
			"\tlocal character = game:GetService(\"Players\").LocalPlayer.Character",
			"\tlocal humanoid = character and character:FindFirstChildOfClass(\"Humanoid\")",
			"\tif humanoid then",
			"\t\thumanoid:ChangeState(Enum.HumanoidStateType.Jumping)",
			"\tend",
			"end)",
		}, "\n"),
	},
	{
		"Noclip",
		"Walk through walls. Run it twice to turn it off.",
		table.concat({
			"local env = getgenv()",
			"if env.EchelonOSNoclip then",
			"\tenv.EchelonOSNoclip:Disconnect()",
			"\tenv.EchelonOSNoclip = nil",
			"\treturn",
			"end",
			"env.EchelonOSNoclip = game:GetService(\"RunService\").Stepped:Connect(function()",
			"\tlocal character = game:GetService(\"Players\").LocalPlayer.Character",
			"\tif not character then",
			"\t\treturn",
			"\tend",
			"\tfor _, part in ipairs(character:GetDescendants()) do",
			"\t\tif part:IsA(\"BasePart\") then",
			"\t\t\tpart.CanCollide = false",
			"\t\tend",
			"\tend",
			"end)",
		}, "\n"),
	},
	{
		"Fullbright",
		"Removes darkness and fog so everything is lit.",
		table.concat({
			"local lighting = game:GetService(\"Lighting\")",
			"lighting.Brightness = 2",
			"lighting.ClockTime = 14",
			"lighting.FogEnd = 100000",
			"lighting.GlobalShadows = false",
			"lighting.Ambient = Color3.fromRGB(178, 178, 178)",
			"lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)",
		}, "\n"),
	},
	{
		"Speed and Jump",
		"Sets walk speed to 50 and jump power to 75.",
		table.concat({
			"local character = game:GetService(\"Players\").LocalPlayer.Character",
			"local humanoid = character and character:FindFirstChildOfClass(\"Humanoid\")",
			"if humanoid then",
			"\thumanoid.WalkSpeed = 50",
			"\thumanoid.UseJumpPower = true",
			"\thumanoid.JumpPower = 75",
			"end",
		}, "\n"),
	},
	{
		"Click Teleport",
		"Hold Left Ctrl and click to teleport. Run it twice to turn it off.",
		table.concat({
			"local env = getgenv()",
			"if env.EchelonOSClickTeleport then",
			"\tenv.EchelonOSClickTeleport:Disconnect()",
			"\tenv.EchelonOSClickTeleport = nil",
			"\treturn",
			"end",
			"local players = game:GetService(\"Players\")",
			"local userInput = game:GetService(\"UserInputService\")",
			"local mouse = players.LocalPlayer:GetMouse()",
			"env.EchelonOSClickTeleport = mouse.Button1Down:Connect(function()",
			"\tif not userInput:IsKeyDown(Enum.KeyCode.LeftControl) then",
			"\t\treturn",
			"\tend",
			"\tlocal character = players.LocalPlayer.Character",
			"\tlocal root = character and character:FindFirstChild(\"HumanoidRootPart\")",
			"\tif root and mouse.Hit then",
			"\t\troot.CFrame = mouse.Hit + Vector3.new(0, 3, 0)",
			"\tend",
			"end)",
		}, "\n"),
	},
	{
		"List Remotes",
		"Prints every RemoteEvent and RemoteFunction to the console.",
		table.concat({
			"local count = 0",
			"for _, object in ipairs(game:GetDescendants()) do",
			"\tif object:IsA(\"RemoteEvent\") or object:IsA(\"RemoteFunction\") then",
			"\t\tcount = count + 1",
			"\t\tprint(object.ClassName, object:GetFullName())",
			"\tend",
			"end",
			"print(\"Found \" .. count .. \" remotes\")",
		}, "\n"),
	},
	{
		"Copy Position",
		"Copies your character CFrame to the clipboard.",
		table.concat({
			"local character = game:GetService(\"Players\").LocalPlayer.Character",
			"local root = character and character:FindFirstChild(\"HumanoidRootPart\")",
			"if root then",
			"\tlocal text = tostring(root.CFrame)",
			"\tprint(text)",
			"\tif setclipboard then",
			"\t\tsetclipboard(\"CFrame.new(\" .. text .. \")\")",
			"\tend",
			"end",
		}, "\n"),
	},
	{
		"Reset Lighting",
		"Restores brightness, time and shadows to common defaults.",
		table.concat({
			"local lighting = game:GetService(\"Lighting\")",
			"lighting.Brightness = 1",
			"lighting.ClockTime = 12",
			"lighting.FogEnd = 100000",
			"lighting.GlobalShadows = true",
			"lighting.Ambient = Color3.fromRGB(70, 70, 70)",
			"lighting.OutdoorAmbient = Color3.fromRGB(127, 127, 127)",
		}, "\n"),
	},
}

do
	local content = UI.extra.section("snippets", "Snippets", 14)
	local grid = new("Frame", { Name = "SnippetGrid", AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1 }, content)
	new("UIGridLayout", {
		CellSize = UDim2.new(1 / 3, -8, 0, 96),
		CellPadding = UDim2.new(0, 12, 0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, grid)
	UI.snippetCards = {}
	for i, def in ipairs(UI.snippets) do
		local card = new("Frame", { Name = "Snippet_" .. i, BackgroundColor3 = C.card, BackgroundTransparency = 0.6, BorderSizePixel = 0, LayoutOrder = i }, grid)
		corner(card, 8)
		new("TextLabel", {
			Size = UDim2.new(1, -24, 0, 20),
			Position = UDim2.new(0, 12, 0, 8),
			BackgroundTransparency = 1,
			Text = def[1],
			TextColor3 = C.text,
			TextSize = 14,
			FontFace = sans(),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, card)
		new("TextLabel", {
			Size = UDim2.new(1, -24, 0, 28),
			Position = UDim2.new(0, 12, 0, 29),
			BackgroundTransparency = 1,
			Text = def[2],
			TextColor3 = C.sub,
			TextSize = 12,
			FontFace = sans(Enum.FontWeight.Regular),
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, card)
		local run = iconBtn("Run", { "play-small" }, 68, card, 26, true)
		run.Name = "Run"
		run.Position = UDim2.new(0, 12, 1, -34)
		accentize(run)
		local insert = iconBtn("Insert", { "plus-small" }, 78, card, 26, false)
		insert.Name = "Insert"
		insert.Position = UDim2.new(0, 88, 1, -34)
		run.MouseButton1Click:Connect(function()
			runSource(def[3], def[1])
		end)
		insert.MouseButton1Click:Connect(function()
			addTab(def[1], def[3])
		end)
		UI.snippetCards[i] = card
	end
end

do
	local content = UI.extra.section("tools", "Game Tools", 16)
	local grid = new("Frame", { Name = "ToolGrid", AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1 }, content)
	new("UIGridLayout", {
		CellSize = UDim2.new(0.25, -9, 0, 40),
		CellPadding = UDim2.new(0, 12, 0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, grid)
	UI.gameTools = {}
	local order = 0
	local function tool(key, text)
		order += 1
		local btn = UI.outlineButton(grid, 100, 40, text, false)
		btn.AnchorPoint = Vector2.new(0, 0)
		btn.Position = UDim2.new(0, 0, 0, 0)
		btn.Name = "Tool_" .. key
		btn.LayoutOrder = order
		UI.gameTools[key] = btn
		return btn
	end
	UI.extra.rejoin = function()
		local ok, err = pcall(function()
			local lp = players.LocalPlayer
			local teleport = game:GetService("TeleportService")
			if #players:GetPlayers() <= 1 then
				teleport:Teleport(game.PlaceId, lp)
			else
				teleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
			end
		end)
		if ok then
			notify("Rejoining...", "info")
		else
			notify("Rejoin failed: " .. tostring(err), "error")
		end
	end
	UI.extra.armed(tool("rejoin", "Rejoin"), "Rejoin", UI.extra.rejoin)
	UI.extra.hop = function()
		notify("Looking for another server...", "info")
		task.spawn(function()
			local okGet, body = pcall(function()
				return game:HttpGet("https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100")
			end)
			local okDecode, decoded = pcall(function()
				return httpService:JSONDecode(body)
			end)
			local list = okGet and okDecode and type(decoded) == "table" and decoded.data
			if type(list) ~= "table" then
				notify("Could not read the server list", "error")
				return
			end
			local choices = {}
			for _, s in ipairs(list) do
				if type(s) == "table" and s.id ~= game.JobId and type(s.playing) == "number" and type(s.maxPlayers) == "number" and s.playing < s.maxPlayers then
					choices[#choices + 1] = s.id
				end
			end
			if #choices == 0 then
				notify("No other servers found", "warn")
				return
			end
			local pick = choices[math.random(1, #choices)]
			local ok, err = pcall(function()
				game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, pick, players.LocalPlayer)
			end)
			if not ok then
				notify("Server hop failed: " .. tostring(err), "error")
			end
		end)
	end
	UI.extra.armed(tool("hop", "Server Hop"), "Server Hop", UI.extra.hop)
	tool("placeId", "Copy Place ID").MouseButton1Click:Connect(function()
		UI.extra.copy(game.PlaceId, "Place ID")
	end)
	tool("jobId", "Copy Job ID").MouseButton1Click:Connect(function()
		UI.extra.copy(game.JobId, "Job ID")
	end)
	tool("joinScript", "Copy Join Script").MouseButton1Click:Connect(function()
		UI.extra.copy('game:GetService("TeleportService"):TeleportToPlaceInstance(' .. tostring(game.PlaceId) .. ', "' .. tostring(game.JobId) .. '", game:GetService("Players").LocalPlayer)', "Join script")
	end)
	tool("gameLink", "Copy Game Link").MouseButton1Click:Connect(function()
		UI.extra.copy("https://www.roblox.com/games/" .. tostring(game.PlaceId), "Game link")
	end)
	UI.extra.armed(tool("reset", "Reset Character"), "Reset Character", function()
		local character = players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.Health = 0
		else
			notify("No character to reset", "warn")
		end
	end)
	local idle = tool("idle", "Anti Idle")
	idle.MouseButton1Click:Connect(function()
		setSetting("antiIdle", not settings.antiIdle)
	end)
	bind("antiIdle", function(v)
		idle.Text = "Anti Idle: " .. (v and "On" or "Off")
	end)
end

UI.homePage = new("ScrollingFrame", {
	Name = "HomePage",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(150, 150, 165),
	ScrollBarImageTransparency = 0.45,
	ElasticBehavior = Enum.ElasticBehavior.Never,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	Visible = true,
}, UI.pageContainer)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12) }, UI.homePage)
padding(UI.homePage, 16, 24, 24, 24)
UI.executorPage.Visible = false

UI.home = { order = 0, acc = 0, frames = 0, fps = 0, samples = 0, bars = 30, name = "friend" }

function UI.home.card(height, parent, width)
	UI.home.order += 1
	local f = new("Frame", {
		Size = width and UDim2.new(width, -6, 0, height) or UDim2.new(1, 0, 0, height),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		LayoutOrder = UI.home.order,
	}, parent or UI.homePage)
	corner(f, 8)
	return f
end

function UI.home.row(height)
	UI.home.order += 1
	local r = new("Frame", { Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 1, LayoutOrder = UI.home.order }, UI.homePage)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, r)
	return r
end

function UI.home.label(parent, props)
	local base = {
		BackgroundTransparency = 1,
		TextColor3 = C.text,
		TextSize = 14,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}
	for k, v in pairs(props) do
		base[k] = v
	end
	return new("TextLabel", base, parent)
end

function UI.home.greeting()
	local ok, hour = pcall(function()
		return tonumber(os.date("%H"))
	end)
	hour = ok and hour or 12
	if hour < 5 then
		return "Good night"
	elseif hour < 11 then
		return "Good morning"
	elseif hour < 15 then
		return "Good afternoon"
	elseif hour < 19 then
		return "Good evening"
	end
	return "Good night"
end

function UI.home.executorName()
	if type(identifyexecutor) == "function" then
		local ok, name, version = pcall(identifyexecutor)
		if ok and type(name) == "string" and name ~= "" then
			return name .. ((type(version) == "string" and version ~= "") and (" " .. version) or "")
		end
	end
	return "Unknown executor"
end

function UI.home.copy(text, what)
	if setclipboard then
		pcall(setclipboard, tostring(text))
		notify("Copied " .. what, "success")
	else
		notify("setclipboard is not supported by your executor", "warn")
	end
end

function UI.home.smallBtn(parent, text, width, callback, filled)
	local b = new("TextButton", {
		Size = UDim2.fromOffset(width, 28),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.2,
		AutoButtonColor = false,
		Text = text,
		TextColor3 = C.text,
		TextSize = 13,
		FontFace = sans(),
	}, parent)
	corner(b, 6)
	if filled then
		accentize(b)
		b.BackgroundTransparency = 0
	else
		b.MouseEnter:Connect(function()
			b.BackgroundTransparency = 0.02
		end)
		b.MouseLeave:Connect(function()
			b.BackgroundTransparency = 0.2
		end)
	end
	b.MouseButton1Click:Connect(callback)
	return b
end

function UI.home.spark(tile)
	local H = UI.home
	local holder = new("Frame", { Position = UDim2.new(0, 14, 0, 62), Size = UDim2.new(1, -28, 0, 20), BackgroundTransparency = 1 }, tile)
	local spark = { values = {}, bars = {} }
	for i = 1, H.bars do
		local bar = new("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new((i - 1) / H.bars, 0, 1, 0),
			Size = UDim2.new(1 / H.bars, -2, 0, 2),
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
		}, holder)
		accentize(bar)
		spark.bars[i] = bar
	end
	function spark.push(value, ceiling)
		local v = spark.values
		v[#v + 1] = value
		if #v > H.bars then
			table.remove(v, 1)
		end
		local top = ceiling
		for _, x in ipairs(v) do
			top = math.max(top, x)
		end
		local offset = H.bars - #v
		for i, bar in ipairs(spark.bars) do
			local x = v[i - offset]
			local h = x and math.max(2, math.floor(20 * x / math.max(top, 1))) or 2
			bar.Size = UDim2.new(1 / H.bars, -2, 0, h)
			bar.BackgroundTransparency = x and 0.35 or 0.85
		end
	end
	return spark
end

function UI.home.pill(parent, text, order)
	local f = new("Frame", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 0, 24),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		LayoutOrder = order or 1,
	}, parent)
	corner(f, 12)
	local l = new("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = C.text,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Medium),
	}, f)
	padding(l, 0, 10, 0, 10)
	return l
end

function UI.home.paintBanner()
	local H = UI.home
	local color = accent()
	if H.painted ~= color and H.bannerGradient then
		H.painted = color
		H.bannerGradient.Color = ColorSequence.new(color:Lerp(Color3.new(0.05, 0.05, 0.07), 0.5), Color3.new(0.1, 0.1, 0.125))
		H.avatarStroke.Color = color
	end
end

function UI.home.buildTop()
	local H = UI.home
	H.order += 1
	local banner = new("Frame", {
		Size = UDim2.new(1, 0, 0, 124),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		LayoutOrder = H.order,
	}, UI.homePage)
	corner(banner, 10)
	H.bannerGradient = new("UIGradient", { Rotation = 12 }, banner)
	H.avatar = new("ImageLabel", {
		Position = UDim2.new(0, 22, 0.5, -42),
		Size = UDim2.fromOffset(84, 84),
		BackgroundColor3 = C.dark,
		BorderSizePixel = 0,
		Image = "",
	}, banner)
	corner(H.avatar, 42)
	H.avatarStroke = new("UIStroke", { Thickness = 3, Transparency = 0.1, Color = accent() }, H.avatar)
	H.greet = H.label(banner, {
		Position = UDim2.new(0, 124, 0, 20),
		Size = UDim2.new(1, -300, 0, 36),
		Text = H.greeting(),
		TextSize = 28,
	})
	local pills = new("Frame", { Position = UDim2.new(0, 124, 0, 66), Size = UDim2.new(1, -300, 0, 24), BackgroundTransparency = 1 }, banner)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, pills)
	H.sub = H.pill(pills, "@player", 1)
	H.execPill = H.pill(pills, H.executorName(), 2)
	H.clockTime = H.label(banner, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -24, 0, 18),
		Size = UDim2.fromOffset(160, 40),
		TextSize = 34,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	H.clock = H.label(banner, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -24, 0, 62),
		Size = UDim2.fromOffset(200, 18),
		TextColor3 = C.sub,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Right,
		FontFace = sans(Enum.FontWeight.Medium),
	})
	H.paintBanner()

	local server = H.card(112)
	H.gameIcon = new("ImageLabel", {
		Position = UDim2.new(0, 16, 0.5, -40),
		Size = UDim2.fromOffset(80, 80),
		BackgroundColor3 = C.dark,
		BorderSizePixel = 0,
		Image = "",
	}, server)
	corner(H.gameIcon, 16)
	new("UIStroke", { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.88, Thickness = 1 }, H.gameIcon)
	H.place = H.label(server, {
		Position = UDim2.new(0, 112, 0, 16),
		Size = UDim2.new(1, -392, 0, 26),
		Text = game.Name ~= "" and game.Name or "Current game",
		TextSize = 20,
	})
	local chips = new("Frame", {
		Position = UDim2.new(0, 112, 0, 50),
		Size = UDim2.new(1, -392, 0, 24),
		BackgroundTransparency = 1,
	}, server)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, chips)
	local function chip(order, what, getValue)
		local c = new("TextButton", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 24),
			BackgroundColor3 = Color3.fromRGB(48, 48, 56),
			BackgroundTransparency = 0.35,
			AutoButtonColor = false,
			Text = "",
			TextColor3 = C.sub,
			TextSize = 12,
			FontFace = sans(Enum.FontWeight.Medium),
			LayoutOrder = order,
		}, chips)
		corner(c, 12)
		padding(c, 0, 28, 0, 10)
		local copyIcon = newIcon(c, { "two-stacked-squares" }, false, 12, C.sub)
		copyIcon.AnchorPoint = Vector2.new(0, 0.5)
		copyIcon.Position = UDim2.new(1, 8, 0.5, 0)
		c.MouseEnter:Connect(function()
			c.BackgroundTransparency = 0.1
			c.TextColor3 = C.text
		end)
		c.MouseLeave:Connect(function()
			c.BackgroundTransparency = 0.35
			c.TextColor3 = C.sub
		end)
		c.MouseButton1Click:Connect(function()
			H.copy(getValue(), what)
		end)
		return c
	end
	H.placeChip = chip(1, "Place ID", function()
		return game.PlaceId
	end)
	H.serverChip = chip(2, "Job ID", function()
		return game.JobId
	end)
	H.placeChip.Text = "Place " .. tostring(game.PlaceId)
	local job0 = tostring(game.JobId)
	H.serverChip.Text = job0 ~= "" and ("Server " .. job0:sub(1, 8)) or "Server -"
	H.serverChip.Visible = job0 ~= ""

	local meter = new("Frame", {
		Position = UDim2.new(0, 112, 0, 84),
		Size = UDim2.new(1, -392, 0, 16),
		BackgroundTransparency = 1,
	}, server)
	local track = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(120, 6),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.9,
		BorderSizePixel = 0,
	}, meter)
	corner(track, 3)
	H.playersFill = new("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BorderSizePixel = 0,
	}, track)
	corner(H.playersFill, 3)
	accentize(H.playersFill)
	H.playersInfo = H.label(meter, {
		Position = UDim2.new(0, 132, 0, 0),
		Size = UDim2.new(1, -132, 1, 0),
		Text = "",
		TextColor3 = C.sub,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Medium),
	})

	local actions = new("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0.5, 0),
		Size = UDim2.fromOffset(248, 40),
		BackgroundTransparency = 1,
	}, server)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, actions)
	local rejoin = H.smallBtn(actions, "Rejoin", 108, function() end)
	rejoin.Size = UDim2.fromOffset(108, 40)
	rejoin.LayoutOrder = 1
	rejoin.BackgroundColor3 = Color3.fromRGB(48, 48, 56)
	rejoin.BackgroundTransparency = 0.2
	rejoin.TextSize = 14
	corner(rejoin, 10)
	local hop = H.smallBtn(actions, "Server Hop", 132, function() end, true)
	hop.Size = UDim2.fromOffset(132, 40)
	hop.LayoutOrder = 2
	hop.TextSize = 14
	corner(hop, 10)
	UI.extra.armed(rejoin, "Rejoin", UI.extra.rejoin)
	UI.extra.armed(hop, "Server Hop", UI.extra.hop)
	task.spawn(function()
		local ok, info = pcall(function()
			return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
		end)
		if ok and type(info) == "table" and type(info.Name) == "string" and H.place.Parent then
			H.place.Text = info.Name
		end
	end)
end

function UI.home.buildStats()
	local H = UI.home
	local row = H.row(92)
	H.values, H.sparks = {}, {}
	for i, name in ipairs({ "FPS", "Ping", "Players", "Memory" }) do
		local tile = H.card(92, row, 0.25)
		tile.Size = UDim2.new(0.25, -9, 1, 0)
		tile.LayoutOrder = i
		H.label(tile, {
			Position = UDim2.new(0, 14, 0, 10),
			Size = UDim2.new(1, -28, 0, 14),
			Text = string.upper(name),
			TextColor3 = C.sub,
			TextSize = 11,
		})
		H.values[name] = H.label(tile, {
			Position = UDim2.new(0, 14, 0, 26),
			Size = UDim2.new(1, -28, 0, 28),
			Text = "-",
			TextSize = 24,
		})
		if name == "Players" then
			local track = new("Frame", {
				Position = UDim2.new(0, 14, 0, 70),
				Size = UDim2.new(1, -28, 0, 6),
				BackgroundColor3 = Color3.new(0.2, 0.2, 0.25),
				BorderSizePixel = 0,
			}, tile)
			corner(track, 3)
			H.playersFill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, track)
			accentize(H.playersFill)
			corner(H.playersFill, 3)
		else
			H.sparks[name] = H.spark(tile)
		end
	end
end

function UI.home.buildBottom()
	local H = UI.home
	local row = H.row(224)

	local recent = H.card(224, row, 1)
	recent.Size = UDim2.new(1, 0, 1, 0)
	recent.LayoutOrder = 1
	H.label(recent, { Position = UDim2.new(0, 16, 0, 12), Size = UDim2.new(1, -120, 0, 20), Text = "Recent scripts", TextSize = 15 })
	H.recentBtn = H.smallBtn(recent, "Open Executor", 110, function()
		goToPage("Executor")
	end)
	H.recentBtn.AnchorPoint = Vector2.new(1, 0)
	H.recentBtn.Position = UDim2.new(1, -12, 0, 8)
	H.recentList = new("Frame", { Position = UDim2.new(0, 12, 0, 44), Size = UDim2.new(1, -24, 1, -52), BackgroundTransparency = 1 }, recent)
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, H.recentList)
	H.recentEmpty = H.label(recent, {
		Position = UDim2.new(0, 16, 0, 80),
		Size = UDim2.new(1, -32, 0, 40),
		Text = "Nothing executed yet.\nRun a script from the Executor or Script Hub tab.",
		TextColor3 = C.sub,
		TextSize = 13,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.None,
		FontFace = sans(Enum.FontWeight.Medium),
	})
	H.recentRows = {}

end

function UI.home.dayKey(offset)
	return os.date("%Y-%m-%d", os.time() - offset * 86400)
end

function UI.home.stats()
	local stats = settings.runStats
	if type(stats.days) ~= "table" then
		stats.days = {}
	end
	stats.total = tonumber(stats.total) or 0
	stats.ok = tonumber(stats.ok) or 0
	stats.fail = tonumber(stats.fail) or 0
	stats.best = tonumber(stats.best) or 0
	return stats
end

function UI.home.streak()
	local H = UI.home
	local days = H.stats().days
	local count = 0
	local first = (days[H.dayKey(0)] or 0) > 0 and 0 or 1
	for i = first, 400 do
		if (days[H.dayKey(i)] or 0) > 0 then
			count += 1
		else
			break
		end
	end
	return count
end

function UI.home.recordRun(good)
	local H = UI.home
	local stats = H.stats()
	local key = H.dayKey(0)
	stats.total += 1
	if good then
		stats.ok += 1
	else
		stats.fail += 1
	end
	stats.days[key] = (stats.days[key] or 0) + 1
	local keys = {}
	for k in pairs(stats.days) do
		keys[#keys + 1] = k
	end
	if #keys > 60 then
		table.sort(keys)
		for i = 1, #keys - 60 do
			stats.days[keys[i]] = nil
		end
	end
	stats.best = math.max(stats.best, H.streak())
	setSetting("runStats", stats)
	H.renderActivity()
end

function UI.home.recordFail()
	local H = UI.home
	local stats = H.stats()
	stats.ok = math.max(0, stats.ok - 1)
	stats.fail += 1
	setSetting("runStats", stats)
	H.renderActivity()
end

function UI.home.buildActivity(row)
	local H = UI.home
	local card = H.card(186, row, 1)
	card.Size = UDim2.new(1, 0, 1, 0)
	card.LayoutOrder = 1
	H.label(card, { Position = UDim2.new(0, 16, 0, 12), Size = UDim2.new(1, -32, 0, 20), Text = "Activity", TextSize = 15 })
	local flame = newIcon(card, { "flame" }, true, 28, Color3.fromRGB(255, 150, 60))
	flame.Position = UDim2.new(0, 16, 0, 40)
	H.streakValue = H.label(card, { Position = UDim2.new(0, 54, 0, 36), Size = UDim2.fromOffset(80, 34), Text = "0", TextSize = 30 })
	H.streakLabel = H.label(card, {
		Position = UDim2.new(0, 54, 0, 70),
		Size = UDim2.fromOffset(90, 14),
		Text = "day streak",
		TextColor3 = C.sub,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Medium),
	})
	H.bestLabel = H.label(card, {
		Position = UDim2.new(0, 16, 0, 90),
		Size = UDim2.fromOffset(130, 14),
		Text = "Best: 0 days",
		TextColor3 = C.sub,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Medium),
	})
	H.chips = {}
	for i, name in ipairs({ "Scripts run", "Success rate", "Failed", "Today" }) do
		local x = 160 + ((i - 1) % 2) * 140
		local y = 36 + math.floor((i - 1) / 2) * 44
		H.chips[name] = H.label(card, { Position = UDim2.new(0, x, 0, y), Size = UDim2.fromOffset(130, 22), Text = "0", TextSize = 18 })
		H.label(card, {
			Position = UDim2.new(0, x, 0, y + 22),
			Size = UDim2.fromOffset(130, 14),
			Text = name,
			TextColor3 = C.sub,
			TextSize = 11,
			FontFace = sans(Enum.FontWeight.Medium),
		})
	end
	local week = new("Frame", { Position = UDim2.new(0, 16, 0, 124), Size = UDim2.new(1, -32, 0, 54), BackgroundTransparency = 1 }, card)
	H.weekBars, H.weekLabels = {}, {}
	for i = 1, 7 do
		local col = new("Frame", { Position = UDim2.new((i - 1) / 7, 0, 0, 0), Size = UDim2.new(1 / 7, 0, 1, 0), BackgroundTransparency = 1 }, week)
		local bar = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -16),
			Size = UDim2.new(0.5, 0, 0, 3),
			BackgroundColor3 = C.sub,
			BackgroundTransparency = 0.6,
			BorderSizePixel = 0,
		}, col)
		corner(bar, 3)
		H.weekBars[i] = bar
		H.weekLabels[i] = H.label(col, {
			Position = UDim2.new(0, 0, 1, -14),
			Size = UDim2.new(1, 0, 0, 14),
			Text = "",
			TextColor3 = C.sub,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Center,
			FontFace = sans(Enum.FontWeight.Medium),
		})
	end
end

function UI.home.renderActivity()
	local H = UI.home
	if not H.streakValue then
		return
	end
	local stats = H.stats()
	local streak = H.streak()
	local today = stats.days[H.dayKey(0)] or 0
	local key = table.concat({ streak, stats.best, stats.total, stats.ok, stats.fail, today, H.dayKey(0) }, "|")
	if H.activityKey == key then
		return
	end
	H.activityKey = key
	H.streakValue.Text = tostring(streak)
	H.streakLabel.Text = streak == 1 and "day streak" or "day streak"
	H.bestLabel.Text = "Best: " .. math.max(stats.best, streak) .. (math.max(stats.best, streak) == 1 and " day" or " days")
	H.chips["Scripts run"].Text = tostring(stats.total)
	H.chips["Success rate"].Text = stats.total > 0 and (math.floor(stats.ok / stats.total * 100 + 0.5) .. "%") or "-"
	H.chips["Failed"].Text = tostring(stats.fail)
	H.chips["Today"].Text = tostring(today)
	local top = 1
	for i = 0, 6 do
		top = math.max(top, stats.days[H.dayKey(i)] or 0)
	end
	for i = 1, 7 do
		local ago = 7 - i
		local count = stats.days[H.dayKey(ago)] or 0
		local height = count > 0 and math.max(5, math.floor(32 * count / top)) or 3
		local bar = H.weekBars[i]
		bar.Size = UDim2.new(0.5, 0, 0, height)
		bar.BackgroundColor3 = count > 0 and accent() or C.sub
		bar.BackgroundTransparency = count > 0 and (ago == 0 and 0 or 0.35) or 0.7
		local okLabel, label = pcall(function()
			return os.date("%a", os.time() - ago * 86400)
		end)
		H.weekLabels[i].Text = ago == 0 and "Today" or (okLabel and label or "")
	end
end

function UI.home.renderRecent()
	local H = UI.home
	local list = UI.history.list
	local keyParts = {}
	for i = 1, math.min(#list, 4) do
		keyParts[#keyParts + 1] = list[i].name .. tostring(list[i].ok) .. tostring(list[i].at)
	end
	local key = table.concat(keyParts, "|")
	if H.recentKey == key then
		return
	end
	H.recentKey = key
	for _, r in ipairs(H.recentRows) do
		r:Destroy()
	end
	H.recentRows = {}
	H.recentEmpty.Visible = #list == 0
	for i = 1, math.min(#list, 4) do
		local entry = list[i]
		local row = new("Frame", {
			Size = UDim2.new(1, 0, 0, 44),
			BackgroundColor3 = C.dark,
			BackgroundTransparency = 0.3,
			BorderSizePixel = 0,
			LayoutOrder = i,
		}, H.recentList)
		corner(row, 6)
		local dot = new("Frame", {
			Position = UDim2.new(0, 12, 0.5, -4),
			Size = UDim2.fromOffset(8, 8),
			BackgroundColor3 = entry.ok and UI.extra.green or UI.extra.red,
			BorderSizePixel = 0,
		}, row)
		corner(dot, 4)
		H.label(row, { Position = UDim2.new(0, 28, 0, 6), Size = UDim2.new(1, -120, 0, 18), Text = entry.name, TextSize = 13 })
		H.label(row, {
			Position = UDim2.new(0, 28, 0, 24),
			Size = UDim2.new(1, -120, 0, 14),
			Text = UI.history.ago(entry.at) .. "  -  " .. #entry.source .. " chars",
			TextColor3 = C.sub,
			TextSize = 11,
			FontFace = sans(Enum.FontWeight.Medium),
		})
		local run = H.smallBtn(row, "Run", 56, function()
			runSource(entry.source, entry.name)
		end, true)
		run.AnchorPoint = Vector2.new(1, 0.5)
		run.Position = UDim2.new(1, -8, 0.5, 0)
		H.recentRows[#H.recentRows + 1] = row
	end
end

function UI.home.identify()
	local H = UI.home
	local me = players.LocalPlayer
	if me and H.identified ~= me.UserId then
		H.identified = me.UserId
		H.name = tostring(me.DisplayName ~= "" and me.DisplayName or me.Name)
		H.subRaw = "@" .. me.Name
		task.spawn(function()
			local ok, content = pcall(function()
				return (players:GetUserThumbnailAsync(me.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100))
			end)
			if ok and type(content) == "string" and H.avatar.Parent then
				H.avatar.Image = content
			end
		end)
	end
	local subText = UI.stream.mask(H.subRaw or "@player")
	if H.sub.Text ~= subText then
		H.sub.Text = subText
	end
	H.avatar.ImageTransparency = UI.stream.on and 1 or 0
	if H.gameIcon.Image == "" and game.GameId ~= 0 then
		H.gameIcon.Image = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=150&h=150"
	end
	local greet = H.greeting() .. ", " .. UI.stream.mask(H.name)
	if H.greet.Text ~= greet then
		H.greet.Text = greet
	end
	local okClock, hm, date = pcall(function()
		return os.date("%H:%M"), os.date("%A, %d %B %Y")
	end)
	if okClock then
		if H.clockTime.Text ~= hm then
			H.clockTime.Text = hm
		end
		if H.clock.Text ~= date then
			H.clock.Text = date
		end
	end
	local job = tostring(game.JobId)
	local placeText = UI.stream.mask("Place " .. tostring(game.PlaceId))
	if H.placeChip.Text ~= placeText then
		H.placeChip.Text = placeText
	end
	local serverText = UI.stream.mask(job ~= "" and ("Server " .. job:sub(1, 8)) or "Server -")
	if H.serverChip.Text ~= serverText then
		H.serverChip.Text = serverText
	end
	local okCount, count = pcall(function()
		return #players:GetPlayers() .. " / " .. players.MaxPlayers .. " players  -  up " .. string.format("%d:%02d", math.floor(workspace.DistributedGameTime / 60), math.floor(workspace.DistributedGameTime) % 60)
	end)
	if okCount and H.playersInfo.Text ~= count then
		H.playersInfo.Text = count
	end
	local okFill, ratio = pcall(function()
		return math.clamp(#players:GetPlayers() / math.max(players.MaxPlayers, 1), 0, 1)
	end)
	if okFill then
		H.playersFill.Size = UDim2.new(ratio, 0, 1, 0)
	end
	H.paintBanner()
end

UI.home.toggles = {
	{ "Fly", "lpFly" },
	{ "Noclip", "lpNoclip" },
	{ "Infinite Jump", "lpInfJump" },
	{ "Speed", "lpSpeedOn" },
	{ "Jump Power", "lpJumpOn" },
	{ "Fullbright", "lpFullbright" },
	{ "No Fog", "lpNoFog" },
	{ "Click TP", "lpClickTp" },
}

UI.home.tips = {
	"Press your Execute key (set in Settings) to run the script in the editor.",
	"Pin a script from Recent in the Executor to keep it in Quick Scripts.",
	"Turn Everything Off in Local Player restores the game values in one click.",
	"Server Hop picks a random public server that still has free slots.",
	"Ctrl+S in the Executor saves every open tab.",
	"Drag the tab strip or use the mouse wheel to reach tabs that do not fit.",
}

function UI.home.buildMiddle()
	local H = UI.home
	local row = H.row(112)

	local toggles = H.card(112, row, 1)
	toggles.Size = UDim2.new(1, 0, 1, 0)
	toggles.LayoutOrder = 1
	H.label(toggles, { Position = UDim2.new(0, 16, 0, 12), Size = UDim2.new(1, -32, 0, 20), Text = "Quick toggles", TextSize = 15 })
	local flow = new("Frame", { Position = UDim2.new(0, 12, 0, 42), Size = UDim2.new(1, -24, 1, -50), BackgroundTransparency = 1 }, toggles)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, flow)
	H.toggleBtns = {}
	for i, item in ipairs(H.toggles) do
		local b = new("TextButton", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 0, 28),
			AutoButtonColor = false,
			Text = item[1],
			TextColor3 = C.text,
			TextSize = 12,
			FontFace = sans(),
			BackgroundColor3 = C.dark,
			BackgroundTransparency = 0.3,
			LayoutOrder = i,
		}, flow)
		corner(b, 14)
		padding(b, 0, 12, 0, 12)
		H.toggleBtns[item[2]] = b
		b.MouseButton1Click:Connect(function()
			setSetting(item[2], not settings[item[2]])
		end)
		local function style()
			local on = settings[item[2]] == true
			b.BackgroundColor3 = on and accent() or C.dark
			b.BackgroundTransparency = on and 0 or 0.3
		end
		style()
		bind(item[2], style, true)
		bind("accent", style, true)
	end

	local second = H.row(112)
	local pinned = H.card(112, second, 0.58)
	pinned.Size = UDim2.new(0.58, -6, 1, 0)
	pinned.LayoutOrder = 1
	H.pinnedTitle = H.label(pinned, { Position = UDim2.new(0, 16, 0, 12), Size = UDim2.new(1, -32, 0, 20), Text = "Pinned scripts", TextSize = 15 })
	H.pinnedList = new("Frame", { Position = UDim2.new(0, 12, 0, 42), Size = UDim2.new(1, -24, 1, -50), BackgroundTransparency = 1, ClipsDescendants = true }, pinned)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, H.pinnedList)
	H.pinnedEmpty = H.label(pinned, {
		Position = UDim2.new(0, 16, 0, 46),
		Size = UDim2.new(1, -32, 0, 40),
		Text = "No pinned scripts yet.\nPin one from Recent in the Executor tab.",
		TextColor3 = C.sub,
		TextSize = 13,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.None,
		FontFace = sans(Enum.FontWeight.Medium),
	})
	H.pinnedRows = {}

	local tip = H.card(112, second, 0.42)
	tip.Size = UDim2.new(0.42, -6, 1, 0)
	tip.LayoutOrder = 2
	H.label(tip, { Position = UDim2.new(0, 16, 0, 12), Size = UDim2.new(1, -110, 0, 20), Text = "Tip of the day", TextSize = 15 })
	H.tipIndex = (math.floor(os.time() / 86400) % #H.tips) + 1
	H.tipText = H.label(tip, {
		Position = UDim2.new(0, 16, 0, 40),
		Size = UDim2.new(1, -32, 0, 60),
		Text = H.tips[H.tipIndex],
		TextColor3 = C.sub,
		TextSize = 13,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextTruncate = Enum.TextTruncate.None,
		FontFace = sans(Enum.FontWeight.Medium),
	})
	local nextBtn = H.smallBtn(tip, "Next tip", 80, function()
		H.tipIndex = (H.tipIndex % #H.tips) + 1
		H.tipText.Text = H.tips[H.tipIndex]
	end)
	nextBtn.AnchorPoint = Vector2.new(1, 0)
	nextBtn.Position = UDim2.new(1, -12, 0, 8)
end

function UI.home.renderPinned()
	local H = UI.home
	local parts = {}
	for i, item in ipairs(settings.pinned) do
		parts[#parts + 1] = tostring(type(item) == "table" and item.name or i)
	end
	local key = table.concat(parts, "|")
	if H.pinnedKey == key then
		return
	end
	H.pinnedKey = key
	for _, r in ipairs(H.pinnedRows) do
		r:Destroy()
	end
	H.pinnedRows = {}
	H.pinnedEmpty.Visible = #settings.pinned == 0
	H.pinnedTitle.Text = #settings.pinned > 0 and ("Pinned scripts  (" .. #settings.pinned .. ")") or "Pinned scripts"
	for i, item in ipairs(settings.pinned) do
		if i > 8 then
			break
		end
		if type(item) == "table" and type(item.source) == "string" then
			local b = new("TextButton", {
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.new(0, 0, 0, 28),
				AutoButtonColor = false,
				Text = tostring(item.name),
				TextColor3 = C.text,
				TextSize = 12,
				FontFace = sans(),
				BackgroundColor3 = C.dark,
				BackgroundTransparency = 0.3,
				LayoutOrder = i,
			}, H.pinnedList)
			corner(b, 6)
			padding(b, 0, 12, 0, 12)
			b.MouseEnter:Connect(function()
				b.BackgroundTransparency = 0.05
			end)
			b.MouseLeave:Connect(function()
				b.BackgroundTransparency = 0.3
			end)
			b.MouseButton1Click:Connect(function()
				runSource(item.source, item.name)
			end)
			H.pinnedRows[#H.pinnedRows + 1] = b
		end
	end
end

function UI.home.buildFooter()
	local H = UI.home
	H.order += 1
	local foot = new("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = H.order }, UI.homePage)
	H.footLeft = new("TextLabel", {
		Size = UDim2.new(0.5, 0, 1, 0),
		BackgroundTransparency = 1,
		TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = 0.55,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Medium),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, foot)
	UI.brand.bind(H.footLeft, function(name)
		return name .. " v" .. tostring(UI.version)
	end)
	new("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0.5, 0, 1, 0),
		BackgroundTransparency = 1,
		RichText = true,
		Text = 'Created with <font family="rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json" color="#eb4052">heart</font> by Echelon OS',
		TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = 0.55,
		TextSize = 12,
		FontFace = sans(Enum.FontWeight.Medium),
		TextXAlignment = Enum.TextXAlignment.Right,
	}, foot)
end

function UI.home.build()
	UI.home.buildTop()
	UI.home.buildStats()
	UI.home.buildBottom()
	UI.home.renderRecent()
	UI.home.buildMiddle()
	local extra = UI.home.row(186)
	UI.home.buildActivity(extra)
	UI.home.renderActivity()
	UI.home.buildFooter()
	UI.home.renderPinned()
	UI.home.identify()
end

function UI.home.refresh()
	local H = UI.home
	local function set(label, text)
		if label and label.Text ~= text then
			label.Text = text
		end
	end
	local fps = H.fps
	set(H.values.FPS, fps > 0 and tostring(math.floor(fps + 0.5)) or "-")
	local ping
	local ok = pcall(function()
		ping = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if not ok or type(ping) ~= "number" then
		local okPing, value = pcall(function()
			return players.LocalPlayer:GetNetworkPing() * 1000
		end)
		ping = okPing and value or nil
	end
	set(H.values.Ping, type(ping) == "number" and (math.floor(ping + 0.5) .. " ms") or "-")
	local okCount, count, ratio = pcall(function()
		local n, max = #players:GetPlayers(), math.max(players.MaxPlayers, 1)
		return n .. " / " .. max, n / max
	end)
	set(H.values.Players, okCount and count or "-")
	if okCount and H.playersFill then
		H.playersFill.Size = UDim2.new(math.clamp(ratio, 0, 1), 0, 1, 0)
	end
	local okMem, mem = pcall(function()
		return game:GetService("Stats"):GetTotalMemoryUsageMb()
	end)
	set(H.values.Memory, (okMem and type(mem) == "number") and (math.floor(mem + 0.5) .. " MB") or "-")
	H.samples += 1
	if H.samples % 2 == 0 then
		if fps > 0 then
			H.sparks.FPS.push(fps, 60)
		end
		if type(ping) == "number" then
			H.sparks.Ping.push(ping, 100)
		end
		if okMem and type(mem) == "number" then
			H.sparks.Memory.push(mem, 500)
		end
	end
	H.renderRecent()
	H.renderActivity()
	H.renderPinned()
	H.identify()
end

UI.home.build()
track(runService.Heartbeat:Connect(function(dt)
	local H = UI.home
	H.acc += dt
	H.frames += 1
	if H.acc < 0.5 then
		return
	end
	H.fps = H.frames / H.acc
	H.acc, H.frames = 0, 0
	if UI.content.Visible and UI.homePage.Visible then
		H.refresh()
	end
end))
UI.homePage:GetPropertyChangedSignal("Visible"):Connect(function()
	if UI.homePage.Visible then
		UI.home.refresh()
	end
end)

UI.localPage = new("Frame", {
	Name = "LocalPlayerPage",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Visible = false,
}, UI.pageContainer)
UI.lpSubBar = new("Frame", {
	Name = "LocalPlayerSubTabs",
	Position = UDim2.new(0, 24, 0, 8),
	Size = UDim2.new(1, -48, 0, 38),
	BackgroundTransparency = 1,
}, UI.localPage)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, UI.lpSubBar)
UI.lpSubPages = {}
UI.lpSubButtons = {}
local function makeLocalSubPage(key, label, iconName)
	local page = new("ScrollingFrame", {
		Name = key .. "SubPage",
		Position = UDim2.new(0, 0, 0, 52),
		Size = UDim2.new(1, 0, 1, -52),
		BackgroundTransparency = 1,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Color3.fromRGB(150, 150, 165),
		ScrollBarImageTransparency = 0.45,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = key == "Movement",
	}, UI.localPage)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0) }, page)
	padding(page, 8, 24, 24, 24)
	local button = new("TextButton", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = key == "Movement" and accent() or C.card,
		BackgroundTransparency = key == "Movement" and 0 or 0.35,
		AutoButtonColor = false,
		Text = label,
		TextColor3 = C.text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = sans(),
	}, UI.lpSubBar)
	corner(button, 7)
	padding(button, 0, 12, 0, 12)
	button.MouseButton1Click:Connect(function()
		for name, target in pairs(UI.lpSubPages) do
			target.Visible = name == key
			local b = UI.lpSubButtons[name]
			b.BackgroundColor3 = name == key and accent() or C.card
			b.BackgroundTransparency = name == key and 0 or 0.35
		end
	end)
	UI.lpSubPages[key] = page
	UI.lpSubButtons[key] = button
	return page
end
UI.lpMovementPage = makeLocalSubPage("Movement", "Movement", "speedometer")
UI.lpCharacterPage = makeLocalSubPage("Character", "Character", "person")
UI.lpWorldPage = makeLocalSubPage("World", "World & Teleport", "globe-simplified")
UI.lpEspPage = makeLocalSubPage("ESP", "ESP", "scan-eye")
UI.lpAimPage = makeLocalSubPage("AIM", "AIM", "crosshair")
bind("accent", function()
	for name, button in pairs(UI.lpSubButtons) do
		local selected = UI.lpSubPages[name] and UI.lpSubPages[name].Visible
		button.BackgroundColor3 = selected and accent() or C.card
	end
end, true)

UI.lp = { orig = {}, saved = nil, fly = nil, lighting = game:GetService("Lighting") }
UI.lp.keys = {
	"lpSpeedOn", "lpJumpOn", "lpInfJump", "lpFly", "lpNoclip", "lpBhop", "lpClickTp", "lpGravityOn",
	"lpHipOn", "lpFreeze", "lpFovOn", "lpZoomOn", "lpFullbright", "lpNoFog", "lpTimeOn",
	"lpEspName", "lpEspDistance", "lpEspHighlight", "lpAimLock", "lpSilentAim", "lpAimFovCircle", "lpKorblox", "lpHeadless",
}

function UI.lp.character()
	local lp = players.LocalPlayer
	return lp and lp.Character
end

function UI.lp.humanoid()
	local character = UI.lp.character()
	return character and character:FindFirstChildOfClass("Humanoid")
end

function UI.lp.root()
	local character = UI.lp.character()
	return character and (character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart)
end

function UI.lp.drive(slot, on, obj, prop, value)
	local orig = UI.lp.orig
	if on then
		if obj == nil then
			return
		end
		local entry = orig[slot]
		if entry and entry.obj ~= obj then
			entry = nil
		end
		if not entry then
			entry = { obj = obj, prop = prop, value = obj[prop] }
			orig[slot] = entry
		end
		if obj[prop] ~= value then
			obj[prop] = value
		end
	else
		local entry = orig[slot]
		if entry then
			orig[slot] = nil
			pcall(function()
				entry.obj[entry.prop] = entry.value
			end)
		end
	end
end

function UI.lp.anyOn()
	for _, key in ipairs(UI.lp.keys) do
		if settings[key] == true then
			return true
		end
	end
	return false
end

function UI.lp.flyStop()
	local f = UI.lp.fly
	UI.lp.fly = nil
	if not f then return end
	pcall(function() f.bv:Destroy() end)
	pcall(function() f.bg:Destroy() end)
	pcall(function()
		if f.hum and f.hum.Parent then
			f.hum.PlatformStand = f.platform == true
			f.hum.AutoRotate = f.autoRotate ~= false
			if not f.platform then f.hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
		end
	end)
	pcall(function()
		if f.animate and f.animate.Parent then f.animate.Disabled = f.animateDisabled == true end
	end)
	for sound, volume in pairs(f.soundVolumes or {}) do
		pcall(function() if sound and sound.Parent then sound.Volume = volume end end)
	end
end

function UI.lp.flyStart()
	local root, hum = UI.lp.root(), UI.lp.humanoid()
	if not root or not hum then return false end
	UI.lp.flyStop()
	local character = root.Parent
	local animate = character and character:FindFirstChild("Animate")
	local soundVolumes = {}
	if character then
		for _, obj in ipairs(character:GetDescendants()) do
			if obj:IsA("Sound") then
				soundVolumes[obj] = obj.Volume
				pcall(function() obj:Stop() end)
				obj.Volume = 0
			end
		end
	end
	local animator = hum:FindFirstChildOfClass("Animator")
	if animator then
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			pcall(function() track:Stop(0) end)
		end
	end
	local bv = Instance.new("BodyVelocity")
	bv.Name = "EchelonOSFlyVelocity"
	bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
	bv.P = 25000
	bv.Velocity = Vector3.zero
	bv.Parent = root
	local bg = Instance.new("BodyGyro")
	bg.Name = "EchelonOSFlyGyro"
	bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
	bg.P = 20000
	bg.D = 500
	bg.CFrame = root.CFrame
	bg.Parent = root
	UI.lp.fly = {
		bv = bv, bg = bg, hum = hum, root = root,
		platform = hum.PlatformStand, autoRotate = hum.AutoRotate,
		animate = animate, animateDisabled = animate and animate.Disabled or false,
		soundVolumes = soundVolumes, vel = Vector3.zero,
	}
	-- Disable the stock character animator and mute character-owned movement sounds.
	if animate then animate.Disabled = true end
	hum.AutoRotate = false
	hum.PlatformStand = true
	hum:ChangeState(Enum.HumanoidStateType.Physics)
	return true
end

function UI.lp.flyDirection(cam, hum)
	local uis = userInputService
	if uis:GetFocusedTextBox() then
		return Vector3.zero
	end

	-- Movement follows the camera's full 3D look direction. Looking up and
	-- moving forward ascends; looking down and moving forward descends.
	local look = cam.CFrame.LookVector
	local right = cam.CFrame.RightVector
	local dir = Vector3.zero
	if uis.KeyboardEnabled then
		if uis:IsKeyDown(Enum.KeyCode.W) then dir += look end
		if uis:IsKeyDown(Enum.KeyCode.S) then dir -= look end
		if uis:IsKeyDown(Enum.KeyCode.D) then dir += right end
		if uis:IsKeyDown(Enum.KeyCode.A) then dir -= right end
	else
		-- Mobile joystick direction is world-horizontal; map its forward/side
		-- components onto the camera's pitched forward and right vectors.
		local move = hum and hum.MoveDirection or Vector3.zero
		local flatLook = Vector3.new(look.X, 0, look.Z)
		local flatRight = Vector3.new(right.X, 0, right.Z)
		if flatLook.Magnitude > 0.001 then flatLook = flatLook.Unit end
		if flatRight.Magnitude > 0.001 then flatRight = flatRight.Unit end
		local forwardAmount = move:Dot(flatLook)
		local sideAmount = move:Dot(flatRight)
		dir += look * forwardAmount + right * sideAmount
	end
	return dir
end

function UI.lp.flyStep(dt)
	local L = UI.lp
	if not settings.lpFly then
		if L.fly then
			L.flyStop()
		end
		return
	end
	local f = L.fly
	if not f or not f.bv.Parent or f.root ~= L.root() or f.hum ~= L.humanoid() then
		if not L.flyStart() then
			return
		end
		f = L.fly
	end
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	-- Some animation hubs restart tracks independently of the default Animate
	-- script. Stop them while flying and suppress newly-created character sounds.
	local animator = f.hum:FindFirstChildOfClass("Animator")
	if animator then
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			pcall(function() track:Stop(0) end)
		end
	end
	for _, obj in ipairs(f.root.Parent:GetDescendants()) do
		if obj:IsA("Sound") then
			if f.soundVolumes[obj] == nil then f.soundVolumes[obj] = obj.Volume end
			if obj.Volume ~= 0 then obj.Volume = 0 end
			if obj.IsPlaying then pcall(function() obj:Stop() end) end
		end
	end
	local dir = L.flyDirection(cam, f.hum)
	local target = Vector3.zero
	if dir.Magnitude > 0.01 then
		-- Normalize combined input so diagonal movement does not gain extra speed.
		target = dir.Unit * settings.lpFlySpeed
	end
	-- Fast response with a little damping; also kills residual drift when input stops.
	f.vel = f.vel:Lerp(target, math.clamp(dt * 14, 0, 1))
	if target.Magnitude == 0 and f.vel.Magnitude < 0.35 then
		f.vel = Vector3.zero
	end
	f.bv.Velocity = f.vel
	local pos = f.root.Position
	local look = cam.CFrame.LookVector
	if look.Magnitude > 0.001 then
		f.bg.CFrame = CFrame.lookAt(pos, pos + look, Vector3.yAxis)
	end
end

function UI.lp.noclipStep()
	if not settings.lpNoclip then
		return
	end
	local character = UI.lp.character()
	if not character then
		return
	end
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") and part.CanCollide then
			part.CanCollide = false
		end
	end
end

function UI.lp.step(dt)
	local L = UI.lp
	if not L.anyOn() and next(L.orig) == nil and not L.fly then
		return
	end
	local hum = L.humanoid()
	local lighting = L.lighting
	L.drive("speed", settings.lpSpeedOn, hum, "WalkSpeed", settings.lpSpeed)
	L.drive("jumpMode", settings.lpJumpOn, hum, "UseJumpPower", true)
	L.drive("jump", settings.lpJumpOn, hum, "JumpPower", settings.lpJump)
	L.drive("hip", settings.lpHipOn, hum, "HipHeight", settings.lpHip)
	L.drive("freeze", settings.lpFreeze, L.root(), "Anchored", true)
	L.drive("gravity", settings.lpGravityOn, workspace, "Gravity", settings.lpGravity)
	L.drive("zoom", settings.lpZoomOn, players.LocalPlayer, "CameraMaxZoomDistance", settings.lpZoom)
	L.drive("fbBrightness", settings.lpFullbright, lighting, "Brightness", 2)
	L.drive("fbShadows", settings.lpFullbright, lighting, "GlobalShadows", false)
	L.drive("fbAmbient", settings.lpFullbright, lighting, "Ambient", Color3.fromRGB(178, 178, 178))
	L.drive("fbOutdoor", settings.lpFullbright, lighting, "OutdoorAmbient", Color3.fromRGB(178, 178, 178))
	L.drive("fogEnd", settings.lpNoFog, lighting, "FogEnd", 1000000)
	L.drive("atmosphere", settings.lpNoFog, lighting:FindFirstChildOfClass("Atmosphere"), "Density", 0)
	L.drive("time", settings.lpTimeOn, lighting, "ClockTime", settings.lpTime)
	if settings.lpBhop and hum and not userInputService:GetFocusedTextBox() and userInputService:IsKeyDown(Enum.KeyCode.Space) then
		if hum.FloorMaterial ~= Enum.Material.Air then
			hum.Jump = true
		end
	end
	L.flyStep(dt)
end

function UI.lp.cameraStep()
	local cam = workspace.CurrentCamera
	UI.lp.drive("fov", settings.lpFovOn, cam, "FieldOfView", settings.lpFov)
end

function UI.lp.guard(name, fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then
		local message = name .. ": " .. tostring(err)
		if UI.lp.lastError ~= message then
			UI.lp.lastError = message
			notify("Local Player error - " .. message, "error")
		end
	end
end

function UI.lp.restoreAll()
	UI.lp.flyStop()
	local slots = {}
	for slot in pairs(UI.lp.orig) do
		slots[#slots + 1] = slot
	end
	for _, slot in ipairs(slots) do
		local entry = UI.lp.orig[slot]
		UI.lp.orig[slot] = nil
		pcall(function()
			entry.obj[entry.prop] = entry.value
		end)
	end
end

track(runService.Heartbeat:Connect(function(dt)
	UI.lp.guard("update", UI.lp.step, dt)
end))
track(runService.Stepped:Connect(function()
	UI.lp.guard("noclip", UI.lp.noclipStep)
end))
track(runService.RenderStepped:Connect(function()
	UI.lp.guard("camera", UI.lp.cameraStep)
end))
track(userInputService.JumpRequest:Connect(function()
	if settings.lpInfJump then
		local hum = UI.lp.humanoid()
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end))
pcall(function()
	local mouse = players.LocalPlayer:GetMouse()
	track(mouse.Button1Down:Connect(function()
		if settings.lpClickTp and userInputService:IsKeyDown(Enum.KeyCode.LeftControl) and mouse.Hit then
			local root = UI.lp.root()
			if root then
				root.CFrame = mouse.Hit + Vector3.new(0, 3, 0)
			end
		end
	end))
end)

track(userInputService.InputBegan:Connect(function(input, processed)
	if processed or input.KeyCode ~= Enum.KeyCode.J then return end
	local menuOpen = false
	pcall(function() menuOpen = guiService.MenuIsOpen end)
	if menuOpen then
		pcall(function() game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, players.LocalPlayer) end)
	end
end))

function UI.lp.need(what)
	local root, hum = UI.lp.root(), UI.lp.humanoid()
	if not root or not hum then
		notify("No character to " .. what, "warn")
		return nil
	end
	return root, hum
end

function UI.lp.position()
	local root = UI.lp.root()
	if not root then
		notify("No character found", "warn")
		return nil
	end
	return root.Position
end

function UI.lp.teleport(cf)
	local root = UI.lp.root()
	if not root then
		notify("No character to teleport", "warn")
		return false
	end
	root.CFrame = cf
	root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	return true
end

function UI.lp.respawnHere()
	local root, hum = UI.lp.need("respawn")
	if not root then
		return
	end
	local cf = root.CFrame
	local lp = players.LocalPlayer
	local conn
	conn = lp.CharacterAdded:Connect(function(character)
		conn:Disconnect()
		local newRoot = character:WaitForChild("HumanoidRootPart", 5)
		if newRoot then
			task.wait(0.15)
			newRoot.CFrame = cf
		end
	end)
	task.delay(12, function()
		if conn.Connected then
			conn:Disconnect()
		end
	end)
	hum.Health = 0
	notify("Respawning at your position", "info")
end

function UI.lp.spawnPoint()
	for _, object in ipairs(workspace:GetDescendants()) do
		if object:IsA("SpawnLocation") then
			return object
		end
	end
	return nil
end

function UI.lp.gotoCoords()
	local pos = UI.lp.root() and UI.lp.root().Position or Vector3.new(0, 0, 0)
	ov.modal({
		title = "Teleport To Coordinates",
		desc = "Type the X, Y and Z position you want to go to.",
		okText = "Teleport",
		okIcon = "person-teleport",
		fields = {
			{ key = "x", placeholder = "X", text = tostring(math.floor(pos.X + 0.5)) },
			{ key = "y", placeholder = "Y", text = tostring(math.floor(pos.Y + 0.5)) },
			{ key = "z", placeholder = "Z", text = tostring(math.floor(pos.Z + 0.5)) },
		},
		onSubmit = function(vals, api)
			local x, y, z = tonumber(vals.x), tonumber(vals.y), tonumber(vals.z)
			if not (x and y and z) then
				api.status("Every field needs a number", C.red)
				return false
			end
			if UI.lp.teleport(CFrame.new(x, y, z)) then
				notify("Teleported to " .. x .. ", " .. y .. ", " .. z, "success")
			end
			return true
		end,
	})
end

function UI.lp.resetAll()
	local count = 0
	if settings.lpEspTeamMode ~= "All Players" then
		setSetting("lpEspTeamMode", "All Players")
		count += 1
	end
	for _, key in ipairs(UI.lp.keys) do
		if settings[key] then
			count += 1
			setSetting(key, false)
		end
	end
	notify(count == 0 and "Nothing was turned on" or ("Turned off " .. count .. " feature(s)"), count == 0 and "info" or "success")
end

-- Player ESP overlays: client-side, respawn-safe and cleaned on player removal.
UI.lp.esp = { entries = {}, playerConnections = {}, updateClock = 0 }
function UI.lp.esp.remove(player)
	local entry = UI.lp.esp.entries[player]
	UI.lp.esp.entries[player] = nil
	if entry then
		pcall(function() entry.billboard:Destroy() end)
		pcall(function() entry.highlight:Destroy() end)
	end
end
function UI.lp.esp.attach(player, character)
	if not player or player == players.LocalPlayer or not character then return end
	UI.lp.esp.remove(player)
	local root = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 5)
	if not root or not root.Parent then return end
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "EchelonPlayerESP"
	billboard.Adornee = root
	billboard.AlwaysOnTop = false
	billboard.LightInfluence = 0
	billboard.Size = UDim2.fromOffset(190, 42)
	billboard.StudsOffset = Vector3.new(0, 3.1, 0)
	billboard.MaxDistance = settings.lpEspMaxDistance
	local label = Instance.new("TextLabel")
	label.Name = "Info"
	label.BackgroundColor3 = Color3.fromRGB(13, 16, 24)
	label.BackgroundTransparency = 0.22
	label.BorderSizePixel = 0
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamSemibold
	label.TextSize = 12
	label.TextColor3 = Color3.fromRGB(245, 247, 255)
	label.TextStrokeTransparency = 0.7
	label.Text = player.DisplayName
	label.Parent = billboard
	local labelCorner = Instance.new("UICorner")
	labelCorner.CornerRadius = UDim.new(0, 7)
	labelCorner.Parent = label
	billboard.Parent = character
	local highlight = Instance.new("Highlight")
	highlight.Name = "EchelonPlayerESPHighlight"
	highlight.Adornee = character
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.FillColor = accent()
	highlight.OutlineColor = Color3.fromRGB(230, 235, 255)
	highlight.FillTransparency = 0.82
	highlight.OutlineTransparency = 0.12
	highlight.Enabled = settings.lpEspHighlight == true
	highlight.Parent = character
	UI.lp.esp.entries[player] = { billboard = billboard, label = label, highlight = highlight, character = character }
	UI.lp.esp.refreshPlayer(player)
end
function UI.lp.esp.refreshPlayer(player)
	local entry = UI.lp.esp.entries[player]
	if not entry then return end
	local localTeam = players.LocalPlayer and players.LocalPlayer.Team
	local targetTeam = player.Team
	local teamMode = settings.lpEspTeamMode or "All Players"
	local teamVisible = true
	if teamMode == "Opponents Only" then
		teamVisible = (localTeam == nil) or (targetTeam ~= localTeam)
	elseif teamMode == "Teammates Only" then
		teamVisible = localTeam ~= nil and targetTeam == localTeam
	end
	entry.billboard.Enabled = teamVisible and (settings.lpEspName == true or settings.lpEspDistance == true)
	entry.billboard.MaxDistance = settings.lpEspMaxDistance
	entry.highlight.Enabled = teamVisible and settings.lpEspHighlight == true
	if entry.highlight and player.Team then
		entry.highlight.FillColor = player.TeamColor.Color
	end
	local bits = {}
	if teamVisible and settings.lpEspName then
		bits[#bits + 1] = player.DisplayName ~= player.Name and (player.DisplayName .. "  (" .. player.Name .. ")") or player.Name
	end
	if teamVisible and settings.lpEspDistance then
		local myRoot = UI.lp.root()
		local targetRoot = entry.character and entry.character:FindFirstChild("HumanoidRootPart")
		if myRoot and targetRoot then
			bits[#bits + 1] = tostring(math.floor((myRoot.Position - targetRoot.Position).Magnitude + 0.5)) .. " studs"
		end
	end
	entry.label.Text = table.concat(bits, "  ·  ")
end
function UI.lp.esp.refreshAll()
	for player in pairs(UI.lp.esp.entries) do UI.lp.esp.refreshPlayer(player) end
end
function UI.lp.esp.start()
	for _, player in ipairs(players:GetPlayers()) do
		if player ~= players.LocalPlayer then
			if player.Character and not UI.lp.esp.entries[player] then task.spawn(UI.lp.esp.attach, player, player.Character) end
			if not UI.lp.esp.playerConnections[player] then
				UI.lp.esp.playerConnections[player] = player.CharacterAdded:Connect(function(character)
					task.wait(0.2)
					if settings.lpEspName or settings.lpEspDistance or settings.lpEspHighlight then UI.lp.esp.attach(player, character) end
				end)
			end
		end
	end
end
track(players.PlayerAdded:Connect(function(player)
	if player == players.LocalPlayer then return end
	UI.lp.esp.playerConnections[player] = player.CharacterAdded:Connect(function(character)
		task.wait(0.2)
		if settings.lpEspName or settings.lpEspDistance or settings.lpEspHighlight then UI.lp.esp.attach(player, character) end
	end)
	if player.Character and (settings.lpEspName or settings.lpEspDistance or settings.lpEspHighlight) then
		task.spawn(UI.lp.esp.attach, player, player.Character)
	end
end))
track(players.PlayerRemoving:Connect(function(player)
	UI.lp.esp.remove(player)
	local connection = UI.lp.esp.playerConnections[player]
	if connection then connection:Disconnect() end
	UI.lp.esp.playerConnections[player] = nil
end))
track(runService.Heartbeat:Connect(function(dt)
	if not (settings.lpEspName or settings.lpEspDistance or settings.lpEspHighlight) then return end
	UI.lp.esp.updateClock += dt
	if UI.lp.esp.updateClock < 0.2 then return end
	UI.lp.esp.updateClock = 0
	UI.lp.esp.refreshAll()
end))
local function syncESP()
	if settings.lpEspName or settings.lpEspDistance or settings.lpEspHighlight then
		UI.lp.esp.start()
	else
		for player in pairs(UI.lp.esp.entries) do UI.lp.esp.remove(player) end
	end
	UI.lp.esp.refreshAll()
end
bind("lpEspName", syncESP)
bind("lpEspDistance", syncESP)
bind("lpEspHighlight", syncESP)
bind("lpEspMaxDistance", syncESP)
bind("lpEspTeamMode", syncESP)
onCleanup(function()
	for player in pairs(UI.lp.esp.entries) do UI.lp.esp.remove(player) end
	for player, connection in pairs(UI.lp.esp.playerConnections) do
		pcall(function() connection:Disconnect() end)
		UI.lp.esp.playerConnections[player] = nil
	end
end)

-- Self-only Korblox / Headless animation toggles. These never target other players.
UI.lp.cosmetic = { tracks = {}, character = nil }
function UI.lp.cosmetic.stopAll()
	for name, trackObj in pairs(UI.lp.cosmetic.tracks) do
		pcall(function() trackObj:Stop(0.2) end)
		pcall(function() trackObj:Destroy() end)
		UI.lp.cosmetic.tracks[name] = nil
	end
end
function UI.lp.cosmetic.load(character)
	UI.lp.cosmetic.stopAll()
	UI.lp.cosmetic.character = character
	local hum = character and (character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5))
	if not hum then return end
	local animator = hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5)
	if not animator then return end
	local definitions = {
		Korblox = { id = "rbxassetid://74895458261666", priority = Enum.AnimationPriority.Action3, enabled = settings.lpKorblox },
		Headless = { id = "rbxassetid://100199766676370", priority = Enum.AnimationPriority.Action4, enabled = settings.lpHeadless },
	}
	for name, data in pairs(definitions) do
		local animation = Instance.new("Animation")
		animation.AnimationId = data.id
		local ok, tr = pcall(function() return animator:LoadAnimation(animation) end)
		if ok and tr then
			tr.Priority = data.priority
			tr.Looped = true
			UI.lp.cosmetic.tracks[name] = tr
			if data.enabled then pcall(function() tr:Play(0.2) end) end
		end
		pcall(function() animation:Destroy() end)
	end
end
function UI.lp.cosmetic.sync(name, enabled)
	local tr = UI.lp.cosmetic.tracks[name]
	if not tr then
		local character = UI.lp.character()
		if character then UI.lp.cosmetic.load(character) end
		tr = UI.lp.cosmetic.tracks[name]
	end
	if tr then
		if enabled then pcall(function() if not tr.IsPlaying then tr:Play(0.2) end end)
		else pcall(function() tr:Stop(0.2) end) end
	end
end
track(players.LocalPlayer.CharacterAdded:Connect(function(character)
	task.wait(0.25)
	UI.lp.cosmetic.load(character)
end))
if players.LocalPlayer.Character then task.spawn(UI.lp.cosmetic.load, players.LocalPlayer.Character) end
bind("lpKorblox", function(v) UI.lp.cosmetic.sync("Korblox", v) end)
bind("lpHeadless", function(v) UI.lp.cosmetic.sync("Headless", v) end)
onCleanup(function() UI.lp.cosmetic.stopAll() end)

-- Camera aim assistant. Silent Aim exposes a target/position API for the user's own
-- weapon scripts; it does not hook or rewrite third-party game remotes.
do
	local Aim = { target = nil, circle = nil, stroke = nil, gui = nil, lastCamera = nil }
	UI.lp.aim = Aim
	local function aimPart(character)
		local wanted = settings.lpAimPart or "Head"
		return character and (character:FindFirstChild(wanted) or character:FindFirstChild("HumanoidRootPart"))
	end
	local function alive(player)
		if not player or player == players.LocalPlayer then return nil end
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local part = aimPart(char)
		if not hum or hum.Health <= 0 or not part then return nil end
		return char, hum, part
	end
	local function allowed(player, part)
		if settings.lpAimTeamCheck and players.LocalPlayer.Team ~= nil and player.Team == players.LocalPlayer.Team then return false end
		if settings.lpAimWallCheck then
			local cam = workspace.CurrentCamera
			if not cam then return false end
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { players.LocalPlayer.Character, cam }
			local origin = cam.CFrame.Position
			local hit = workspace:Raycast(origin, part.Position - origin, params)
			if hit and not hit.Instance:IsDescendantOf(player.Character) then return false end
		end
		return true
	end
	function Aim.getTarget()
		return Aim.target
	end
	function Aim.getAimPosition()
		local target = Aim.target
		if target then
			local char = target.Character
			local part = aimPart(char)
			if part then return part.Position end
		end
		return nil
	end
	local function ensureCircle()
		if Aim.circle and Aim.circle.Parent then return end
		local pg = players.LocalPlayer:FindFirstChildOfClass("PlayerGui") or players.LocalPlayer:WaitForChild("PlayerGui")
		local gui = Instance.new("ScreenGui")
		gui.Name = "EchelonAimOverlay"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 30
		gui.Parent = pg
		local circle = Instance.new("Frame")
		circle.Name = "FOVCircle"
		circle.AnchorPoint = Vector2.new(0.5, 0.5)
		circle.BackgroundTransparency = 1
		circle.BorderSizePixel = 0
		circle.Parent = gui
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(1, 0)
		round.Parent = circle
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 1.5
		stroke.Color = accent()
		stroke.Transparency = 0.08
		stroke.Parent = circle
		Aim.gui, Aim.circle, Aim.stroke = gui, circle, stroke
	end
	local function update(dt)
		local cam = workspace.CurrentCamera
		if not cam then return end
		if settings.lpAimFovCircle then
			ensureCircle()
			local radius = math.clamp(tonumber(settings.lpAimFov) or 160, 30, 600)
			Aim.circle.Visible = true
			Aim.circle.Size = UDim2.fromOffset(radius * 2, radius * 2)
			Aim.circle.Position = UDim2.fromOffset(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
			Aim.stroke.Color = accent()
		else
			if Aim.circle then Aim.circle.Visible = false end
		end
		local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
		local radius = math.clamp(tonumber(settings.lpAimFov) or 160, 30, 600)
		local best, bestDistance = nil, radius
		for _, player in ipairs(players:GetPlayers()) do
			local char, hum, part = alive(player)
			if char and allowed(player, part) then
				local point, visible = cam:WorldToViewportPoint(part.Position)
				if visible and point.Z > 0 then
					local distance = (Vector2.new(point.X, point.Y) - center).Magnitude
					if distance < bestDistance then best, bestDistance = player, distance end
				end
			end
		end
		Aim.target = best
		if settings.lpAimLock and best then
			local pos = Aim.getAimPosition()
			if pos then
				local goal = CFrame.lookAt(cam.CFrame.Position, pos)
				local smooth = math.clamp(tonumber(settings.lpAimSmoothness) or 0.18, 0.01, 1)
				cam.CFrame = cam.CFrame:Lerp(goal, 1 - math.pow(1 - smooth, math.max(dt, 1/240) * 60))
			end
		end
	end
	track(runService.RenderStepped:Connect(function(dt)
		local ok, err = pcall(update, dt)
		if not ok and UI.lp.lastAimError ~= tostring(err) then
			UI.lp.lastAimError = tostring(err)
			notify("Aim update error: " .. tostring(err), "error")
		end
	end))
	onCleanup(function()
		if Aim.gui then pcall(function() Aim.gui:Destroy() end) end
	end)
end

function UI.lp.build()
	local R = UI.rows
	local prevPage, prevOrder = R.page, R.order
	R.page, R.order = UI.lpMovementPage, 0
	local B = UI.build
	local num = function(unit)
		return function(v)
			return v .. unit
		end
	end

	B.section("Movement")
	B.toggle("Walk Speed", "lpSpeedOn", "Overrides how fast you walk, using the value below", { "speedometer" })
	B.slider("Walk Speed Value", "lpSpeed", 16, 300, 2, num(" studs/s"), { "speedometer" })
	B.toggle("Jump Power", "lpJumpOn", "Overrides how high you jump, using the value below", { "arrow-up-from-line" })
	B.slider("Jump Power Value", "lpJump", 50, 500, 5, num(""), { "arrow-up-from-line" })
	B.toggle("Infinite Jump", "lpInfJump", "Jump again in mid air as many times as you want", { "arrow-medium-up" })
	B.toggle("Bunny Hop", "lpBhop", "Hold Space to keep jumping every time you land", { "person-walking" })
	B.toggle("Fly", "lpFly", "Move with WASD / mobile joystick; movement follows camera direction", { "paper-airplane" })
	B.slider("Fly Speed", "lpFlySpeed", 10, 300, 5, num(" studs/s"), { "paper-airplane" })
	B.toggle("Noclip", "lpNoclip", "Walk through walls and other solid parts", { "person-circle-slash" })
	B.toggle("Click Teleport", "lpClickTp", "Hold Left Ctrl and click to teleport to the spot", { "cursor" })
	B.toggle("Freeze In Place", "lpFreeze", "Anchors your character so nothing can push you", { "pin" })
	B.toggle("Custom Gravity", "lpGravityOn", "Overrides the world gravity, using the value below", { "dual-arrows-vertical" })
	B.slider("Gravity Value", "lpGravity", 0, 400, 5, num(""), { "dual-arrows-vertical" })

	R.page, R.order = UI.lpCharacterPage, 0
	B.section("Character")
	B.toggle("Korblox Animation", "lpKorblox", "Applies the Korblox animation to your own character", "image:13705914578")
	B.toggle("Headless Animation", "lpHeadless", "Applies the Headless animation to your own character", "image:13029096417")
	B.toggle("Custom Hip Height", "lpHipOn", "Raises or lowers your character above the ground", { "ruler" })
	B.slider("Hip Height Value", "lpHip", 0, 30, 1, num(" studs"), { "ruler" })
	B.action("Full Heal", "Heal", function()
		local _, hum = UI.lp.need("heal")
		if hum then
			hum.Health = hum.MaxHealth
			notify("Health restored", "success")
		end
	end, "Sets your health back to the maximum", { "heart" })
	B.action("Sit Or Stand", "Toggle", function()
		local _, hum = UI.lp.need("move")
		if hum then
			hum.Sit = not hum.Sit
		end
	end, "Makes your character sit down or stand back up", { "person" })
	B.action("Stop Moving", "Stop", function()
		local root = UI.lp.need("stop")
		if root then
			root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
		end
	end, "Cancels all speed and spinning, useful when you get flung", { "stop-small" })
	B.action("Respawn Here", "Respawn", UI.lp.respawnHere, "Resets your character and puts the new one at the same spot", { "arrow-rotate-right" })

	R.page, R.order = UI.lpWorldPage, 0
	B.section("Camera And World")
	B.toggle("Field Of View", "lpFovOn", "Overrides the camera field of view, using the value below", { "video-camera" })
	B.slider("Field Of View Value", "lpFov", 30, 120, 1, num(" deg"), { "video-camera" })
	B.toggle("Max Zoom Distance", "lpZoomOn", "Lets the camera zoom out much further", { "binoculars" })
	B.slider("Max Zoom Value", "lpZoom", 20, 2000, 10, num(" studs"), { "binoculars" })
	B.toggle("Fullbright", "lpFullbright", "Removes shadows and darkness so everything is bright", { "flame" })
	B.toggle("No Fog", "lpNoFog", "Pushes the fog away so you can see far", { "blur" })
	B.toggle("Custom Time Of Day", "lpTimeOn", "Locks the clock to the value below", { "clock" })
	B.slider("Time Of Day Value", "lpTime", 0, 24, 0.5, function(v)
		return string.format("%02d:%02d", math.floor(v) % 24, (v % 1) * 60)
	end, { "moon" })

	B.section("Teleport")
	B.action("Rejoin Current Server", "Rejoin", function()
		local teleportService = game:GetService("TeleportService")
		local ok, err = pcall(function()
			teleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, players.LocalPlayer)
		end)
		if not ok then notify("Rejoin failed: " .. tostring(err), "error") end
	end, "Returns to this same server instance", { "refresh-cw" })
	B.action("Save Position", "Save", function()
		local root = UI.lp.need("save")
		if root then
			UI.lp.saved = root.CFrame
			local p = root.Position
			notify(string.format("Saved %d, %d, %d", p.X, p.Y, p.Z), "success")
		end
	end, "Remembers where you stand until you close the menu", { "location-pin" })
	B.action("Teleport To Saved", "Go", function()
		if not UI.lp.saved then
			notify("Save a position first", "warn")
		elseif UI.lp.teleport(UI.lp.saved) then
			notify("Teleported to the saved position", "success")
		end
	end, "Takes you back to the position you saved", { "person-teleport" })
	B.action("Teleport To Spawn", "Go", function()
		local spawn = UI.lp.spawnPoint()
		if not spawn then
			notify("This game has no spawn point", "warn")
		elseif UI.lp.teleport(spawn.CFrame + Vector3.new(0, 5, 0)) then
			notify("Teleported to the spawn", "success")
		end
	end, "Goes to the first spawn point in the game", { "house" })
	B.action("Teleport To Coordinates", "Enter", UI.lp.gotoCoords, "Type an exact X, Y and Z to go to", { "crosshairs" })
	B.action("Copy Position", "Copy", function()
		local p = UI.lp.position()
		if p then
			UI.extra.copy(string.format("Vector3.new(%.2f, %.2f, %.2f)", p.X, p.Y, p.Z), "Position")
		end
	end, "Copies your position as a Vector3 you can paste into scripts", { "chain-link" })

	R.page, R.order = UI.lpEspPage, 0
	B.section("Player ESP")
	B.choice("Team Filter", "lpEspTeamMode", {
		{ label = "All Players", value = "All Players" },
		{ label = "Opponents Only", value = "Opponents Only" },
		{ label = "Teammates Only", value = "Teammates Only" },
	}, { "users" })
	B.toggle("Name ESP", "lpEspName", "Shows player names above their characters", { "user-round" })
	B.toggle("Distance ESP", "lpEspDistance", "Displays the live distance from your character", { "ruler" })
	B.toggle("Character Highlight", "lpEspHighlight", "Adds a subtle outline and fill to other characters", { "scan-eye" })
	B.slider("ESP Max Distance", "lpEspMaxDistance", 50, 5000, 50, num(" studs"), { "maximize" })
	B.action("Refresh ESP", "Refresh", function()
		for player in pairs(UI.lp.esp.entries) do UI.lp.esp.remove(player) end
		UI.lp.esp.start()
		notify("ESP refreshed", "success")
	end, "Rebuilds ESP overlays for the current players", { "refresh-cw" })

	R.page, R.order = UI.lpAimPage, 0
	B.section("Aim Assistant")
	B.toggle("Camera Lock", "lpAimLock", "Smoothly turns your camera toward the nearest valid target inside the FOV", { "camera" })
	B.toggle("Silent Aim Mode", "lpSilentAim", "Exposes UI.lp.aim.getTarget() and getAimPosition() for your own weapon code; no remote hooks are installed", { "target" })
	B.toggle("Team Check", "lpAimTeamCheck", "Ignores players on your team", { "three-people" })
	B.toggle("Wall Check", "lpAimWallCheck", "Only selects targets visible from the camera", { "eye" })
	B.choice("Aim Part", "lpAimPart", {
		{ label = "Head", value = "Head" },
		{ label = "Upper Torso", value = "UpperTorso" },
		{ label = "Humanoid Root Part", value = "HumanoidRootPart" },
	}, { "body" })
	B.slider("Smoothness", "lpAimSmoothness", 0.01, 1, 0.01, function(v) return string.format("%.2f", v) end, { "sliders" })
	B.toggle("FOV Circle", "lpAimFovCircle", "Shows the on-screen target selection radius", { "circle-dashed" })
	B.slider("FOV Radius", "lpAimFov", 30, 600, 5, num(" px"), { "circle-dot" })

	R.page, R.order = prevPage, prevOrder
	B.section("Reset")
	B.action("Turn Everything Off", "Turn Off", UI.lp.resetAll, "Switches off every feature on this tab and restores the game values", { "x" })
	R.page, R.order = prevPage, prevOrder
end

UI.lp.build()
if UI.content then
	track(UI.content:GetPropertyChangedSignal("Visible"):Connect(updateLPMobileVisibility))
end

onCleanup(function()
	UI.lp.restoreAll()
	if lpMobileGui then pcall(function() lpMobileGui:Destroy() end) end
end)


-- ==================== ANIMATIONS TAB ====================
-- Integrated from Echelon AnimationsHub: pack catalog, one-click apply and mix.
-- Target-follow / intimate emote features from the separate emote module are
-- intentionally not embedded in this general animation-pack page.
local animPlayer = players.LocalPlayer
local animData, animOrder, animResolveCache = {}, {}, {}
local animSelected = { Idle = nil, Walk = nil, Run = nil, Jump = nil, Fall = nil, Swim = nil }
local animCatalogUrls = {
	"https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/misc/AnimationSniper.json",
	"https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/misc/AnimationSniperoffsale.json",
}
local animStatusText
local animPackList
local animMixList
local animCurrentSub = "Search"
local animSubButtons = {}
local animConfigPage, animSettingsPage, animDashboardPage

local function animClearTracks()
	local char = animPlayer and animPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	for _, trackObj in ipairs(hum:GetPlayingAnimationTracks()) do
		pcall(function() trackObj:Stop(0) end)
	end
end

local function animSet(animate, folderName, animName, assetId)
	if not assetId or assetId == 0 then return false end
	local folder = animate:FindFirstChild(folderName)
	if not folder then return false end
	local item = folder:FindFirstChild(animName)
	if item and item:IsA("Animation") then
		item.AnimationId = "rbxassetid://" .. tostring(assetId)
	else
		local created = Instance.new("Animation")
		created.Name = animName
		created.AnimationId = "rbxassetid://" .. tostring(assetId)
		created.Parent = folder
	end
	return true
end

local function animNumericId(value)
	local digits = tostring(value or ""):match("(%d+)")
	return digits and tonumber(digits) or nil
end

local function animResolveBundle(bundle)
	local cacheKey = tostring(bundle.id)
	if animResolveCache[cacheKey] then return animResolveCache[cacheKey] end
	if type(bundle.bundledItems) ~= "table" then return nil end
	local assetIds, seen = {}, {}
	local function collect(value)
		if type(value) == "table" then
			for _, child in pairs(value) do collect(child) end
		elseif type(value) == "number" or type(value) == "string" then
			local id = tonumber(value)
			if id and id > 0 and not seen[id] then
				seen[id] = true
				assetIds[#assetIds + 1] = id
			end
		end
	end
	collect(bundle.bundledItems)
	local categories = { idle = {}, walk = {}, run = {}, jump = {}, fall = {}, climb = {}, swim = {}, swimidle = {} }
	for _, assetId in ipairs(assetIds) do
		local ok, objects = pcall(function()
			return game:GetObjects("rbxassetid://" .. tostring(assetId))
		end)
		if ok and type(objects) == "table" then
			local function scan(node)
				if node:IsA("Animation") then
					local parent = node.Parent
					local category = parent and string.lower(parent.Name or "") or ""
					if categories[category] then
						local id = animNumericId(node.AnimationId)
						if id then
							table.insert(categories[category], { name = string.lower(node.Name or ""), id = id })
						end
					end
				end
				for _, child in ipairs(node:GetChildren()) do scan(child) end
			end
			for _, object in ipairs(objects) do
				pcall(scan, object)
				pcall(function() object:Destroy() end)
			end
		end
	end
	local function choose(category, preferred, index)
		local list = categories[category] or {}
		for _, item in ipairs(list) do
			if item.name == string.lower(preferred) then return item.id end
		end
		return list[index or 1] and list[index or 1].id or nil
	end
	local resolved = {
		Idle = choose("idle", "Animation1", 1),
		Idle2 = choose("idle", "Animation2", 2),
		Walk = choose("walk", "WalkAnim", 1),
		Run = choose("run", "RunAnim", 1),
		Jump = choose("jump", "JumpAnim", 1),
		Fall = choose("fall", "FallAnim", 1),
		Climb = choose("climb", "ClimbAnim", 1),
		Swim = choose("swim", "Swim", 1),
		SwimIdle = choose("swimidle", "SwimIdle", 1),
	}
	if not (resolved.Idle or resolved.Walk or resolved.Run or resolved.Jump or resolved.Fall or resolved.Swim or resolved.Climb) then
		return nil
	end
	animResolveCache[cacheKey] = resolved
	return resolved
end

local function animGetData(name)
	local entry = animData[name]
	if not entry then return nil end
	if entry._bundle then
		local resolved = animResolveBundle(entry._bundle)
		if not resolved then return nil end
		entry._bundle = nil
		for key, value in pairs(resolved) do entry[key] = value end
	end
	return entry
end

local function animApplyPack(name)
	local data = animGetData(name)
	local char = animPlayer and animPlayer.Character
	local animate = char and char:FindFirstChild("Animate")
	if not data or not animate then return false end
	animClearTracks()
	animate.Disabled = true
	task.wait(0.08)
	animSet(animate, "idle", "Animation1", data.Idle)
	animSet(animate, "idle", "Animation2", data.Idle2)
	animSet(animate, "walk", "WalkAnim", data.Walk)
	animSet(animate, "run", "RunAnim", data.Run)
	animSet(animate, "jump", "JumpAnim", data.Jump)
	animSet(animate, "fall", "FallAnim", data.Fall)
	animSet(animate, "climb", "ClimbAnim", data.Climb)
	animSet(animate, "swim", "Swim", data.Swim)
	animSet(animate, "swimidle", "SwimIdle", data.SwimIdle)
	task.wait(0.08)
	animate.Disabled = false
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function()
			hum:ChangeState(Enum.HumanoidStateType.Landed)
			task.wait(0.04)
			hum:ChangeState(Enum.HumanoidStateType.Running)
		end)
	end
	animClearTracks()
	return true
end

local function animApplyMix()
	local char = animPlayer and animPlayer.Character
	local animate = char and (char:FindFirstChild("Animate") or char:WaitForChild("Animate", 5))
	if not animate then return false end
	local resolved, any = {}, false
	for category, name in pairs(animSelected) do
		if name then
			any = true
			resolved[category] = animGetData(name)
		end
	end
	if not any then return false end
	animClearTracks()
	animate.Disabled = true
	task.wait(0.06)
	local idleData = resolved.Idle
	if idleData then
		animSet(animate, "idle", "Animation1", idleData.Idle)
		animSet(animate, "idle", "Animation2", idleData.Idle2)
		animSet(animate, "climb", "ClimbAnim", idleData.Climb)
	end
	local mappings = {
		Walk = { "walk", "WalkAnim", "Walk" },
		Run = { "run", "RunAnim", "Run" },
		Jump = { "jump", "JumpAnim", "Jump" },
		Fall = { "fall", "FallAnim", "Fall" },
	}
	for category, spec in pairs(mappings) do
		local data = resolved[category]
		if data then animSet(animate, spec[1], spec[2], data[spec[3]]) end
	end
	local swimData = resolved.Swim
	if swimData then
		animSet(animate, "swim", "Swim", swimData.Swim)
		animSet(animate, "swimidle", "SwimIdle", swimData.SwimIdle)
	end
	task.wait(0.06)
	animate.Disabled = false
	animClearTracks()
	return true
end

local function animMakeButton(parent, title, subtitle, callback, iconName)
	local btn = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 54),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.12,
		AutoButtonColor = false,
		Text = "",
	}, parent)
	corner(btn, 9)
	local iconImage
	if type(iconName) == "string" and iconName:sub(1, 7) == "bundle:" then
		local bundleId = iconName:sub(8)
		iconImage = new("ImageLabel", {
			Name = "BundleThumbnail",
			Size = UDim2.fromOffset(38, 38),
			Position = UDim2.new(0, 8, 0.5, -19),
			BackgroundTransparency = 1,
			Image = "rbxthumb://type=BundleThumbnail&id=" .. bundleId .. "&w=150&h=150",
			ScaleType = Enum.ScaleType.Fit,
		}, btn)
	else
		iconImage = UI.newLibraryImageIcon(btn, iconName or "clapperboard", 20, C.sub)
		iconImage.Position = UDim2.new(0, 13, 0.5, -10)
	end
	local textOffset = (type(iconName) == "string" and iconName:sub(1, 7) == "bundle:") and 54 or 44
	local titleLabel = new("TextLabel", {
		Position = UDim2.new(0, textOffset, 0, 7),
		Size = UDim2.new(1, -(textOffset + 12), 0, 20),
		BackgroundTransparency = 1,
		Text = title,
		TextColor3 = C.text,
		TextSize = 13,
		FontFace = sans(),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, btn)
	if subtitle then
		new("TextLabel", {
			Position = UDim2.new(0, textOffset, 0, 28),
			Size = UDim2.new(1, -(textOffset + 12), 0, 16),
			BackgroundTransparency = 1,
			Text = subtitle,
			TextColor3 = C.sub,
			TextSize = 10,
			FontFace = sans(Enum.FontWeight.Regular),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, btn)
	end
	btn.MouseButton1Click:Connect(callback)
	return btn
end

UI.animationsPage = new("Frame", {
	Name = "AnimationsPage",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Visible = false,
}, UI.pageContainer)
local animTitle = new("TextLabel", {
	Position = UDim2.new(0, 24, 0, 10),
	Size = UDim2.new(1, -48, 0, 28),
	BackgroundTransparency = 1,
	Text = "Animations",
	TextColor3 = C.text,
	TextSize = 21,
	FontFace = sans(),
	TextXAlignment = Enum.TextXAlignment.Left,
}, UI.animationsPage)
local animSubtitle = new("TextLabel", {
	Position = UDim2.new(0, 24, 0, 38),
	Size = UDim2.new(1, -48, 0, 20),
	BackgroundTransparency = 1,
	Text = "Browse animation bundles and build a custom movement mix.",
	TextColor3 = C.sub,
	TextSize = 11,
	FontFace = sans(Enum.FontWeight.Regular),
	TextXAlignment = Enum.TextXAlignment.Left,
}, UI.animationsPage)
animStatusText = new("TextLabel", {
	Position = UDim2.new(0, 24, 0, 62),
	Size = UDim2.new(1, -190, 0, 20),
	BackgroundTransparency = 1,
	Text = "Catalog: waiting to load",
	TextColor3 = C.sub,
	TextSize = 11,
	FontFace = sans(Enum.FontWeight.Regular),
	TextXAlignment = Enum.TextXAlignment.Left,
}, UI.animationsPage)
local animSubBar = new("Frame", {
	Position = UDim2.new(0, 24, 0, 88),
	Size = UDim2.new(1, -48, 0, 34),
	BackgroundTransparency = 1,
}, UI.animationsPage)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 8),
}, animSubBar)
local animBody = new("Frame", {
	Position = UDim2.new(0, 24, 0, 130),
	Size = UDim2.new(1, -48, 1, -142),
	BackgroundTransparency = 1,
}, UI.animationsPage)
local function animCreateScroll(name, visible)
	local frame = new("ScrollingFrame", {
		Name = name,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = accent(),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = visible,
	}, animBody)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, frame)
	padding(frame, 4, 8, 12, 0)
	return frame
end
animPackList = animCreateScroll("AnimationSearch", true)
animPackList.Position = UDim2.new(0, 0, 0, 42)
animPackList.Size = UDim2.new(1, 0, 1, -42)
animMixList = animCreateScroll("AnimationMix", false)
local animPackSearch = new("TextBox", {
	Name = "AnimationSearchBox",
	Position = UDim2.new(0, 0, 0, 0),
	Size = UDim2.new(1, 0, 0, 34),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.05,
	Text = "",
	PlaceholderText = "Search animations...",
	PlaceholderColor3 = C.sub,
	TextColor3 = C.text,
	TextSize = 12,
	FontFace = sans(),
	ClearTextOnFocus = false,
}, animBody)
corner(animPackSearch, 7)
local animPackFiltered, animPackRendered, animPackBatchSize = {}, 0, 15
local animRenderPackBatch
local function animSwitchSub(name)
	animCurrentSub = name
	animPackList.Visible = name == "Search"
	animPackSearch.Visible = name == "Search"
	animMixList.Visible = name == "Mix"
	if animConfigPage then animConfigPage.Visible = name == "Configs" end
	if animSettingsPage then animSettingsPage.Visible = name == "Settings" end
	if animDashboardPage then animDashboardPage.Visible = name == "Dashboard" end
	for _, btn in ipairs(animSubButtons) do
		local active = btn.Name == name
		btn.BackgroundColor3 = active and accent() or C.card
		btn.BackgroundTransparency = active and 0 or 0.3
	end
end
for _, name in ipairs({ "Dashboard", "Search", "Mix", "Configs", "Settings" }) do
	local btn = new("TextButton", {
		Name = name,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 0, 30),
		BackgroundColor3 = name == "Search" and accent() or C.card,
		BackgroundTransparency = name == "Search" and 0 or 0.3,
		AutoButtonColor = false,
		Text = "  " .. name .. "  ",
		TextColor3 = C.text,
		TextSize = 12,
		FontFace = sans(),
	}, animSubBar)
	corner(btn, 7)
	table.insert(animSubButtons, btn)
	btn.MouseButton1Click:Connect(function() animSwitchSub(name) end)
end

local function animPackMatches(query)
	local out = {}
	query = string.lower(tostring(query or ""))
	for _, name in ipairs(animOrder) do
		if query == "" or string.find(string.lower(name), query, 1, true) then
			table.insert(out, name)
		end
	end
	return out
end

animRenderPackBatch = function(reset)
	if reset then
		for _, child in ipairs(animPackList:GetChildren()) do
			if child ~= animPackSearch and child:IsA("GuiObject") and not child:IsA("UIListLayout") then child:Destroy() end
		end
		animPackRendered = 0
		animPackList.CanvasPosition = Vector2.new(0, 0)
		animPackFiltered = animPackMatches(animPackSearch.Text)
	end
	if #animPackFiltered == 0 then
		if animPackRendered == 0 then
			local msg = animMakeButton(animPackList, #animOrder == 0 and "Loading animation catalog..." or "No matching animations", "Try another search term.", function() end, "activity")
			msg.LayoutOrder = 1
			animPackRendered = -1
		end
		return
	end
	local last = math.min(animPackRendered + animPackBatchSize, #animPackFiltered)
	for index = animPackRendered + 1, last do
		local name = animPackFiltered[index]
		local entry = animData[name]
		local bundleId = entry and entry._bundleId
		local btn = animMakeButton(animPackList, name, "Tap to apply this animation bundle", function()
			local ok, result = pcall(animApplyPack, name)
			if ok and result then
				notify("Applied animation pack: " .. name, "success")
			else
				notify("Could not apply this pack. Check that your character has an Animate script.", "warn")
			end
		end, bundleId and ("bundle:" .. tostring(bundleId)) or "clapperboard")
		btn.LayoutOrder = index
	end
	animPackRendered = last
end

local function animRefreshPacks()
	animRenderPackBatch(true)
end

animPackSearch:GetPropertyChangedSignal("Text"):Connect(function()
	animRenderPackBatch(true)
end)
animPackList:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
	if animPackRendered >= 0 and animPackRendered < #animPackFiltered then
		local remaining = animPackList.AbsoluteCanvasSize.Y - (animPackList.CanvasPosition.Y + animPackList.AbsoluteSize.Y)
		if remaining < 140 then animRenderPackBatch(false) end
	end
end)

local function animRefreshMix()
	for _, child in ipairs(animMixList:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIListLayout") then child:Destroy() end
	end
	local categories = { "Idle", "Walk", "Run", "Jump", "Fall", "Swim" }
	for _, category in ipairs(categories) do
		local panel = new("Frame", {
			Size = UDim2.new(1, 0, 0, 210),
			BackgroundColor3 = C.card,
			BackgroundTransparency = 0.12,
		}, animMixList)
		corner(panel, 8)
		new("TextLabel", {
			Position = UDim2.new(0, 10, 0, 5), Size = UDim2.new(1, -20, 0, 18),
			BackgroundTransparency = 1, Text = category .. "  ·  " .. (animSelected[category] or "Not selected"),
			TextColor3 = C.text, TextSize = 11, FontFace = sans(), TextXAlignment = Enum.TextXAlignment.Left,
			Name = "SelectedLabel",
		}, panel)
		local searchBox = new("TextBox", {
			Position = UDim2.new(0, 8, 0, 27), Size = UDim2.new(1, -16, 0, 28),
			BackgroundColor3 = C.dark, BackgroundTransparency = 0.05,
			Text = "", PlaceholderText = "Search " .. category .. " animation...",
			PlaceholderColor3 = C.sub, TextColor3 = C.text, TextSize = 10, FontFace = sans(), ClearTextOnFocus = false,
		}, panel)
		corner(searchBox, 6)
		local results = new("ScrollingFrame", {
			Name = category .. "Results",
			Position = UDim2.new(0, 8, 0, 59), Size = UDim2.new(1, -16, 0, 143),
			BackgroundTransparency = 1, BorderSizePixel = 0,
			Active = true,
			ScrollingEnabled = true,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 3, ScrollBarImageColor3 = accent(),
			CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ElasticBehavior = Enum.ElasticBehavior.Never,
		}, panel)
		new("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, results)
		padding(results, 0, 4, 0, 0)
		local filteredMix, renderedMix = {}, 0
		local mixBatchSize = 15
		local function renderMixBatch(reset)
			if reset then
				for _, child in ipairs(results:GetChildren()) do
					if child:IsA("GuiObject") and not child:IsA("UIListLayout") then child:Destroy() end
				end
				results.CanvasPosition = Vector2.new(0, 0)
				filteredMix, renderedMix = {}, 0
				local query = string.lower(searchBox.Text or "")
				for _, packName in ipairs(animOrder) do
					if query == "" or string.find(string.lower(packName), query, 1, true) then
						table.insert(filteredMix, packName)
					end
				end
			end
			local last = math.min(renderedMix + mixBatchSize, #filteredMix)
			for index = renderedMix + 1, last do
				local packName = filteredMix[index]
				local choice = new("TextButton", {
					Size = UDim2.new(1, -5, 0, 34), BackgroundColor3 = C.dark,
					BackgroundTransparency = 0.05, AutoButtonColor = false,
					Text = "", TextColor3 = C.text, TextSize = 9, FontFace = sans(),
				}, results)
				corner(choice, 5)
				local packEntry = animData[packName]
				local packBundleId = packEntry and packEntry._bundleId
				if packBundleId then
					new("ImageLabel", {
						Size = UDim2.fromOffset(27, 27), Position = UDim2.new(0, 5, 0.5, -13.5),
						BackgroundTransparency = 1,
						Image = "rbxthumb://type=BundleThumbnail&id=" .. tostring(packBundleId) .. "&w=150&h=150",
						ScaleType = Enum.ScaleType.Fit,
					}, choice)
				end
				new("TextLabel", {
					Position = UDim2.new(0, 39, 0, 0), Size = UDim2.new(1, -45, 1, 0),
					BackgroundTransparency = 1, Text = packName, TextColor3 = C.text,
					TextSize = 10, FontFace = sans(), TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, choice)
				choice.MouseButton1Click:Connect(function()
					animSelected[category] = packName
					local selectedLabel = panel:FindFirstChild("SelectedLabel")
					if selectedLabel then selectedLabel.Text = category .. "  ·  " .. packName end
					local ok, applied = pcall(animApplyMix)
					if ok and applied then
						animStatusText.Text = "Mix updated: " .. category .. " → " .. packName
					else
						animStatusText.Text = "Selected " .. category .. "; character Animate script not ready yet."
					end
					searchBox.Text = ""
					renderMixBatch(true)
				end)
			end
			renderedMix = last
			if #filteredMix == 0 and renderedMix == 0 then
				new("TextLabel", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Text = "No matches", TextColor3 = C.sub, TextSize = 10, FontFace = sans() }, results)
			end
		end
		searchBox:GetPropertyChangedSignal("Text"):Connect(function() renderMixBatch(true) end)
		results:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if renderedMix < #filteredMix then
				local remaining = results.AbsoluteCanvasSize.Y - (results.CanvasPosition.Y + results.AbsoluteSize.Y)
				if remaining < 90 then renderMixBatch(false) end
			end
		end)
		renderMixBatch(true)
	end
	animMakeButton(animMixList, "Clear Mix", "Remove all six movement selections", function()
		for category in pairs(animSelected) do animSelected[category] = nil end
		animRefreshMix()
	end, "x")
end

local function animLoadCatalog()
	animStatusText.Text = "Catalog: downloading animation lists..."
	local byId = {}
	for _, url in ipairs(animCatalogUrls) do
		local ok, decoded = pcall(function()
			local body = game:HttpGet(url)
			if type(body) ~= "string" or body == "" then error("Empty catalog response") end
			return httpService:JSONDecode(body)
		end)
		if ok and type(decoded) == "table" then
			local items = decoded.data or decoded
			if type(items) == "table" then
				for _, item in pairs(items) do
					if type(item) == "table" then
						local id = tonumber(item.id)
						if id and id > 0 and type(item.bundledItems) == "table" and not byId[id] then
							byId[id] = { id = id, name = tostring(item.name or ("Animation_" .. id)), bundledItems = item.bundledItems }
						end
					end
				end
			end
		end
	end
	animData, animOrder = {}, {}
	local usedNames = {}
	for id, bundle in pairs(byId) do
		local name = bundle.name
		if usedNames[name] then name = name .. " [" .. tostring(id) .. "]" end
		usedNames[name] = true
		animData[name] = { _bundle = bundle, _bundleId = id }
		table.insert(animOrder, name)
	end
	table.sort(animOrder, function(a, b) return string.lower(a) < string.lower(b) end)
	animStatusText.Text = #animOrder > 0 and ("Catalog: " .. tostring(#animOrder) .. " animation packs available · loads 15 at a time") or "Catalog: unavailable — check HTTP access and try again"
	animRefreshPacks()
	animRefreshMix()
end

-- Config manager, dashboard and action settings from the original animation hub.
animConfigPage = animCreateScroll("AnimationConfigs", false)
animSettingsPage = animCreateScroll("AnimationSettings", false)
animDashboardPage = animCreateScroll("AnimationDashboard", false)

local animConfigFolder = "EchelonAnimConfigs"
local animConfigHasFS = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
local function animSafeConfigName(raw)
	local name = tostring(raw or ""):gsub("%c", ""):gsub("[^%w_%- ]", ""):gsub("%s+", "_")
	return name:sub(1, 36)
end
local function animEnsureConfigFolder()
	if not animConfigHasFS then return false end
	pcall(function()
		if type(makefolder) == "function" and (type(isfolder) ~= "function" or not isfolder(animConfigFolder)) then
			makefolder(animConfigFolder)
		end
	end)
	return true
end
local function animSaveConfig(name)
	name = animSafeConfigName(name)
	if not animConfigHasFS or name == "" then return false end
	animEnsureConfigFolder()
	return pcall(function()
		writefile(animConfigFolder .. "/" .. name .. ".json", httpService:JSONEncode(animSelected))
	end)
end
local function animLoadConfig(name)
	name = animSafeConfigName(name)
	if not animConfigHasFS or name == "" then return nil end
	local path = animConfigFolder .. "/" .. name .. ".json"
	local ok, raw = pcall(function()
		if isfile(path) then return readfile(path) end
	end)
	if not ok or type(raw) ~= "string" then return nil end
	local decodedOk, decoded = pcall(function() return httpService:JSONDecode(raw) end)
	return decodedOk and type(decoded) == "table" and decoded or nil
end
local function animListConfigs()
	local names = {}
	if not animConfigHasFS or type(listfiles) ~= "function" then return names end
	animEnsureConfigFolder()
	pcall(function()
		for _, path in ipairs(listfiles(animConfigFolder) or {}) do
			local name = tostring(path):match("([^/\\]+)%.json$")
			if name then table.insert(names, name) end
		end
	end)
	table.sort(names)
	return names
end
local function animDeleteConfig(name)
	name = animSafeConfigName(name)
	if not animConfigHasFS or type(delfile) ~= "function" or name == "" then return false end
	local path = animConfigFolder .. "/" .. name .. ".json"
	return pcall(function() if isfile(path) then delfile(path) end end)
end

local configNameBox = new("TextBox", {
	Size = UDim2.new(1, 0, 0, 34),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.08,
	Text = "",
	PlaceholderText = "Config name...",
	PlaceholderColor3 = C.sub,
	TextColor3 = C.text,
	TextSize = 12,
	FontFace = sans(),
	ClearTextOnFocus = false,
}, animConfigPage)
corner(configNameBox, 7)
local configStatus = new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 22),
	BackgroundTransparency = 1,
	Text = animConfigHasFS and "Save or load your animation mix." or "Executor filesystem support is unavailable.",
	TextColor3 = C.sub,
	TextSize = 10,
	FontFace = sans(Enum.FontWeight.Regular),
	TextXAlignment = Enum.TextXAlignment.Left,
}, animConfigPage)
local configListFrame = new("Frame", {
	Size = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
}, animConfigPage)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) }, configListFrame)
local function animRefreshConfigList()
	for _, child in ipairs(configListFrame:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIListLayout") then child:Destroy() end
	end
	local names = animListConfigs()
	if #names == 0 then
		animMakeButton(configListFrame, "No saved configs", "Save a mix to create your first config.", function() end, "folder")
		return
	end
	for _, name in ipairs(names) do
		animMakeButton(configListFrame, name, "Tap to select this config", function()
			configNameBox.Text = name
			configStatus.Text = "Selected: " .. name
		end, "folder")
	end
end
animMakeButton(animConfigPage, "Save Current Mix", "Save the six movement selections", function()
	local name = animSafeConfigName(configNameBox.Text)
	local ok = animSaveConfig(name)
	configStatus.Text = ok and ("Saved: " .. name) or "Save failed — check filesystem support and name."
	animRefreshConfigList()
end, "save")
animMakeButton(animConfigPage, "Load Selected Config", "Load the config name entered above", function()
	local data = animLoadConfig(configNameBox.Text)
	if not data then
		configStatus.Text = "Could not load that config."
		return
	end
	for category in pairs(animSelected) do
		local value = data[category]
		animSelected[category] = type(value) == "string" and value or nil
	end
	animRefreshMix()
	local appliedOk, applied = pcall(animApplyMix)
	configStatus.Text = appliedOk and applied and "Config loaded and applied." or "Config loaded; choose a movement animation to apply the mix."
end, "folder-open")
animMakeButton(animConfigPage, "Delete Selected Config", "Delete the config name entered above", function()
	local ok = animDeleteConfig(configNameBox.Text)
	configStatus.Text = ok and "Config deleted." or "Delete failed."
	animRefreshConfigList()
end, "trash")
animMakeButton(animConfigPage, "Refresh Config List", "Rescan saved config files", animRefreshConfigList, "refresh-cw")
animRefreshConfigList()

animMakeButton(animSettingsPage, "Stop All Animations", "Stop currently playing character animation tracks", function()
	animClearTracks()
	notify("Stopped character animations", "success")
end, "circle-stop")
animMakeButton(animSettingsPage, "Clear Mix Selections", "Clear all six movement categories", function()
	for category in pairs(animSelected) do animSelected[category] = nil end
	animRefreshMix()
	notify("Mix selections cleared", "info")
end, "x")

animMakeButton(animDashboardPage, "Animation Search", "Search and apply animation bundles", function()
	animSwitchSub("Search")
end, "clapperboard")
animMakeButton(animDashboardPage, "Custom Animation Mix", "Choose separate packs for each movement category", function()
	animSwitchSub("Mix")
end, "sliders-horizontal")
animMakeButton(animDashboardPage, "Config Manager", "Save, load and delete your animation mixes", function()
	animSwitchSub("Configs")
end, "folder")
animMakeButton(animDashboardPage, "Animation Status", "Catalog status and pack count", function()
	notify("Animation catalog: " .. tostring(#animOrder) .. " pack(s)", "info")
end, "activity")

local animRefreshButton = new("TextButton", {
	Position = UDim2.new(1, -154, 0, 60),
	Size = UDim2.new(0, 130, 0, 28),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.08,
	AutoButtonColor = false,
	Text = "Refresh Catalog",
	TextColor3 = C.text,
	TextSize = 11,
	FontFace = sans(),
}, UI.animationsPage)
corner(animRefreshButton, 7)
local animRefreshIcon = UI.newLibraryImageIcon(animRefreshButton, "cloud-download", 14, C.sub)
animRefreshIcon.Position = UDim2.new(0, 8, 0.5, -7)
animRefreshButton.TextXAlignment = Enum.TextXAlignment.Center
animRefreshButton.MouseButton1Click:Connect(function()
	task.spawn(function()
		local ok, err = pcall(animLoadCatalog)
		if not ok then
			animStatusText.Text = "Catalog: error — " .. tostring(err)
			notify("Animation catalog could not be loaded", "error")
		end
	end)
end)
animRefreshMix()
animSwitchSub("Dashboard")
task.spawn(function()
	local ok, err = pcall(animLoadCatalog)
	if not ok then
		animStatusText.Text = "Catalog: error — " .. tostring(err)
	end
end)


-- ==================== CUSTOM EMOTES TAB ====================
-- Loads the name/asset catalog from the supplied GitHub raw file.
local CUSTOM_EMOTES_URL = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/misc/Custom-emotes.lua"
local customEmoteEntries, customEmoteTracks = {}, {}
local customEmoteCurrentTrack, customEmoteCurrentName
local customEmoteStatus, customEmoteList, customEmoteSearch
local customEmoteTouchConnections = {}
local customEmoteCharacterConnection

UI.customEmotesPage = new("Frame", {
	Name = "CustomEmotesPage",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Visible = false,
}, UI.pageContainer)

local customEmoteTitle = new("TextLabel", {
	Position = UDim2.new(0, 24, 0, 10),
	Size = UDim2.new(1, -48, 0, 28),
	BackgroundTransparency = 1,
	Text = "Custom Emotes",
	TextColor3 = C.text,
	TextSize = 21,
	FontFace = sans(),
	TextXAlignment = Enum.TextXAlignment.Left,
}, UI.customEmotesPage)

new("TextLabel", {
	Position = UDim2.new(0, 24, 0, 38),
	Size = UDim2.new(1, -48, 0, 20),
	BackgroundTransparency = 1,
	Text = "Play custom emotes. Movement will stop the current emote.",
	TextColor3 = C.sub,
	TextSize = 11,
	FontFace = sans(Enum.FontWeight.Regular),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, UI.customEmotesPage)

customEmoteStatus = new("TextLabel", {
	Position = UDim2.new(0, 24, 0, 64),
	Size = UDim2.new(1, -48, 0, 18),
	BackgroundTransparency = 1,
	Text = "Catalog: waiting to load",
	TextColor3 = C.sub,
	TextSize = 11,
	FontFace = sans(Enum.FontWeight.Regular),
	TextXAlignment = Enum.TextXAlignment.Left,
}, UI.customEmotesPage)

customEmoteSearch = new("TextBox", {
	Name = "CustomEmoteSearch",
	Position = UDim2.new(0, 24, 0, 90),
	Size = UDim2.new(1, -48, 0, 34),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.05,
	Text = "",
	PlaceholderText = "Search emotes...",
	PlaceholderColor3 = C.sub,
	TextColor3 = C.text,
	TextSize = 12,
	FontFace = sans(),
	ClearTextOnFocus = false,
}, UI.customEmotesPage)
corner(customEmoteSearch, 7)
padding(customEmoteSearch, 0, 10, 0, 10)

local customEmoteStop = new("TextButton", {
	Position = UDim2.new(1, -112, 0, 132),
	Size = UDim2.fromOffset(88, 28),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.05,
	AutoButtonColor = false,
	Text = "Stop Emote",
	TextColor3 = C.text,
	TextSize = 11,
	FontFace = sans(),
}, UI.customEmotesPage)
corner(customEmoteStop, 7)

customEmoteList = new("ScrollingFrame", {
	Name = "CustomEmoteList",
	Position = UDim2.new(0, 24, 0, 168),
	Size = UDim2.new(1, -48, 1, -180),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = accent(),
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, UI.customEmotesPage)
new("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 8),
}, customEmoteList)
padding(customEmoteList, 4, 8, 12, 0)

local function customEmoteStopPlayback(reason)
	if customEmoteCurrentTrack then
		pcall(function() customEmoteCurrentTrack:Stop(0.12) end)
		pcall(function() customEmoteCurrentTrack:Destroy() end)
		customEmoteCurrentTrack = nil
	end
	customEmoteCurrentName = nil
	if customEmoteStatus and customEmoteStatus.Parent then
		customEmoteStatus.Text = reason or "Ready — choose an emote"
	end
end

local function customEmoteDisconnectTouches()
	for _, connection in ipairs(customEmoteTouchConnections) do
		pcall(function() connection:Disconnect() end)
	end
	table.clear(customEmoteTouchConnections)
end

-- Emotes are no longer cancelled by another player's character touching yours.
-- Movement-based cancellation remains in customEmotePlay's Heartbeat monitor.
local function customEmoteBindCharacter(character)
	customEmoteDisconnectTouches()
end

local function customEmotePlay(entry)
	local player = players.LocalPlayer
	local character = player and player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		customEmoteStatus.Text = "Cannot play — character is not ready"
		return
	end
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	customEmoteStopPlayback()
	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://" .. tostring(entry.id)
	local ok, loadedTrack = pcall(function()
		return animator:LoadAnimation(animation)
	end)
	animation:Destroy()
	if not ok or not loadedTrack then
		customEmoteStatus.Text = "Could not load: " .. entry.name
		return
	end

	loadedTrack.Priority = Enum.AnimationPriority.Action
	loadedTrack.Looped = true
	customEmoteCurrentTrack = loadedTrack
	customEmoteCurrentName = entry.name
	local played, playError = pcall(function() loadedTrack:Play(0.12, 1, 1) end)
	if not played then
		customEmoteStopPlayback("Playback failed: " .. tostring(playError))
		return
	end
	customEmoteStatus.Text = "Playing: " .. entry.name .. "  ·  move or get touched to stop"

	-- Roblox-like emote behavior: stop when the character starts moving or enters
	-- a movement state. The monitor is disconnected automatically on stop/cleanup.
	local monitor
	monitor = runService.Heartbeat:Connect(function()
		if not running or not customEmoteCurrentTrack or customEmoteCurrentTrack ~= loadedTrack then
			if monitor then monitor:Disconnect() end
			return
		end
		if not character.Parent or humanoid.Health <= 0 then
			customEmoteStopPlayback("Stopped — character unavailable")
			if monitor then monitor:Disconnect() end
			return
		end
		local state = humanoid:GetState()
		local movingState = state == Enum.HumanoidStateType.Jumping
			or state == Enum.HumanoidStateType.Freefall
			or state == Enum.HumanoidStateType.Climbing
			or state == Enum.HumanoidStateType.Swimming
			or state == Enum.HumanoidStateType.Seated
		if humanoid.MoveDirection.Magnitude > 0.05 or movingState then
			customEmoteStopPlayback("Stopped — movement detected")
			if monitor then monitor:Disconnect() end
			return
		end
		if not loadedTrack.IsPlaying then
			customEmoteStopPlayback("Emote ended")
			if monitor then monitor:Disconnect() end
		end
	end)
	table.insert(customEmoteTracks, loadedTrack)
end

local function customEmoteRender()
	for _, child in ipairs(customEmoteList:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
	local query = string.lower(customEmoteSearch.Text or "")
	local shown = 0
	for _, entry in ipairs(customEmoteEntries) do
		if query == "" or string.find(string.lower(entry.name), query, 1, true) then
			shown += 1
			animMakeButton(customEmoteList, entry.name, "Animation ID: " .. tostring(entry.id), function()
				customEmotePlay(entry)
			end, "activity")
		end
	end
	if shown == 0 then
		animMakeButton(customEmoteList, "No emotes found", "Try another search or refresh the catalog.", function() end, "search")
	end
end

local function customEmoteLoadCatalog()
	customEmoteStatus.Text = "Catalog: downloading..."
	local ok, raw = pcall(function() return game:HttpGet(CUSTOM_EMOTES_URL) end)
	if not ok or type(raw) ~= "string" or raw == "" then
		customEmoteStatus.Text = "Catalog: download failed — check HTTP access"
		return
	end
	local parsed, seen = {}, {}
	for line in raw:gmatch("[^\r\n]+") do
		local name, id = line:match("^%s*(.-)%s*:%s*(%d+)%s*$")
		if name and name ~= "" and id then
			local numericId = tonumber(id)
			if numericId and numericId > 0 and not seen[numericId] then
				seen[numericId] = true
				table.insert(parsed, { name = name, id = numericId })
			end
		end
	end
	customEmoteEntries = parsed
	customEmoteStatus.Text = "Catalog: " .. tostring(#parsed) .. " emotes loaded"
	customEmoteRender()
end

customEmoteSearch:GetPropertyChangedSignal("Text"):Connect(customEmoteRender)
customEmoteStop.MouseButton1Click:Connect(function()
	customEmoteStopPlayback("Stopped manually")
end)
track(players.LocalPlayer.CharacterAdded:Connect(function(character)
	customEmoteStopPlayback("Character respawned — choose an emote")
	task.defer(customEmoteBindCharacter, character)
end))
if players.LocalPlayer.Character then
	task.defer(customEmoteBindCharacter, players.LocalPlayer.Character)
end
track(runService.Heartbeat:Connect(function()
	if customEmoteCurrentTrack and not customEmoteCurrentTrack.IsPlaying then
		customEmoteStopPlayback("Emote stopped")
	end
end))
onCleanup(function()
	customEmoteStopPlayback("Stopped — Echelon OS closed")
	customEmoteDisconnectTouches()
end)

local customEmoteRefresh = new("TextButton", {
	Position = UDim2.new(1, -112, 0, 62),
	Size = UDim2.fromOffset(88, 22),
	BackgroundTransparency = 1,
	AutoButtonColor = false,
	Text = "Refresh",
	TextColor3 = accent(),
	TextSize = 11,
	FontFace = sans(),
}, UI.customEmotesPage)
customEmoteRefresh.MouseButton1Click:Connect(function()
	task.spawn(function()
		customEmoteLoadCatalog()
	end)
end)

task.spawn(customEmoteLoadCatalog)
-- ================== END CUSTOM EMOTES TAB ==================


-- ==================== GAME RECOGNITION / GAME HUB TAB ====================
-- Reads the supported-game table from the user's loader.lua, detects PlaceId,
-- displays the game metadata, then runs that game's remote script.
-- Compatible game scripts may mount their UI into _G.EchelonGameTabContent.
local GAME_LOADER_URL = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/game/loader.lua"
local gameHubEntries = {}
local gameHubPage, gameHubHeader, gameHubIcon, gameHubName, gameHubShort, gameHubStatus
local gameHubContent, gameHubLoadButton
local gameHubCurrentEntry
local gameHubRunToken = 0
local gameHubTabButton

gameHubPage = new("Frame", {
	Name = "GameRecognitionPage",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Visible = false,
}, UI.pageContainer)

gameHubHeader = new("Frame", {
	Name = "DetectedGameHeader",
	Position = UDim2.new(0, 16, 0, 10),
	Size = UDim2.new(1, -32, 0, 76),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.08,
	BorderSizePixel = 0,
}, gameHubPage)
corner(gameHubHeader, 10)

gameHubIcon = new("ImageLabel", {
	Name = "GameIcon",
	Position = UDim2.fromOffset(10, 9),
	Size = UDim2.fromOffset(58, 58),
	BackgroundColor3 = C.panel or C.card,
	BackgroundTransparency = 0.1,
	Image = "",
	ScaleType = Enum.ScaleType.Fit,
}, gameHubHeader)
corner(gameHubIcon, 9)

gameHubName = new("TextLabel", {
	Name = "GameName",
	Position = UDim2.new(0, 78, 0, 13),
	Size = UDim2.new(1, -90, 0, 25),
	BackgroundTransparency = 1,
	Text = "Detecting game...",
	TextColor3 = C.text,
	TextSize = 16,
	FontFace = sans(),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, gameHubHeader)

gameHubShort = new("TextLabel", {
	Name = "GameShortName",
	Position = UDim2.new(0, 78, 0, 40),
	Size = UDim2.new(1, -90, 0, 18),
	BackgroundTransparency = 1,
	Text = "Echelon Game Recognition",
	TextColor3 = C.sub,
	TextSize = 11,
	FontFace = sans(Enum.FontWeight.Regular),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, gameHubHeader)

local gameHubNotice = new("TextLabel", {
	Name = "EchelonNotice",
	Position = UDim2.new(0, 16, 0, 94),
	Size = UDim2.new(1, -32, 0, 34),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.12,
	BorderSizePixel = 0,
	Text = "Games listed here are curated by Echelon.",
	TextColor3 = C.sub,
	TextSize = 11,
	FontFace = sans(Enum.FontWeight.Medium),
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Center,
	TextWrapped = true,
}, gameHubPage)
corner(gameHubNotice, 8)

gameHubStatus = new("TextLabel", {
	Name = "GameLoadStatus",
	Position = UDim2.new(0, 18, 0, 139),
	Size = UDim2.new(1, -36, 0, 20),
	BackgroundTransparency = 1,
	Text = "Checking supported games...",
	TextColor3 = C.sub,
	TextSize = 11,
	FontFace = sans(Enum.FontWeight.Regular),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, gameHubPage)

gameHubLoadButton = new("TextButton", {
	Name = "LoadGameScript",
	Position = UDim2.new(0, 16, 0, 164),
	Size = UDim2.new(1, -32, 0, 42),
	BackgroundColor3 = accent(),
	BackgroundTransparency = 0,
	AutoButtonColor = false,
	Text = "▶   LOAD GAME SCRIPT",
	TextColor3 = C.text,
	TextSize = 13,
	FontFace = sans(Enum.FontWeight.Bold),
	Visible = false,
}, gameHubPage)
corner(gameHubLoadButton, 10)
new("UIStroke", { Color = C.sub, Transparency = 0.72, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, gameHubLoadButton)
gameHubLoadButton.MouseEnter:Connect(function()
	if gameHubLoadButton.Active then gameHubLoadButton.BackgroundColor3 = accent():Lerp(C.text, 0.08) end
end)
gameHubLoadButton.MouseLeave:Connect(function()
	gameHubLoadButton.BackgroundColor3 = accent()
end)

gameHubContent = new("Frame", {
	Name = "GameScriptContainer",
	Position = UDim2.new(0, 16, 0, 216),
	Size = UDim2.new(1, -32, 1, -228),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.94,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, gameHubPage)
corner(gameHubContent, 8)

-- Public mount point for game scripts that have been adapted for Echelon's
-- embedded page. Unadapted legacy scripts may still create their own GUI.
_G.EchelonGameTabContent = gameHubContent
_G.EchelonGameTabPage = gameHubPage

local gameHubEmptyState = new("TextLabel", {
	Name = "GameHubEmptyState",
	Size = UDim2.new(1, -28, 1, -28),
	Position = UDim2.fromOffset(14, 14),
	BackgroundTransparency = 1,
	Text = "Supported game detected.\nPress LOAD SCRIPT when you're ready.",
	TextColor3 = C.sub,
	TextSize = 12,
	FontFace = sans(Enum.FontWeight.Medium),
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Center,
}, gameHubContent)

local function gameHubSetStatus(message, isError)
	if gameHubStatus and gameHubStatus.Parent then
		gameHubStatus.Text = tostring(message)
		gameHubStatus.TextColor3 = isError and Color3.fromRGB(235, 105, 105) or C.sub
	end
end

local function gameHubClearContent()
	for _, child in ipairs(gameHubContent:GetChildren()) do
		if child ~= gameHubEmptyState then
			child:Destroy()
		end
	end
end

local function gameHubFetch(url)
	local requestFn = request or http_request or (syn and syn.request)
	for attempt = 1, 3 do
		local ok, body = pcall(function()
			return game:HttpGet(url)
		end)
		if ok and type(body) == "string" and #body > 0 then
			return body
		end
		-- Fallback for executors where game:HttpGet is intermittently unavailable.
		if type(requestFn) == "function" then
			local reqOk, response = pcall(function()
				return requestFn({ Url = url, Method = "GET" })
			end)
			if reqOk and type(response) == "table" then
				local statusCode = tonumber(response.StatusCode or response.Status)
				local responseBody = response.Body or response.body
				if (statusCode == nil or statusCode == 200) and type(responseBody) == "string" and #responseBody > 0 then
					return responseBody
				end
			end
		end
		if attempt < 3 then task.wait(0.35 * attempt) end
	end
	return nil
end

local function gameHubExtractGames(loaderSource)
	local startAt = loaderSource:find("local%s+GAMES%s*=")
	if not startAt then return nil, "GAMES table was not found in loader.lua" end
	local openAt = loaderSource:find("{", startAt, true)
	if not openAt then return nil, "GAMES table is malformed" end

	local depth, quote, escaped = 0, nil, false
	local closeAt
	for i = openAt, #loaderSource do
		local ch = loaderSource:sub(i, i)
		if quote then
			if escaped then
				escaped = false
			elseif ch == "\\" then
				escaped = true
			elseif ch == quote then
				quote = nil
			end
		else
			if ch == '"' or ch == "'" then
				quote = ch
			elseif ch == "{" then
				depth += 1
			elseif ch == "}" then
				depth -= 1
				if depth == 0 then
					closeAt = i
					break
				end
			end
		end
	end
	if not closeAt then return nil, "GAMES table is incomplete" end

	local expression = "return " .. loaderSource:sub(openAt, closeAt)
	local compiler = loadstring or load
	if type(compiler) ~= "function" then
		return nil, "Lua compiler is unavailable"
	end
	local chunk, compileError = compiler(expression)
	if not chunk then return nil, compileError end
	local ok, entries = pcall(chunk)
	if not ok or type(entries) ~= "table" then
		return nil, "Could not read supported-game list"
	end
	return entries
end

local function gameHubFindCurrentGame(entries)
	local currentPlaceId = tonumber(game.PlaceId)
	local currentUniverseId = tonumber(game.GameId)
	for _, entry in ipairs(entries) do
		if type(entry) == "table" then
			local entryId = tonumber(entry.id)
			if entryId and (entryId == currentPlaceId or (currentUniverseId and currentUniverseId ~= 0 and entryId == currentUniverseId)) then
				return entry
			end
			if type(entry.ids) == "table" then
				for _, supportedId in ipairs(entry.ids) do
					local id = tonumber(supportedId)
					if id and (id == currentPlaceId or (currentUniverseId and currentUniverseId ~= 0 and id == currentUniverseId)) then
						return entry
					end
				end
			end
		end
	end
	return nil
end

local function gameHubSetTabName(name)
	if gameHubTabButton then
		local label = gameHubTabButton:FindFirstChild("TabLabel")
		if label and label:IsA("TextLabel") then
			label.Text = tostring(name)
			local width = 76
			pcall(function()
				width = textService:GetTextSize(tostring(name), 15, Enum.Font.GothamMedium, Vector2.new(500, 30)).X
			end)
			gameHubTabButton.Size = UDim2.new(0, math.ceil(width) + 54, 1, 0)
		end
		local icon = gameHubTabButton:FindFirstChildOfClass("ImageLabel")
		if icon and gameHubIcon then
			icon.Image = gameHubIcon.Image
			icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
		end
	end
end

local function gameHubExecuteCurrentGame()
	local found = gameHubCurrentEntry
	if not found then
		gameHubSetStatus("No supported game detected.", true)
		return
	end
	if type(found.url) ~= "string" or found.url == "" then
		gameHubSetStatus("Game found, but no script URL is configured.", true)
		return
	end

	gameHubLoadButton.Text = "LOADING..."
	gameHubLoadButton.Active = false
	gameHubLoadButton.AutoButtonColor = false
	gameHubSetStatus("Downloading " .. tostring(found.name or "game") .. " script...", false)

	local thisRun = gameHubRunToken
	task.spawn(function()
		local gameSource = gameHubFetch(found.url)
		if thisRun ~= gameHubRunToken then return end
		if not gameSource then
			gameHubSetStatus("Script could not be downloaded. Try again.", true)
			gameHubLoadButton.Text = "TRY LOAD AGAIN"
			gameHubLoadButton.Active = true
			return
		end

		local compiler = loadstring or load
		if type(compiler) ~= "function" then
			gameHubSetStatus("Script execution is unavailable in this executor.", true)
			gameHubLoadButton.Text = "TRY LOAD AGAIN"
			gameHubLoadButton.Active = true
			return
		end
		local chunk, compileError = compiler(gameSource)
		if not chunk then
			gameHubSetStatus("Script compile error: " .. tostring(compileError), true)
			gameHubLoadButton.Text = "TRY LOAD AGAIN"
			gameHubLoadButton.Active = true
			return
		end

		gameHubClearContent()
		gameHubSetStatus("Starting " .. tostring(found.name or "game") .. "...", false)
		local ok, runtimeError = pcall(chunk)
		if thisRun ~= gameHubRunToken then return end
		if not ok then
			gameHubSetStatus("Script error: " .. tostring(runtimeError), true)
			gameHubLoadButton.Text = "TRY LOAD AGAIN"
			gameHubLoadButton.Active = true
			return
		end
		gameHubSetStatus(tostring(found.name or "Game") .. " loaded.", false)
		gameHubLoadButton.Text = "LOADED"
		gameHubLoadButton.Active = false
	end)
end

local function gameHubBuildSupportedList(entries)
	gameHubClearContent()
	gameHubEmptyState.Visible = false
	gameHubLoadButton.Visible = false

	local list = new("ScrollingFrame", {
		Name = "SupportedGamesList",
		Size = UDim2.new(1, -12, 1, -12),
		Position = UDim2.fromOffset(6, 6),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = accent(),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, gameHubContent)

	local layout = new("UIListLayout", {
		Padding = UDim.new(0, 7),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, list)

	local rows, seen = 0, {}
	for _, entry in ipairs(entries or {}) do
		if type(entry) == "table" then
			local ids = {}
			if tonumber(entry.id) then table.insert(ids, tonumber(entry.id)) end
			if type(entry.ids) == "table" then
				for _, rawId in ipairs(entry.ids) do
					local id = tonumber(rawId)
					if id then table.insert(ids, id) end
				end
			end
			for _, placeId in ipairs(ids) do
				local uniqueKey = tostring(placeId)
				if not seen[uniqueKey] then
					seen[uniqueKey] = true
					rows += 1
					local row = new("Frame", {
						Name = "SupportedGame_" .. uniqueKey,
						Size = UDim2.new(1, -4, 0, 56),
						BackgroundColor3 = C.panel or C.card,
						BackgroundTransparency = 0.08,
						BorderSizePixel = 0,
						LayoutOrder = rows,
					}, list)
					corner(row, 8)

					local gameName = "Loading Roblox game name..."
					local gameIcon = new("ImageLabel", {
						Name = "GameIcon",
						Position = UDim2.fromOffset(8, 9),
						Size = UDim2.fromOffset(38, 38),
						BackgroundColor3 = C.panel or C.card,
						BackgroundTransparency = 0.05,
						BorderSizePixel = 0,
						Image = "",
						ScaleType = Enum.ScaleType.Crop,
					}, row)
					corner(gameIcon, 7)
					local nameLabel = new("TextLabel", {
						Name = "GameName",
						Position = UDim2.new(0, 54, 0, 9),
						Size = UDim2.new(1, -146, 0, 20),
						BackgroundTransparency = 1,
						Text = gameName,
						TextColor3 = C.text,
						TextSize = 12,
						FontFace = sans(Enum.FontWeight.SemiBold),
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
					}, row)
					local idLabel = new("TextLabel", {
						Name = "PlaceId",
						Position = UDim2.new(0, 54, 0, 30),
						Size = UDim2.new(1, -146, 0, 15),
						BackgroundTransparency = 1,
						Text = "Place ID: " .. uniqueKey,
						TextColor3 = C.sub,
						TextSize = 10,
						FontFace = sans(Enum.FontWeight.Regular),
						TextXAlignment = Enum.TextXAlignment.Left,
					}, row)

					-- Resolve PlaceId to UniverseId, then load the official Roblox game icon.
					task.spawn(function()
						local details = gameHubFetch("https://apis.roblox.com/universes/v1/places/" .. uniqueKey .. "/universe")
						if not details or not gameIcon.Parent then return end
						local decodeOk, decoded = pcall(function()
							return game:GetService("HttpService"):JSONDecode(details)
						end)
						local universeId = decodeOk and type(decoded) == "table" and tonumber(decoded.universeId)
						if universeId and gameIcon.Parent then
							gameIcon.Image = "rbxthumb://type=GameIcon&id=" .. tostring(universeId) .. "&w=150&h=150"
						end
					end)

					local joinButton = new("TextButton", {
						Name = "JoinGame",
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -8, 0.5, 0),
						Size = UDim2.fromOffset(86, 34),
						BackgroundColor3 = accent(),
						BorderSizePixel = 0,
						AutoButtonColor = false,
						Text = "JOIN  ›",
						TextColor3 = C.text,
						TextSize = 12,
						FontFace = sans(Enum.FontWeight.Bold),
					}, row)
					corner(joinButton, 9)
					local joinStroke = new("UIStroke", { Color = C.sub, Transparency = 0.78, Thickness = 1 }, joinButton)
					joinButton.MouseEnter:Connect(function()
						if joinButton.Active then
							joinButton.BackgroundColor3 = accent():Lerp(C.text, 0.08)
							joinStroke.Transparency = 0.08
						end
					end)
					joinButton.MouseLeave:Connect(function()
						joinButton.BackgroundColor3 = accent()
						joinStroke.Transparency = 0.35
					end)

					-- Fetch the official Roblox experience name for this exact PlaceId.
					task.spawn(function()
						local okInfo, info = pcall(function()
							return game:GetService("MarketplaceService"):GetProductInfo(placeId)
						end)
						if nameLabel.Parent then
							if okInfo and type(info) == "table" and type(info.Name) == "string" and info.Name ~= "" then
								nameLabel.Text = info.Name
								gameName = info.Name
							else
								nameLabel.Text = "Roblox Experience"
								gameName = "Roblox Experience"
							end
						end
					end)

					joinButton.MouseButton1Click:Connect(function()
						joinButton.Text = "OPENING..."
						joinButton.Active = false
						joinButton.BackgroundColor3 = C.dim
						gameHubSetStatus("Joining " .. gameName .. "...", false)
						local ok, err = pcall(function()
							game:GetService("TeleportService"):Teleport(placeId, players.LocalPlayer)
						end)
						if not ok then
							joinButton.Text = "RETRY  ↻"
							joinButton.Active = true
							joinButton.BackgroundColor3 = accent()
							gameHubSetStatus("Join failed: " .. tostring(err), true)
						end
					end)
				end
			end
		end
	end

	if rows == 0 then
		gameHubEmptyState.Text = "No supported games were found in the loader list."
		gameHubEmptyState.Visible = true
	else
		gameHubSetStatus("Unsupported here. Choose a supported game below to join.", false)
	end
end

local function gameHubLoadDetectedGame()
	gameHubRunToken += 1
	local thisRun = gameHubRunToken
	gameHubCurrentEntry = nil
	gameHubLoadButton.Visible = false
	gameHubLoadButton.Text = "▶   LOAD GAME SCRIPT"
	gameHubLoadButton.Active = true
	gameHubClearContent()
	gameHubEmptyState.Visible = true
	gameHubIcon.Image = "rbxthumb://type=GameIcon&id=" .. tostring((game.GameId and game.GameId ~= 0) and game.GameId or game.PlaceId) .. "&w=150&h=150"
	gameHubName.Text = "Detecting game..."
	gameHubShort.Text = "Place ID: " .. tostring(game.PlaceId)
	gameHubSetTabName("Detecting...")
	gameHubSetStatus("Checking supported games...", false)

	task.spawn(function()
		local loaderSource = gameHubFetch(GAME_LOADER_URL)
		if thisRun ~= gameHubRunToken then return end
		if not loaderSource then
			gameHubName.Text = "Game Recognition"
			gameHubSetTabName("Game Recognition")
			gameHubSetStatus("Could not read game list. Check HTTP access.", true)
			return
		end

		local entries, parseError = gameHubExtractGames(loaderSource)
		if thisRun ~= gameHubRunToken then return end
		if not entries then
			gameHubName.Text = "Game Recognition"
			gameHubSetTabName("Game Recognition")
			gameHubSetStatus("Recognition error: " .. tostring(parseError), true)
			return
		end
		gameHubEntries = entries

		local found = gameHubFindCurrentGame(entries)
		if not found then
			local displayName = nil
			pcall(function()
				local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
				if type(info) == "table" and type(info.Name) == "string" and info.Name ~= "" then
					displayName = info.Name
				end
			end)
			displayName = displayName or ((game.Name and game.Name ~= "") and tostring(game.Name) or "Unknown Game")
			gameHubName.Text = displayName
			gameHubShort.Text = "Unsupported game  ·  Place ID: " .. tostring(game.PlaceId)
			gameHubSetTabName(displayName)
			gameHubSetStatus("This game is not supported. Select a supported game below.", true)
			gameHubBuildSupportedList(entries)
			return
		end

		gameHubCurrentEntry = found
		local detectedName = tostring(found.name or "Unknown Game")
		gameHubName.Text = detectedName
		gameHubSetTabName(detectedName)
		gameHubShort.Text = tostring(found.short or "Supported game") .. "  ·  Place ID: " .. tostring(game.PlaceId)
		-- Roblox thumbnail endpoint displays the current game's official icon.
		gameHubIcon.Image = "rbxthumb://type=GameIcon&id=" .. tostring((game.GameId and game.GameId ~= 0) and game.GameId or game.PlaceId) .. "&w=150&h=150"
		gameHubEmptyState.Text = "Ready to use.\nPress LOAD SCRIPT to load the Echelon game module."
		gameHubEmptyState.Visible = true
		gameHubLoadButton.Visible = true
		gameHubSetStatus("Supported game detected. Script has not been loaded yet.", false)
	end)
end

gameHubLoadButton.MouseButton1Click:Connect(gameHubExecuteCurrentGame)
gameHubLoadDetectedGame()

onCleanup(function()
	gameHubRunToken += 1
	_G.EchelonGameTabContent = nil
	_G.EchelonGameTabPage = nil
end)
-- ================== END GAME RECOGNITION TAB ==================

UI.susPage = new("Frame", {
	Name = "SusPage", Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1, Visible = false,
}, UI.pageContainer)
UI.sus = { available = true, confirmed = false, blur = nil, tabButton = nil, wallpaperIndex = 1 }

local susWallpaperUrls = {
	"https://ftopx.com/pic/1920x1080/201901/5c4c5a0c631bb.jpg",
	"https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=1920&q=85",
}
local susWallpaperAssets, susWallpaperPaths = {}, {}
if hasFS and type(env.getcustomasset) == "function" and type(env.writefile) == "function" then
	for index, wallpaperUrl in ipairs(susWallpaperUrls) do
		local ok, asset = pcall(function()
			local bytes = game:HttpGet(wallpaperUrl)
			if type(bytes) ~= "string" or #bytes < 1024 then error("Wallpaper download returned no image data") end
			local path = ROOT .. "/SusWallpaper_" .. tostring(index) .. ".jpg"
			fsEnsure(ROOT)
			if not fsWrite(path, bytes) then error("Could not save wallpaper") end
			return env.getcustomasset(path), path
		end)
		if ok and type(asset) == "string" and asset ~= "" then
			table.insert(susWallpaperAssets, asset)
			table.insert(susWallpaperPaths, ROOT .. "/SusWallpaper_" .. tostring(index) .. ".jpg")
		end
	end
end

local subTabs = new("Frame", { Name = "SusSubTabs", Size = UDim2.new(1, -24, 0, 42), Position = UDim2.fromOffset(12, 8), BackgroundTransparency = 1 }, UI.susPage)
local function subTabButton(label, index)
	local b = new("TextButton", {
		Name = label .. "SubTab", Size = UDim2.new(1/3, -8, 0, 34),
		Position = UDim2.new((index - 1) / 3, 4, 0, 4),
		BackgroundColor3 = C.card, Text = label, TextColor3 = C.sub,
		TextSize = 12, FontFace = sans(Enum.FontWeight.Medium), AutoButtonColor = false,
	}, subTabs)
	corner(b, 8)
	local st = Instance.new("UIStroke")
	st.Color = (UI.setStyle and UI.setStyle.line) or Color3.fromRGB(75, 75, 85)
	st.Transparency = 0.65
	st.Thickness = 1
	st.Parent = b
	return b, st
end
local previewTab, previewTabStroke = subTabButton("Preview", 1)
local targetTab, targetTabStroke = subTabButton("Target", 2)
local settingsTab, settingsTabStroke = subTabButton("Settings", 3)
local previewPage = new("Frame", { Name = "PreviewTab", Position = UDim2.fromOffset(12, 58), Size = UDim2.new(1, -24, 1, -70), BackgroundTransparency = 1, Visible = true }, UI.susPage)
local emotePage = new("Frame", { Name = "EmoteControls", Position = UDim2.fromOffset(12, 58), Size = UDim2.new(1, -24, 1, -70), BackgroundTransparency = 1, Visible = false }, UI.susPage)

local preview = new("ImageLabel", { Name = "WallpaperPreview", AnchorPoint = Vector2.new(.5,.5), Position = UDim2.fromScale(.5,.40), Size = UDim2.new(1,-12,0.66,0), BackgroundColor3 = Color3.fromRGB(12,12,16), Image = susWallpaperAssets[1] or "", ScaleType = Enum.ScaleType.Fit }, previewPage)
local aspect = Instance.new("UIAspectRatioConstraint")
aspect.AspectRatio = 16/9
aspect.DominantAxis = Enum.DominantAxis.Width
aspect.Parent = preview
corner(preview, 10)
local previewStroke = Instance.new("UIStroke")
previewStroke.Color = UI.setStyle.line
previewStroke.Transparency = .65
previewStroke.Parent = preview
local emptyPreview = new("TextLabel", { Size = UDim2.new(1,-24,0,54), AnchorPoint = Vector2.new(.5,.5), Position = UDim2.fromScale(.5,.40), BackgroundTransparency = 1, Text = "No preview images loaded. Other Sus features are still available.", TextColor3 = C.sub, TextSize = 12, FontFace = sans(), TextWrapped = true, Visible = #susWallpaperAssets == 0 }, previewPage)
local pathFrame = new("Frame", { Position = UDim2.new(0,0,1,-78), Size = UDim2.new(1,0,0,34), BackgroundColor3 = C.card, BorderSizePixel = 0 }, previewPage)
corner(pathFrame, 8)
local pathStroke = Instance.new("UIStroke")
pathStroke.Color = UI.setStyle.line
pathStroke.Transparency = .7
pathStroke.Parent = pathFrame
local pathText = new("TextLabel", { Position = UDim2.fromOffset(10,0), Size = UDim2.new(1,-92,1,0), BackgroundTransparency = 1, Text = susWallpaperPaths[1] or susWallpaperUrls[1] or "No local preview path", TextColor3 = C.sub, TextSize = 11, FontFace = sans(), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, pathFrame)
local copyPath = new("TextButton", { AnchorPoint = Vector2.new(1,.5), Position = UDim2.new(1,-5,.5,0), Size = UDim2.fromOffset(76,26), BackgroundColor3 = Color3.fromRGB(45,45,56), Text = "Copy", TextColor3 = C.text, TextSize = 11, FontFace = sans() }, pathFrame)
corner(copyPath, 6)
local nav = new("Frame", { AnchorPoint = Vector2.new(.5,1), Position = UDim2.new(.5,0,1,-4), Size = UDim2.fromOffset(104,30), BackgroundTransparency = 1 }, previewPage)
local function updateWallpaper(i)
	local n = #susWallpaperAssets
	if n == 0 then return end
	UI.sus.wallpaperIndex = ((i - 1) % n) + 1
	local idx = UI.sus.wallpaperIndex
	preview.Image = susWallpaperAssets[idx]
	pathText.Text = susWallpaperPaths[idx] or susWallpaperUrls[idx] or ""
end
for i, symbol in ipairs({"‹", "›"}) do
	local b = new("TextButton", { Position = UDim2.fromOffset((i-1)*54,0), Size = UDim2.fromOffset(48,30), BackgroundColor3 = C.card, Text = symbol, TextColor3 = C.text, TextSize = 21, FontFace = sans(Enum.FontWeight.Bold) }, nav)
	corner(b,7)
	b.MouseButton1Click:Connect(function() updateWallpaper(UI.sus.wallpaperIndex + (i == 1 and -1 or 1)) end)
end
copyPath.MouseButton1Click:Connect(function()
	local value = susWallpaperPaths[UI.sus.wallpaperIndex] or susWallpaperUrls[UI.sus.wallpaperIndex]
	if not value then notify("No preview path available", "warn"); return end
	if setclipboard then pcall(setclipboard, value); notify("Preview path copied", "success") else notify("Clipboard is not supported", "warn") end
end)

local emoteController
local function setSusSubTab(active)
	previewPage.Visible = active == "Preview"
	emotePage.Visible = active ~= "Preview"
	for _, entry in ipairs({
		{ "Preview", previewTab, previewTabStroke },
		{ "Target", targetTab, targetTabStroke },
		{ "Settings", settingsTab, settingsTabStroke },
	}) do
		local name, button, st = entry[1], entry[2], entry[3]
		local selected = name == active
		local echelonAccent = (UI.setStyle and UI.setStyle.accent) or Color3.fromRGB(55, 99, 255)
		button.BackgroundColor3 = selected and Color3.fromRGB(34, 53, 105) or C.card
		button.TextColor3 = selected and C.text or C.sub
		st.Color = selected and echelonAccent or ((UI.setStyle and UI.setStyle.line) or Color3.fromRGB(75, 75, 85))
		st.Transparency = selected and 0.25 or 0.65
	end
	if emoteController and emoteController.switchTab and active ~= "Preview" then
		emoteController.switchTab(string.lower(active))
	end
end
previewTab.MouseButton1Click:Connect(function() setSusSubTab("Preview") end)
targetTab.MouseButton1Click:Connect(function() setSusSubTab("Target") end)
settingsTab.MouseButton1Click:Connect(function() setSusSubTab("Settings") end)
setSusSubTab("Preview")

bind("hideSusImages", function(hidden)
	preview.Visible = not hidden and #susWallpaperAssets > 0
	emptyPreview.Visible = not hidden and #susWallpaperAssets == 0
	pathFrame.Visible = not hidden
	nav.Visible = not hidden and #susWallpaperAssets > 0
end)


-- Embedded Target Emote module for Echelon OS Sus tab
local function buildTargetEmote(parentPage)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LP = Players.LocalPlayer

local IS_MOBILE = UIS.TouchEnabled and (not UIS.KeyboardEnabled or not UIS.MouseEnabled)
if UIS.TouchEnabled and UIS.KeyboardEnabled and UIS.MouseEnabled then
	IS_MOBILE = false
end

local function detectExecutor()
	local ok, res = pcall(function()
		if identifyexecutor then return identifyexecutor() end
		if getexecutorname then return getexecutorname() end
		return nil
	end)
	if ok and type(res) == "string" and res ~= "" then return res end
	return "Unknown"
end
local EXECUTOR = detectExecutor()

local LOGO_ID = "rbxassetid://76750791766189"
local BG_IMAGE = "rbxassetid://122175611163743"

-- Working Lucide-style icons (Echelon Hub embedded)
local ICONS = {
	crosshair = "rbxassetid://134242818164054",
	settings  = "rbxassetid://80758916183665",
	user      = "rbxassetid://81589895647169",
	smile     = "rbxassetid://105880397565283",
	play      = "rbxassetid://135609604299893",
	music     = "rbxassetid://113343203848535",
	chevron   = "rbxassetid://134242818164054", -- fallback
}

-- defaultSide: 1 = behind, -1 = front, nil = user choice
-- Separate lists: defaultSide locked (1 = Behind, -1 = Front)
local BEHIND_EMOTES = {
	{ id = "101540546706611", name = "Balloon",        defaultSide = 1, defaultYaw = 0 },
	{ id = "122257458498464", name = "Step forward",   defaultSide = 1, defaultYaw = 0 },
	{ id = "103307782635727", name = "Swing 2",        defaultSide = 1, defaultYaw = 0 },
	{ id = "101148092053848", name = "Swing",          defaultSide = 1, defaultYaw = 0 }, -- was front; now behind, yaw 0
	{ id = "140259838757686", name = "Helping hand",   defaultSide = 1, defaultYaw = 0 },
	{ id = "84138843287421",  name = "Swing B",        defaultSide = 1, defaultYaw = 0 },
	{ id = "94182251040908",  name = "Wave hello",     defaultSide = 1, defaultYaw = 0 },
	{ id = "79006953393514",  name = "Pose",           defaultSide = 1, defaultYaw = 0 },
	{ id = "137459236283685", name = "Step forward 2", defaultSide = 1, defaultYaw = 0 },
	{ id = "113553235693939", name = "Dance",          defaultSide = 1, defaultYaw = 0 },
	{ id = "132356346601876", name = "Wiggle",         defaultSide = 1, defaultYaw = 0 },
	{ id = "129064352200886", name = "Bounce",         defaultSide = 1, defaultYaw = 0 },
	{ id = "92618727772186",  name = "Shuffle",        defaultSide = 1, defaultYaw = 0 },
	{ id = "79949766096980",  name = "Groove",         defaultSide = 1, defaultYaw = 0 },
	{ id = "16302968986",     name = "Clap",           defaultSide = 1, defaultYaw = 0 },
}

local FRONT_EMOTES = {
	{ id = "115401808466788", name = "Lean on wall",   defaultSide = -1, defaultYaw = -45, closeDist = 0.75 },
	{ id = "72266614272987",  name = "Lean 2",         defaultSide = -1, defaultYaw = 0, closeDist = 0.75 },
	{ id = "10714360343",     name = "Lean 3",         defaultSide = -1, defaultYaw = 0, closeDist = 0.75 },
	{ id = "87444765617239",  name = "Lean 4",         defaultSide = -1, defaultYaw = -45, closeDist = 0.75 },
	{ id = "137544387661597", name = "Pull rope",      defaultSide = -1, defaultYaw = 180 },
	{ id = "92366485905379",  name = "Sit",            defaultSide = -1, defaultYaw = 180 },
	{ id = "96954333682051",  name = "Swing 3",        defaultSide = -1, defaultYaw = 180 },
	{ id = "137750456319472", name = "Swing back",     defaultSide = -1, defaultYaw = 0 },
	{ id = "78454447846851",  name = "High five",      defaultSide = -1, defaultYaw = 180 },
	{ id = "83341137622668",  name = "Shiver",         defaultSide = -1, defaultYaw = 0 },
	{ id = "86505781071212",  name = "Pick flower",    defaultSide = -1, defaultYaw = 0 },
	{ id = "123593420944339", name = "Thanks",         defaultSide = -1, defaultYaw = 0 },
	{ id = "111285999947082", name = "Stretch",        defaultSide = -1, defaultYaw = 0 },
	{ id = "88956725199015",  name = "Sit down",       defaultSide = -1, defaultYaw = 0 },
	{ id = "92824429927180",  name = "Cat nap",        defaultSide = -1, defaultYaw = 0 },
}
local STATIONARY_EMOTES = {
	{ id = "95128526244610", name = "Close Pose", defaultSide = 1, defaultYaw = 0 },
}

local FOLLOW_EMOTES = {}
for _, e in ipairs(BEHIND_EMOTES) do table.insert(FOLLOW_EMOTES, e) end
for _, e in ipairs(FRONT_EMOTES) do table.insert(FOLLOW_EMOTES, e) end


local State = {
	target = nil,
	playing = false,
	track = nil,
	followConn = nil,
	animConns = {},
	side = 1,
	yawOffset = 0,
	phase = 0,
	offsetDist = 1.15,
	heightOffset = 0, -- optional only, default 0
	bobSpeed = 4.5,
	bobRange = 15,
	selectedFollow = BEHIND_EMOTES[1],
	selectedStationary = STATIONARY_EMOTES[1],
	mode = "follow",
	animSpeed = 1,
	loopStart = 0,
	loopEnd = nil,
	guiVisible = true,
	emoteNoclip = false,
	extrasTracks = {},
	emoteListMode = "behind", -- behind | front
	-- curve tool
}

-- Echelon Hub master theme (from mm2 reference)
local Theme = {
	bg = C.dark,
	panel = C.dim,
	card = C.card,
	cardSel = Color3.fromRGB(34, 53, 105),
	accent = (UI.setStyle and UI.setStyle.accent) or Color3.fromRGB(55, 99, 255),
	accent2 = C.text,
	text = C.text,
	text2 = C.sub,
	muted = C.sub,
	ok = C.green,
	off = C.red,
	warn = C.yellow,
	glass = C.dark,
	green = (UI.setStyle and UI.setStyle.accent) or Color3.fromRGB(55, 99, 255),
}

local GUI_W = IS_MOBILE and 620 or 860
local GUI_H = IS_MOBILE and 460 or 600
local TOP_H = IS_MOBILE and 42 or 48
local SIDE_W = IS_MOBILE and 100 or 160

local function corner(p, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = p
end

local function stroke(p, col, th, tr)
	local s = Instance.new("UIStroke")
	s.Color = col or Theme.accent
	s.Thickness = th or 1
	s.Transparency = tr or 0.45
	s.Parent = p
	return s
end

local function gradient(p, c1, c2, rot)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, c1 or Theme.accent),
		ColorSequenceKeypoint.new(1, c2 or Theme.accent2),
	})
	g.Rotation = rot or 90
	g.Parent = p
	return g
end

local function tween(obj, props, t)
	pcall(function()
		TweenService:Create(obj, TweenInfo.new(t or 0.28, Enum.EasingStyle.Quint), props):Play()
	end)
end

local function icon(parent, name, size, color, pos)
	local img = Instance.new("ImageLabel")
	img.Name = "Icon_" .. tostring(name)
	img.Size = UDim2.new(0, size or 16, 0, size or 16)
	img.Position = pos or UDim2.new(0, 8, 0.5, -(size or 16) / 2)
	img.BackgroundTransparency = 1
	img.Image = ICONS[name] or ICONS.smile
	img.ImageColor3 = color or Theme.accent
	img.ScaleType = Enum.ScaleType.Fit
	img.ZIndex = (parent.ZIndex or 1) + 2
	img.Parent = parent
	return img
end

local function getHRP(char)
	return char and char:FindFirstChild("HumanoidRootPart")
end
local function getHum(char)
	return char and char:FindFirstChildOfClass("Humanoid")
end
local function getAnimator(hum)
	if not hum then return nil end
	local a = hum:FindFirstChildOfClass("Animator")
	if not a then a = Instance.new("Animator"); a.Parent = hum end
	return a
end
local function flatLook(cf)
	local look = cf.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.05 then return Vector3.new(0, 0, -1) end
	return flat.Unit
end

local function clearAnimConns()
	for _, c in pairs(State.animConns) do pcall(function() c:Disconnect() end) end
	State.animConns = {}
end


local function stopFollow()
	State.playing = false
	if State.followConn then State.followConn:Disconnect(); State.followConn = nil end
	clearAnimConns()
	if State.track then pcall(function() State.track:Stop(0.08) end); State.track = nil end
	-- Do not modify the player's movement speed when stopping an emote.
end

local function curvePlay(animator, animId, speed, startT, endT, slot)
	if not animator or not animId then return nil end
	pcall(function()
		for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
			if tr.Priority.Value >= Enum.AnimationPriority.Action.Value then tr:Stop(0.04) end
		end
	end)
	local anim = Instance.new("Animation")
	anim.AnimationId = "rbxassetid://" .. tostring(animId)
	local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
	if not ok or not track then return nil end
	track.Priority = Enum.AnimationPriority.Action4
	track.Looped = true -- keep visible to others, never freeze
	track:AdjustSpeed(speed or 1)
	track:Play(0.05)
	track.TimePosition = startT or 0
	local sT = startT or 0
	local eT = endT
	local lastKick = 0
	local conn = RunService.Heartbeat:Connect(function()
		if not track then return end
		pcall(function()
			local spd = State.animSpeed or speed or 1
			track:AdjustSpeed(spd)
			-- force keep alive every frame if stopped
			if not track.IsPlaying then
				track:Play(0.02)
				track.TimePosition = sT
				track:AdjustSpeed(spd)
			end
			local len = track.Length
			if len and len > 0 then
				local endPos = (eT and eT > 0) and eT or (len * 0.99)
				if track.TimePosition >= endPos then
					track.TimePosition = sT
				end
			end
			-- periodic re-play to fix replication freeze for remote viewers
			lastKick = lastKick + 1
			if lastKick >= 120 then -- ~2s at 60fps
				lastKick = 0
				if track.IsPlaying then
					local tp = track.TimePosition
					track:Stop(0)
					track:Play(0)
					track.TimePosition = tp
					track:AdjustSpeed(spd)
				end
			end
		end)
	end)
	State.animConns[slot or #State.animConns + 1] = conn
	return track
end

local function computeOffsetCF(tHRP, bobExtra, inside)
	local yOff = State.heightOffset or 0
	local look = flatLook(tHRP.CFrame)
	local targetPos = tHRP.Position + Vector3.new(0, yOff, 0)

	if inside then
		local base = CFrame.new(targetPos) * CFrame.Angles(0, math.atan2(-look.X, -look.Z), 0)
		return base * CFrame.Angles(0, math.rad(State.yawOffset or 0), 0)
	end

	local dir = (State.side == 1) and (-look) or look
	local bobStuds = (bobExtra or 0) * 0.04
	local emote = State.mode == "stationary" and State.selectedStationary or State.selectedFollow
	local baseDist = State.offsetDist
	if emote and emote.closeDist then
		baseDist = emote.closeDist
	end
	local minD = (State.side == -1) and 0.7 or 1.0
	if emote and emote.closeDist then
		minD = math.min(minD, emote.closeDist)
	end
	local dist = math.max(baseDist + bobStuds, minD)
	-- Y locked: always target Y + heightOffset (does not drift)
	local pos = Vector3.new(
		tHRP.Position.X + dir.X * dist,
		tHRP.Position.Y + yOff,
		tHRP.Position.Z + dir.Z * dist
	)

	local base
	if State.side == 1 then
		local faceTarget = Vector3.new(tHRP.Position.X, pos.Y, tHRP.Position.Z)
		base = CFrame.lookAt(pos, faceTarget, Vector3.yAxis)
	else
		local faceAway = pos + look
		base = CFrame.lookAt(pos, faceAway, Vector3.yAxis)
	end
	return base * CFrame.Angles(0, math.rad(State.yawOffset or 0), 0)
end

local function startFollow()
	stopFollow()
	local myChar = LP.Character
	if not myChar then return false end
	local myHRP = getHRP(myChar)
	local myHum = getHum(myChar)
	if not myHRP or not myHum then return false end

	local emote = State.mode == "stationary" and State.selectedStationary or State.selectedFollow
	if not emote then return false end
	local inside = (State.mode == "stationary")

	local animator = getAnimator(myHum)
	local track = curvePlay(animator, emote.id, State.animSpeed, State.loopStart, State.loopEnd, "follow")
	if not track then warn("[Emote] load fail", emote.id) return false end
	State.track = track
	State.playing = true
	State.phase = 0

	local tChar = State.target and State.target.Character
	local tHRP = tChar and getHRP(tChar)

	-- no target: play anim only (no lock / no move)
	if not tHRP then
		return true
	end

	myHRP.CFrame = computeOffsetCF(tHRP, 0, inside)

	State.followConn = RunService.RenderStepped:Connect(function(dt)
		if not State.playing then return end
		myChar = LP.Character
		tChar = State.target and State.target.Character
		myHRP = getHRP(myChar)
		tHRP = tChar and getHRP(tChar)
		myHum = getHum(myChar)
		if not myHRP or not myHum or myHum.Health <= 0 then stopFollow() return end
		-- target left: keep anim, stop move lock
		if not tHRP then
			return
		end
		local bobExtra = 0
		if State.mode == "follow" then
			State.phase = State.phase + dt * State.bobSpeed
			bobExtra = math.sin(State.phase) * State.bobRange
		end
		local goal = computeOffsetCF(tHRP, bobExtra, inside)
		myHRP.CFrame = myHRP.CFrame:Lerp(goal, math.clamp(dt * (inside and 22 or 18), 0, 1))
		if not inside then
			local delta = myHRP.Position - tHRP.Position
			local flat = Vector3.new(delta.X, 0, delta.Z)
			local minSep = (State.side == -1) and 1.2 or 1.0
			if flat.Magnitude < minSep then
				myHRP.CFrame = computeOffsetCF(tHRP, 0, false)
			end
		end
	end)
	return true
end

-- ========== GUI ==========
local UI = {}

local function gradBtn(parent, text, size, pos, c1, c2, cb)
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = pos
	b.BackgroundColor3 = C.card
	b.Text = text
	b.FontFace = sans(Enum.FontWeight.Medium)
	b.TextSize = IS_MOBILE and 11 or 12
	b.TextColor3 = C.text
	b.AutoButtonColor = false
	b.ZIndex = (parent.ZIndex or 1) + 1
	b.Parent = parent
	corner(b, 8)
	local st = Instance.new("UIStroke")
	st.Color = (UI.setStyle and UI.setStyle.line) or C.sub
	st.Transparency = 0.55
	st.Thickness = 1
	st.Parent = b
	b.MouseEnter:Connect(function() b.BackgroundColor3 = Color3.fromRGB(38, 42, 55); st.Color = accent() end)
	b.MouseLeave:Connect(function() b.BackgroundColor3 = C.card; st.Color = (UI.setStyle and UI.setStyle.line) or C.sub end)
	b.MouseButton1Click:Connect(cb)
	return b
end

local function notify(kind, title, msg, dur)
	dur = dur or 3.5
	local col = ({ Success = Theme.ok, Error = Theme.off, Warning = Theme.warn, Info = Theme.accent })[kind] or Theme.accent
	if not UI.sg then return end
	local n = Instance.new("Frame")
	n.Size = UDim2.new(0, IS_MOBILE and 260 or 300, 0, 72)
	n.Position = UDim2.new(1, 20, 0, 16)
	n.BackgroundColor3 = Theme.bg
	n.BackgroundTransparency = 0.1
	n.BorderSizePixel = 0
	n.ZIndex = 400
	n.Parent = UI.sg
	corner(n, 12)
	stroke(n, col, 1.4, 0.35)
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 3, 1, -12)
	bar.Position = UDim2.new(0, 6, 0, 6)
	bar.BackgroundColor3 = col
	bar.BorderSizePixel = 0
	bar.ZIndex = 401
	bar.Parent = n
	corner(bar, 2)
	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -40, 0, 22)
	t.Position = UDim2.new(0, 16, 0, 10)
	t.BackgroundTransparency = 1
	t.Text = title or kind
	t.TextColor3 = col
	t.FontFace = sans(Enum.FontWeight.Bold)
	t.TextSize = 13
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.ZIndex = 401
	t.Parent = n
	local m = Instance.new("TextLabel")
	m.Size = UDim2.new(1, -40, 0, 30)
	m.Position = UDim2.new(0, 16, 0, 32)
	m.BackgroundTransparency = 1
	m.Text = msg or ""
	m.TextColor3 = Theme.text2
	m.FontFace = sans(Enum.FontWeight.Regular)
	m.TextSize = 11
	m.TextXAlignment = Enum.TextXAlignment.Left
	m.TextWrapped = true
	m.ZIndex = 401
	m.Parent = n
	local prog = Instance.new("Frame")
	prog.Size = UDim2.new(1, 0, 0, 2)
	prog.Position = UDim2.new(0, 0, 1, -2)
	prog.BackgroundColor3 = col
	prog.BorderSizePixel = 0
	prog.ZIndex = 401
	prog.Parent = n
	tween(n, { Position = UDim2.new(1, IS_MOBILE and -276 or -316, 0, 16) }, 0.4)
	tween(prog, { Size = UDim2.new(0, 0, 0, 2) }, dur)
	task.delay(dur, function()
		tween(n, { Position = UDim2.new(1, 20, 0, 16), BackgroundTransparency = 1 }, 0.3)
		task.delay(0.35, function() pcall(function() n:Destroy() end) end)
	end)
end

-- Echelon-style settings slider: clean row, value on the right, slim accent track.
local function makeSlider(parent, label, _yIgnored, minV, maxV, cur, cb)
	local wrap = Instance.new("Frame")
	wrap.Name = "Setting_" .. tostring(label):gsub("%s+", "")
	wrap.Size = UDim2.new(1, 0, 0, 82)
	wrap.BackgroundColor3 = C.card
	wrap.BackgroundTransparency = 0
	wrap.BorderSizePixel = 0
	wrap.ZIndex = 12
	wrap.Parent = parent
	corner(wrap, 8)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.48, -12, 0, 20)
	lbl.Position = UDim2.new(0, 12, 0, 12)
	lbl.BackgroundTransparency = 1
	lbl.Text = label
	lbl.FontFace = sans(Enum.FontWeight.Medium)
	lbl.TextSize = 13
	lbl.TextColor3 = C.text
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 13
	lbl.Parent = wrap

	local value = Instance.new("TextLabel")
	value.AnchorPoint = Vector2.new(1, 0)
	value.Size = UDim2.new(0.48, -12, 0, 20)
	value.Position = UDim2.new(1, -12, 0, 8)
	value.BackgroundTransparency = 1
	value.Text = string.format("%.1f", cur)
	value.FontFace = sans(Enum.FontWeight.Medium)
	value.TextSize = 13
	value.TextColor3 = C.text
	value.TextXAlignment = Enum.TextXAlignment.Right
	value.ZIndex = 13
	value.Parent = wrap

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -28, 0, 6)
	bar.Position = UDim2.new(0, 14, 0, 42)
	bar.BackgroundColor3 = Color3.fromRGB(55, 55, 63)
	bar.BorderSizePixel = 0
	bar.ZIndex = 13
	bar.Parent = wrap
	corner(bar, 4)

	local alpha = math.clamp((cur - minV) / math.max(maxV - minV, 0.001), 0, 1)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(alpha, 0, 1, 0)
	fill.BackgroundColor3 = accent()
	fill.BorderSizePixel = 0
	fill.ZIndex = 14
	fill.Parent = bar
	corner(fill, 4)

	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Size = UDim2.fromOffset(22, 22)
	knob.Position = UDim2.new(alpha, 0, 0.5, 0)
	knob.BackgroundColor3 = C.text
	knob.BorderSizePixel = 0
	knob.ZIndex = 15
	knob.Parent = bar
	corner(knob, 11)

	local minLabel = Instance.new("TextLabel")
	minLabel.Size = UDim2.new(0.5, -14, 0, 15)
	minLabel.Position = UDim2.new(0, 14, 0, 55)
	minLabel.BackgroundTransparency = 1
	minLabel.Text = tostring(minV)
	minLabel.FontFace = sans(Enum.FontWeight.Regular)
	minLabel.TextSize = 10
	minLabel.TextColor3 = C.sub
	minLabel.TextXAlignment = Enum.TextXAlignment.Left
	minLabel.ZIndex = 13
	minLabel.Parent = wrap

	local maxLabel = Instance.new("TextLabel")
	maxLabel.AnchorPoint = Vector2.new(1, 0)
	maxLabel.Size = UDim2.new(0.5, -14, 0, 15)
	maxLabel.Position = UDim2.new(1, -14, 0, 55)
	maxLabel.BackgroundTransparency = 1
	maxLabel.Text = tostring(maxV)
	maxLabel.FontFace = sans(Enum.FontWeight.Regular)
	maxLabel.TextSize = 10
	maxLabel.TextColor3 = C.sub
	maxLabel.TextXAlignment = Enum.TextXAlignment.Right
	maxLabel.ZIndex = 13
	maxLabel.Parent = wrap

	local hit = Instance.new("TextButton")
	hit.Size = UDim2.new(1, -20, 0, 38)
	hit.Position = UDim2.new(0, 10, 0, 30)
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.ZIndex = 16
	hit.Parent = wrap

	local dragging = false
	local function update(x)
		local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local val = minV + rel * (maxV - minV)
		fill.Size = UDim2.new(rel, 0, 1, 0)
		knob.Position = UDim2.new(rel, 0, 0.5, 0)
		value.Text = string.format("%.1f", val)
		cb(val)
	end
	hit.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			update(inp.Position.X)
		end
	end)
	UIS.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end)
	UIS.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then update(inp.Position.X) end
	end)
	return wrap
end

local refreshUI
local function buildGui(parentPage)
	local sg = parentPage
	UI.sg = sg

	local main = Instance.new("Frame")
	main.Name = "Main"
	main.Size = UDim2.new(1, 0, 1, 0)
	main.Position = UDim2.new(0, 0, 0, 0)
	main.BackgroundColor3 = Theme.bg
	main.BackgroundTransparency = 1
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	main.Parent = sg
	UI.main = main
	-- Flat Echelon surface; no glass/white highlight treatment.
	corner(main, 12)

	local bgImg = Instance.new("ImageLabel")
	bgImg.Size = UDim2.new(1, 0, 1, 0)
	bgImg.BackgroundTransparency = 1
	bgImg.Image = BG_IMAGE
	bgImg.ImageTransparency = 0.55
	bgImg.ScaleType = Enum.ScaleType.Crop
	bgImg.ZIndex = 0
	bgImg.Parent = main
	corner(bgImg, 16)

	local dim = Instance.new("Frame")
	dim.Size = UDim2.new(1, 0, 1, 0)
	dim.BackgroundColor3 = Theme.glass
	dim.BackgroundTransparency = 0.25
	dim.BorderSizePixel = 0
	dim.ZIndex = 1
	dim.Parent = main
	corner(dim, 16)
	gradient(dim, Color3.fromRGB(18, 20, 29), Color3.fromRGB(10, 12, 18), 125)

	-- top
	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, TOP_H)
	top.BackgroundColor3 = Theme.panel
	top.BackgroundTransparency = 0.3
	top.BorderSizePixel = 0
	top.ZIndex = 10
	top.Parent = main

	local logo = Instance.new("ImageLabel")
	logo.Size = UDim2.new(0, 30, 0, 30)
	logo.Position = UDim2.new(0, 12, 0.5, -15)
	logo.BackgroundTransparency = 1
	logo.Image = LOGO_ID
	logo.ZIndex = 11
	logo.Parent = top

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -120, 1, 0)
	title.Position = UDim2.new(0, 48, 0, 0)
	title.BackgroundTransparency = 1
	title.Text = "Echelon Hub"
	title.FontFace = sans(Enum.FontWeight.Bold)
	title.TextSize = IS_MOBILE and 15 or 17
	title.TextColor3 = Theme.text
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 11
	title.Parent = top
	local verBadge = Instance.new("TextLabel")
	verBadge.Size = UDim2.new(0, 36, 0, 16)
	verBadge.Position = UDim2.new(0, IS_MOBILE and 150 or 175, 0.5, -8)
	verBadge.BackgroundColor3 = Color3.fromRGB(18, 90, 50)
	verBadge.Text = "v1.0"
	verBadge.TextColor3 = Color3.fromRGB(180, 255, 210)
	verBadge.FontFace = sans(Enum.FontWeight.Bold)
	verBadge.TextSize = 10
	verBadge.ZIndex = 12
	verBadge.Parent = top
	corner(verBadge, 4)


	-- sidebar tabs
	local side = Instance.new("Frame")
	side.Size = UDim2.new(0, SIDE_W, 1, -TOP_H)
	side.Position = UDim2.new(0, 0, 0, TOP_H)
	side.BackgroundColor3 = Theme.panel
	side.BackgroundTransparency = 0.25
	side.BorderSizePixel = 0
	side.ZIndex = 10
	side.Parent = main

	local content = Instance.new("Frame")
	content.Size = UDim2.new(1, 0, 1, 0)
	content.Position = UDim2.new(0, 0, 0, 0)
	content.BackgroundTransparency = 1
	content.ClipsDescendants = true
	content.ZIndex = 10
	content.Parent = main

	local tabs = {
		{ key = "target", name = "Target", ic = "crosshair" },
		{ key = "settings", name = "Settings", ic = "settings" },
	}
	local tabFrames, tabBtns = {}, {}
	-- These controls are represented by the Echelon Sus sub-tab bar above this page.
	top.Visible = false
	side.Visible = false
	bgImg.Visible = false
	dim.Visible = false

	local function switchTab(key)
		for k, f in pairs(tabFrames) do f.Visible = (k == key) end
		for k, b in pairs(tabBtns) do
			local on = (k == key)
			b.BackgroundColor3 = on and Theme.cardSel or Theme.card
			b.BackgroundTransparency = on and 0.05 or 0.25
			local st = b:FindFirstChildOfClass("UIStroke")
			if st then
				st.Color = on and Theme.accent or Theme.muted
				st.Transparency = on and 0.25 or 0.7
			end
			for _, ch in ipairs(b:GetChildren()) do
				if ch:IsA("ImageLabel") then
					ch.ImageColor3 = on and Theme.accent2 or Theme.muted
				elseif ch:IsA("TextLabel") then
					ch.TextColor3 = on and Theme.text or Theme.text2
				end
			end
		end
	end
	UI.switchTab = switchTab

	for i, t in ipairs(tabs) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, -8, 0, IS_MOBILE and 52 or 58)
		b.Position = UDim2.new(0, 4, 0, 8 + (i - 1) * (IS_MOBILE and 58 or 66))
		b.BackgroundColor3 = Theme.card
		b.Text = ""
		b.ZIndex = 11
		b.Parent = side
		corner(b, 10)
		stroke(b, Theme.accent, 1, 0.7)
		tabBtns[t.key] = b
		icon(b, t.ic, IS_MOBILE and 18 or 20, Theme.accent, UDim2.new(0.5, -9, 0, 8))
		local tl = Instance.new("TextLabel")
		tl.Size = UDim2.new(1, -4, 0, 16)
		tl.Position = UDim2.new(0, 2, 1, -20)
		tl.BackgroundTransparency = 1
		tl.Text = t.name
		tl.FontFace = sans(Enum.FontWeight.Bold)
		tl.TextSize = IS_MOBILE and 9 or 10
		tl.TextColor3 = Theme.text
		tl.ZIndex = 12
		tl.Parent = b
		b.MouseButton1Click:Connect(function() switchTab(t.key) end)

		local fr = Instance.new("ScrollingFrame")
		fr.Name = t.key
		fr.Size = UDim2.new(1, 0, 1, 0)
		fr.BackgroundTransparency = 1
		fr.BorderSizePixel = 0
		fr.ScrollBarThickness = 3
		fr.ScrollBarImageColor3 = Theme.accent
		fr.CanvasSize = UDim2.new(0, 0, 0, 0)
		fr.AutomaticCanvasSize = Enum.AutomaticSize.Y
		fr.Visible = (t.key == "target")
		fr.ZIndex = 10
		fr.Parent = content
		local lay = Instance.new("UIListLayout")
		lay.Padding = UDim.new(0, 8)
		lay.Parent = fr
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 10)
		pad.PaddingBottom = UDim.new(0, 14)
		pad.PaddingLeft = UDim.new(0, 10)
		pad.PaddingRight = UDim.new(0, 10)
		pad.Parent = fr
		tabFrames[t.key] = fr
	end

	-- collapsible with arrow on RIGHT
	local function section(parent, titleText, defaultOpen)
		local wrap = Instance.new("Frame")
		wrap.Size = UDim2.new(1, 0, 0, 0)
		wrap.BackgroundTransparency = 1
		wrap.AutomaticSize = Enum.AutomaticSize.Y
		wrap.ZIndex = 11
		wrap.Parent = parent

		local head = Instance.new("TextButton")
		head.Size = UDim2.new(1, 0, 0, 32)
		head.BackgroundColor3 = Theme.card
		head.BackgroundTransparency = 0
		head.Text = ""
		head.ZIndex = 12
		head.Parent = wrap
		corner(head, 9)
		stroke(head, Theme.accent, 1, 0.65)

		local ht = Instance.new("TextLabel")
		ht.Size = UDim2.new(1, -36, 1, 0)
		ht.Position = UDim2.new(0, 12, 0, 0)
		ht.BackgroundTransparency = 1
		ht.Text = titleText
		ht.FontFace = sans(Enum.FontWeight.Bold)
		ht.TextSize = 12
		ht.TextColor3 = Theme.text
		ht.TextXAlignment = Enum.TextXAlignment.Left
		ht.ZIndex = 13
		ht.Parent = head

		local arrow = Instance.new("TextLabel")
		arrow.Size = UDim2.new(0, 28, 1, 0)
		arrow.Position = UDim2.new(1, -32, 0, 0)
		arrow.BackgroundTransparency = 1
		arrow.Text = defaultOpen and "▲" or "▼"
		arrow.TextColor3 = Theme.accent
		arrow.FontFace = sans(Enum.FontWeight.Bold)
		arrow.TextSize = 12
		arrow.ZIndex = 13
		arrow.Parent = head

		local content = Instance.new("Frame")
		content.Size = UDim2.new(1, 0, 0, 0)
		content.Position = UDim2.new(0, 0, 0, 36)
		content.BackgroundTransparency = 1
		content.AutomaticSize = Enum.AutomaticSize.Y
		content.Visible = defaultOpen
		content.ZIndex = 12
		content.Parent = wrap

		local open = defaultOpen
		head.MouseButton1Click:Connect(function()
			open = not open
			content.Visible = open
			arrow.Text = open and "▲" or "▼"
		end)
		return content
	end

	local tf = tabFrames.target

	-- status
	local statusCard = Instance.new("Frame")
	statusCard.Size = UDim2.new(1, 0, 0, 44)
	statusCard.BackgroundColor3 = Theme.card
	statusCard.BackgroundTransparency = 0
	statusCard.ZIndex = 11
	statusCard.Parent = tf
	corner(statusCard, 10)
	stroke(statusCard, Theme.accent, 1, 0.7)
	local statusLbl = Instance.new("TextLabel")
	statusLbl.Size = UDim2.new(1, -16, 0, 16)
	statusLbl.Position = UDim2.new(0, 10, 0, 6)
	statusLbl.BackgroundTransparency = 1
	statusLbl.Text = "Idle"
	statusLbl.FontFace = sans(Enum.FontWeight.Regular)
	statusLbl.TextSize = 11
	statusLbl.TextColor3 = Theme.muted
	statusLbl.TextXAlignment = Enum.TextXAlignment.Left
	statusLbl.ZIndex = 12
	statusLbl.Parent = statusCard
	UI.statusLbl = statusLbl
	local targetLbl = Instance.new("TextLabel")
	targetLbl.Size = UDim2.new(1, -16, 0, 16)
	targetLbl.Position = UDim2.new(0, 10, 0, 24)
	targetLbl.BackgroundTransparency = 1
	targetLbl.Text = "Target: None"
	targetLbl.FontFace = sans(Enum.FontWeight.Bold)
	targetLbl.TextSize = 12
	targetLbl.TextColor3 = Theme.muted
	targetLbl.TextXAlignment = Enum.TextXAlignment.Left
	targetLbl.ZIndex = 12
	targetLbl.Parent = statusCard
	UI.targetLbl = targetLbl

	-- Player picker: follows the main Echelon Players tab row style and sorting.
	local pContent = section(tf, "Players", true)
	local searchWrap = Instance.new("Frame")
	searchWrap.Size = UDim2.new(1, 0, 0, 36)
	searchWrap.BackgroundColor3 = C.card
	searchWrap.BackgroundTransparency = 0
	searchWrap.BorderSizePixel = 0
	searchWrap.ZIndex = 13
	searchWrap.Parent = pContent
	corner(searchWrap, 8)
	local searchIcon = newIcon(searchWrap, { "magnifying-glass" }, false, 16, C.sub)
	searchIcon.Position = UDim2.new(0, 10, 0.5, -8)
	local search = Instance.new("TextBox")
	search.Size = UDim2.new(1, -42, 1, 0)
	search.Position = UDim2.fromOffset(36, 0)
	search.BackgroundTransparency = 1
	search.PlaceholderText = "Search players..."
	search.PlaceholderColor3 = C.sub
	search.Text = ""
	search.TextColor3 = C.text
	search.FontFace = sans(Enum.FontWeight.Regular)
	search.TextSize = 13
	search.TextXAlignment = Enum.TextXAlignment.Left
	search.ClearTextOnFocus = false
	search.ZIndex = 14
	search.Parent = searchWrap

	local pScroll = Instance.new("ScrollingFrame")
	pScroll.Size = UDim2.new(1, 0, 0, IS_MOBILE and 126 or 174)
	pScroll.Position = UDim2.fromOffset(0, 42)
	pScroll.BackgroundColor3 = C.card
	pScroll.BackgroundTransparency = 0
	pScroll.BorderSizePixel = 0
	pScroll.ScrollBarThickness = 3
	pScroll.ScrollBarImageColor3 = accent()
	pScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	pScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	pScroll.ZIndex = 13
	pScroll.Parent = pContent
	corner(pScroll, 8)
	local pLay = Instance.new("UIListLayout")
	pLay.SortOrder = Enum.SortOrder.LayoutOrder
	pLay.Padding = UDim.new(0, 5)
	pLay.Parent = pScroll
	local pPad = Instance.new("UIPadding")
	pPad.PaddingTop = UDim.new(0, 5); pPad.PaddingBottom = UDim.new(0, 5)
	pPad.PaddingLeft = UDim.new(0, 5); pPad.PaddingRight = UDim.new(0, 5)
	pPad.Parent = pScroll

	local playerRows = {}
	local function playerDistance(plr)
		local a, b = LP.Character and getHRP(LP.Character), plr.Character and getHRP(plr.Character)
		return (a and b) and (a.Position - b.Position).Magnitude or math.huge
	end
	local rebuildPlayers
	local function makeTargetPlayerRow(plr)
		local row = Instance.new("TextButton")
		row.Name = "Player_" .. plr.UserId
		row.Size = UDim2.new(1, 0, 0, 48)
		row.BackgroundColor3 = C.dim
		row.BackgroundTransparency = 0
		row.AutoButtonColor = false
		row.Text = ""
		row.ZIndex = 14
		row.Parent = pScroll
		corner(row, 8)
		local av = Instance.new("ImageLabel")
		av.Size = UDim2.fromOffset(36, 36)
		av.Position = UDim2.new(0, 6, 0.5, -18)
		av.BackgroundColor3 = C.dark
		av.BorderSizePixel = 0
		av.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=48&h=48", plr.UserId)
		av.ZIndex = 15; av.Parent = row; corner(av, 18)
		local nm = Instance.new("TextLabel")
		nm.Position = UDim2.new(0, 50, 0, 6)
		nm.Size = UDim2.new(1, -118, 0, 17)
		nm.BackgroundTransparency = 1
		nm.TextColor3 = C.text; nm.TextSize = 13
		nm.FontFace = sans(Enum.FontWeight.Bold)
		nm.TextXAlignment = Enum.TextXAlignment.Left
		nm.TextTruncate = Enum.TextTruncate.AtEnd
		nm.ZIndex = 15; nm.Parent = row
		local un = Instance.new("TextLabel")
		un.Position = UDim2.new(0, 50, 0, 24)
		un.Size = UDim2.new(1, -118, 0, 15)
		un.BackgroundTransparency = 1
		un.TextColor3 = C.sub; un.TextSize = 11
		un.FontFace = sans(Enum.FontWeight.Medium)
		un.TextXAlignment = Enum.TextXAlignment.Left
		un.TextTruncate = Enum.TextTruncate.AtEnd
		un.ZIndex = 15; un.Parent = row
		local dist = Instance.new("TextLabel")
		dist.Position = UDim2.new(1, -66, 0, 0)
		dist.Size = UDim2.new(0, 60, 1, 0)
		dist.BackgroundTransparency = 1
		dist.TextColor3 = C.sub; dist.TextSize = 10
		dist.FontFace = sans(Enum.FontWeight.Medium)
		dist.TextXAlignment = Enum.TextXAlignment.Right
		dist.ZIndex = 15; dist.Parent = row
		row.MouseButton1Click:Connect(function()
			State.target = plr
			refreshUI()
			if State.selectedFollow or State.selectedStationary then startFollow(); refreshUI() end
		end)
		playerRows[plr] = { row = row, avatar = av, name = nm, user = un, distance = dist }
	end
	rebuildPlayers = function(filter)
		filter = string.lower(filter or "")
		local present, ordered = {}, {}
		for _, plr in ipairs(Players:GetPlayers()) do
			present[plr] = true
			if not playerRows[plr] then makeTargetPlayerRow(plr) end
			local r = playerRows[plr]
			local d = playerDistance(plr)
			local suffix = plr == LP and " (You)" or ""
			r.name.Text = (settings.playerDisplayNames and plr.DisplayName or plr.Name) .. suffix
			r.user.Text = settings.playerDisplayNames and ("@" .. plr.Name) or ("ID " .. plr.UserId)
			r.distance.Text = (settings.playerDistance and d < math.huge) and (math.floor(d) .. " studs") or ""
			-- This module has its own local UI table; use the shared settings directly
			local hidePlayerAvatar = settings.streamerMode == true and (plr == LP or settings.streamerPlayers == true)
			r.avatar.ImageTransparency = hidePlayerAvatar and 1 or 0
			local match = filter == "" or plr.Name:lower():find(filter, 1, true) or plr.DisplayName:lower():find(filter, 1, true)
			r.row.Visible = match and true or false
			local selected = State.target == plr
			r.row.BackgroundColor3 = selected and accent() or C.dim
			r.row.BackgroundTransparency = 0
			ordered[#ordered + 1] = { player = plr, distance = d }
		end
		for plr, r in pairs(playerRows) do
			if not present[plr] then r.row:Destroy(); playerRows[plr] = nil end
		end
		table.sort(ordered, function(a, b)
			if (a.player == LP) ~= (b.player == LP) then return a.player == LP end
			if settings.playerSort == 3 and a.distance ~= b.distance then return a.distance < b.distance end
			if settings.playerSort == 2 then
				local an, bn = a.player.DisplayName:lower(), b.player.DisplayName:lower()
				if an ~= bn then return an < bn end
			end
			return a.player.Name:lower() < b.player.Name:lower()
		end)
		for i, entry in ipairs(ordered) do playerRows[entry.player].row.LayoutOrder = i end
	end
	rebuildPlayers("")
	search:GetPropertyChangedSignal("Text"):Connect(function() rebuildPlayers(search.Text) end)
	Players.PlayerAdded:Connect(function() task.defer(function() rebuildPlayers(search.Text) end) end)
	Players.PlayerRemoving:Connect(function(plr)
		if State.target == plr then State.target = nil; stopFollow() end
		task.defer(function() rebuildPlayers(search.Text); refreshUI() end)
	end)

	-- EMOTES closed by default
	local eContent = section(tf, "Emotes", false)
	local listSwitch = Instance.new("Frame")
	listSwitch.Size = UDim2.new(1, 0, 0, 32)
	listSwitch.BackgroundTransparency = 1
	listSwitch.ZIndex = 20
	listSwitch.Parent = eContent

	local eScroll = Instance.new("ScrollingFrame")
	eScroll.Size = UDim2.new(1, 0, 0, IS_MOBILE and 110 or 200)
	eScroll.Position = UDim2.new(0, 0, 0, 40)
	eScroll.BackgroundColor3 = Theme.panel
	eScroll.BackgroundTransparency = 0
	eScroll.BorderSizePixel = 0
	eScroll.ScrollBarThickness = 3
	eScroll.ScrollBarImageColor3 = Theme.accent
	eScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	eScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	eScroll.ZIndex = 13
	eScroll.Parent = eContent
	corner(eScroll, 9)
	local eLay = Instance.new("UIListLayout")
	eLay.Padding = UDim.new(0, 4)
	eLay.SortOrder = Enum.SortOrder.LayoutOrder
	eLay.Parent = eScroll
	local ep = Instance.new("UIPadding")
	ep.PaddingTop = UDim.new(0, 5)
	ep.PaddingBottom = UDim.new(0, 5)
	ep.PaddingLeft = UDim.new(0, 5)
	ep.PaddingRight = UDim.new(0, 5)
	ep.Parent = eScroll

	local sideBtnRef
	local rebuildEmotes -- forward declare

	local function paintListSwitch()
		for _, ch in ipairs(listSwitch:GetChildren()) do
			if ch:IsA("TextButton") then ch:Destroy() end
		end
		local function mk(text, mode, xScale)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(0.48, -3, 1, 0)
			b.Position = UDim2.new(xScale, 0, 0, 0)
			b.BackgroundColor3 = State.emoteListMode == mode and Color3.fromRGB(34, 53, 105) or C.card
			b.Text = text
			b.FontFace = sans(Enum.FontWeight.Medium)
			b.TextSize = IS_MOBILE and 11 or 12
			b.TextColor3 = C.text
			b.AutoButtonColor = false
			b.ZIndex = 22
			b.Parent = listSwitch
			corner(b, 7)
			local st = Instance.new("UIStroke")
			st.Color = State.emoteListMode == mode and accent() or ((UI.setStyle and UI.setStyle.line) or C.sub)
			st.Transparency = State.emoteListMode == mode and 0.35 or 1
			st.Parent = b
			b.MouseButton1Click:Connect(function()
				State.emoteListMode = mode
				paintListSwitch()
				if rebuildEmotes then rebuildEmotes() end
			end)
		end
		mk("Behind", "behind", 0)
		mk("Front", "front", 0.52)
	end
	paintListSwitch()

	rebuildEmotes = function()
		for _, ch in ipairs(eScroll:GetChildren()) do
			if not ch:IsA("UIListLayout") and not ch:IsA("UIPadding") then
				ch:Destroy()
			end
		end

		local order = 0
		local function header(text, col)
			order = order + 1
			local h = Instance.new("TextLabel")
			h.Name = "Hdr_" .. text
			h.Size = UDim2.new(1, -4, 0, 22)
			h.BackgroundColor3 = C.dim
			h.BackgroundTransparency = 0.12
			h.Text = "  " .. text
			h.FontFace = sans(Enum.FontWeight.Bold)
			h.TextSize = 11
			h.TextColor3 = Theme.text
			h.TextXAlignment = Enum.TextXAlignment.Left
			h.LayoutOrder = order
			h.ZIndex = 14
			h.Parent = eScroll
			corner(h, 6)
			-- Echelon flat section header
			stroke(h, col, 1, 0.4)
		end

		local function add(emote, isStationary)
			order = order + 1
			local sel = false
			if isStationary then
				sel = State.mode == "stationary" and State.selectedStationary == emote
			else
				sel = State.mode == "follow" and State.selectedFollow == emote
			end
			local yawTag = ""
			if emote.defaultYaw and emote.defaultYaw ~= 0 then
				yawTag = "  (" .. tostring(emote.defaultYaw) .. "°)"
			end
			local b = Instance.new("TextButton")
			b.Name = "Emote_" .. emote.name
			b.Size = UDim2.new(1, -4, 0, 28)
			b.BackgroundColor3 = sel and Color3.fromRGB(34, 53, 105) or C.card
			b.Text = "  " .. emote.name .. yawTag
			b.FontFace = sans(Enum.FontWeight.Medium)
			b.TextSize = 11
			b.TextColor3 = Theme.text
			b.TextXAlignment = Enum.TextXAlignment.Left
			b.LayoutOrder = order
			b.ZIndex = 14
			b.Parent = eScroll
			corner(b, 7)
			stroke(b, sel and accent() or ((UI.setStyle and UI.setStyle.line) or C.sub), 1, sel and 0.2 or 0.65)
			b.MouseButton1Click:Connect(function()
				if isStationary then
					State.mode = "stationary"
					State.selectedStationary = emote
				else
					State.mode = "follow"
					State.selectedFollow = emote
				end
				-- force side from list
				State.side = emote.defaultSide or State.side
				if sideBtnRef then
					sideBtnRef.Text = State.side == 1 and "Behind" or "Front"
				end
				if emote.defaultYaw ~= nil then
					State.yawOffset = emote.defaultYaw
					if UI.yawLbl then UI.yawLbl.Text = "Rotate: " .. tostring(math.floor(State.yawOffset)) .. "°" end
				end
				rebuildEmotes()
				refreshUI()
				startFollow()
				refreshUI()
			end)
		end

		if State.emoteListMode == "behind" then
			header("BEHIND LIST", Theme.accent)
			for _, e in ipairs(BEHIND_EMOTES) do
				add(e, false)
			end
		else
			header("FRONT LIST", Theme.accent)
			for _, e in ipairs(FRONT_EMOTES) do
				add(e, false)
			end
		end
		header("CLOSE", Color3.fromRGB(45, 125, 190))
		for _, e in ipairs(STATIONARY_EMOTES) do
			add(e, true)
		end
	end
	rebuildEmotes()

	-- controls
	local cContent = section(tf, "Controls", true)
	local yawLbl = Instance.new("TextLabel")
	yawLbl.Size = UDim2.new(1, 0, 0, 14)
	yawLbl.BackgroundTransparency = 1
	yawLbl.Text = "Rotate: 0°"
	yawLbl.FontFace = sans(Enum.FontWeight.Regular)
	yawLbl.TextSize = 10
	yawLbl.TextColor3 = Theme.muted
	yawLbl.TextXAlignment = Enum.TextXAlignment.Left
	yawLbl.ZIndex = 13
	yawLbl.Parent = cContent
	UI.yawLbl = yawLbl

	local function setYaw(d)
		State.yawOffset = d
		if UI.yawLbl then UI.yawLbl.Text = "Rotate: " .. tostring(math.floor(d)) .. "°" end
	end

	local yawRow = Instance.new("Frame")
	yawRow.Size = UDim2.new(1, 0, 0, 28)
	yawRow.Position = UDim2.new(0, 0, 0, 16)
	yawRow.BackgroundTransparency = 1
	yawRow.ZIndex = 13
	yawRow.Parent = cContent
	gradBtn(yawRow, "-45°", UDim2.new(0.24, -2, 1, 0), UDim2.new(0, 0, 0, 0),
		Theme.accent, Color3.fromRGB(30, 58, 145), function() setYaw(State.yawOffset - 45) end)
	gradBtn(yawRow, "+45°", UDim2.new(0.24, -2, 1, 0), UDim2.new(0.25, 0, 0, 0),
		Theme.accent, Color3.fromRGB(30, 58, 145), function() setYaw(State.yawOffset + 45) end)
	gradBtn(yawRow, "0°", UDim2.new(0.24, -2, 1, 0), UDim2.new(0.5, 0, 0, 0),
		Color3.fromRGB(40, 70, 110), Color3.fromRGB(30, 50, 80), function() setYaw(0) end)
	gradBtn(yawRow, "180°", UDim2.new(0.24, -2, 1, 0), UDim2.new(0.75, 0, 0, 0),
		Color3.fromRGB(40, 70, 110), Color3.fromRGB(30, 50, 80), function() setYaw(180) end)

	local playRow = Instance.new("Frame")
	playRow.Size = UDim2.new(1, 0, 0, 46)
	playRow.Position = UDim2.new(0, 0, 0, 52)
	playRow.BackgroundColor3 = C.card
	playRow.BackgroundTransparency = 0
	playRow.BorderSizePixel = 0
	playRow.ZIndex = 13
	playRow.Parent = cContent
	corner(playRow, 8)
	local playTitle = Instance.new("TextLabel")
	playTitle.Position = UDim2.new(0, 34, 0, 5)
	playTitle.Size = UDim2.new(1, -104, 0, 18)
	playTitle.BackgroundTransparency = 1
	playTitle.Text = "Emote Playback"
	playTitle.TextColor3 = C.text
	playTitle.TextSize = 12
	playTitle.FontFace = sans(Enum.FontWeight.Bold)
	playTitle.TextXAlignment = Enum.TextXAlignment.Left
	playTitle.ZIndex = 14; playTitle.Parent = playRow
	icon(playRow, "smile", 16, Theme.accent, UDim2.new(0, 11, 0, 6))
	local playHint = Instance.new("TextLabel")
	playHint.Position = UDim2.new(0, 12, 0, 24)
	playHint.Size = UDim2.new(1, -82, 0, 14)
	playHint.BackgroundTransparency = 1
	playHint.Text = "Start or stop selected emote"
	playHint.TextColor3 = C.sub
	playHint.TextSize = 10
	playHint.FontFace = sans(Enum.FontWeight.Regular)
	playHint.TextXAlignment = Enum.TextXAlignment.Left
	playHint.ZIndex = 14; playHint.Parent = playRow
	local playToggle = Instance.new("TextButton")
	playToggle.Size = UDim2.fromOffset(48, 26)
	playToggle.Position = UDim2.new(1, -60, 0.5, -13)
	playToggle.BackgroundColor3 = C.dim
	playToggle.Text = ""
	playToggle.AutoButtonColor = false
	playToggle.ZIndex = 14; playToggle.Parent = playRow
	corner(playToggle, 20)
	local playKnob = Instance.new("Frame")
	playKnob.Size = UDim2.fromOffset(20, 20)
	playKnob.Position = UDim2.fromOffset(3, 3)
	playKnob.BackgroundColor3 = C.text
	playKnob.BorderSizePixel = 0
	playKnob.ZIndex = 15; playKnob.Parent = playToggle
	corner(playKnob, 20)
	local playStroke = Instance.new("UIStroke")
	playStroke.Color = (UI.setStyle and UI.setStyle.line) or C.sub; playStroke.Transparency = 0.55; playStroke.Parent = playToggle
	UI.playBtn = playToggle
	UI.playHint = playHint
	local function paintPlayToggle(on)
		playToggle.BackgroundColor3 = on and accent() or C.dim
		playKnob.Position = on and UDim2.new(1, -23, 0, 3) or UDim2.fromOffset(3, 3)
		playHint.Text = on and "Playing · tap to stop" or "Idle · tap to start"
	end
	playToggle.MouseButton1Click:Connect(function()
		if State.playing then stopFollow() else startFollow() end
		refreshUI()
	end)
	paintPlayToggle(State.playing)

	local sideRow = Instance.new("Frame")
	sideRow.Size = UDim2.new(1, 0, 0, 30)
	sideRow.Position = UDim2.new(0, 0, 0, 104)
	sideRow.BackgroundTransparency = 1
	sideRow.ZIndex = 13; sideRow.Parent = cContent
	sideBtnRef = gradBtn(sideRow, State.side == 1 and "Behind" or "Front", UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0),
		Theme.accent, Color3.fromRGB(30, 58, 145), function()
			State.side = -State.side
			sideBtnRef.Text = State.side == 1 and "Behind" or "Front"
			local em = State.mode == "stationary" and State.selectedStationary or State.selectedFollow
			if em and em.flipYawOnBehind then
				State.yawOffset = State.side == 1 and ((em.defaultYaw or 0) + em.flipYawOnBehind) or (em.defaultYaw or 0)
				if UI.yawLbl then UI.yawLbl.Text = "Rotate: " .. tostring(math.floor(State.yawOffset)) .. "°" end
			end
		end)

	UI.floatingButton = function()
		return lpMobileButtons.lpEmote and lpMobileButtons.lpEmote.button or nil
	end

	local function stopAllEmotes()
		for name, track in pairs(State.extrasTracks) do
			if track then pcall(function() track:Stop(0.1) end) end
			State.extrasTracks[name] = nil
			local slot = "extra_" .. name
			if State.animConns[slot] then pcall(function() State.animConns[slot]:Disconnect() end); State.animConns[slot] = nil end
		end
		stopFollow()
		refreshUI()
	end
	UI.stopAll = stopAllEmotes
	UI.toggleAll = function()
		if State.playing or next(State.extrasTracks) ~= nil then stopAllEmotes() else startFollow(); refreshUI() end
	end
	lpEmoteToggleAction = UI.toggleAll

	-- ===== SETTINGS TAB =====
	local sf = tabFrames.settings
	makeSlider(sf, "Distance", 0, 0.5, 5, State.offsetDist, function(v) State.offsetDist = v end)
	makeSlider(sf, "Height (optional)", 0, -3, 3, 0, function(v) State.heightOffset = v end)

	makeSlider(sf, "Anim Speed", 0, 0.3, 100, State.animSpeed, function(v) State.animSpeed = v end)
	makeSlider(sf, "Yaw Offset", 0, -180, 180, State.yawOffset, function(v) setYaw(v) end)

	local tip = Instance.new("TextLabel")
	tip.Size = UDim2.new(1, 0, 0, 48)
	tip.BackgroundTransparency = 1
	tip.Text = "R15 animations · Echelon Sus controls\nHeight default 0 · Executor: " .. EXECUTOR
	tip.FontFace = sans(Enum.FontWeight.Regular)
	tip.TextSize = 10
	tip.TextColor3 = Theme.muted
	tip.TextXAlignment = Enum.TextXAlignment.Left
	tip.ZIndex = 11
	tip.Parent = sf

	switchTab("target")
	main.BackgroundTransparency = 1
end
refreshUI = function()
	if UI.targetLbl then
		if State.target then
			UI.targetLbl.Text = "Target: " .. State.target.DisplayName .. " (@" .. State.target.Name .. ")"
			UI.targetLbl.TextColor3 = Theme.ok
		else
			UI.targetLbl.Text = "Target: None"
			UI.targetLbl.TextColor3 = Theme.muted
		end
	end
	local extraPlaying = next(State.extrasTracks) ~= nil
	local anyPlaying = State.playing or extraPlaying
	if UI.playBtn then
		UI.playBtn.BackgroundColor3 = anyPlaying and accent() or C.dim
		local knob = UI.playBtn:FindFirstChildOfClass("Frame")
		if knob then knob.Position = anyPlaying and UDim2.new(1, -23, 0, 3) or UDim2.fromOffset(3, 3) end
	end
	if UI.playHint then UI.playHint.Text = anyPlaying and "Playing · tap to stop" or "Idle · tap to start" end
	local floatButton = lpMobileButtons.lpEmote and lpMobileButtons.lpEmote.button
	if floatButton then floatButton.Text = anyPlaying and "Ⅱ" or "▶" end
	if UI.statusLbl then
		local em = State.mode == "stationary" and (State.selectedStationary and State.selectedStationary.name)
			or (State.selectedFollow and State.selectedFollow.name)
		UI.statusLbl.Text = State.playing and ("Playing · " .. (em or "?")) or (extraPlaying and "Playing" or "Idle")
		UI.statusLbl.TextColor3 = anyPlaying and Theme.accent2 or Theme.muted
	end
	if UI.yawLbl then UI.yawLbl.Text = "Rotate: " .. tostring(math.floor(State.yawOffset or 0)) .. "°" end
end

buildGui(parentPage)
task.defer(function()
	task.wait(0.35)
	notify("Info", "Echelon", "Emote controls ready · R15 animations", 3)
end)
LP.CharacterAdded:Connect(function()
	stopFollow()
	refreshUI()
end)
return UI
end

local emoteBuildOk, emoteBuildError = pcall(function()
	emoteController = buildTargetEmote(emotePage)
end)
if emoteBuildOk then
	setSusSubTab("Target")
end
if not emoteBuildOk then
	warn("[Echelon] Emotes tab failed to initialize: " .. tostring(emoteBuildError))
	for _, child in ipairs(emotePage:GetChildren()) do
		child:Destroy()
	end
	new("TextLabel", {
		Size = UDim2.new(1, -24, 0, 70),
		Position = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		Text = "Emotes could not be initialized. Check the executor console for details.",
		TextColor3 = C.sub,
		TextSize = 12,
		FontFace = sans(),
		TextWrapped = true,
	}, emotePage)
end

local pages = {
	Home = UI.homePage,
	GameHub = gameHubPage,
	Executor = UI.executorPage,
	LocalPlayer = UI.localPage,
	Animations = UI.animationsPage,
	CustomEmotes = UI.customEmotesPage,
	ScriptHub = UI.scriptHubPage,
	Players = UI.playersPage,
	Workspace = UI.workspacePage,
	Console = UI.consolePage,
	Settings = UI.settingsPage,
	Sus = UI.susPage,
}
local tabButtonsList = {}
local tabIconByButton = {}
local tabLabelByButton = {}
local currentTabBtn

UI.anim.indX = UI.anim.spring(0, function(x)
	UI.animatedBorder.Position = UDim2.new(0, x, 1, 0)
end, 34, 0.88, 0.05)
UI.anim.indW = UI.anim.spring(0, function(w)
	UI.animatedBorder.Size = UDim2.new(0, w, 0, 2)
end, 34, 0.88, 0.05)
local function moveIndicator(btn, instant)
	if not btn then
		return
	end
	local scale = UI.scaleValue or 1
	local x = (btn.AbsolutePosition.X - UI.tabsContainer.AbsolutePosition.X) / scale
	local width = btn.AbsoluteSize.X / scale
	local goalPos = UDim2.new(0, x, 1, 0)
	local goalSize = UDim2.new(0, width, 0, 2)
	if not instant and UI.anim.enabled() then
		UI.anim.indX.to(x)
		UI.anim.indW.to(width)
		return
	end
	UI.anim.indX.cancel(x)
	UI.anim.indW.cancel(width)
	if instant then
		UI.animatedBorder.Position = goalPos
		UI.animatedBorder.Size = goalSize
	else
		tweenService:Create(UI.animatedBorder, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = goalPos, Size = goalSize }):Play()
	end
end

local tabByPage = {}
UI.anim.pageSpring = UI.anim.spring(0, function(off)
	local shown = UI.anim.pageShown
	if shown then
		shown.Position = UDim2.new(0, 0, 0, off)
	end
end, 34, 0.9, 0.2)
local switchTab = function(tabBtn, targetPage)
	ov.close(true)
	local previousTab = currentTabBtn
	currentTabBtn = tabBtn
	for _, child in ipairs(tabButtonsList) do
		tweenService:Create(child, TweenInfo.new(0.2), { TextColor3 = C.sub }):Play()
		if tabIconByButton[child] then
			local icon = tabIconByButton[child]
			if icon:IsA("ImageLabel") then icon.ImageColor3 = C.sub else icon.TextColor3 = C.sub end
		end
		if tabLabelByButton[child] then tabLabelByButton[child].TextColor3 = C.sub end
	end
	tweenService:Create(tabBtn, TweenInfo.new(0.2), { TextColor3 = C.text }):Play()
	if tabIconByButton[tabBtn] then
		local icon = tabIconByButton[tabBtn]
		if icon:IsA("ImageLabel") then icon.ImageColor3 = C.text else icon.TextColor3 = C.text end
	end
	if tabLabelByButton[tabBtn] then tabLabelByButton[tabBtn].TextColor3 = C.text end
	UI.anim.pageSpring.cancel(0)
	for _, page in pairs(pages) do
		page.Visible = false
		page.Position = UDim2.new(0, 0, 0, 0)
	end
	local shownPage = pages[targetPage]
	shownPage.Visible = true
	if UI.settingsSubBar then
		UI.settingsSubBar.Visible = targetPage == "Settings"
	end
	if previousTab ~= tabBtn and UI.anim.enabled() then
		UI.anim.pageShown = shownPage
		shownPage.Position = UDim2.new(0, 0, 0, 16)
		UI.anim.pageSpring.cancel(16)
		UI.anim.pageSpring.to(0)
	end
	moveIndicator(tabBtn, false)
	if targetPage == "ScriptHub" and not hubLoaded then
		fetchScripts("")
	elseif targetPage == "Executor" then
		task.defer(relayout)
	elseif targetPage == "Players" then
		updatePlayers()
	elseif targetPage == "Workspace" then
		refreshWorkspace()
	elseif targetPage == "Music" then
		rescanMusic()
	end
end
goToPage = function(name)
	if tabByPage[name] then
		switchTab(tabByPage[name], name)
	end
end

local openSusConfirm
local function createTabBtn(tabName, targetPage, isFirst, iconName)
	local textWidth = 76
	pcall(function()
		textWidth = textService:GetTextSize(tabName, 15, Enum.Font.GothamMedium, Vector2.new(500, 30)).X
	end)
	local textBtn = new("TextButton", {
		Size = UDim2.new(0, math.ceil(textWidth) + 54, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = isFirst and C.text or C.sub,
		AutoButtonColor = false,
	}, UI.tabScroll)
	local tabIcon
	if type(iconName) == "string" and iconName:sub(1, 6) == "image:" then
		tabIcon = new("ImageLabel", {
			Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1,
			Image = "rbxassetid://" .. iconName:sub(7),
			ImageColor3 = isFirst and C.text or C.sub,
			ScaleType = Enum.ScaleType.Fit,
		}, textBtn)
	elseif type(iconName) == "string" and iconName:sub(1, 8) == "library:" then
		tabIcon = UI.newLibraryImageIcon(textBtn, iconName:sub(9), 20, isFirst and C.text or C.sub)
	else
		tabIcon = newIcon(textBtn, { iconName }, false, 15, isFirst and C.text or C.sub)
	end
	tabIcon.Position = UDim2.new(0, 10, 0.5, -10)
	tabIconByButton[textBtn] = tabIcon
	local tabLabel = new("TextLabel", {
		Name = "TabLabel",
		Position = UDim2.new(0, 38, 0, 0),
		Size = UDim2.new(1, -46, 1, 0),
		BackgroundTransparency = 1,
		Text = tabName,
		TextColor3 = isFirst and C.text or C.sub,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = sans(),
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, textBtn)
	tabLabelByButton[textBtn] = tabLabel
	table.insert(tabButtonsList, textBtn)
	tabByPage[targetPage] = textBtn
	textBtn.MouseButton1Click:Connect(function()
		if targetPage == "Sus" and openSusConfirm then
			openSusConfirm()
		else
			switchTab(textBtn, targetPage)
		end
	end)
	if isFirst then
		currentTabBtn = textBtn
		task.spawn(function()
			task.wait(0.05)
			moveIndicator(textBtn, true)
		end)
	end
	return textBtn
end

createTabBtn("Home", "Home", true, "library:house")
gameHubTabButton = createTabBtn("Detecting...", "GameHub", false, "image:0")
if gameHubIcon then
	gameHubIcon.Image = "rbxthumb://type=GameIcon&id=" .. tostring((game.GameId and game.GameId ~= 0) and game.GameId or game.PlaceId) .. "&w=150&h=150"
end
do
	local tabLabel = gameHubTabButton and gameHubTabButton:FindFirstChild("TabLabel")
	if tabLabel and tabLabel:IsA("TextLabel") then
		tabLabel.Text = gameHubName.Text
	end
	local tabIcon = gameHubTabButton and gameHubTabButton:FindFirstChildOfClass("ImageLabel")
	if tabIcon then
		tabIcon.Image = gameHubIcon.Image
	end
end
createTabBtn("Executor", "Executor", false, "library:code")
createTabBtn("Local Player", "LocalPlayer", false, "library:user")
createTabBtn("Animations", "Animations", false, "library:clapperboard")
createTabBtn("Custom Emotes", "CustomEmotes", false, "music-note")
if UI.sus.available then
	UI.sus.tabButton = createTabBtn("Sus", "Sus", false, "image:139829003087047")
	function UI.sus.clearBlur()
		if UI.sus.blur then
			pcall(function() UI.sus.blur:Destroy() end)
			UI.sus.blur = nil
		end
	end
	openSusConfirm = function()
		UI.sus.clearBlur()
		local blur = Instance.new("BlurEffect")
		blur.Name = "EchelonSusConfirmBlur"
		blur.Size = 18
		blur.Parent = game:GetService("Lighting")
		UI.sus.blur = blur
		ov.modal({
			title = "Confirmation",
			desc = "Do you really want to enter here?",
			okText = "Yes",
			cancelText = "No",
			onSubmit = function()
				UI.sus.clearBlur()
				switchTab(UI.sus.tabButton, "Sus")
				return true
			end,
			onCancel = function() UI.sus.clearBlur() end,
		})
	end
	onCleanup(function()
	UI.sus.clearBlur()
	if lpMobileButtons.lpEmote and lpMobileButtons.lpEmote.button then
		pcall(function() lpMobileButtons.lpEmote.button:Destroy() end)
		lpMobileButtons.lpEmote = nil
	end
end)
end
createTabBtn("Script Hub", "ScriptHub", false, "library:cloud-download")
createTabBtn("Players", "Players", false, "library:users")
createTabBtn("Workspace", "Workspace", false, "library:folder")
createTabBtn("Console", "Console", false, "teletype")
createTabBtn("Settings", "Settings", false, "library:settings")

function UI.hubOpen()
	return UI.content.Visible and not UI.anim.closing
end

UI.anim.hubSpring = UI.anim.spring(0, function(off)
	local r = UI.anim.rest
	if r then
		UI.windowFrame.Position = UDim2.new(r.X.Scale, r.X.Offset, r.Y.Scale, r.Y.Offset + off)
	end
end, 34, 0.86, 0.3)
function UI.anim.restore()
	local r = UI.anim.rest
	UI.anim.rest = nil
	if r then
		UI.windowFrame.Position = r
	end
end
UI.dock = { docked = false, busy = false, closing = false, home = nil, homeSize = nil, homeRadius = nil, target = nil, tween = nil, hidden = {}, dimmed = nil, watch = {} }
local setHubVisible
function setHubVisible(state)
	if UI.intro and UI.intro.active then
		UI.intro.openAfter = state
		UI.intro.requested = true
		return
	end
	if UI.intro and UI.intro.suppressNextOpen then
		UI.intro.suppressNextOpen = false
	end
	if UI.dock.docked and not UI.dock.busy and not state then
		UI.dock.close(true)
		return
	end
	ov.close(true)
	local A = UI.anim
	local changedVisibility = state ~= UI.hubOpen()
	if updateLPMobileVisibility then task.defer(updateLPMobileVisibility) end
	local animated = A.enabled() and changedVisibility and not UI.dock.busy
	A.visibilityToken += 1
	local visibilityToken = A.visibilityToken
	local baseSize = UDim2.new(0, 844, 0, 600)
	if changedVisibility then
		if state then UI.content.Visible = true end
		if settings.uiTransitions then
			if state then
				UI.windowFrame.Size = UDim2.new(0, 824, 0, 584)
				UI.content.BackgroundTransparency = math.max(settings.opacity, 0.24)
				tweenService:Create(UI.windowFrame, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = baseSize }):Play()
				tweenService:Create(UI.content, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = settings.opacity }):Play()
			else
				tweenService:Create(UI.windowFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.new(0, 824, 0, 584) }):Play()
				tweenService:Create(UI.content, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 }):Play()
			end
		else
			UI.windowFrame.Size = baseSize
			UI.content.BackgroundTransparency = settings.opacity
		end
	end
	if animated then
		local fresh = A.rest == nil
		if fresh then
			A.rest = UI.windowFrame.Position
		end
		if state then
			A.closing = false
			UI.content.Visible = true
			if fresh then
				A.hubSpring.snap(26)
			end
			A.hubSpring.to(0, function()
				UI.anim.restore()
				moveIndicator(currentTabBtn, true)
				relayout()
			end)
		else
			A.closing = true
			if fresh then
				A.hubSpring.snap(0)
			end
			A.hubSpring.to(16, function()
				A.closing = false
				UI.content.Visible = false
				UI.windowFrame.Size = baseSize
				UI.content.BackgroundTransparency = settings.opacity
				UI.anim.restore()
			end)
		end
	else
		A.hubSpring.cancel(0)
		UI.anim.restore()
		if state then
			A.closing = false
			UI.content.Visible = true
		else
			A.closing = true
			local closeDelay = settings.uiTransitions and 0.16 or 0
			if closeDelay == 0 then
				A.closing = false
				UI.content.Visible = false
				UI.windowFrame.Size = baseSize
				UI.content.BackgroundTransparency = settings.opacity
			else
				task.delay(closeDelay, function()
					if UI.anim.visibilityToken == visibilityToken then
						A.closing = false
						UI.content.Visible = false
						UI.windowFrame.Size = baseSize
						UI.content.BackgroundTransparency = settings.opacity
					end
				end)
			end
		end
	end
	if state then
		if not animated then
			task.defer(function()
				moveIndicator(currentTabBtn, true)
				relayout()
			end)
		end
		if UI.scriptHubPage.Visible and not hubLoaded then
			fetchScripts("")
		end
	end
	if UI.dock.sync then
		UI.dock.sync()
	end
end

function UI.dock.container()
	local gui = coreGui:FindFirstChild("RobloxGui")
	local box = gui and gui:FindFirstChild("SettingsClippingShield")
	box = box and box:FindFirstChild("SettingsShield")
	return box and box:FindFirstChild("MenuContainer")
end

function UI.dock.fit(container)
	local D = UI.dock
	D.reveal()
	local function hide(obj, prop)
		if obj[prop] then
			D.hidden[#D.hidden + 1] = { obj = obj, prop = prop }
			obj[prop] = false
		end
	end
	pcall(hide, container, "Visible")
	for _, gui in ipairs(coreGui:GetChildren()) do
		if gui:IsA("ScreenGui") and gui ~= UI.basesScreen and gui.Name:sub(1, 11) == "WindowHost:" then
			pcall(hide, gui, "Enabled")
		end
	end
	local round = UI.content:FindFirstChildOfClass("UICorner")
	if round then
		D.homeRadius = D.homeRadius or round.CornerRadius
		round.CornerRadius = UDim.new(0, 10)
	end
end

function UI.dock.reveal()
	local D = UI.dock
	local list = D.hidden
	D.hidden = {}
	for _, item in ipairs(list) do
		pcall(function()
			item.obj[item.prop] = true
		end)
	end
end

function UI.dock.unfit()
	local D = UI.dock
	D.reveal()
	local round = UI.content:FindFirstChildOfClass("UICorner")
	if round and D.homeRadius then
		round.CornerRadius = D.homeRadius
	end
	D.homeRadius = nil
	if D.homeSize then
		UI.windowFrame.Size = D.homeSize
		D.homeSize = nil
	end
end

function UI.dock.escape()
	local ok = pcall(function()
		local input = game:GetService("VirtualInputManager")
		input:SendKeyEvent(true, Enum.KeyCode.Escape, false, game)
		task.wait()
		input:SendKeyEvent(false, Enum.KeyCode.Escape, false, game)
	end)
	if not ok then
		pcall(function()
			guiService:SetMenuIsOpen(false)
		end)
	end
end

function UI.dock.rows()
	local drawer = coreGui:FindFirstChild("Drawer")
	local list = drawer and drawer:FindFirstChild("BelowFoldList", true)
	local out = {}
	if list then
		for _, row in ipairs(list:GetChildren()) do
			local box = row.Name ~= "Echelon OS" and row:FindFirstChild("IconContainer")
			local icon = box and box:FindFirstChild("Icon")
			if icon and icon:IsA("TextLabel") then
				out[#out + 1] = icon
			end
		end
	end
	return out
end

function UI.dock.regular(icon)
	local face = icon.FontFace
	icon.FontFace = Font.new(face.Family, Enum.FontWeight.Regular, face.Style)
end

function UI.dock.dim()
	local D = UI.dock
	D.unwatch()
	local icons = D.rows()
	for _, icon in ipairs(icons) do
		if icon.FontFace.Weight == Enum.FontWeight.Bold then
			D.dimmed = icon
			D.regular(icon)
		end
	end
	for _, icon in ipairs(icons) do
		D.watch[#D.watch + 1] = icon:GetPropertyChangedSignal("FontFace"):Connect(function()
			if not D.docked or D.closing or icon.FontFace.Weight ~= Enum.FontWeight.Bold then
				return
			end
			if icon == D.dimmed then
				D.regular(icon)
			else
				D.close(false)
			end
		end)
	end
end

function UI.dock.unwatch()
	local D = UI.dock
	for _, conn in ipairs(D.watch) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	D.watch = {}
end

function UI.dock.undim()
	local D = UI.dock
	D.unwatch()
	local icon = D.dimmed
	D.dimmed = nil
	if not icon or not icon.Parent then
		return
	end
	for _, other in ipairs(D.rows()) do
		if other ~= icon and other.FontFace.Weight == Enum.FontWeight.Bold then
			return
		end
	end
	local face = icon.FontFace
	icon.FontFace = Font.new(face.Family, Enum.FontWeight.Bold, face.Style)
end

function UI.dock.center(container)
	local inner = container.Parent
	local room = inner:IsA("GuiObject") and inner.AbsoluteSize or UI.basesScreen.AbsoluteSize
	local pos, size, anchor = container.Position, container.AbsoluteSize, container.AnchorPoint
	local inset = guiService:GetGuiInset()
	return Vector2.new(
		pos.X.Scale * room.X + pos.X.Offset + size.X * (0.5 - anchor.X),
		pos.Y.Scale * room.Y + pos.Y.Offset + size.Y * (0.5 - anchor.Y) - inset.Y
	)
end

function UI.dock.cancel()
	local D = UI.dock
	if D.tween then
		local tw = D.tween
		D.tween = nil
		pcall(function()
			tw:Cancel()
		end)
	end
end

function UI.dock.open()
	local D = UI.dock
	local container = D.container()
	if not container then
		setHubVisible(true)
		return
	end
	D.cancel()
	local frame = UI.windowFrame
	if not D.docked then
		D.home = frame.Position
		D.homeSize = frame.Size
	end
	D.docked = true
	D.closing = false
	local center = UI.dock.center(container)
	local now = frame.AbsolutePosition + frame.AbsoluteSize / 2
	local p = frame.Position
	local target = UDim2.new(p.X.Scale, p.X.Offset + (center.X - now.X), p.Y.Scale, p.Y.Offset + (center.Y - now.Y))
	D.target = target
	local scale = math.max(UI.scaleValue or 1, 0.1)
	frame.Size = UDim2.fromOffset(container.AbsoluteSize.X / scale, container.AbsoluteSize.Y / scale)
	local animated = UI.anim.enabled()
	if animated then
		frame.Position = UDim2.new(target.X.Scale, target.X.Offset, target.Y.Scale, target.Y.Offset + UI.basesScreen.AbsoluteSize.Y)
	else
		frame.Position = target
	end
	D.busy = true
	setHubVisible(true)
	D.busy = false
	D.fit(container)
	D.dim()
	if UI.dock.sync then
		UI.dock.sync()
	end
	if animated then
		local tw = tweenService:Create(frame, TweenInfo.new(0.36, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = target })
		D.tween = tw
		tw:Play()
	end
end

function UI.dock.close(pressEsc)
	local D = UI.dock
	if not D.docked or D.closing then
		return
	end
	D.closing = true
	D.cancel()
	D.undim()
	if UI.dock.sync then
		UI.dock.sync()
	end
	if pressEsc then
		task.spawn(D.escape)
	end
	local frame = UI.windowFrame
	local function finish()
		D.tween = nil
		D.docked = false
		D.busy = true
		setHubVisible(false)
		D.busy = false
		D.closing = false
		D.unfit()
		frame.Position = D.home or UI.WINDOW_DEFAULT_POS
		if UI.dock.sync then
			UI.dock.sync()
		end
	end
	if not UI.anim.enabled() then
		finish()
		return
	end
	local p = frame.Position
	local away = UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset + UI.basesScreen.AbsoluteSize.Y)
	local tw = tweenService:Create(frame, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = away })
	D.tween = tw
	tw.Completed:Once(function(state)
		if D.tween == tw and state == Enum.PlaybackState.Completed then
			finish()
		end
	end)
	tw:Play()
end

function UI.dock.toggle()
	if UI.intro and UI.intro.active then
		UI.intro.picked = true
		return
	end
	if UI.hubOpen() then
		if UI.dock.docked then
			UI.dock.close(false)
		else
			setHubVisible(false)
		end
	else
		UI.dock.open()
	end
end

track(guiService.MenuClosed:Connect(function()
	if UI.dock.docked and UI.hubOpen() then
		UI.dock.close(false)
	end
end))
onCleanup(function()
	UI.dock.cancel()
	UI.dock.undim()
	UI.dock.reveal()
	if UI.dock.docked and UI.dock.home then
		UI.windowFrame.Position = UI.dock.home
	end
	if UI.dock.homeSize then
		UI.windowFrame.Size = UI.dock.homeSize
	end
	UI.dock.docked = false
end)

UI.closeButton.MouseButton1Click:Connect(function()
	setHubVisible(false)
end)
UI.dotsBtn.MouseButton1Click:Connect(function()
	goToPage("Settings")
end)
UI.searchTopBtn.MouseButton1Click:Connect(function()
	UI.search.toggle()
end)

local dragging = false
local dragInput, dragStart, startPos

function UI.beginDrag(input)
	if UI.dock.docked then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = UI.windowFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				if settings.rememberPos and not UI.dock.docked then
					local wp = UI.windowFrame.Position
					setSetting("winX", wp.X.Offset)
					setSetting("winY", wp.Y.Offset)
				end
			end
		end)
	end
end
function UI.trackDragInput(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end
UI.topBar.InputBegan:Connect(UI.beginDrag)
UI.topBar.InputChanged:Connect(UI.trackDragInput)
UI.titleBox.InputBegan:Connect(function(input)
	if not UI.titleBox:IsFocused() then
		UI.beginDrag(input)
	end
end)
UI.titleBox.InputChanged:Connect(UI.trackDragInput)

track(userInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		UI.windowFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
	local drag = env.EchelonOSSliderDrag
	local dragType = env.EchelonOSSliderDragType
	if drag and input.UserInputType == Enum.UserInputType.MouseMovement then
		-- Mouse movement only changes a slider while the left button is physically held.
		if userInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and dragType == Enum.UserInputType.MouseButton1 then
			drag(input.Position.X)
		else
			env.EchelonOSSliderDrag = nil
	env.EchelonOSSliderDragType = nil
			env.EchelonOSSliderDragType = nil
		end
	elseif drag and input.UserInputType == Enum.UserInputType.Touch and dragType == Enum.UserInputType.Touch then
		drag(input.Position.X)
	end
end))
track(userInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		env.EchelonOSSliderDrag = nil
	env.EchelonOSSliderDragType = nil
		env.EchelonOSSliderDragType = nil
	end
end))

track(userInputService.InputBegan:Connect(function(input)
	local inputType = input.UserInputType
	local mouseBindName = nil
	if inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.MouseButton2 or inputType == Enum.UserInputType.MouseButton3 then
		mouseBindName = inputType.Name
	end

	if capturingKey then
		if inputType == Enum.UserInputType.Keyboard then
			if input.KeyCode == Enum.KeyCode.Escape then
				capturingKey(nil)
			elseif input.KeyCode == Enum.KeyCode.Backspace then
				capturingKey({ Name = "None" })
			elseif input.KeyCode ~= Enum.KeyCode.Unknown then
				capturingKey(input.KeyCode)
			end
		elseif mouseBindName then
			capturingKey({ Name = mouseBindName })
		end
		return
	end

	if inputType ~= Enum.UserInputType.Keyboard and not mouseBindName then return end

	local focused = userInputService:GetFocusedTextBox()
	if not focused then
		local pressed = mouseBindName or input.KeyCode.Name
		for featureKey, cfg in pairs(lpControlKeys) do
			if settings[cfg.bind] == pressed and pressed ~= "None" then runLPControl(featureKey); return end
		end
	end

	if input.KeyCode.Name == settings.toggleKey and not focused then
		setHubVisible(not UI.hubOpen())
		return
	end
	if not focused then
		local keyName = input.KeyCode.Name
		if keyName ~= "None" and keyName ~= "Unknown" then
			if keyName == settings.musicPlayKey then
				musicTogglePlay()
				return
			elseif keyName == settings.musicNextKey then
				musicNext()
				return
			elseif keyName == settings.musicPrevKey then
				musicPrev()
				return
			elseif keyName == settings.streamerKey then
				setSetting("streamerMode", not settings.streamerMode)
				notify("Streamer Mode " .. (settings.streamerMode and "on" or "off"), "info")
				return
			end
		end
	end
	if not UI.content.Visible then
		return
	end

	local ctrl = userInputService:IsKeyDown(Enum.KeyCode.LeftControl)
		or userInputService:IsKeyDown(Enum.KeyCode.RightControl)
		or userInputService:IsKeyDown(Enum.KeyCode.LeftMeta)
		or userInputService:IsKeyDown(Enum.KeyCode.RightMeta)
	local shift = userInputService:IsKeyDown(Enum.KeyCode.LeftShift) or userInputService:IsKeyDown(Enum.KeyCode.RightShift)
	local kc = input.KeyCode
	local onExecutor = UI.executorPage.Visible

	if kc.Name == settings.execKey and onExecutor then
		execute()
	elseif ctrl and kc == Enum.KeyCode.S then
		local n = saveDirty(true)
		notify("Saved " .. n .. " script(s)", "success")
	elseif ctrl and kc == Enum.KeyCode.F and onExecutor then
		openFind()
	elseif focused == UI.editorBox then
		if ctrl and kc == Enum.KeyCode.Z then
			if shift then
				redo()
			else
				undo()
			end
		elseif ctrl and kc == Enum.KeyCode.Y then
			redo()
		elseif ctrl and kc == Enum.KeyCode.Slash then
			toggleComment()
		elseif kc == Enum.KeyCode.Tab then
			local before = UI.editorBox.Text
			task.delay(0.05, function()
				if UI.editorBox:IsFocused() and UI.editorBox.Text == before and lastText == before then
					local cur = UI.editorBox.CursorPosition
					if cur >= 1 then
						local spaces = string.rep(" ", settings.tabSize)
						commitEdit(before:sub(1, cur - 1) .. spaces .. before:sub(cur), cur + #spaces)
					end
				end
			end)
		end
	end
end))

UI.search = {
	open = false,
	index = 1,
	results = {},
	rows = {},
	pages = {
		{ "Home", "Home" },
		{ "Executor", "Executor" },
		{ "Local Player", "LocalPlayer" },
		{ "Script Hub", "ScriptHub" },
		{ "Players", "Players" },
		{ "Workspace", "Workspace" },
		{ "Console", "Console" },
		{ "Remote Spy", "Console", "remote" },
		{ "HTTP Spy", "Console", "http" },
		{ "Settings", "Settings" },
	},
	icons = {
		Page = { "arrow-medium-right" },
		Setting = { "gear" },
		Script = { "play-small" },
		Music = { "music-note" },
		Player = { "person" },
		Hub = { "globe-detailed" },
	},
}

UI.search.backdrop = new("TextButton", {
	Name = "GlobalSearch",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.45,
	AutoButtonColor = false,
	Text = "",
	Visible = false,
	ZIndex = 60,
}, UI.windowFrame)
corner(UI.search.backdrop, 12)

UI.search.card = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 70),
	Size = UDim2.fromOffset(560, 56),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.02,
	Active = true,
	ZIndex = 61,
}, UI.search.backdrop)
corner(UI.search.card, 12)
new("UIStroke", { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.9, Thickness = 1 }, UI.search.card)

do
	local icon = newIcon(UI.search.card, { "magnifying-glass" }, false, 20, C.sub)
	icon.Position = UDim2.new(0, 16, 0, 18)
	icon.ZIndex = 62
end
UI.search.box = new("TextBox", {
	Position = UDim2.new(0, 48, 0, 0),
	Size = UDim2.new(1, -64, 0, 56),
	BackgroundTransparency = 1,
	Text = "",
	PlaceholderText = "Search settings, scripts, music, players...",
	PlaceholderColor3 = C.sub,
	TextColor3 = C.text,
	TextSize = 16,
	FontFace = sans(),
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
	ZIndex = 62,
}, UI.search.card)

UI.search.list = new("ScrollingFrame", {
	Position = UDim2.new(0, 8, 0, 60),
	Size = UDim2.new(1, -16, 0, 0),
	BackgroundTransparency = 1,
	ScrollBarThickness = 4,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ZIndex = 62,
}, UI.search.card)
new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, UI.search.list)

function UI.search.score(title, desc, words)
	local t, d = title:lower(), (desc or ""):lower()
	local score = 0
	for _, word in ipairs(words) do
		if t:sub(1, #word) == word then
			score += 4
		elseif t:find(word, 1, true) then
			score += 3
		elseif d:find(word, 1, true) then
			score += 1
		else
			return 0
		end
	end
	return score
end

function UI.search.pageOf(obj)
	local cur = obj
	while cur do
		if cur == UI.settingsPage then
			return "Settings", "Settings"
		elseif cur == UI.localPage then
			return "LocalPlayer", "Local Player"
		end
		cur = cur.Parent
	end
	return nil
end

function UI.search.collect(query)
	local S = UI.search
	local words = {}
	for word in query:lower():gmatch("%S+") do
		words[#words + 1] = word
	end
	local groups = { Page = {}, Setting = {}, Script = {}, Player = {} }
	if #words == 0 then
		for _, page in ipairs(S.pages) do
			groups.Page[#groups.Page + 1] = { kind = "Page", title = page[1], page = page[2], spy = page[3], score = 1 }
		end
	else
		for _, page in ipairs(S.pages) do
			local score = S.score(page[1], nil, words)
			if score > 0 then
				groups.Page[#groups.Page + 1] = { kind = "Page", title = page[1], page = page[2], spy = page[3], score = score }
			end
		end
		for _, root in ipairs({ UI.settingsPage, UI.localPage }) do
			for _, obj in ipairs(root:GetDescendants()) do
				local title = obj:GetAttribute("SearchTitle")
				if title then
					local score = S.score(title, obj:GetAttribute("SearchDesc"), words)
					if score > 0 then
						local pageKey, label = S.pageOf(obj)
						groups.Setting[#groups.Setting + 1] = { kind = "Setting", title = title, page = pageKey, label = label, target = obj, score = score }
					end
				end
			end
		end
		for _, obj in ipairs(UI.quickScriptsScroll:GetChildren()) do
			local title = obj:GetAttribute("SearchTitle")
			if title then
				local score = S.score(title, nil, words)
				if score > 0 then
					groups.Script[#groups.Script + 1] = { kind = "Script", title = title, page = "Executor", label = "Quick Script", target = obj, score = score }
				end
			end
		end
		for _, p in ipairs(players:GetPlayers()) do
			local score = math.max(S.score(p.DisplayName, p.Name, words), S.score(p.Name, nil, words))
			if score > 0 then
				groups.Player[#groups.Player + 1] = { kind = "Player", title = UI.stream.player(p, p.DisplayName ~= p.Name and p.DisplayName or p.Name), page = "Players", label = "Player", text = p.Name, score = score }
			end
		end
	end
	local out = {}
	for _, kind in ipairs({ "Page", "Setting", "Script", "Player" }) do
		local list = groups[kind]
		table.sort(list, function(a, b)
			if a.score ~= b.score then
				return a.score > b.score
			end
			return a.title < b.title
		end)
		for i = 1, math.min(#list, kind == "Page" and 12 or 6) do
			out[#out + 1] = list[i]
		end
	end
	if #words > 0 then
		out[#out + 1] = { kind = "Hub", title = "Search Script Hub for '" .. query .. "'", page = "ScriptHub", label = "Script Hub", text = query }
	end
	return out
end

function UI.search.flash(obj)
	if not obj or not obj.Parent then
		return
	end
	local glow = new("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ZIndex = 20,
		Active = false,
	}, obj)
	accentize(glow)
	corner(glow, 8)
	task.spawn(function()
		for _ = 1, 2 do
			tweenService:Create(glow, TweenInfo.new(0.35), { BackgroundTransparency = 0.88 }):Play()
			task.wait(0.4)
			tweenService:Create(glow, TweenInfo.new(0.35), { BackgroundTransparency = 0.55 }):Play()
			task.wait(0.4)
		end
		tweenService:Create(glow, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
		task.wait(0.55)
		glow:Destroy()
	end)
end

function UI.search.reveal(obj)
	local scroll = obj.Parent
	while scroll and not scroll:IsA("ScrollingFrame") do
		scroll = scroll.Parent
	end
	if not scroll then
		return
	end
	local scale = UI.scaleValue or 1
	local horizontal = scroll.ScrollingDirection == Enum.ScrollingDirection.X
	if horizontal then
		local x = scroll.CanvasPosition.X + (obj.AbsolutePosition.X - scroll.AbsolutePosition.X) / scale - 12
		scroll.CanvasPosition = Vector2.new(math.max(x, 0), 0)
	else
		local y = scroll.CanvasPosition.Y + (obj.AbsolutePosition.Y - scroll.AbsolutePosition.Y) / scale - 40
		scroll.CanvasPosition = Vector2.new(0, math.max(y, 0))
	end
end

function UI.search.activate(result)
	local S = UI.search
	if not result then
		return
	end
	S.close()
	goToPage(result.page)
	if result.kind == "Setting" or result.kind == "Script" then
		task.delay(0.4, function()
			if result.target and result.target.Parent then
				S.reveal(result.target)
				task.wait(0.05)
				S.flash(result.target)
			end
		end)
	elseif result.kind == "Page" and result.spy then
		if UI.spy and UI.spy.show then
			UI.spy.show(true, result.spy)
		end
	elseif result.kind == "Music" then
		UI.musicSearch.Text = result.text
	elseif result.kind == "Player" then
		UI.plSearch.Text = result.text
	elseif result.kind == "Hub" then
		UI.searchBox.Text = result.text
		fetchScripts(result.text)
	end
end

function UI.search.select(index)
	local S = UI.search
	if #S.results == 0 then
		return
	end
	S.index = ((index - 1) % #S.results) + 1
	for i, entry in ipairs(S.rows) do
		entry.row.BackgroundTransparency = i == S.index and 0.55 or 1
	end
	local row = S.rows[S.index] and S.rows[S.index].row
	if row then
		local top = row.AbsolutePosition.Y - S.list.AbsolutePosition.Y
		local scale = UI.scaleValue or 1
		if top < 0 then
			S.list.CanvasPosition = Vector2.new(0, math.max(S.list.CanvasPosition.Y + top / scale, 0))
		elseif top + row.AbsoluteSize.Y > S.list.AbsoluteSize.Y then
			S.list.CanvasPosition = Vector2.new(0, S.list.CanvasPosition.Y + (top + row.AbsoluteSize.Y - S.list.AbsoluteSize.Y) / scale)
		end
	end
end

function UI.search.render()
	local S = UI.search
	for _, entry in ipairs(S.rows) do
		entry.row:Destroy()
	end
	S.rows = {}
	S.results = S.collect(S.box.Text)
	local order = 0
	for _, result in ipairs(S.results) do
		order += 1
		local row = new("TextButton", {
			Size = UDim2.new(1, 0, 0, 38),
			BackgroundColor3 = C.dim,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = order,
			ZIndex = 63,
		}, S.list)
		corner(row, 8)
		local icon = newIcon(row, S.icons[result.kind], false, 18, C.sub)
		icon.Position = UDim2.new(0, 12, 0.5, -11)
		icon.ZIndex = 64
		new("TextLabel", {
			Position = UDim2.new(0, 44, 0, 0),
			Size = UDim2.new(1, -190, 1, 0),
			BackgroundTransparency = 1,
			Text = result.title,
			TextColor3 = C.text,
			TextSize = 15,
			FontFace = sans(),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 64,
		}, row)
		new("TextLabel", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 0),
			Size = UDim2.new(0, 130, 1, 0),
			BackgroundTransparency = 1,
			Text = result.label or result.kind,
			TextColor3 = C.sub,
			TextSize = 12,
			FontFace = sans(Enum.FontWeight.Medium),
			TextXAlignment = Enum.TextXAlignment.Right,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 64,
		}, row)
		local slot = #S.rows + 1
		row.MouseEnter:Connect(function()
			S.select(slot)
		end)
		row.MouseButton1Click:Connect(function()
			S.activate(result)
		end)
		S.rows[slot] = { row = row, result = result }
	end
	local count = #S.rows
	local height = math.min(count * 40, 360)
	S.list.Size = UDim2.new(1, -16, 0, height)
	S.card.Size = UDim2.fromOffset(560, 56 + (count > 0 and (height + 12) or 0))
	S.index = 1
	S.select(1)
end

function UI.search.show()
	local S = UI.search
	if S.open then
		return
	end
	S.open = true
	S.backdrop.Visible = true
	S.box.Text = ""
	S.render()
	task.defer(function()
		if S.open then
			S.box:CaptureFocus()
		end
	end)
end

function UI.search.close()
	local S = UI.search
	if not S.open then
		return
	end
	S.open = false
	S.backdrop.Visible = false
	S.box:ReleaseFocus()
end

function UI.search.toggle()
	if UI.search.open then
		UI.search.close()
	else
		UI.search.show()
	end
end

UI.search.box:GetPropertyChangedSignal("Text"):Connect(function()
	if UI.search.open then
		UI.search.render()
	end
end)
UI.search.box.FocusLost:Connect(function(enterPressed)
	if enterPressed and UI.search.open then
		local entry = UI.search.rows[UI.search.index]
		if entry then
			UI.search.activate(entry.result)
		end
	end
end)
UI.search.backdrop.MouseButton1Click:Connect(function()
	UI.search.close()
end)
track(userInputService.InputBegan:Connect(function(input)
	local S = UI.search
	if not S.open then
		return
	end
	if input.KeyCode == Enum.KeyCode.Escape then
		S.close()
	elseif input.KeyCode == Enum.KeyCode.Down then
		S.select(S.index + 1)
	elseif input.KeyCode == Enum.KeyCode.Up then
		S.select(S.index - 1)
	end
end))
onCleanup(function()
	UI.search.open = false
end)
local idleConn
bind("antiIdle", function(v)
	if v then
		if not idleConn then
			idleConn = players.LocalPlayer.Idled:Connect(function()
				virtualUser:CaptureController()
				virtualUser:ClickButton2(Vector2.new())
			end)
		end
	elseif idleConn then
		idleConn:Disconnect()
		idleConn = nil
	end
end)
onCleanup(function()
	if idleConn then
		idleConn:Disconnect()
		idleConn = nil
	end
end)

local function applyFps()
	if setfpscap then
		pcall(setfpscap, settings.unlockFps and settings.fpsCap or 60)
	end
end
bind("unlockFps", applyFps, true)
bind("fpsCap", function()
	if settings.unlockFps then
		applyFps()
	end
end, true)

bind("highlight", refreshEditor, true)
bind("fontSize", applyFont, true)
bind("lineNumbers", function()
	relayout()
end, true)
bind("highlightLine", updateCursorUI, true)
bind("indentGuides", function()
	IND.guideKey = nil
	IND.drawGuides(true)
end, true)
bind("bracketMatch", function()
	IND.drawBrackets()
end, true)
bind("errorIndicators", function(v)
	if v then
		IND.lintText = nil
		IND.update()
	else
		IND.setError(nil, nil)
	end
end, true)
bind("accent", function()
	IND.guideKey = nil
	IND.update()
end, true)
bind("statusBar", function(v)
	UI.statusBar.Visible = v
end)
bind("topmost", function(v)
	UI.basesScreen.DisplayOrder = v and 2000 or 100
end)
bind("opacity", function(v)
	UI.content.BackgroundTransparency = v
end)
bind("uiScale", function()
	UI.scaleToken = (UI.scaleToken or 0) + 1
	local mine = UI.scaleToken
	task.delay(0.12, function()
		if running and mine == UI.scaleToken then
			UI.applyScale()
		end
	end)
end, true)
UI.auto = { last = 0, tries = 0 }

function UI.auto.rejoin()
	if not settings.autoRejoin then
		return
	end
	local now = os.clock()
	if now - UI.auto.last > 120 then
		UI.auto.tries = 0
	end
	if now - UI.auto.last < 8 or UI.auto.tries >= 5 then
		return
	end
	UI.auto.last = now
	UI.auto.tries += 1
	local attempt = UI.auto.tries
	notify("Disconnected. Rejoining in 3 seconds...", "warn")
	task.delay(3, function()
		if not settings.autoRejoin or not running then
			return
		end
		local ok = pcall(function()
			local teleport = game:GetService("TeleportService")
			local lp = players.LocalPlayer
			if attempt == 1 and #players:GetPlayers() > 1 then
				teleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
			else
				teleport:Teleport(game.PlaceId, lp)
			end
		end)
		if not ok then
			notify("Could not rejoin automatically", "error", "arrow-spin-clockwise")
		end
	end)
end

track(guiService.ErrorMessageChanged:Connect(function()
	local ok, message = pcall(function()
		return guiService:GetErrorMessage()
	end)
	if ok and type(message) == "string" and message ~= "" then
		UI.auto.rejoin()
	end
end))

UI.power = { low = false, cap = 15 }

function UI.power.apply()
	if not setfpscap then
		return
	end
	if settings.lowPower and UI.power.low then
		pcall(setfpscap, UI.power.cap)
	else
		pcall(setfpscap, settings.unlockFps and settings.fpsCap or 60)
	end
end

track(userInputService.WindowFocusReleased:Connect(function()
	UI.power.low = true
	UI.power.apply()
end))
track(userInputService.WindowFocused:Connect(function()
	UI.power.low = false
	UI.power.apply()
end))
bind("lowPower", UI.power.apply, true)
onCleanup(function()
	UI.power.low = false
	UI.power.apply()
end)
do
	local cam = workspace.CurrentCamera
	if cam then
		pcall(function()
			track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				UI.applyScale()
			end))
		end)
	end
end
UI.modalBtn = new("TextButton", {
	Name = "ModalHandler",
	Size = UDim2.new(0, 0, 0, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Text = "",
	Selectable = false,
	ZIndex = 1,
}, UI.content)
bind("modalHandler", function(v)
	pcall(function()
		UI.modalBtn.Modal = v == true
	end)
end)
bind("accent", function()
	applyAccentTargets()
	renderScriptTabs()
	UI.caseBtn.TextColor3 = caseSensitive and accent() or C.text
	if findOpen then
		drawMatches()
	end
end, true)

local function waitPath(root, names, timeout)
	local obj = root
	for _, name in ipairs(names) do
		obj = obj and obj:WaitForChild(name, timeout)
	end
	return obj
end

UI.drawer = { rows = {}, legacy = {}, pending = setmetatable({}, { __mode = "k" }), outline = "rbxassetid://99767531103139" }

function UI.drawer.image(active)
	return active and UI.assets.logo or UI.drawer.outline
end

function UI.dock.sync()
	local active = UI.hubOpen() and not UI.dock.closing
	local alive = {}
	for _, row in ipairs(UI.drawer.rows) do
		if row.Parent then
			alive[#alive + 1] = row
			local img = row:FindFirstChild("EchelonOSIcon", true)
			if img then
				img.Image = UI.drawer.image(active)
			end
		end
	end
	UI.drawer.rows = alive
	local live = {}
	for _, button in ipairs(UI.drawer.legacy) do
		if button.Parent then
			live[#live + 1] = button
			local img = button:FindFirstChild("IntegrationIcon", true)
			if img then
				img.Image = UI.drawer.image(active)
			end
		end
	end
	UI.drawer.legacy = live
end

function UI.drawer.inject(list)
	if UI.drawer.pending[list] then
		return
	end
	UI.drawer.pending[list] = true
	task.spawn(function()
		local template = list:WaitForChild("music_entrypoint", 3) or list:FindFirstChild("selfie_view")
		if not template or not running or not list.Parent then
			return
		end
		local iconBox = template:WaitForChild("IconContainer", 3)
		local label = template:WaitForChild("Label", 3)
		if not iconBox or not label or list:FindFirstChild("Echelon OS") then
			return
		end
		local row = template:Clone()
		row.Name = "Echelon OS"
		row.LayoutOrder = 15
		local rowLabel = row:FindFirstChild("Label")
		if rowLabel then
			UI.brand.bind(rowLabel, tostring)
		end
		local rowBox = row:FindFirstChild("IconContainer")
		local glyph = rowBox and rowBox:FindFirstChild("Icon")
		if glyph then
			glyph.Visible = false
			new("ImageLabel", {
				Name = "EchelonOSIcon",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.new(0, 24, 0, 24),
				BackgroundTransparency = 1,
				Image = UI.drawer.image(UI.hubOpen() and not UI.dock.closing),
			}, rowBox)
		end
		row.Activated:Connect(UI.dock.toggle)
		row.Parent = list
		UI.drawer.rows[#UI.drawer.rows + 1] = row
	end)
end

function UI.drawer.scan(inst)
	if inst.Name == "BelowFoldList" then
		UI.drawer.inject(inst)
	elseif inst.Parent and inst.Parent.Name == "BelowFoldList" and (inst.Name == "music_entrypoint" or inst.Name == "selfie_view") then
		UI.drawer.inject(inst.Parent)
	end
end

function UI.drawer.watch(drawer)
	for _, inst in ipairs(drawer:GetDescendants()) do
		UI.drawer.scan(inst)
	end
	track(drawer.DescendantAdded:Connect(UI.drawer.scan))
end

do
	local existing = coreGui:FindFirstChild("Drawer")
	if existing then
		UI.drawer.watch(existing)
	end
	track(coreGui.ChildAdded:Connect(function(child)
		if child.Name == "Drawer" then
			UI.drawer.watch(child)
		end
	end))
end

function UI.drawer.legacyInject(nineDot)
	local canvas = waitPath(nineDot, { "ScrollingFrame", "MainCanvas" }, 10)
	if not canvas then
		return
	end
	local stale = canvas:FindFirstChild("Echelon OS")
	if stale then
		stale:Destroy()
	end
	canvas.AutomaticCanvasSize = Enum.AutomaticSize.Y

	local newBtn = new("ImageButton", {
		Name = "Echelon OS",
		Size = UDim2.new(1, 0, 0, 56),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
	}, canvas)
	table.insert(UI.drawer.legacy, newBtn)
	corner(newBtn, 8)

	local rowLabel = new("Frame", { Name = "RowLabel", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, newBtn)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8) }, rowLabel)
	padding(rowLabel, 0, 8, 0, 8)

	local iconHost = new("Frame", { Name = "IconHost", Size = UDim2.new(0, 44, 0, 44), BackgroundTransparency = 1 }, rowLabel)
	local iconFrame = new("Frame", { Name = "IntegrationIconFrame", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, iconHost)
	new("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center }, iconFrame)
	local icon = new("ImageLabel", {
		Name = "IntegrationIcon",
		Size = UDim2.new(0, 24, 0, 24),
		BackgroundTransparency = 1,
		Image = UI.drawer.image(UI.hubOpen() and not UI.dock.closing),
		ImageTransparency = 1,
	}, iconFrame)

	local labelHost = new("Frame", { Name = "Label", Size = UDim2.new(0, 0, 1, 0), BackgroundTransparency = 1 }, rowLabel)
	new("UIFlexItem", {}, labelHost)
	local text = new("TextLabel", {
		Name = "StyledTextLabel",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		FontFace = sans(),
		Text = UI.brand.name,
		TextSize = 20,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTransparency = 1,
	}, labelHost)
	new("UITextSizeConstraint", { MinTextSize = 20, MaxTextSize = 20 }, text)
	UI.brand.bind(text, tostring)

	local function getSiblingLabel()
		for _, child in ipairs(canvas:GetChildren()) do
			if child:IsA("ImageButton") and child ~= newBtn then
				local lbl = child:FindFirstChild("RowLabel")
				local lHost = lbl and lbl:FindFirstChild("Label")
				local st = lHost and lHost:FindFirstChild("StyledTextLabel")
				if st then
					return st
				end
			end
		end
		return nil
	end

	task.spawn(function()
		local siblingText
		repeat
			siblingText = getSiblingLabel()
			if not siblingText then
				task.wait(0.05)
			end
		until siblingText or not newBtn.Parent or not running
		if siblingText and newBtn.Parent then
			icon.ImageTransparency = siblingText.TextTransparency
			text.TextTransparency = siblingText.TextTransparency
			siblingText:GetPropertyChangedSignal("TextTransparency"):Connect(function()
				icon.ImageTransparency = siblingText.TextTransparency
				text.TextTransparency = siblingText.TextTransparency
			end)
		end
	end)

	newBtn.MouseEnter:Connect(function()
		newBtn.BackgroundTransparency = 0.95
	end)
	newBtn.MouseLeave:Connect(function()
		newBtn.BackgroundTransparency = 1
	end)
	newBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			newBtn.BackgroundTransparency = 0.6
		end
	end)
	newBtn.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			newBtn.BackgroundTransparency = 1
		end
	end)
	newBtn.MouseButton1Click:Connect(function()
		if UI.intro and UI.intro.active then
			UI.intro.picked = true
			return
		end
		setHubVisible(not UI.hubOpen())
	end)
end

task.spawn(function()
	local ok, subMenuHost = pcall(function()
		return waitPath(coreGui, { "TopBarApp", "TopBarApp", "UnibarLeftFrame", "UnibarMenu", "SubMenuHost" }, 15)
	end)
	if not ok or not subMenuHost or not running then
		return
	end
	local function tryInject(child)
		if child.Name == "nine_dot" then
			pcall(UI.drawer.legacyInject, child)
		end
	end
	local existing = subMenuHost:FindFirstChild("nine_dot")
	if existing then
		task.spawn(tryInject, existing)
	end
	track(subMenuHost.ChildAdded:Connect(function(child)
		task.spawn(tryInject, child)
	end))
end)

local menuState = {
	openPosition = UDim2.new(0.2, 52, 0.4, 0),
	closedPosition = UDim2.new(0.2, 52, 1.5, 0),
	tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
}

local function unlockMenu()
	if menuState.lockConnection then
		menuState.lockConnection:Disconnect()
		menuState.lockConnection = nil
	end
end
local function applyMenuLayout()
	if not menuState.container then
		return
	end
	unlockMenu()
	if not settings.moveMenu then
		return
	end
	local target = menuState.isOpen and menuState.openPosition or menuState.closedPosition
	local tw = tweenService:Create(menuState.container, menuState.tweenInfo, { Position = target })
	menuState.currentTween = tw
	tw:Play()
	if menuState.isOpen then
		tw.Completed:Once(function()
			if menuState.currentTween == tw and menuState.isOpen and settings.moveMenu and running then
				menuState.lockConnection = menuState.container:GetPropertyChangedSignal("Position"):Connect(function()
					menuState.container.Position = menuState.openPosition
				end)
			end
		end)
	end
end

bind("moveMenu", function(v)
	if not menuState.container then
		return
	end
	if v then
		if menuState.isOpen then
			applyMenuLayout()
		end
	else
		unlockMenu()
		menuState.currentTween = nil
		if menuState.originalPosition then
			menuState.container.Position = menuState.originalPosition
		end
	end
end, true)
bind("bgImage", function(v)
	if menuState.backgroundLabel then
		menuState.backgroundLabel.Visible = v
	end
end, true)
bind("bgTransparency", function(v)
	if menuState.backgroundLabel then
		menuState.backgroundLabel.ImageTransparency = v
	end
end, true)

task.spawn(function()
	local mc = waitPath(coreGui, { "RobloxGui", "SettingsClippingShield", "SettingsShield", "MenuContainer" }, 15)
	if not mc or not running then
		return
	end
	menuState.container = mc
	menuState.originalPosition = mc.Position

	local stale = mc:FindFirstChild("SunriseImage")
	if stale then
		stale:Destroy()
	end
	menuState.backgroundLabel = new("ImageLabel", {
		Name = "SunriseImage",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ImageTransparency = settings.bgTransparency,
		ZIndex = -10,
		ScaleType = Enum.ScaleType.Crop,
		Visible = settings.bgImage,
	}, mc)
	corner(menuState.backgroundLabel, 10)
	if getcustomasset and hasFS then
		task.spawn(function()
			pcall(function()
				if isfile("sunrise-bali-jungle.jpg") then
					menuState.backgroundLabel.Image = getcustomasset("sunrise-bali-jungle.jpg")
				end
			end)
		end)
	end

	track(guiService.MenuOpened:Connect(function()
		menuState.isOpen = true
		applyMenuLayout()
	end))
	track(guiService.MenuClosed:Connect(function()
		menuState.isOpen = false
		applyMenuLayout()
	end))
end)

onCleanup(function()
	unlockMenu()
	menuState.currentTween = nil
	if menuState.container and menuState.originalPosition then
		pcall(function()
			menuState.container.Position = menuState.originalPosition
		end)
	end
	if menuState.backgroundLabel then
		menuState.backgroundLabel:Destroy()
	end
	for _, list in ipairs({ UI.drawer.rows, UI.drawer.legacy }) do
		for _, b in ipairs(list) do
			pcall(function()
				b:Destroy()
			end)
		end
	end
end)

bind("theme", function(v)
	local t = themes[v] or themes[1]
	for k, c in pairs(t.colors) do
		HL[k] = c
	end
	refreshEditor()
end)
bind("editorHeight", function(v)
	UI.editorHolder.Size = UDim2.new(1, 0, 0, v)
	relayout()
end)
UI.applyWindowPos = function()
	if settings.rememberPos then
		UI.windowFrame.Position = UDim2.new(0.5, settings.winX, 0.5, settings.winY)
	end
end

function UI.mergeSavedScripts(loaded, listed)
	local taken = {}
	for _, d in ipairs(loaded) do
		taken[d.name:lower()] = true
	end
	local all = {}
	for _, d in ipairs(loaded) do
		all[#all + 1] = d
	end
	local created = false
	if #loaded == 0 then
		if listed == false then
			for _, n in ipairs(settings.tabOrder) do
				if type(n) == "string" then
					taken[n:lower()] = true
				end
			end
		end
		local name, n = "Script 1", 1
		while taken[name:lower()] do
			n += 1
			name = "Script " .. n
		end
		all[1] = { name = name, source = welcomeSource(), dirty = listed ~= false }
		created = true
	end
	local order = {}
	for i, n in ipairs(settings.tabOrder) do
		if type(n) == "string" then
			order[n] = i
		end
	end
	table.sort(all, function(a, b)
		local ia, ib = order[a.name] or math.huge, order[b.name] or math.huge
		if ia ~= ib then
			return ia < ib
		end
		return a.name:lower() < b.name:lower()
	end)
	for i = #scriptData, 1, -1 do
		scriptData[i] = nil
	end
	for i, d in ipairs(all) do
		scriptData[i] = d
	end
	scriptsLoaded = true
	UI.editorBox.TextEditable = true
	loadTab(1)
	if created and listed ~= false then
		saveTabOrder()
	end
end

applyAllSettings()
UI.applyWindowPos()
applyFont()
if not scriptsLoaded then
	UI.editorBox.TextEditable = false
end
loadTab(1)

env.EchelonOSCleanup = function()
	if settings.autoSave then
		pcall(saveDirty)
	end
	running = false
	env.EchelonOSSliderDrag = nil
	env.EchelonOSSliderDragType = nil
	for _, c in ipairs(connections) do
		pcall(function()
			c:Disconnect()
		end)
	end
	for _, fn in ipairs(extraCleanup) do
		pcall(fn)
	end
	pcall(function()
		UI.basesScreen:Destroy()
	end)
	env.EchelonOSCleanup = nil
	env.BasesMenuCleanup = nil
end
UI.intro = { active = false, played = false, openAfter = nil, suppressNextOpen = false, skip = false, clock = os.clock, gui = nil, blur = nil, tint = nil, conn = nil, inputConn = nil, bob = true, picked = false, requested = false, skipTutorial = false, tutorialConn = nil, hubOrder = nil, ringGui = nil }
UI.intro.config = {
	Icon = UI.assets.logo,
	Color = (UI.setStyle and UI.setStyle.accent) or Color3.fromRGB(55, 99, 255),
	IconSize = 128,
	LoadTime = 4,
	MaxLoadTime = 12,
	RealLoading = true,
	MaxAssets = 150,
	IntroTime = 3,
	BlurSize = 22,
	ShowLoader = true,
	ShowPercent = false,
	Shadow = true,
	ShadowOpacity = 0.45,
	SwipeAngle = 14.43,
	SwipeTime = 1.2,
	SwipeLeftToRight = true,
	Tutorial = true,
}

function UI.intro.wait(seconds)
	task.wait(seconds)
end

function UI.intro.frame()
	return runService.RenderStepped:Wait()
end

function UI.intro.destroy()
	local intro = UI.intro
	if intro.conn then
		pcall(function()
			intro.conn:Disconnect()
		end)
		intro.conn = nil
	end
	if intro.inputConn then
		pcall(function()
			intro.inputConn:Disconnect()
		end)
		intro.inputConn = nil
	end
	if intro.tutorialConn then
		pcall(function()
			intro.tutorialConn:Disconnect()
		end)
		intro.tutorialConn = nil
	end
	if intro.hubOrder then
		local order = intro.hubOrder
		intro.hubOrder = nil
		pcall(function()
			UI.basesScreen.DisplayOrder = order
		end)
	end
	for _, key in ipairs({ "gui", "blur", "tint", "ringGui" }) do
		local obj = intro[key]
		intro[key] = nil
		if obj then
			pcall(function()
				obj:Destroy()
			end)
		end
	end
end

function UI.intro.play()
	local intro = UI.intro
	local cfg = intro.config
	local clock = intro.clock
	local lighting = game:GetService("Lighting")
	local contentProvider = game:GetService("ContentProvider")
	local GUI_NAME, BLUR_NAME, TINT_NAME = "EchelonOSIntro", "EchelonOSIntroBlur", "EchelonOSIntroTint"
	local S = cfg.IconSize
	local SINE, QUINT, QUART = Enum.EasingStyle.Sine, Enum.EasingStyle.Quint, Enum.EasingStyle.Quart
	local OUT, INOUT = Enum.EasingDirection.Out, Enum.EasingDirection.InOut

	local function tween(obj, time, props, style, direction)
		local t = tweenService:Create(obj, TweenInfo.new(time, style or QUINT, direction or OUT), props)
		t:Play()
		return t
	end

	local function makeShadow(parent, blurRadius, offsetY, spread)
		if not cfg.Shadow then
			return nil
		end
		local ok, shadow = pcall(function()
			local s = Instance.new("UIShadow")
			s.Color = Color3.new(0, 0, 0)
			s.BlurRadius = UDim.new(0, blurRadius)
			s.Offset = UDim2.fromOffset(0, offsetY)
			s.Spread = UDim2.fromOffset(spread, spread)
			s.Transparency = 1
			s.ZIndex = -1
			s.Parent = parent
			return s
		end)
		return ok and shadow or nil
	end

	local function mount(gui)
		if syn and syn.protect_gui then
			pcall(syn.protect_gui, gui)
		end
		local mounted = false
		if gethui then
			mounted = pcall(function()
				gui.Parent = gethui()
			end)
		end
		if not mounted or not gui.Parent then
			pcall(function()
				gui.Parent = coreGui
			end)
		end
		if not gui.Parent then
			gui.Parent = players.LocalPlayer:WaitForChild("PlayerGui")
		end
	end

	local function clearOld(parent, name)
		local old = parent and parent:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	intro.destroy()
	intro.bob = true
	intro.picked = false
	intro.requested = false
	intro.skipTutorial = false
	pcall(clearOld, coreGui, GUI_NAME)
	pcall(clearOld, players.LocalPlayer and players.LocalPlayer:FindFirstChild("PlayerGui"), GUI_NAME)
	if gethui then
		local ok, hui = pcall(gethui)
		if ok then
			pcall(clearOld, hui, GUI_NAME)
		end
	end
	pcall(clearOld, lighting, BLUR_NAME)
	pcall(clearOld, lighting, TINT_NAME)

	local blur = Instance.new("BlurEffect")
	blur.Name = BLUR_NAME
	blur.Size = 0
	blur.Parent = lighting
	intro.blur = blur

	local tint = Instance.new("ColorCorrectionEffect")
	tint.Name = TINT_NAME
	tint.TintColor = Color3.new(1, 1, 1)
	tint.Saturation = 0
	tint.Brightness = 0
	tint.Parent = lighting
	intro.tint = tint

	local gui = Instance.new("ScreenGui")
	gui.Name = GUI_NAME
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 2147483647
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	intro.gui = gui

	local background = Instance.new("Frame")
	background.Name = "Background"
	background.Size = UDim2.fromScale(1, 1)
	background.BackgroundColor3 = cfg.Color
	background.BackgroundTransparency = 1
	background.BorderSizePixel = 0
	background.Parent = gui

	local SOFT = 0.35
	local SWEEP = 0.9

	local gradient = Instance.new("UIGradient")
	gradient.Rotation = cfg.SwipeAngle
	if cfg.SwipeLeftToRight then
		gradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5 - SOFT / 2, 1),
			NumberSequenceKeypoint.new(0.5 + SOFT / 2, 0),
			NumberSequenceKeypoint.new(1, 0),
		})
		gradient.Offset = Vector2.new(-SWEEP, 0)
	else
		gradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5 - SOFT / 2, 0),
			NumberSequenceKeypoint.new(0.5 + SOFT / 2, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		gradient.Offset = Vector2.new(SWEEP, 0)
	end
	gradient.Parent = background

	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.Size = UDim2.fromOffset(S * 0.88, S * 0.88)
	icon.BackgroundTransparency = 1
	icon.Image = cfg.Icon
	icon.ImageTransparency = 1
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = background

	local iconShadow = makeShadow(icon, 28, 6, 0)
	if iconShadow then
		Instance.new("UICorner", icon).CornerRadius = UDim.new(0.25, 0)
	end

	local trackBar = Instance.new("Frame")
	trackBar.Name = "LoaderTrack"
	trackBar.AnchorPoint = Vector2.new(0.5, 0)
	trackBar.Position = UDim2.new(0.5, 0, 0.5, S / 2 + 36)
	trackBar.Size = UDim2.fromOffset(120, 2)
	trackBar.BackgroundColor3 = Color3.new(1, 1, 1)
	trackBar.BackgroundTransparency = 1
	trackBar.BorderSizePixel = 0
	trackBar.Visible = cfg.ShowLoader
	trackBar.Parent = background
	Instance.new("UICorner", trackBar).CornerRadius = UDim.new(1, 0)
	local trackShadow = makeShadow(trackBar, 10, 2, 0)

	local fill = Instance.new("Frame")
	fill.Name = "LoaderFill"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = Color3.new(1, 1, 1)
	fill.BackgroundTransparency = 1
	fill.BorderSizePixel = 0
	fill.Parent = trackBar
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local percent = Instance.new("TextLabel")
	percent.Name = "Percent"
	percent.AnchorPoint = Vector2.new(0.5, 0)
	percent.Position = UDim2.new(0.5, 0, 0.5, S / 2 + 48)
	percent.Size = UDim2.fromOffset(120, 14)
	percent.BackgroundTransparency = 1
	percent.Font = Enum.Font.GothamMedium
	percent.TextSize = 11
	percent.TextColor3 = Color3.new(1, 1, 1)
	percent.TextTransparency = 1
	percent.Text = "0%"
	percent.Visible = cfg.ShowPercent
	percent.Parent = background

	mount(gui)

	intro.skip = false
	intro.inputConn = userInputService.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.Keyboard then
			intro.skip = true
		end
	end)

	pcall(function()
		contentProvider:PreloadAsync({ icon })
	end)

	local function buildSchedule(total)
		local rng = Random.new()
		local n = rng:NextInteger(9, 13)
		local chunks, gSum, tSum = {}, 0, 0
		for i = 1, n do
			local k = i / n
			local g = rng:NextNumber(0.5, 1.5) * (1.4 - 0.9 * k)
			local d = rng:NextNumber(0.5, 1.5) * (0.6 + 0.9 * k)
			local s = (i < n and rng:NextNumber() < 0.45) and rng:NextNumber(0.15, 0.7) or 0
			chunks[i] = { g = g, d = d, s = s }
			gSum = gSum + g
			tSum = tSum + d + s
		end
		local lead = 0.12 * total
		local scaleT = (total - lead) / tSum
		local segs = {}
		local t, p = lead, 0
		for _, c in ipairs(chunks) do
			local d = c.d * scaleT
			local gain = c.g / gSum
			segs[#segs + 1] = { t0 = t, t1 = t + d, p0 = p, p1 = p + gain }
			t = t + d + c.s * scaleT
			p = p + gain
		end
		segs[#segs].p1 = 1
		return function(time)
			if time <= lead then
				return 0
			end
			for _, sg in ipairs(segs) do
				if time < sg.t0 then
					return sg.p0
				end
				if time < sg.t1 then
					local a = (time - sg.t0) / (sg.t1 - sg.t0)
					a = 1 - (1 - a) * (1 - a)
					return sg.p0 + (sg.p1 - sg.p0) * a
				end
			end
			return 1
		end
	end

	local function startRealLoading()
		if not cfg.RealLoading then
			return function()
				return 1
			end
		end
		local real = 0
		task.spawn(function()
			pcall(function()
				local t0 = clock()
				while not game:IsLoaded() and clock() - t0 < 6 and running do
					task.wait(0.1)
				end
				real = 0.15
				local lp = players.LocalPlayer
				if lp then
					local t1 = clock()
					while not lp.Character and clock() - t1 < 2 and running do
						task.wait(0.1)
					end
				end
				real = 0.3
				local list = {}
				for _, d in ipairs(game:GetService("Workspace"):GetDescendants()) do
					if d:IsA("Decal") or d:IsA("Texture") or d:IsA("MeshPart") or d:IsA("Sound") or d:IsA("ParticleEmitter") then
						list[#list + 1] = d
						if #list >= cfg.MaxAssets then
							break
						end
					end
				end
				if #list == 0 then
					return
				end
				local done = 0
				contentProvider:PreloadAsync(list, function()
					done = done + 1
					real = 0.3 + 0.7 * math.min(done / #list, 1)
				end)
			end)
			real = 1
		end)
		return function()
			return real
		end
	end

	local startClock = clock()
	intro.conn = runService.RenderStepped:Connect(function()
		local t = clock() - startClock
		if intro.bob then
			icon.Position = UDim2.new(0.5, 0, 0.5, math.sin(t * 1.5) * 3)
		end
		percent.Text = string.format("%d%%", math.floor(fill.Size.X.Scale * 100))
	end)

	local function apply(p)
		local e = p * p * (3 - 2 * p)
		fill.Size = UDim2.fromScale(p, 1)
		tint.TintColor = Color3.new(1, 1, 1):Lerp(cfg.Color, e)
		tint.Saturation = -0.15 * e
		tint.Brightness = 0.08 * e
		blur.Size = cfg.BlurSize * e
		icon.ImageTransparency = 1 - e
		if iconShadow then
			iconShadow.Transparency = 1 - cfg.ShadowOpacity * e
		end
		local sz = S * (0.88 + 0.12 * e)
		icon.Size = UDim2.fromOffset(sz, sz)
	end
	apply(0)

	tween(trackBar, 0.6, { BackgroundTransparency = 0.85 }, QUINT, OUT)
	if trackShadow then
		tween(trackShadow, 0.6, { Transparency = 1 - cfg.ShadowOpacity }, QUINT, OUT)
	end
	tween(fill, 0.6, { BackgroundTransparency = 0.05 }, QUINT, OUT)
	tween(percent, 0.6, { TextTransparency = 0.45 }, QUINT, OUT)

	local sim = buildSchedule(cfg.LoadTime)
	local readReal = startRealLoading()
	local loadStart = clock()
	local progress = 0

	while running do
		local dt = intro.frame()
		local elapsed = clock() - loadStart
		local real = (elapsed > cfg.MaxLoadTime) and 1 or readReal()
		local target = math.min(sim(elapsed), real)
		if intro.skip then
			target = 1
		end
		progress = progress + (target - progress) * (1 - math.exp(-dt * 7))
		if target >= 1 and 1 - progress < 0.002 then
			progress = 1
		end
		apply(progress)
		if progress >= 1 then
			break
		end
	end
	if not running then
		return
	end

	intro.wait(0.15)

	local function dropShadow(s)
		if not s then
			return
		end
		tween(s, 0.5, { Transparency = 1 }, SINE, INOUT).Completed:Connect(function()
			s.Enabled = false
		end)
	end
	dropShadow(iconShadow)
	dropShadow(trackShadow)

	tween(trackBar, 0.5, { BackgroundTransparency = 1 }, SINE, INOUT)
	tween(fill, 0.5, { BackgroundTransparency = 1 }, SINE, INOUT)
	tween(percent, 0.5, { TextTransparency = 1 }, SINE, INOUT)
	tween(background, 0.9, { BackgroundTransparency = 0 }, SINE, INOUT)

	local holdTime = intro.skip and 0.35 or cfg.IntroTime
	tween(icon, holdTime, { Size = UDim2.fromOffset(S * 1.12, S * 1.12) }, QUINT, OUT)
	local holdStart = clock()
	while running and clock() - holdStart < holdTime and not intro.skip do
		intro.wait(0.05)
	end

	local function swipeOut(fromCorner)
		local iconProps = { ImageTransparency = 1 }
		if not fromCorner then
			iconProps.Size = UDim2.fromOffset(S * 1.2, S * 1.2)
		end
		tween(icon, 0.8, iconProps, QUINT, OUT)
		local sweepEnd = cfg.SwipeLeftToRight and SWEEP or -SWEEP
		tween(gradient, cfg.SwipeTime, { Offset = Vector2.new(sweepEnd, 0) }, QUART, INOUT)
		tween(blur, 1.2, { Size = 0 }, SINE, INOUT)
		tween(tint, 1.3, { TintColor = Color3.new(1, 1, 1), Saturation = 0, Brightness = 0 }, SINE, INOUT).Completed:Wait()
	end

	local ctx = { gui = gui, background = background, icon = icon, tween = tween, iconShadow = iconShadow, blur = blur, tint = tint }
	local outcome = nil
	if cfg.Tutorial and running then
		local ok, res = pcall(intro.tutorial, ctx)
		if ok then
			outcome = res
		else
			warn("[EchelonOS] Tutorial failed: " .. tostring(res))
		end
	end
	if outcome == "pick" and running then
		local ok, err = pcall(intro.morph, ctx)
		if not ok then
			warn("[EchelonOS] Intro morph failed: " .. tostring(err))
			swipeOut(true)
		end
	elseif outcome == "skip" then
		if ctx.layer then
			UI.intro.fadeOut(ctx.layer, 0.3)
		end
		swipeOut(true)
	else
		swipeOut(false)
	end
end

function UI.intro.fadeOut(root, time)
	local info = TweenInfo.new(time, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	for _, d in ipairs(root:GetDescendants()) do
		local goal = nil
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			goal = { TextTransparency = 1 }
		elseif d:IsA("Frame") and d.BackgroundTransparency < 1 then
			goal = { BackgroundTransparency = 1 }
		end
		if goal then
			tweenService:Create(d, info, goal):Play()
		end
	end
end

function UI.intro.findToggle()
	local top = coreGui:FindFirstChild("TopBarApp")
	local app = top and top:FindFirstChild("TopBarApp")
	local left = app and app:FindFirstChild("UnibarLeftFrame")
	local menu = left and left:FindFirstChild("UnibarMenu")
	if not menu or not app:IsA("ScreenGui") then
		return nil
	end
	for _, d in ipairs(menu:GetDescendants()) do
		if d.Name == "nine_dot" and d:IsA("GuiObject") and not d:FindFirstAncestor("SubMenuHost") then
			return d, menu:FindFirstChild("SubMenuHost"), app
		end
	end
	return nil
end

function UI.intro.findRow(host)
	local drawer = coreGui:FindFirstChild("Drawer")
	local row = drawer and drawer:FindFirstChild("Echelon OS", true)
	if row and row:IsA("GuiObject") and row.AbsoluteSize.X > 40 then
		return row
	end
	local old = host and host:FindFirstChild("nine_dot") and host:FindFirstChild("Echelon OS", true)
	if old and old:IsA("GuiObject") and old.AbsoluteSize.X > 40 then
		return old
	end
	return nil
end

function UI.intro.tutorial(ctx)
	local intro = UI.intro
	local clock = intro.clock
	local gui, background, icon, tween = ctx.gui, ctx.background, ctx.icon, ctx.tween
	local SINE, QUINT = Enum.EasingStyle.Sine, Enum.EasingStyle.Quint
	local OUT, INOUT = Enum.EasingDirection.Out, Enum.EasingDirection.InOut
	local mobile = userInputService.TouchEnabled and not userInputService.KeyboardEnabled
	local ink = Color3.fromRGB(14, 21, 48)

	local toggle, host, app
	local waitStart = clock()
	while running and clock() - waitStart < 8 do
		toggle, host, app = intro.findToggle()
		if toggle and host and toggle.AbsoluteSize.X > 0 then
			break
		end
		toggle = nil
		task.wait(0.1)
	end
	if not toggle or not running then
		return nil
	end

	if intro.inputConn then
		pcall(function()
			intro.inputConn:Disconnect()
		end)
		intro.inputConn = nil
	end
	intro.skip = false
	intro.skipTutorial = false
	intro.bob = false
	gui.DisplayOrder = app.DisplayOrder - 1

	local layer = Instance.new("Frame")
	layer.Name = "Tutorial"
	layer.Size = UDim2.fromScale(1, 1)
	layer.BackgroundTransparency = 1
	layer.Parent = background
	ctx.layer = layer

	if ctx.iconShadow then
		tween(ctx.iconShadow, 0.4, { Transparency = 1 }, SINE, INOUT)
	end
	tween(icon, 0.8, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 24, 1, -24), Size = UDim2.fromOffset(30, 30) }, QUINT, INOUT)

	local wordmark = Instance.new("TextLabel")
	wordmark.BackgroundTransparency = 1
	wordmark.AnchorPoint = Vector2.new(0, 1)
	wordmark.Position = UDim2.new(0, 64, 1, -24)
	wordmark.Size = UDim2.fromOffset(180, 30)
	wordmark.FontFace = sans(Enum.FontWeight.Regular)
	wordmark.TextSize = 15
	wordmark.TextColor3 = Color3.new(1, 1, 1)
	wordmark.TextXAlignment = Enum.TextXAlignment.Left
	wordmark.Text = tostring(UI.brand.name)
	wordmark.TextTransparency = 1
	wordmark.Parent = layer

	local skipBtn = Instance.new("TextButton")
	skipBtn.AnchorPoint = Vector2.new(1, 1)
	skipBtn.Position = UDim2.new(1, -20, 1, -20)
	skipBtn.Size = UDim2.fromOffset(140, mobile and 44 or 32)
	skipBtn.BackgroundTransparency = 1
	skipBtn.Font = Enum.Font.GothamMedium
	skipBtn.TextSize = 13
	skipBtn.TextColor3 = Color3.new(1, 1, 1)
	skipBtn.Text = "Skip tutorial"
	skipBtn.TextTransparency = 1
	skipBtn.AutoButtonColor = false
	skipBtn.Parent = layer
	skipBtn.MouseButton1Click:Connect(function()
		intro.skipTutorial = true
	end)

	local ringGui = Instance.new("ScreenGui")
	ringGui.Name = "EchelonOSIntroRings"
	ringGui.IgnoreGuiInset = true
	ringGui.ResetOnSpawn = false
	ringGui.DisplayOrder = math.max(app.DisplayOrder, 12) + 1
	ringGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ringGui.Parent = gui.Parent
	intro.ringGui = ringGui

	local function makeRing()
		local ring = Instance.new("Frame")
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.BackgroundTransparency = 1
		ring.BorderSizePixel = 0
		ring.Visible = false
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = ring
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.new(1, 1, 1)
		stroke.Thickness = 2
		stroke.Parent = ring
		ring.Parent = ringGui
		return ring, corner, stroke
	end
	local ringA, cornerA, strokeA = makeRing()
	local ringB, cornerB, strokeB = makeRing()

	local bubble = Instance.new("Frame")
	bubble.Name = "Bubble"
	bubble.AnchorPoint = Vector2.new(0, 0.5)
	bubble.AutomaticSize = Enum.AutomaticSize.XY
	bubble.Size = UDim2.fromOffset(0, 0)
	bubble.BackgroundTransparency = 1
	bubble.Visible = false
	bubble.Parent = layer
	local bubblePad = Instance.new("UIPadding")
	bubblePad.PaddingLeft = UDim.new(0, 8)
	bubblePad.Parent = bubble
	local arrow = Instance.new("Frame")
	arrow.Size = UDim2.fromOffset(10, 10)
	arrow.Position = UDim2.new(0, -5, 0.5, -5)
	arrow.Rotation = 45
	arrow.BackgroundColor3 = Color3.new(1, 1, 1)
	arrow.BackgroundTransparency = 1
	arrow.BorderSizePixel = 0
	arrow.Parent = bubble
	local card = Instance.new("Frame")
	card.AutomaticSize = Enum.AutomaticSize.XY
	card.Size = UDim2.fromOffset(0, 0)
	card.BackgroundColor3 = Color3.new(1, 1, 1)
	card.BackgroundTransparency = 1
	card.BorderSizePixel = 0
	card.Parent = bubble
	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = UDim.new(0, 10)
	cardCorner.Parent = card
	local cardPad = Instance.new("UIPadding")
	cardPad.PaddingTop = UDim.new(0, 10)
	cardPad.PaddingBottom = UDim.new(0, 10)
	cardPad.PaddingLeft = UDim.new(0, 14)
	cardPad.PaddingRight = UDim.new(0, 14)
	cardPad.Parent = card
	local cardList = Instance.new("UIListLayout")
	cardList.Padding = UDim.new(0, 4)
	cardList.SortOrder = Enum.SortOrder.LayoutOrder
	cardList.Parent = card

	local function makeText(order, size, color)
		local label = Instance.new("TextLabel")
		label.LayoutOrder = order
		label.AutomaticSize = Enum.AutomaticSize.XY
		label.Size = UDim2.fromOffset(0, 0)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.Gotham
		label.TextSize = size
		label.TextColor3 = color
		label.TextTransparency = 1
		label.TextWrapped = true
		label.RichText = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Parent = card
		local limit = Instance.new("UISizeConstraint")
		limit.MaxSize = Vector2.new(mobile and 280 or 250, math.huge)
		limit.Parent = label
		return label
	end
	local bodyLabel = makeText(1, mobile and 15 or 14, ink)
	local hintLabel = makeText(2, 12, Color3.fromRGB(90, 97, 128))

	local keyName = tostring(settings.toggleKey or "None"):gsub("(%l)(%u)", "%1 %2")
	local hintText = (not mobile and keyName ~= "None") and ("Or press " .. keyName .. " anytime.") or ""
	local verb = mobile and "Tap" or "Click"

	local function fadeBubble(alpha, time)
		local goal = 1 - alpha
		local info = TweenInfo.new(time, SINE, OUT)
		tweenService:Create(card, info, { BackgroundTransparency = goal }):Play()
		tweenService:Create(arrow, info, { BackgroundTransparency = goal }):Play()
		tweenService:Create(bodyLabel, info, { TextTransparency = goal }):Play()
		return tweenService:Create(hintLabel, info, { TextTransparency = goal })
	end

	local step = 0
	local stepToken = 0
	local function setStep(n)
		step = n
		stepToken = stepToken + 1
		local token = stepToken
		local first = not bubble.Visible
		cornerA.CornerRadius = n == 1 and UDim.new(1, 0) or UDim.new(0, 14)
		cornerB.CornerRadius = cornerA.CornerRadius
		task.spawn(function()
			if not first then
				local out = fadeBubble(0, 0.15)
				out:Play()
				out.Completed:Wait()
			end
			if token ~= stepToken or not bubble.Parent then
				return
			end
			if n == 1 then
				bodyLabel.Text = "<b>" .. verb .. " the menu button</b> to open the Roblox menu."
				hintLabel.Text = hintText
				hintLabel.Visible = hintText ~= ""
			else
				bodyLabel.Text = "<b>Pick Echelon OS</b>. It is the first item in the list."
				hintLabel.Visible = false
			end
			bubble.Visible = true
			fadeBubble(1, 0.3):Play()
		end)
	end

	local cur = { x = 0, y = 0, w = 38, h = 38, bx = 0 }
	local seeded = false
	local last = clock()
	intro.tutorialConn = runService.RenderStepped:Connect(function()
		local now = clock()
		local dt = math.min(now - last, 0.1)
		last = now
		if not toggle.Parent then
			local t2, h2 = intro.findToggle()
			if t2 and h2 then
				toggle, host = t2, h2
			end
		end
		local origin = background.AbsolutePosition
		local tx, ty, tw, th, tb
		local row = step == 2 and intro.findRow(host) or nil
		if row and row.AbsoluteSize.X > 0 then
			local p = row.AbsolutePosition - origin
			tx, ty, tw, th = p.X + row.AbsoluteSize.X / 2, p.Y + row.AbsoluteSize.Y / 2, row.AbsoluteSize.X + 6, row.AbsoluteSize.Y + 6
			tb = p.X + row.AbsoluteSize.X + 12
		else
			local p = toggle.AbsolutePosition - origin
			tx, ty, tw, th = p.X + toggle.AbsoluteSize.X / 2, p.Y + toggle.AbsoluteSize.Y / 2, 38, 38
			local pill = toggle.Parent
			tb = (pill:IsA("GuiObject") and (pill.AbsolutePosition.X - origin.X + pill.AbsoluteSize.X) or (p.X + toggle.AbsoluteSize.X)) + 12
		end
		if not seeded then
			cur.x, cur.y, cur.w, cur.h, cur.bx = tx, ty, tw, th, tb
			seeded = true
		else
			local a = 1 - math.exp(-dt * 14)
			cur.x = cur.x + (tx - cur.x) * a
			cur.y = cur.y + (ty - cur.y) * a
			cur.w = cur.w + (tw - cur.w) * a
			cur.h = cur.h + (th - cur.h) * a
			cur.bx = cur.bx + (tb - cur.bx) * a
		end
		ringA.Position = UDim2.fromOffset(cur.x, cur.y)
		ringA.Size = UDim2.fromOffset(cur.w, cur.h)
		local phase = (now * 0.9) % 1
		ringB.Position = ringA.Position
		ringB.Size = UDim2.fromOffset(cur.w + phase * 18, cur.h + phase * 18)
		strokeB.Transparency = phase
		bubble.Position = UDim2.fromOffset(math.floor(math.min(cur.bx, math.max(background.AbsoluteSize.X - bubble.AbsoluteSize.X - 8, 0)) + 0.5), math.floor(cur.y + 0.5))
	end)

	setStep(1)
	ringA.Visible = true
	ringB.Visible = true
	strokeA.Transparency = 1
	strokeB.Transparency = 1
	tween(strokeA, 0.5, { Transparency = 0 }, SINE, OUT)
	tween(wordmark, 0.6, { TextTransparency = 0 }, SINE, OUT)
	tween(skipBtn, 0.6, { TextTransparency = 0.15 }, SINE, OUT)

	local result = nil
	while running do
		task.wait(0.05)
		if intro.skipTutorial then
			result = "skip"
			break
		end
		if intro.picked or intro.requested then
			result = "pick"
			break
		end
		local ready = intro.findRow(host) ~= nil
		if step == 1 and ready then
			setStep(2)
		elseif step == 2 and not ready then
			setStep(1)
		end
	end
	if intro.tutorialConn then
		intro.tutorialConn:Disconnect()
		intro.tutorialConn = nil
	end
	ringB.Visible = false
	tween(strokeA, 0.25, { Transparency = 1 }, SINE, OUT)
	return result
end

function UI.intro.morph(ctx)
	local intro = UI.intro
	local SINE, QUART = Enum.EasingStyle.Sine, Enum.EasingStyle.Quart
	local OUT, INOUT = Enum.EasingDirection.Out, Enum.EasingDirection.InOut
	local tween, gui, background, layer, icon = ctx.tween, ctx.gui, ctx.background, ctx.layer, ctx.icon

	local screen = UI.basesScreen
	intro.hubOrder = screen.DisplayOrder
	screen.DisplayOrder = gui.DisplayOrder - 1
	intro.openAfter = true
	intro.active = false
	pcall(setHubVisible, true)
	intro.active = true

	intro.fadeOut(layer, 0.3)
	tween(icon, 0.3, { ImageTransparency = 1 }, SINE, OUT)
	task.wait(0.12)

	local frame = UI.windowFrame
	local pos = frame.AbsolutePosition - background.AbsolutePosition
	local size = frame.AbsoluteSize
	if size.X < 50 or size.Y < 50 then
		size = Vector2.new(844, 600) * (UI.scaleValue or 1)
		pos = (background.AbsoluteSize - size) / 2
	end

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 0)
	corner.Parent = background
	tween(corner, 0.9, { CornerRadius = UDim.new(0, 8 * (UI.scaleValue or 1)) }, QUART, INOUT)
	tween(background, 0.9, { Position = UDim2.fromOffset(pos.X, pos.Y), Size = UDim2.fromOffset(size.X, size.Y) }, QUART, INOUT)
	tween(ctx.blur, 1, { Size = 0 }, SINE, INOUT)
	tween(ctx.tint, 1, { TintColor = Color3.new(1, 1, 1), Saturation = 0, Brightness = 0 }, SINE, INOUT)
	task.wait(0.6)
	tween(background, 0.4, { BackgroundTransparency = 1 }, SINE, INOUT).Completed:Wait()
end

function UI.intro.finish()
	local intro = UI.intro
	intro.active = false
	local want = intro.openAfter
	intro.openAfter = nil
	if running and want ~= nil then
		intro.suppressNextOpen = true
		setHubVisible(want)
	end
end

function UI.intro.start(openAfter)
	local intro = UI.intro
	if intro.active or intro.played then
		return
	end
	intro.played = true
	intro.active = true
	intro.openAfter = openAfter
	task.spawn(function()
		local ok, err = pcall(intro.play)
		if not ok then
			warn("[EchelonOS] Intro failed: " .. tostring(err))
		end
		intro.destroy()
		intro.finish()
	end)
end

onCleanup(function()
	UI.intro.destroy()
end)
if not settings.introSeen then
	setSetting("introSeen", true)
	UI.intro.start(settings.openOnStart == true)
elseif settings.openOnStart then
	setHubVisible(true)
end
task.defer(function()
	UI.anim.ready = true
end)

task.spawn(function()
	if not hasFS then
		return
	end
	pcall(fsEnsureStorage)
	pcall(UI.notifyIcons.warm)
	if not settings.storageMigrated and pcall(fsMigrateStorage) then
		setSetting("storageMigrated", true)
	end
	local ok = pcall(function()
		local loaded, listed = loadSavedScripts()
		UI.mergeSavedScripts(loaded, listed)
	end)
	if not ok and not scriptsLoaded then
		UI.mergeSavedScripts({}, false)
	end
end)

end)()
