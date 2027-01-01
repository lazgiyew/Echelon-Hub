
local Players           = game:GetService("Players")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local HttpService       = game:GetService("HttpService")
local SoundService      = game:GetService("SoundService")
local LocalPlayer       = Players.LocalPlayer
local PlaceId           = game.PlaceId

local GAMES = {
	{
		id    = 142823291,
		name  = "Murder Mystery 2",
		short = "MM2",
		image = "rbxassetid://14260707709",
		url   = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/game/mm2.obf.lua",
		color = Color3.fromRGB(235, 235, 240),
	},
	{
		id    = 128736949265057,
		name  = "Gakuran",
		short = "Gakuran",
		image = "rbxassetid://81448404842253",
		url   = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/game/Gakuranscript.lua",
		color = Color3.fromRGB(190, 190, 200),
	},
	{
		id    = 155615604,
		name  = "Prison Life",
		short = "Prisonlife",
		image = "rbxassetid://122728613872558",
		url   = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/game/Prisonlife.lua",
		color = Color3.fromRGB(190, 190, 200),
	},
	{
		ids   = {
			16389395869,
			16389398622,
			17527914941,
		},
		name  = "A Dusty Trip",
		short = "Dusty Trip",
		image = "rbxassetid://18224011619",
		url   = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/game/a%20dusty%20trip.lua",
		color = Color3.fromRGB(190, 190, 200),
	},
  {
		id    = 128736949265057,
		name  = "Gakuran",
		short = "Gakuran",
		image = "rbxassetid://81448404842253",
		url   = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/game/Gakuranscript.lua",
		color = Color3.fromRGB(190, 190, 200),
	},
}

local DISCORD_INVITE = "discord.gg/echelonn"

local function findGame()
	for _, g in ipairs(GAMES) do
		if g.ids then
			for _, id in ipairs(g.ids) do
				if id == PlaceId then
					return g
				end
			end
		end
		if g.id and g.id == PlaceId then
			return g
		end
	end
	return nil
end

local function tween(obj, props, dur, style, dir)
	local t = TweenService:Create(
		obj,
		TweenInfo.new(dur or 0.35, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		props
	)
	t:Play()
	return t
end

local function corner(p, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 12)
	c.Parent = p
	return c
end

local function stroke(p, col, th, tr)
	local s = Instance.new("UIStroke")
	s.Color = col or Color3.fromRGB(200, 28, 48)
	s.Thickness = th or 1
	s.Transparency = tr or 0.4
	s.Parent = p
	return s
end

local function makeDraggable(frame, handle)
	handle = handle or frame
	local dragging, dragStart, startPos
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

local function formatNumber(n)
	n = math.floor(tonumber(n) or 0)
	local s = tostring(n)
	return s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

local function detectExecutor()
	local name = "Unknown"
	pcall(function()
		if identifyexecutor then name = tostring(identifyexecutor())
		elseif getexecutorname then name = tostring(getexecutorname())
		elseif syn and syn.request then name = "Synapse X"
		elseif is_sirhurt_closure then name = "SirHurt"
		elseif PROTOSMASHER_LOADED then name = "ProtoSmasher"
		elseif KRNL_LOADED then name = "Krnl"
		elseif fluxus then name = "Fluxus"
		elseif isexecutorclosure then name = "Generic Executor"
		end
	end)
	return { name = name }
end

local EXEC = detectExecutor()

local function playClick(kind)
	local ids = { click = "rbxassetid://6895079853", hover = "rbxassetid://10066921516", success = "rbxassetid://6026984224", close = "rbxassetid://9113889750" }
	local id = ids[kind] or ids.click
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = id
		s.Volume = kind == "hover" and 0.15 or 0.35
		s.PlaybackSpeed = kind == "hover" and 1.2 or 1
		s.Parent = SoundService
		s:Play()
		task.delay(2, function() pcall(function() s:Destroy() end) end)
	end)
end

local function httpGet(url)
	local headers = { ["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36" }
	if request then
		local res = request({Url = url, Method = "GET", Headers = headers})
		if res and res.StatusCode == 200 then return res.Body end
	elseif http_request then
		local res = http_request({Url = url, Method = "GET", Headers = headers})
		if res and res.StatusCode == 200 then return res.body end
	elseif syn and syn.request then
		local res = syn.request({Url = url, Method = "GET", Headers = headers})
		if res and res.StatusCode == 200 then return res.body end
	end
	return nil
end

local function inject(body)
	local fn, err = loadstring(body)
	if not fn then error(err or "loadstring failed") end
	fn()
end

local function main()
	print("[Echelon Enjektör] Başlatılıyor...")

	local gameInfo = findGame()
	if not gameInfo then
		print("❌ Bu oyuna destek yok! PlaceId: " .. PlaceId)
		return
	end

	print("✅ Oyun Tanımlandı: " .. gameInfo.name .. " (" .. gameInfo.short .. ")")

	playClick("success")
	Notify("Success", "Echelon", gameInfo.name .. " bulundu!", 2.5)

	local body, err = httpGet(gameInfo.url)
	if not body then
		print("❌ İndirme hatası: " .. tostring(err))
		return
	end

	print("📥 Script hazır! " .. #body .. " bytes")
	Notify("Info", "Execute", gameInfo.name .. " yükleniyor...", 2)

	local ran, runErr = pcall(function() inject(body) end)
	if not ran then
		print("❌ Runtime hata: " .. tostring(runErr))
		return
	end

	print("🎉 " .. gameInfo.name .. " başarıyla enjekte edildi!")
	Notify("Success", "Echelon", gameInfo.name .. " hazır!", 3)
end

task.spawn(function()
	local ok, err = pcall(main)
	if not ok then
		warn("[Echelon] ", err)
	end
end)

print("[Echelon Enjektör] v2.7 · PlaceId: " .. PlaceId)
