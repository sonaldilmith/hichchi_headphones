local soundName
local currentVolume = Config.DefaultVolume or 0.3
local currentMode = nil -- nil, 'xsound', 'youtube'
local youtubePaused = false

local function getSoundName()
    if not soundName then
        local serverId = GetPlayerServerId(PlayerId())
        soundName = ('hichchi_headphones_%s'):format(serverId)
    end

    return soundName
end

local function trim(value)
    return tostring(value or ''):gsub('^%s+', ''):gsub('%s+$', '')
end

local function urlDecode(value)
    value = tostring(value or '')
    value = value:gsub('+', ' ')
    value = value:gsub('%%(%x%x)', function(hex)
        return string.char(tonumber(hex, 16))
    end)
    return value
end

local function notify(message, notifyType)
    lib.notify({
        title = 'Headphones',
        description = message,
        type = notifyType or 'inform'
    })
end

local function hasXsound()
    if GetResourceState('xsound') ~= 'started' then
        notify('xsound is not started.', 'error')
        return false
    end

    return true
end

local function soundExists()
    if GetResourceState('xsound') ~= 'started' then return false end

    local ok, result = pcall(function()
        return exports.xsound:soundExists(getSoundName())
    end)

    return ok and result == true
end

local function isYoutubeUrl(url)
    local lower = tostring(url or ''):lower()
    return lower:find('youtube.com', 1, true) ~= nil
        or lower:find('youtu.be', 1, true) ~= nil
        or lower:find('youtube-nocookie.com', 1, true) ~= nil
end

local function getQueryParam(url, param)
    url = tostring(url or '')
    param = tostring(param or ''):gsub('([^%w])', '%%%1')

    local value = url:match('[?&]' .. param .. '=([^&#]+)')
    if value then return urlDecode(value) end

    return nil
end

local function getYoutubeVideoId(url)
    url = tostring(url or '')

    local id = getQueryParam(url, 'v')
    if id and id ~= '' then return id end

    id = url:match('youtu%.be/([^?&#/]+)')
    if id and id ~= '' then return urlDecode(id) end

    id = url:match('/embed/([^?&#/]+)')
    if id and id ~= '' then return urlDecode(id) end

    id = url:match('/shorts/([^?&#/]+)')
    if id and id ~= '' then return urlDecode(id) end

    return nil
end

local function getYoutubeListId(url)
    local list = getQueryParam(url, 'list')
    if list and list ~= '' then return list end

    return nil
end

local function isYoutubeMix(listId)
    listId = tostring(listId or '')

    return listId:sub(1, 2) == 'RD'
        or listId:sub(1, 2) == 'UL'
end

local function stopYoutube()
    SendNUIMessage({ action = 'stopYoutube' })
    youtubePaused = false
end

local function stopXsound(silent)
    if GetResourceState('xsound') ~= 'started' then return end

    if soundExists() then
        exports.xsound:Destroy(getSoundName())
        if not silent then notify(Config.Text.Stopped, 'success') end
    elseif not silent then
        notify(Config.Text.NothingPlaying, 'error')
    end
end

local function stopSound(silent)
    local hadSomething = currentMode ~= nil or soundExists()

    if currentMode == 'youtube' then
        stopYoutube()
    end

    stopXsound(true)
    currentMode = nil

    if not silent then
        if hadSomething then
            notify(Config.Text.Stopped, 'success')
        else
            notify(Config.Text.NothingPlaying, 'error')
        end
    end
end

local function playYoutube(url, videoId, listId)
    if not Config.EnableYoutubePlaylistSupport then return false end

    local hasPlaylist = listId and listId ~= ''
    local mixMode = hasPlaylist and isYoutubeMix(listId)

    stopSound(true)
    Wait(150)

    SendNUIMessage({
        action = 'playYoutube',
        url = url,
        videoId = videoId,
        list = listId,
        mixMode = mixMode,
        volume = currentVolume,
        autoNext = Config.AutoNextPlaylist ~= false,
        loopPlaylist = Config.LoopPlaylist ~= false,
        index = 0
    })

    currentMode = 'youtube'
    youtubePaused = false

    if hasPlaylist then
        notify(Config.Text.PlaylistStarted, 'success')
    else
        notify(Config.Text.YoutubeStarted or Config.Text.Started, 'success')
    end

    return true
end

local function playXsound(url)
    if not hasXsound() then return end

    stopSound(true)
    Wait(150)

    exports.xsound:PlayUrl(getSoundName(), url, currentVolume, false)
    currentMode = 'xsound'
    notify(Config.Text.Started, 'success')
end

local function playUrl(url)
    url = trim(url)

    if url == '' then
        notify(Config.Text.NoUrl, 'error')
        return
    end

    if isYoutubeUrl(url) then
        local listId = getYoutubeListId(url)
        local videoId = getYoutubeVideoId(url)

        if listId and Config.EnableYoutubePlaylistSupport then
            playYoutube(url, videoId, listId)
            return
        end

        if videoId and Config.UseNuiForSingleYoutube then
            playYoutube(url, videoId, nil)
            return
        end
    end

    playXsound(url)
end

local function askUrl()
    local input = lib.inputDialog(Config.Text.UrlInputTitle, {
        {
            type = 'input',
            label = Config.Text.UrlInputLabel,
            required = true
        }
    })

    if not input then return end

    playUrl(input[1])
end

local function askVolume()
    local defaultValue = math.floor((currentVolume or Config.DefaultVolume or 0.3) * 10)
    if defaultValue < 1 then defaultValue = 1 end
    if defaultValue > 10 then defaultValue = 10 end

    local input = lib.inputDialog(Config.Text.VolumeInputTitle, {
        {
            type = 'slider',
            label = Config.Text.VolumeInputLabel,
            min = 1,
            max = 10,
            default = defaultValue,
            required = true
        }
    })

    if not input then return end

    local value = tonumber(input[1])
    if not value then return end

    currentVolume = math.max(0.1, math.min(1.0, value / 10))

    if currentMode == 'youtube' then
        SendNUIMessage({ action = 'setVolume', volume = currentVolume })
    elseif soundExists() then
        exports.xsound:setVolume(getSoundName(), currentVolume)
    end

    notify(('%s %s/10'):format(Config.Text.VolumeChanged, value), 'success')
end

local function togglePause()
    if currentMode == 'youtube' then
        if youtubePaused then
            SendNUIMessage({ action = 'resumeYoutube' })
            youtubePaused = false
            notify(Config.Text.Resumed, 'success')
        else
            SendNUIMessage({ action = 'pauseYoutube' })
            youtubePaused = true
            notify(Config.Text.Paused, 'inform')
        end
        return
    end

    if not soundExists() then
        notify(Config.Text.NothingPlaying, 'error')
        return
    end

    local paused = false
    local ok, result = pcall(function()
        return exports.xsound:isPaused(getSoundName())
    end)

    if ok then paused = result == true end

    if paused then
        exports.xsound:Resume(getSoundName())
        notify(Config.Text.Resumed, 'success')
    else
        exports.xsound:Pause(getSoundName())
        notify(Config.Text.Paused, 'inform')
    end
end

local function openMenu()
    lib.registerContext({
        id = 'hichchi_headphones_menu',
        title = Config.Text.MenuTitle,
        options = {
            {
                title = Config.Text.PlayTitle,
                description = Config.Text.PlayDesc,
                icon = 'music',
                onSelect = askUrl
            },
            {
                title = Config.Text.VolumeTitle,
                description = Config.Text.VolumeDesc,
                icon = 'volume-high',
                onSelect = askVolume
            },
            {
                title = Config.Text.PauseTitle,
                description = Config.Text.PauseDesc,
                icon = 'pause',
                onSelect = togglePause
            },
            {
                title = Config.Text.StopTitle,
                description = Config.Text.StopDesc,
                icon = 'stop',
                onSelect = function()
                    stopSound(false)
                end
            }
        }
    })

    lib.showContext('hichchi_headphones_menu')
end

-- ox_inventory client export. The existing ox_inventory flow is intentionally preserved.
exports('useHeadphones', function(data, slot)
    if GetResourceState('ox_inventory') ~= 'started' then
        notify(Config.Text.InventoryCheckFailed, 'error')
        return
    end

    exports.ox_inventory:useItem(data, function(used)
        if used then
            openMenu()
        else
            notify(Config.Text.InventoryCheckFailed, 'error')
        end
    end)
end)

-- qb-inventory opens the same menu through a server-registered usable item.
RegisterNetEvent('hichchi_headphones:client:open', function()
    openMenu()
end)

if Config.EnableCommand then
    RegisterCommand(Config.Command, function()
        openMenu()
    end, false)
end

RegisterNUICallback('youtubeStatus', function(data, cb)
    if data and data.paused ~= nil then
        youtubePaused = data.paused == true
    end

    cb(true)
end)

RegisterNUICallback('youtubeError', function(data, cb)
    local code = data and data.code or 'unknown'
    notify(('YouTube player error: %s. Some private, age-restricted, or blocked videos cannot be played.'):format(code), 'error')
    cb(true)
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end

    stopYoutube()

    if GetResourceState('xsound') == 'started' and soundExists() then
        exports.xsound:Destroy(getSoundName())
    end
end)
