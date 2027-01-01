
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlaceId = game.PlaceId

local GAMES = {
    {
        id = 142823291,
        name = "Murder Mystery 2",
        url = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/game/mm2.obf.lua"
    },
    {
        id = 128736949265057,
        name = "Gakuran",
        url = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/game/Gakuranscript.lua"
    },
    {
        id = 155615604,
        name = "Prison Life",
        url = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/game/Prisonlife.lua"
    },
    {
        ids = {
            16389395869,
            16389398622,
            17527914941
        },
        name = "A Dusty Trip",
        url = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/game/a%20dusty%20trip.lua"
    },
        {
        id = 137629355240872,
        name = "GloryBound",
        url = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/game/Glorybound.lua"
    },

            {
        id = 93978595733734,
        name = "Violence District",
        url = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/game/Violence%20district.lua"
    },

        {
        ids = {
            110570058234582,
            78699621133325,
        },
        name = "Meet People Across The World 🔊",
        url = "https://raw.githubusercontent.com/lazgiyew/Echelon-Hub/refs/heads/main/game/meet%20people.lua"
    },
    
}

local function findGame()
    for _, gameInfo in ipairs(GAMES) do
        if gameInfo.id == PlaceId then
            return gameInfo
        end

        if gameInfo.ids then
            for _, id in ipairs(gameInfo.ids) do
                if id == PlaceId then
                    return gameInfo
                end
            end
        end
    end

    return nil
end

local function httpGet(url)
    local headers = {
        ["User-Agent"] = "Mozilla/5.0"
    }

    local requestFunction = request or http_request or (syn and syn.request)

    if not requestFunction then
        error("HTTP request is not supported by this executor.")
    end

    local response = requestFunction({
        Url = url,
        Method = "GET",
        Headers = headers
    })

    if not response then
        error("Failed to retrieve the script.")
    end

    local status = response.StatusCode or response.Status

    if status ~= 200 then
        error("HTTP request failed: " .. tostring(status))
    end

    return response.Body or response.body
end

local function main()
    local gameInfo = findGame()

    if not gameInfo then
        warn("Unsupported game. PlaceId: " .. PlaceId)
        return
    end

    print("Game detected: " .. gameInfo.name)

    local success, body = pcall(httpGet, gameInfo.url)

    if not success or not body then
        warn("Failed to download script: " .. tostring(body))
        return
    end

    print("Script downloaded: " .. gameInfo.name)

    local fn, loadError = loadstring(body)

    if not fn then
        warn("Script compilation failed: " .. tostring(loadError))
        return
    end

    local executed, runtimeError = pcall(fn)

    if not executed then
        warn("Script execution failed: " .. tostring(runtimeError))
        return
    end

    print("Script loaded successfully: " .. gameInfo.name)
end

task.spawn(main)
