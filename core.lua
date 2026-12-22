local AddonName, BlizzTrackerProfiler = ...
local C_AddOns = _G["C_AddOns"]
local C_AddOnProfiler = _G["C_AddOnProfiler"]
local GetNumAddOns = C_AddOns and C_AddOns.GetNumAddOns or _G["GetNumAddOns"]
local GetAddOnInfo = C_AddOns and C_AddOns.GetAddOnInfo or _G["GetAddOnInfo"]
local IsAddOnLoaded = C_AddOns and C_AddOns.IsAddOnLoaded or _G["IsAddOnLoaded"]
local UpdateAddOnMemoryUsage = _G["UpdateAddOnMemoryUsage"]
local GetAddOnMemoryUsage = _G["GetAddOnMemoryUsage"]
local GetTime = _G["GetTime"]
local C_ChatInfo = _G["C_ChatInfo"]
local hooksecurefunc = _G["hooksecurefunc"]
local Metric = Enum and Enum.AddOnProfilerMetric
BlizzTrackerProfiler.Defaults = {
    ["INTERVAL"] = 1,
    ["MEMINTERVAL"] = 5,
    ["HISTORY"] = 300,
    ["BACKGROUND"] = true,
    ["GRAPHHEIGHT"] = 180,
    ["MODE"] = "CPU",
    ["NETDIR"] = "ALL",
    ["SORTKEY"] = "cpu",
    ["SORTASC"] = false,
    ["SHOWTOTAL"] = true,
    ["MK_COMBAT"] = true,
    ["MK_MAP"] = true,
    ["MK_ENCOUNTER"] = true,
    ["MK_LOADING"] = true,
}

BlizzTrackerProfiler.EventKinds = {
    ["COMBAT_START"] = {
        ["group"] = "COMBAT",
        ["label"] = "LID_EV_COMBATSTART",
        ["color"] = {1, 0.25, 0.25},
        ["opens"] = "COMBAT"
    },
    ["COMBAT_END"] = {
        ["group"] = "COMBAT",
        ["label"] = "LID_EV_COMBATEND",
        ["color"] = {0.3, 1, 0.3},
        ["closes"] = "COMBAT"
    },
    ["MAP_OPEN"] = {
        ["group"] = "MAP",
        ["label"] = "LID_EV_MAPOPEN",
        ["color"] = {0.3, 0.6, 1},
        ["opens"] = "MAP"
    },
    ["MAP_CLOSE"] = {
        ["group"] = "MAP",
        ["label"] = "LID_EV_MAPCLOSE",
        ["color"] = {0.6, 0.85, 1},
        ["closes"] = "MAP"
    },
    ["ENC_START"] = {
        ["group"] = "ENCOUNTER",
        ["label"] = "LID_EV_ENCSTART",
        ["color"] = {0.8, 0.35, 1},
        ["opens"] = "ENCOUNTER"
    },
    ["ENC_END"] = {
        ["group"] = "ENCOUNTER",
        ["label"] = "LID_EV_ENCEND",
        ["color"] = {1, 0.65, 1},
        ["closes"] = "ENCOUNTER"
    },
    ["LOADING"] = {
        ["group"] = "LOADING",
        ["label"] = "LID_EV_LOADING",
        ["color"] = {0.75, 0.75, 0.75}
    },
}

BlizzTrackerProfiler.ToolAddons = {
    [AddonName] = true,
    ["BugSack"] = true,
    ["BugGrabber"] = true,
    ["!BugGrabber"] = true,
}

BlizzTrackerProfiler.GroupShade = {
    ["COMBAT"] = {1, 0.2, 0.2, 0.1},
    ["MAP"] = {0.3, 0.6, 1, 0.08},
    ["ENCOUNTER"] = {0.8, 0.35, 1, 0.08},
}

BlizzTrackerProfiler.Data = {
    ["addons"] = {},
    ["order"] = {},
    ["times"] = {},
    ["totalCpu"] = {},
    ["totalApp"] = {},
    ["totalMem"] = {},
    ["events"] = {},
    ["count"] = 0,
    ["max"] = 300,
    ["lastMem"] = 0,
    ["paused"] = false,
    ["net"] = {
        ["prefixes"] = {},
        ["order"] = {},
        ["totalRate"] = {},
        ["totalTxRate"] = {},
        ["totalRxRate"] = {},
        ["totalBytesRate"] = {},
        ["winTx"] = 0,
        ["winRx"] = 0,
        ["winTxBytes"] = 0,
        ["winRxBytes"] = 0,
        ["txTotal"] = 0,
        ["rxTotal"] = 0,
        ["txBytesTotal"] = 0,
        ["rxBytesTotal"] = 0,
        ["txRate"] = 0,
        ["rxRate"] = 0,
        ["msgRate"] = 0,
        ["byteRate"] = 0,
        ["lastSample"] = 0,
    },
}

local KNOWN_PREFIXES = {
    ["D4LibErr"] = "D4Lib",
    ["D4VERSION"] = "D4Lib",
    ["GHBridge"] = "GuildHelper",
    ["GHFeedShare"] = "GuildHelper",
    ["GuildHelper"] = "GuildHelper",
    ["GuildHelperFB"] = "GuildHelper",
    ["MapUtils"] = "MapUtils",
}

local function PrefixLabel(prefix)
    local owner = KNOWN_PREFIXES[prefix]
    if owner == nil and string.sub(prefix, -8) == "D4PREFIX" then
        owner = string.sub(prefix, 1, -9)
    end

    if owner and owner ~= "" and owner ~= prefix then return prefix .. " |cff888888(" .. owner .. ")|r" end

    return prefix
end

local function EnsureNetPrefix(prefix)
    local net = BlizzTrackerProfiler.Data.net
    local entry = net.prefixes[prefix]
    if entry ~= nil then return entry end
    local title = PrefixLabel(prefix)
    entry = {
        ["name"] = prefix,
        ["title"] = title,
        ["plain"] = string.lower(gsub(gsub(title, "|c%x%x%x%x%x%x%x%x", ""), "|r", "")),
        ["channels"] = {},
        ["winTx"] = 0,
        ["winRx"] = 0,
        ["winTxBytes"] = 0,
        ["winRxBytes"] = 0,
        ["txTotal"] = 0,
        ["rxTotal"] = 0,
        ["txBytesTotal"] = 0,
        ["rxBytesTotal"] = 0,
        ["txRate"] = 0,
        ["rxRate"] = 0,
        ["msgRate"] = 0,
        ["byteRate"] = 0,
        ["peakRate"] = 0,
        ["totalMsgs"] = 0,
        ["totalBytes"] = 0,
        ["hNet"] = {},
        ["hNetTx"] = {},
        ["hNetRx"] = {},
        ["hNetBytes"] = {},
    }

    net.prefixes[prefix] = entry
    tinsert(net.order, prefix)
    return entry
end

local function RecordNetMessage(isTx, prefix, message, chatType)
    local data = BlizzTrackerProfiler.Data
    if data.paused then return end
    if not BlizzTrackerProfiler:CanAccessValues(prefix, message, chatType) then return end
    if type(prefix) ~= "string" or prefix == "" then return end
    local bytes = #prefix + (type(message) == "string" and #message or 0)
    local entry = EnsureNetPrefix(prefix)
    local net = data.net
    if isTx then
        entry.winTx = entry.winTx + 1
        entry.winTxBytes = entry.winTxBytes + bytes
        entry.txTotal = entry.txTotal + 1
        entry.txBytesTotal = entry.txBytesTotal + bytes
        net.winTx = net.winTx + 1
        net.winTxBytes = net.winTxBytes + bytes
        net.txTotal = net.txTotal + 1
        net.txBytesTotal = net.txBytesTotal + bytes
    else
        entry.winRx = entry.winRx + 1
        entry.winRxBytes = entry.winRxBytes + bytes
        entry.rxTotal = entry.rxTotal + 1
        entry.rxBytesTotal = entry.rxBytesTotal + bytes
        net.winRx = net.winRx + 1
        net.winRxBytes = net.winRxBytes + bytes
        net.rxTotal = net.rxTotal + 1
        net.rxBytesTotal = net.rxBytesTotal + bytes
    end

    if type(chatType) == "string" and chatType ~= "" then
        entry.channels[chatType] = (entry.channels[chatType] or 0) + 1
    end
end

local function HookAddonMessages()
    if BlizzTrackerProfiler.netHooked then return end
    BlizzTrackerProfiler.netHooked = true
    if type(hooksecurefunc) == "function" then
        if C_ChatInfo and type(C_ChatInfo.SendAddonMessage) == "function" then
            hooksecurefunc(C_ChatInfo, "SendAddonMessage", function(prefix, message, chatType)
                RecordNetMessage(true, prefix, message, chatType)
            end)
        end

        if C_ChatInfo and type(C_ChatInfo.SendAddonMessageLogged) == "function" then
            hooksecurefunc(C_ChatInfo, "SendAddonMessageLogged", function(prefix, message, chatType)
                RecordNetMessage(true, prefix, message, chatType)
            end)
        end

        if (C_ChatInfo == nil or C_ChatInfo.SendAddonMessage == nil) and type(_G["SendAddonMessage"]) == "function" then
            hooksecurefunc("SendAddonMessage", function(prefix, message, chatType)
                RecordNetMessage(true, prefix, message, chatType)
            end)
        end
    end
end

local function Readable(value)
    if value == nil then return nil end
    if not BlizzTrackerProfiler:CanAccessValue(value) then return nil end
    if type(value) ~= "number" then return nil end

    return value
end

function BlizzTrackerProfiler:Get(key)
    BTPTAB = BTPTAB or {}
    local value = BTPTAB[key]
    if value == nil then return BlizzTrackerProfiler.Defaults[key] end

    return value
end

function BlizzTrackerProfiler:Set(key, value)
    BTPTAB = BTPTAB or {}
    BTPTAB[key] = value
end

function BlizzTrackerProfiler:HasProfiler()
    if C_AddOnProfiler == nil or C_AddOnProfiler.GetAddOnMetric == nil or Metric == nil then return false end
    if C_AddOnProfiler.IsEnabled and not C_AddOnProfiler.IsEnabled() then return false end

    return true
end

local function AddonMetric(name, metric)
    local ok, value = pcall(C_AddOnProfiler.GetAddOnMetric, name, metric)
    if not ok then return nil end

    return Readable(value)
end

local function OverallMetric(metric)
    local ok, value = pcall(C_AddOnProfiler.GetOverallMetric, metric)
    if not ok then return nil end

    return Readable(value)
end

local function AppMetric(metric)
    if C_AddOnProfiler.GetApplicationMetric == nil then return nil end
    local ok, value = pcall(C_AddOnProfiler.GetApplicationMetric, metric)
    if not ok then return nil end

    return Readable(value)
end

local function AddonMemory(name)
    if GetAddOnMemoryUsage == nil then return nil end
    local ok, value = pcall(GetAddOnMemoryUsage, name)
    if not ok then return nil end

    return Readable(value)
end

function BlizzTrackerProfiler:RefreshAddonList()
    local data = BlizzTrackerProfiler.Data
    if GetNumAddOns == nil then return end
    for i = 1, GetNumAddOns() do
        local name, title = GetAddOnInfo(i)
        if name and IsAddOnLoaded(name) and data.addons[name] == nil then
            title = title or name
            data.addons[name] = {
                ["name"] = name,
                ["title"] = title,
                ["plain"] = string.lower(gsub(gsub(title, "|c%x%x%x%x%x%x%x%x", ""), "|r", "")),
                ["tool"] = BlizzTrackerProfiler.ToolAddons[name] == true,
                ["hCpu"] = {},
                ["hMem"] = {},
            }

            tinsert(data.order, name)
        end
    end
end

function BlizzTrackerProfiler:GetIndex(k)
    local data = BlizzTrackerProfiler.Data
    local n = math.min(data.count, data.max)
    if k < 1 or k > n then return nil end

    return (data.count - n + k - 1) % data.max + 1
end

function BlizzTrackerProfiler:GetSampleCount()
    local data = BlizzTrackerProfiler.Data

    return math.min(data.count, data.max)
end

function BlizzTrackerProfiler:ClearHistory()
    local data = BlizzTrackerProfiler.Data
    data.times = {}
    data.totalCpu = {}
    data.totalApp = {}
    data.totalMem = {}
    data.events = {}
    data.count = 0
    data.startTime = nil
    data.max = BlizzTrackerProfiler:Get("HISTORY")
    for _, entry in pairs(data.addons) do
        entry.hCpu = {}
        entry.hMem = {}
        entry.memPeak = entry.mem
        entry.memRate = nil
    end

    local net = data.net
    net.prefixes = {}
    net.order = {}
    net.totalRate = {}
    net.totalTxRate = {}
    net.totalRxRate = {}
    net.totalBytesRate = {}
    net.winTx = 0
    net.winRx = 0
    net.winTxBytes = 0
    net.winRxBytes = 0
    net.txTotal = 0
    net.rxTotal = 0
    net.txBytesTotal = 0
    net.rxBytesTotal = 0
    net.txRate = 0
    net.rxRate = 0
    net.msgRate = 0
    net.byteRate = 0
    net.lastSample = 0

    if BlizzTrackerProfiler.OnDataChanged then BlizzTrackerProfiler:OnDataChanged() end
end

local function TrimEvents()
    local data = BlizzTrackerProfiler.Data
    local first = BlizzTrackerProfiler:GetIndex(1)
    if first == nil then return end
    local oldest = data.times[first]
    while data.events[1] and data.events[1].t < oldest do
        tremove(data.events, 1)
    end
end

function BlizzTrackerProfiler:Sample()
    local data = BlizzTrackerProfiler.Data
    if data.paused then return end
    if not BlizzTrackerProfiler:Get("BACKGROUND") and not BlizzTrackerProfiler:IsWindowShown() then return end
    local now = GetTime()
    local doMem = UpdateAddOnMemoryUsage ~= nil and now - data.lastMem >= BlizzTrackerProfiler:Get("MEMINTERVAL")
    local memDelta = now - data.lastMem
    if doMem then
        pcall(UpdateAddOnMemoryUsage)
        data.lastMem = now
    end

    local profiler = BlizzTrackerProfiler:HasProfiler()
    local overall = nil
    if profiler then
        overall = OverallMetric(Metric.RecentAverageTime)
        data.app = AppMetric(Metric.RecentAverageTime)
        data.overallPeak = OverallMetric(Metric.PeakTime)
        data.overallAvg = OverallMetric(Metric.SessionAverageTime)
    end

    data.count = data.count + 1
    local idx = (data.count - 1) % data.max + 1
    data.times[idx] = now
    if data.startTime == nil then data.startTime = now end
    local totalMem = 0
    local toolCpu = 0
    for _, name in ipairs(data.order) do
        local entry = data.addons[name]
        if profiler then
            entry.cpu = AddonMetric(name, Metric.RecentAverageTime)
            entry.avg = AddonMetric(name, Metric.SessionAverageTime)
            entry.peak = AddonMetric(name, Metric.PeakTime)
            entry.boss = AddonMetric(name, Metric.EncounterAverageTime)
            entry.over5 = AddonMetric(name, Metric.CountTimeOver5Ms)
            entry.over50 = AddonMetric(name, Metric.CountTimeOver50Ms)
            entry.over100 = AddonMetric(name, Metric.CountTimeOver100Ms)
            entry.over500 = AddonMetric(name, Metric.CountTimeOver500Ms)
            if entry.tool then toolCpu = toolCpu + (entry.cpu or 0) end
        end

        if doMem then
            local mem = AddonMemory(name)
            if mem then
                if entry.mem and memDelta > 0 and memDelta < 120 then
                    local diff = mem - entry.mem
                    if diff >= 0 then
                        local rate = diff / memDelta
                        if entry.memRate then
                            entry.memRate = entry.memRate * 0.5 + rate * 0.5
                        else
                            entry.memRate = rate
                        end
                    end
                end

                entry.mem = mem
                if entry.memPeak == nil or mem > entry.memPeak then entry.memPeak = mem end
            end
        end

        entry.hCpu[idx] = entry.cpu or 0
        entry.hMem[idx] = entry.mem or 0
        if not entry.tool then totalMem = totalMem + (entry.mem or 0) end
    end

    if overall then overall = math.max(0, overall - toolCpu) end
    data.overall = overall
    for _, name in ipairs(data.order) do
        local entry = data.addons[name]
        if profiler and not entry.tool and entry.cpu and overall and overall > 0 then
            entry.share = entry.cpu / overall * 100
        else
            entry.share = nil
        end
    end

    data.totalCpu[idx] = overall or 0
    data.totalApp[idx] = data.app or 0
    data.totalMem[idx] = totalMem
    data.memSum = totalMem
    data.lua = collectgarbage("count")
    local net = data.net
    local netDt = net.lastSample > 0 and math.max(0.1, now - net.lastSample) or math.max(0.1, BlizzTrackerProfiler:Get("INTERVAL") or 1)
    net.lastSample = now
    for _, prefix in ipairs(net.order) do
        local entry = net.prefixes[prefix]
        entry.txRate = entry.winTx / netDt
        entry.rxRate = entry.winRx / netDt
        entry.msgRate = (entry.winTx + entry.winRx) / netDt
        entry.byteRate = (entry.winTxBytes + entry.winRxBytes) / netDt
        entry.totalMsgs = entry.txTotal + entry.rxTotal
        entry.totalBytes = (entry.txBytesTotal + entry.rxBytesTotal) / 1024
        if entry.msgRate > entry.peakRate then entry.peakRate = entry.msgRate end
        entry.hNet[idx] = entry.msgRate
        entry.hNetTx[idx] = entry.txRate
        entry.hNetRx[idx] = entry.rxRate
        entry.hNetBytes[idx] = entry.byteRate
        entry.winTx = 0
        entry.winRx = 0
        entry.winTxBytes = 0
        entry.winRxBytes = 0
    end

    net.txRate = net.winTx / netDt
    net.rxRate = net.winRx / netDt
    net.msgRate = (net.winTx + net.winRx) / netDt
    net.byteRate = (net.winTxBytes + net.winRxBytes) / netDt
    net.totalRate[idx] = net.msgRate
    net.totalTxRate[idx] = net.txRate
    net.totalRxRate[idx] = net.rxRate
    net.totalBytesRate[idx] = net.byteRate
    net.winTx = 0
    net.winRx = 0
    net.winTxBytes = 0
    net.winRxBytes = 0
    TrimEvents()
    if BlizzTrackerProfiler.OnDataChanged then BlizzTrackerProfiler:OnDataChanged() end
end

function BlizzTrackerProfiler:RestartTicker()
    if BlizzTrackerProfiler.ticker then BlizzTrackerProfiler.ticker:Cancel() end
    BlizzTrackerProfiler.ticker = C_Timer.NewTicker(BlizzTrackerProfiler:Get("INTERVAL"), function() BlizzTrackerProfiler:Sample() end)
end

function BlizzTrackerProfiler:SetPaused(paused)
    BlizzTrackerProfiler.Data.paused = paused
    if BlizzTrackerProfiler.OnDataChanged then BlizzTrackerProfiler:OnDataChanged() end
end

function BlizzTrackerProfiler:AddEvent(kind, text)
    local info = BlizzTrackerProfiler.EventKinds[kind]
    if info == nil then return end
    if not BlizzTrackerProfiler:Get("MK_" .. info.group) then return end
    if BlizzTrackerProfiler.Data.paused then return end
    tinsert(
        BlizzTrackerProfiler.Data.events,
        {
            ["t"] = GetTime(),
            ["kind"] = kind,
            ["text"] = text
        }
    )
end

function BlizzTrackerProfiler:GetEventText(event)
    local info = BlizzTrackerProfiler.EventKinds[event.kind]
    if info == nil then return "" end

    return BlizzTrackerProfiler:Trans(info.label, nil, event.text or "")
end

function BlizzTrackerProfiler:FormatClock(t)
    return date("%H:%M:%S", time() - math.floor(GetTime() - t + 0.5))
end

local function HookWorldMap()
    if BlizzTrackerProfiler.mapHooked then return end
    local map = _G["WorldMapFrame"]
    if map == nil then return end
    BlizzTrackerProfiler.mapHooked = true
    map:HookScript("OnShow", function() BlizzTrackerProfiler:AddEvent("MAP_OPEN") end)
    map:HookScript("OnHide", function() BlizzTrackerProfiler:AddEvent("MAP_CLOSE") end)
end

local function SafeText(value)
    if value == nil then return "" end
    if not BlizzTrackerProfiler:CanAccessValue(value) then return "" end

    return tostring(value)
end

local loginWarned = false

function BlizzTrackerProfiler:PrintLoginWarning()
    local border = "|cFFFF3333==============================|r"
    print(border)
    BlizzTrackerProfiler:WARN("|r|cFFFF3333" .. BlizzTrackerProfiler:Trans("LID_LOGINWARN_TITLE") .. "|r |cFFFFCC00" .. BlizzTrackerProfiler:Trans("LID_LOGINWARN_TEXT") .. "|r")
    print(border)
end

function BlizzTrackerProfiler:OnInitialize(event, ...)
    if event == "ADDON_LOADED" then
        local addonName = ...
        if addonName == AddonName then
            BlizzTrackerProfiler:SetVersion()
            BTPTAB = BTPTAB or {}
            BlizzTrackerProfiler.Data.max = BlizzTrackerProfiler:Get("HISTORY")
            BlizzTrackerProfiler:InitSettings()
            BlizzTrackerProfiler:InitMinimapButton()
            BlizzTrackerProfiler:RefreshAddonList()
            HookAddonMessages()
            BlizzTrackerProfiler:RestartTicker()
        elseif addonName == "Blizzard_WorldMap" then
            HookWorldMap()
        end

        if BlizzTrackerProfiler.ticker then BlizzTrackerProfiler:RefreshAddonList() end
    elseif event == "PLAYER_LOGIN" then
        HookWorldMap()
        BlizzTrackerProfiler:RefreshAddonList()
    elseif event == "PLAYER_REGEN_DISABLED" then
        BlizzTrackerProfiler:AddEvent("COMBAT_START")
    elseif event == "PLAYER_REGEN_ENABLED" then
        BlizzTrackerProfiler:AddEvent("COMBAT_END")
    elseif event == "ENCOUNTER_START" then
        local _, encounterName = ...
        BlizzTrackerProfiler:AddEvent("ENC_START", SafeText(encounterName))
    elseif event == "ENCOUNTER_END" then
        local _, encounterName = ...
        BlizzTrackerProfiler:AddEvent("ENC_END", SafeText(encounterName))
    elseif event == "PLAYER_ENTERING_WORLD" then
        BlizzTrackerProfiler:AddEvent("LOADING", SafeText(GetRealZoneText and GetRealZoneText()))
        if not loginWarned then
            loginWarned = true
            if C_Timer and C_Timer.After then
                C_Timer.After(3, function() BlizzTrackerProfiler:PrintLoginWarning() end)
            else
                BlizzTrackerProfiler:PrintLoginWarning()
            end
        end
    elseif event == "CHAT_MSG_ADDON" or event == "CHAT_MSG_ADDON_LOGGED" then
        local prefix, message, chatType = ...
        RecordNetMessage(false, prefix, message, chatType)
    end
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_REGEN_DISABLED")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
BlizzTrackerProfiler:RegisterEvent(f, "ENCOUNTER_START")
BlizzTrackerProfiler:RegisterEvent(f, "ENCOUNTER_END")
BlizzTrackerProfiler:RegisterEvent(f, "CHAT_MSG_ADDON")
BlizzTrackerProfiler:RegisterEvent(f, "CHAT_MSG_ADDON_LOGGED")
f:SetScript("OnEvent", BlizzTrackerProfiler.OnInitialize)
