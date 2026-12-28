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
    ["NETUNIT"] = "MSG",
    ["RAMMODE"] = "ABS",
    ["TIMEWINDOW"] = 0,
    ["CPUFPSLINE"] = true,
    ["CPUFRAME"] = false,
    ["EVENTMONITOR"] = false,
    ["AUTOD4CAPTURE"] = false,
    ["DESIGN"] = "modern",
    ["SORTKEY"] = "cpu",
    ["SORTASC"] = false,
    ["SHOWTOTAL"] = true,
    ["MK_COMBAT"] = true,
    ["MK_MAP"] = true,
    ["MK_ENCOUNTER"] = true,
    ["MK_LOADING"] = true,
    ["MK_ZONE"] = true,
    ["MK_GC"] = true,
    ["MK_SPIKE"] = true,
    ["MK_MANUAL"] = true,
}

BlizzTrackerProfiler.DesignOrder = {"modern", "materialdark", "materiallight", "forever"}
BlizzTrackerProfiler.DesignPalettes = {
    ["modern"] = {
        ["light"] = false,
        ["window"] = {0.067, 0.071, 0.082, 0.98},
        ["edge"] = {0.2, 0.215, 0.25, 1},
        ["header"] = {0.09, 0.095, 0.112, 1},
        ["panel"] = {0.098, 0.102, 0.12, 1},
        ["plot"] = {0.055, 0.059, 0.07, 1},
        ["control"] = {0.135, 0.143, 0.168, 1},
        ["hover"] = {0.185, 0.198, 0.232, 1},
        ["selected"] = {0.16, 0.235, 0.3, 1},
        ["border"] = {0.22, 0.235, 0.275, 1},
        ["divider"] = {0.18, 0.195, 0.23, 1},
        ["accent"] = {0.36, 0.78, 0.98, 1},
        ["accentSoft"] = {0.36, 0.78, 0.98, 0.16},
        ["danger"] = {0.92, 0.3, 0.32, 1},
        ["dangerBg"] = {0.34, 0.12, 0.13, 1},
        ["title"] = {1, 0.82, 0.2, 1},
        ["text"] = {0.93, 0.94, 0.96, 1},
        ["muted"] = {0.6, 0.62, 0.68, 1},
        ["stripe"] = {1, 1, 1, 0.035},
        ["rowHover"] = {0.36, 0.78, 0.98, 0.11},
        ["grid"] = {1, 1, 1, 0.08},
        ["gridZero"] = {1, 1, 1, 0.24},
        ["cursor"] = {1, 1, 1, 0.55},
    },
    ["materialdark"] = {
        ["light"] = false,
        ["window"] = {0.078, 0.071, 0.094, 0.98},
        ["edge"] = {0.26, 0.24, 0.29, 1},
        ["header"] = {0.114, 0.106, 0.125, 1},
        ["panel"] = {0.118, 0.114, 0.13, 1},
        ["plot"] = {0.067, 0.063, 0.078, 1},
        ["control"] = {0.165, 0.157, 0.185, 1},
        ["hover"] = {0.22, 0.21, 0.245, 1},
        ["selected"] = {0.28, 0.22, 0.36, 1},
        ["border"] = {0.286, 0.271, 0.31, 1},
        ["divider"] = {0.22, 0.21, 0.25, 1},
        ["accent"] = {0.816, 0.737, 1, 1},
        ["accentSoft"] = {0.816, 0.737, 1, 0.16},
        ["danger"] = {0.95, 0.42, 0.45, 1},
        ["dangerBg"] = {0.34, 0.14, 0.16, 1},
        ["title"] = {0.92, 0.89, 0.96, 1},
        ["text"] = {0.92, 0.9, 0.94, 1},
        ["muted"] = {0.62, 0.6, 0.66, 1},
        ["stripe"] = {1, 1, 1, 0.035},
        ["rowHover"] = {0.816, 0.737, 1, 0.1},
        ["grid"] = {1, 1, 1, 0.08},
        ["gridZero"] = {1, 1, 1, 0.24},
        ["cursor"] = {0.95, 0.92, 1, 0.55},
    },
    ["materiallight"] = {
        ["light"] = true,
        ["window"] = {0.565, 0.643, 0.682, 0.98},
        ["edge"] = {0.29, 0.37, 0.41, 1},
        ["header"] = {0.471, 0.565, 0.612, 1},
        ["panel"] = {0.455, 0.545, 0.592, 1},
        ["plot"] = {0.21, 0.26, 0.29, 0.95},
        ["control"] = {0.365, 0.465, 0.515, 1},
        ["hover"] = {0.31, 0.41, 0.46, 1},
        ["selected"] = {0.22, 0.34, 0.42, 1},
        ["border"] = {0.271, 0.353, 0.392, 1},
        ["divider"] = {0.32, 0.41, 0.45, 1},
        ["accent"] = {0.75, 0.91, 1, 1},
        ["accentSoft"] = {0.082, 0.396, 0.753, 0.35},
        ["danger"] = {1, 0.45, 0.42, 1},
        ["dangerBg"] = {0.48, 0.16, 0.16, 1},
        ["title"] = {1, 1, 1, 1},
        ["text"] = {0.98, 0.99, 1, 1},
        ["muted"] = {0.86, 0.9, 0.93, 1},
        ["stripe"] = {0, 0, 0, 0.08},
        ["rowHover"] = {1, 1, 1, 0.14},
        ["grid"] = {1, 1, 1, 0.1},
        ["gridZero"] = {1, 1, 1, 0.28},
        ["cursor"] = {1, 1, 1, 0.65},
    },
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
    ["ZONE"] = {
        ["group"] = "ZONE",
        ["label"] = "LID_EV_ZONE",
        ["color"] = {0.35, 0.85, 0.95}
    },
    ["GC"] = {
        ["group"] = "GC",
        ["label"] = "LID_EV_GC",
        ["color"] = {1, 0.72, 0.25}
    },
    ["MANUAL"] = {
        ["group"] = "MANUAL",
        ["label"] = "LID_EV_MANUAL",
        ["color"] = {0.95, 0.95, 0.35}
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
    ["totalMemRate"] = {},
    ["sampleSpikes"] = {},
    ["spikes"] = {},
    ["events"] = {},
    ["count"] = 0,
    ["max"] = 300,
    ["lastMem"] = 0,
    ["lastLua"] = nil,
    ["manualCount"] = 0,
    ["paused"] = false,
    ["eventStorm"] = {
        ["counts"] = {},
        ["totals"] = {},
        ["rates"] = {},
        ["order"] = {},
        ["lastSample"] = 0,
    },
    ["net"] = {
        ["prefixes"] = {},
        ["order"] = {},
        ["totalRate"] = {},
        ["totalTxRate"] = {},
        ["totalRxRate"] = {},
        ["totalBytesRate"] = {},
        ["totalTxBytesRate"] = {},
        ["totalRxBytesRate"] = {},
        ["winTx"] = 0,
        ["winRx"] = 0,
        ["winTxBytes"] = 0,
        ["winRxBytes"] = 0,
        ["txTotal"] = 0,
        ["rxTotal"] = 0,
        ["txBytesTotal"] = 0,
        ["rxBytesTotal"] = 0,
        ["dupTotal"] = 0,
        ["emptySysTotal"] = 0,
        ["lastGuildTxTime"] = 0,
        ["lastGuildTxPrefix"] = nil,
        ["txRate"] = 0,
        ["rxRate"] = 0,
        ["msgRate"] = 0,
        ["byteRate"] = 0,
        ["lastSample"] = 0,
    },
}

local MAX_SPIKES = 100
local MAX_RECENT_PACKETS = 40
local MAX_OPCODES = 64
local MAX_SENDERS = 128
local GC_MIN_DROP_KB = 2048
local GC_MIN_DROP_RATIO = 0.08
local DUP_WINDOW = 2.0
local SPIKE_COOLDOWN = 10
local spikeCooldowns = {}
local d4CaptureCooldowns = {}
local eventStormFrame = nil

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

local function ExtractOpcode(message)
    if type(message) ~= "string" or message == "" then return "<empty>" end
    local op = string.match(message, "^([^~;:|,%s]+)")
    if op == nil or op == "" then op = string.sub(message, 1, 12) end
    if #op > 16 then op = string.sub(op, 1, 16) end

    return op
end

local function BuildContext()
    local parts = {}
    if InCombatLockdown and BlizzTrackerProfiler:CanAccessValue(InCombatLockdown()) and InCombatLockdown() == true then tinsert(parts, BlizzTrackerProfiler:Trans("LID_MK_COMBAT")) end
    local map = _G["WorldMapFrame"]
    if map and map.IsShown and map:IsShown() then tinsert(parts, BlizzTrackerProfiler:Trans("LID_MK_MAP")) end
    local zone = GetRealZoneText and GetRealZoneText()
    if zone and BlizzTrackerProfiler:CanAccessValue(zone) and zone ~= "" then tinsert(parts, tostring(zone)) end

    return table.concat(parts, " | ")
end

local function PushSpike(kind, key, title, value, detail, severe)
    local spikes = BlizzTrackerProfiler.Data.spikes
    tinsert(
        spikes,
        1,
        {
            ["t"] = GetTime(),
            ["kind"] = kind,
            ["key"] = key,
            ["title"] = title or key,
            ["value"] = value,
            ["detail"] = detail or "",
            ["severe"] = severe == true,
            ["context"] = BuildContext(),
        }
    )

    while #spikes > MAX_SPIKES do
        tremove(spikes)
    end
end

local function CanLogCooldown(id, now)
    local prev = spikeCooldowns[id]
    if prev and now - prev < SPIKE_COOLDOWN then return false end
    spikeCooldowns[id] = now

    return true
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
        ["opcodes"] = {},
        ["opcodeCount"] = 0,
        ["senders"] = {},
        ["senderCount"] = 0,
        ["recent"] = {},
        ["winTx"] = 0,
        ["winRx"] = 0,
        ["winTxBytes"] = 0,
        ["winRxBytes"] = 0,
        ["txTotal"] = 0,
        ["rxTotal"] = 0,
        ["txBytesTotal"] = 0,
        ["rxBytesTotal"] = 0,
        ["dupCount"] = 0,
        ["emptySys"] = 0,
        ["lastSendSig"] = nil,
        ["lastSendT"] = 0,
        ["txRate"] = 0,
        ["rxRate"] = 0,
        ["msgRate"] = 0,
        ["byteRate"] = 0,
        ["txByteRate"] = 0,
        ["rxByteRate"] = 0,
        ["peakRate"] = 0,
        ["totalMsgs"] = 0,
        ["totalBytes"] = 0,
        ["hNet"] = {},
        ["hNetTx"] = {},
        ["hNetRx"] = {},
        ["hNetBytes"] = {},
        ["hNetTxBytes"] = {},
        ["hNetRxBytes"] = {},
    }

    net.prefixes[prefix] = entry
    tinsert(net.order, prefix)
    return entry
end

local function IsRecordingActive()
    local data = BlizzTrackerProfiler.Data
    if data.paused then return false end
    if not BlizzTrackerProfiler:Get("BACKGROUND") and not BlizzTrackerProfiler:IsWindowShown() then return false end

    return true
end

local function RecordNetMessage(isTx, prefix, message, chatType, sender)
    local data = BlizzTrackerProfiler.Data
    if not IsRecordingActive() then return end
    if not BlizzTrackerProfiler:CanAccessValues(prefix, message, chatType) then return end
    if type(prefix) ~= "string" or prefix == "" then return end
    local msgStr = type(message) == "string" and message or ""
    local bytes = #prefix + #msgStr
    local entry = EnsureNetPrefix(prefix)
    local net = data.net
    local now = GetTime()
    local op = ExtractOpcode(msgStr)
    local opStat = entry.opcodes[op]
    if opStat == nil then
        if (entry.opcodeCount or 0) >= MAX_OPCODES then
            op = "<other>"
            opStat = entry.opcodes[op]
        end

        if opStat == nil then
            opStat = {
                ["tx"] = 0,
                ["rx"] = 0,
                ["bytes"] = 0,
                ["lastT"] = now,
            }

            entry.opcodes[op] = opStat
            entry.opcodeCount = (entry.opcodeCount or 0) + 1
        end
    end

    opStat.bytes = opStat.bytes + bytes
    opStat.lastT = now
    local isDup = false
    if isTx then
        entry.winTx = entry.winTx + 1
        entry.winTxBytes = entry.winTxBytes + bytes
        entry.txTotal = entry.txTotal + 1
        entry.txBytesTotal = entry.txBytesTotal + bytes
        opStat.tx = opStat.tx + 1
        net.winTx = net.winTx + 1
        net.winTxBytes = net.winTxBytes + bytes
        net.txTotal = net.txTotal + 1
        net.txBytesTotal = net.txBytesTotal + bytes
        local chKey = type(chatType) == "string" and chatType or ""
        local sig = chKey .. "\0" .. msgStr
        if entry.lastSendSig == sig and now - entry.lastSendT < DUP_WINDOW then
            isDup = true
            entry.dupCount = entry.dupCount + 1
            net.dupTotal = net.dupTotal + 1
            if CanLogCooldown("DUP:" .. prefix, now) then
                PushSpike("NET", prefix, entry.title, entry.dupCount, format("%s: %s (%dx)", BlizzTrackerProfiler:Trans("LID_SPIKE_DUP"), op, entry.dupCount), false)
            end
        end

        entry.lastSendSig = sig
        entry.lastSendT = now
        if chKey == "GUILD" then
            net.lastGuildTxTime = now
            net.lastGuildTxPrefix = prefix
        end
    else
        entry.winRx = entry.winRx + 1
        entry.winRxBytes = entry.winRxBytes + bytes
        entry.rxTotal = entry.rxTotal + 1
        entry.rxBytesTotal = entry.rxBytesTotal + bytes
        opStat.rx = opStat.rx + 1
        net.winRx = net.winRx + 1
        net.winRxBytes = net.winRxBytes + bytes
        net.rxTotal = net.rxTotal + 1
        net.rxBytesTotal = net.rxBytesTotal + bytes
        if sender and BlizzTrackerProfiler:CanAccessValue(sender) and type(sender) == "string" and sender ~= "" then
            if entry.senders[sender] ~= nil then
                entry.senders[sender] = entry.senders[sender] + 1
            elseif (entry.senderCount or 0) < MAX_SENDERS then
                entry.senders[sender] = 1
                entry.senderCount = (entry.senderCount or 0) + 1
            end
        end
    end

    if type(chatType) == "string" and chatType ~= "" then
        entry.channels[chatType] = (entry.channels[chatType] or 0) + 1
    end

    local safeSender = (not isTx and sender and BlizzTrackerProfiler:CanAccessValue(sender) and type(sender) == "string") and sender or nil
    tinsert(
        entry.recent,
        1,
        {
            ["t"] = now,
            ["tx"] = isTx,
            ["op"] = op,
            ["bytes"] = bytes,
            ["ch"] = type(chatType) == "string" and chatType or "",
            ["sender"] = safeSender,
            ["dup"] = isDup,
        }
    )

    while #entry.recent > MAX_RECENT_PACKETS do
        tremove(entry.recent)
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
    if type(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then return nil end

    return value
end

local function GetClampedNumber(key, minVal, maxVal)
    local val = tonumber(BlizzTrackerProfiler:Get(key)) or BlizzTrackerProfiler.Defaults[key]
    if val ~= val then val = BlizzTrackerProfiler.Defaults[key] end

    return math.max(minVal, math.min(maxVal, val))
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

function BlizzTrackerProfiler:GetDesign()
    local value = BlizzTrackerProfiler:Get("DESIGN")
    if value ~= "forever" and BlizzTrackerProfiler.DesignPalettes[value] == nil then value = "modern" end

    return value
end

function BlizzTrackerProfiler:IsModernDesign()
    return BlizzTrackerProfiler:GetDesign() ~= "forever"
end

function BlizzTrackerProfiler:GetDesignPalette()
    local design = BlizzTrackerProfiler:GetDesign()
    if design == "forever" then return nil end

    return BlizzTrackerProfiler.DesignPalettes[design] or BlizzTrackerProfiler.DesignPalettes["modern"]
end

function BlizzTrackerProfiler:SetDesign(value, fromShared)
    if value ~= "forever" and BlizzTrackerProfiler.DesignPalettes[value] == nil then value = "modern" end
    BlizzTrackerProfiler:Set("DESIGN", value)
    if BlizzTrackerProfiler.SetUIDesign then BlizzTrackerProfiler:SetUIDesign(value) end
    if BlizzTrackerProfiler.ApplyWindowDesign then BlizzTrackerProfiler:ApplyWindowDesign() end
    if BlizzTrackerProfiler.SyncDesignControl then BlizzTrackerProfiler:SyncDesignControl(value) end
    if not fromShared and BlizzTrackerProfiler.SetSharedSetting then BlizzTrackerProfiler:SetSharedSetting("DESIGN", value) end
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
                ["hMemRate"] = {},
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
    data.totalMemRate = {}
    data.sampleSpikes = {}
    data.spikes = {}
    data.events = {}
    data.count = 0
    data.startTime = nil
    data.lastMem = GetTime()
    data.lastLua = nil
    data.manualCount = 0
    data.max = math.floor(GetClampedNumber("HISTORY", 10, 1800) + 0.5)
    wipe(spikeCooldowns)
    wipe(d4CaptureCooldowns)
    for _, entry in pairs(data.addons) do
        entry.hCpu = {}
        entry.hMem = {}
        entry.hMemRate = {}
        entry.memPeak = entry.mem
        entry.memRate = nil
        entry.prevOver50 = entry.over50
        entry.prevOver100 = entry.over100
        entry.prevOver500 = entry.over500
    end

    local es = data.eventStorm
    es.counts = {}
    es.totals = {}
    es.rates = {}
    es.order = {}
    es.lastSample = 0

    local net = data.net
    net.prefixes = {}
    net.order = {}
    net.totalRate = {}
    net.totalTxRate = {}
    net.totalRxRate = {}
    net.totalBytesRate = {}
    net.totalTxBytesRate = {}
    net.totalRxBytesRate = {}
    net.winTx = 0
    net.winRx = 0
    net.winTxBytes = 0
    net.winRxBytes = 0
    net.txTotal = 0
    net.rxTotal = 0
    net.txBytesTotal = 0
    net.rxBytesTotal = 0
    net.dupTotal = 0
    net.emptySysTotal = 0
    net.lastGuildTxTime = 0
    net.lastGuildTxPrefix = nil
    net.txRate = 0
    net.rxRate = 0
    net.msgRate = 0
    net.byteRate = 0
    net.lastSample = 0

    if BlizzTrackerProfiler.OnHistoryCleared then BlizzTrackerProfiler:OnHistoryCleared() end
    if BlizzTrackerProfiler.OnDataChanged then BlizzTrackerProfiler:OnDataChanged() end
end

function BlizzTrackerProfiler:AddManualMarker()
    local data = BlizzTrackerProfiler.Data
    data.manualCount = (data.manualCount or 0) + 1
    BlizzTrackerProfiler:AddEvent("MANUAL", "#" .. tostring(data.manualCount))
    if BlizzTrackerProfiler.OnDataChanged then BlizzTrackerProfiler:OnDataChanged() end
end

function BlizzTrackerProfiler:ApplyEventMonitor()
    if eventStormFrame == nil then
        eventStormFrame = CreateFrame("Frame")
        eventStormFrame:SetScript("OnEvent", function(_, ev)
            if not IsRecordingActive() then return end
            local es = BlizzTrackerProfiler.Data.eventStorm
            if es.totals[ev] == nil then tinsert(es.order, ev) end
            es.counts[ev] = (es.counts[ev] or 0) + 1
            es.totals[ev] = (es.totals[ev] or 0) + 1
        end)
    end

    if BlizzTrackerProfiler:Get("EVENTMONITOR") then
        eventStormFrame:RegisterAllEvents()
        BlizzTrackerProfiler.Data.eventStorm.lastSample = GetTime()
    else
        eventStormFrame:UnregisterAllEvents()
        wipe(BlizzTrackerProfiler.Data.eventStorm.counts)
        wipe(BlizzTrackerProfiler.Data.eventStorm.rates)
    end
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

local function StepCounterDelta(current, prev)
    if current == nil then return 0, prev end
    if prev == nil then return 0, current end

    return math.max(0, current - prev), current
end

local function UpdateAddonSpike(entry, now, sampleSpikes)
    local d50, next50 = StepCounterDelta(entry.over50, entry.prevOver50)
    local d100, next100 = StepCounterDelta(entry.over100, entry.prevOver100)
    local d500, next500 = StepCounterDelta(entry.over500, entry.prevOver500)
    entry.prevOver50 = next50
    entry.prevOver100 = next100
    entry.prevOver500 = next500
    if d50 == 0 and d100 == 0 and d500 == 0 then return end
    local severe = d100 > 0 or d500 > 0
    local detail = d500 > 0 and format("+%d >500ms", d500) or (d100 > 0 and format("+%d >100ms", d100) or format("+%d >50ms", d50))
    tinsert(sampleSpikes, {
        ["name"] = entry.name,
        ["title"] = entry.title,
        ["d50"] = d50,
        ["d100"] = d100,
        ["d500"] = d500,
        ["peak"] = entry.peak,
        ["detail"] = detail,
        ["severe"] = severe,
    })

    if not entry.tool then
        PushSpike("CPU", entry.name, entry.title, entry.peak or entry.cpu or 0, detail, severe)
        if BlizzTrackerProfiler:Get("AUTOD4CAPTURE") and BlizzTrackerProfiler.GetAddonProfiler then
            local prof = BlizzTrackerProfiler:GetAddonProfiler(entry.name)
            local lastCap = d4CaptureCooldowns[entry.name] or 0
            if prof and prof.IsActive() and now - lastCap >= SPIKE_COOLDOWN then
                d4CaptureCooldowns[entry.name] = now
                pcall(prof.Command, "report")
            end
        end
    end
end

local function UpdateAddonMemory(entry, memDelta, now)
    local mem = AddonMemory(entry.name)
    if mem == nil then return end
    local grew = false
    if entry.mem and memDelta > 0 and memDelta < 120 then
        local diff = mem - entry.mem
        if diff >= 0 then
            grew = diff > 0
            local rate = diff / memDelta
            entry.memRate = entry.memRate and (entry.memRate * 0.5 + rate * 0.5) or rate
        end
    end

    entry.mem = mem
    if entry.memPeak == nil or mem > entry.memPeak then entry.memPeak = mem end
    if grew and not entry.tool and (entry.memRate or 0) >= 200 and CanLogCooldown("RAM:" .. entry.name, now) then
        PushSpike("RAM", entry.name, entry.title, entry.memRate, format("%.0f KB/s", entry.memRate), entry.memRate >= 500)
    end
end

function BlizzTrackerProfiler:Sample()
    local data = BlizzTrackerProfiler.Data
    if not IsRecordingActive() then return end
    local now = GetTime()
    local doMem = UpdateAddOnMemoryUsage ~= nil and now - data.lastMem >= GetClampedNumber("MEMINTERVAL", 1, 60)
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
    local totalMemRate = 0
    local toolCpu = 0
    local sampleSpikes = {}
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
            UpdateAddonSpike(entry, now, sampleSpikes)
            if entry.tool then toolCpu = toolCpu + (entry.cpu or 0) end
        end

        if doMem then UpdateAddonMemory(entry, memDelta, now) end

        entry.hCpu[idx] = entry.cpu or 0
        entry.hMem[idx] = entry.mem or 0
        entry.hMemRate[idx] = entry.memRate or 0
        if not entry.tool then
            totalMem = totalMem + (entry.mem or 0)
            totalMemRate = totalMemRate + (entry.memRate or 0)
        end
    end

    data.sampleSpikes[idx] = #sampleSpikes > 0 and sampleSpikes or nil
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
    data.totalMemRate[idx] = totalMemRate
    data.memSum = totalMem
    local luaKb = collectgarbage("count")
    if data.lastLua and data.lastLua > 0 then
        local drop = data.lastLua - luaKb
        if drop >= GC_MIN_DROP_KB and drop / data.lastLua >= GC_MIN_DROP_RATIO then
            local mb = format("%.1f MB", drop / 1024)
            BlizzTrackerProfiler:AddEvent("GC", mb)
            PushSpike("GC", "Lua GC", "Lua GC", drop, "-" .. mb, drop >= 10240)
        end
    end

    data.lastLua = luaKb
    data.lua = luaKb
    local net = data.net
    local netDt = net.lastSample > 0 and math.max(0.1, now - net.lastSample) or math.max(0.1, GetClampedNumber("INTERVAL", 0.5, 10))
    net.lastSample = now
    for _, prefix in ipairs(net.order) do
        local entry = net.prefixes[prefix]
        entry.txRate = entry.winTx / netDt
        entry.rxRate = entry.winRx / netDt
        entry.msgRate = (entry.winTx + entry.winRx) / netDt
        entry.txByteRate = entry.winTxBytes / netDt
        entry.rxByteRate = entry.winRxBytes / netDt
        entry.byteRate = (entry.winTxBytes + entry.winRxBytes) / netDt
        entry.totalMsgs = entry.txTotal + entry.rxTotal
        entry.totalBytes = (entry.txBytesTotal + entry.rxBytesTotal) / 1024
        if entry.msgRate > entry.peakRate then entry.peakRate = entry.msgRate end
        if (entry.msgRate >= 5 or entry.byteRate >= 2048) and CanLogCooldown("NET:" .. prefix, now) then
            PushSpike("NET", prefix, entry.title, entry.msgRate, format("%.1f/s (%.0f B/s)", entry.msgRate, entry.byteRate), entry.msgRate >= 10)
        end

        entry.hNet[idx] = entry.msgRate
        entry.hNetTx[idx] = entry.txRate
        entry.hNetRx[idx] = entry.rxRate
        entry.hNetBytes[idx] = entry.byteRate
        entry.hNetTxBytes[idx] = entry.txByteRate
        entry.hNetRxBytes[idx] = entry.rxByteRate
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
    net.totalTxBytesRate[idx] = net.winTxBytes / netDt
    net.totalRxBytesRate[idx] = net.winRxBytes / netDt
    net.winTx = 0
    net.winRx = 0
    net.winTxBytes = 0
    net.winRxBytes = 0

    local es = data.eventStorm
    if BlizzTrackerProfiler:Get("EVENTMONITOR") then
        local esDt = es.lastSample > 0 and math.max(0.1, now - es.lastSample) or netDt
        es.lastSample = now
        for _, ev in ipairs(es.order) do
            es.rates[ev] = (es.counts[ev] or 0) / esDt
            es.counts[ev] = 0
        end
    end

    TrimEvents()
    if BlizzTrackerProfiler.OnDataChanged then BlizzTrackerProfiler:OnDataChanged() end
end

function BlizzTrackerProfiler:RestartTicker()
    if BlizzTrackerProfiler.ticker then BlizzTrackerProfiler.ticker:Cancel() end
    BlizzTrackerProfiler.ticker = C_Timer.NewTicker(GetClampedNumber("INTERVAL", 0.5, 10), function() BlizzTrackerProfiler:Sample() end)
end

function BlizzTrackerProfiler:ResetSampleClocks()
    local data = BlizzTrackerProfiler.Data
    local now = GetTime()
    data.lastMem = now
    data.net.lastSample = now
    data.eventStorm.lastSample = now
end

function BlizzTrackerProfiler:SetPaused(paused)
    local data = BlizzTrackerProfiler.Data
    local wasPaused = data.paused == true
    data.paused = paused == true
    if wasPaused and not data.paused then BlizzTrackerProfiler:ResetSampleClocks() end
    if BlizzTrackerProfiler.OnDataChanged then BlizzTrackerProfiler:OnDataChanged() end
end

function BlizzTrackerProfiler:AddEvent(kind, text)
    local info = BlizzTrackerProfiler.EventKinds[kind]
    if info == nil then return end
    if not BlizzTrackerProfiler:Get("MK_" .. info.group) then return end
    if kind ~= "MANUAL" and not IsRecordingActive() then return end
    if kind == "MANUAL" and BlizzTrackerProfiler.Data.paused then return end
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
    if t == nil then return "" end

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

local function StripColor(text)
    if type(text) ~= "string" then return "" end

    return gsub(gsub(text, "|c%x%x%x%x%x%x%x%x", ""), "|r", "")
end

function BlizzTrackerProfiler:BuildReport()
    local data = BlizzTrackerProfiler.Data
    local lines = {}
    local ver = BlizzTrackerProfiler:GetVersion() or ""
    local build = BlizzTrackerProfiler.GetWoWBuild and BlizzTrackerProfiler:GetWoWBuild() or ""
    local n = BlizzTrackerProfiler:GetSampleCount()
    local span = 0
    if n > 1 and data.startTime then span = math.max(0, (data.times[BlizzTrackerProfiler:GetIndex(n)] or 0) - data.startTime) end
    tinsert(lines, format("=== BlizzTrackerProfiler v%s (%s) | Samples: %d | Runtime: %ds ===", ver, tostring(build), n, math.floor(span + 0.5)))
    tinsert(lines, format("Overall CPU: %.2f ms | App Frame: %.2f ms | AddOn RAM: %.1f MB | Lua Total: %.1f MB", data.overall or 0, data.app or 0, (data.memSum or 0) / 1024, (data.lua or 0) / 1024))
    local net = data.net
    tinsert(lines, format("NET: %.2f msg/s (Sent: %d, Recv: %d, %.1f KB, Dup: %d, EmptySys: %d)", net.msgRate or 0, net.txTotal or 0, net.rxTotal or 0, ((net.txBytesTotal or 0) + (net.rxBytesTotal or 0)) / 1024, net.dupTotal or 0, net.emptySysTotal or 0))

    local addons = {}
    for _, name in ipairs(data.order) do
        local entry = data.addons[name]
        if entry and not entry.tool then tinsert(addons, entry) end
    end

    if BlizzTrackerProfiler:HasProfiler() and #addons > 0 then
        table.sort(addons, function(a, b) return (a.cpu or 0) > (b.cpu or 0) end)
        tinsert(lines, "")
        tinsert(lines, "-- Top CPU AddOns --")
        for i = 1, math.min(10, #addons) do
            local e = addons[i]
            tinsert(lines, format("  %2d. %-24s CPU: %6.2f ms | Avg: %6.2f | Peak: %6.2f | Share: %4.1f%% | >50:%d >100:%d >500:%d", i, e.name, e.cpu or 0, e.avg or 0, e.peak or 0, e.share or 0, e.over50 or 0, e.over100 or 0, e.over500 or 0))
        end
    end

    if #addons > 0 then
        table.sort(addons, function(a, b) return (a.memRate or 0) > (b.memRate or 0) end)
        tinsert(lines, "")
        tinsert(lines, "-- Top RAM Growth AddOns --")
        for i = 1, math.min(8, #addons) do
            local e = addons[i]
            tinsert(lines, format("  %2d. %-24s RAM/s: %6.1f KB/s | RAM: %7.1f MB | Peak: %7.1f MB", i, e.name, e.memRate or 0, (e.mem or 0) / 1024, (e.memPeak or 0) / 1024))
        end
    end

    if #net.order > 0 then
        local prefixes = {}
        for _, p in ipairs(net.order) do
            tinsert(prefixes, net.prefixes[p])
        end

        table.sort(prefixes, function(a, b) return (a.totalMsgs or 0) > (b.totalMsgs or 0) end)
        tinsert(lines, "")
        tinsert(lines, "-- Top NET Prefixes --")
        for i = 1, math.min(8, #prefixes) do
            local e = prefixes[i]
            local ops = {}
            for op, st in pairs(e.opcodes) do
                tinsert(ops, {op = op, n = st.tx + st.rx, tx = st.tx, rx = st.rx})
            end

            table.sort(ops, function(a, b) return a.n > b.n end)
            local opParts = {}
            for j = 1, math.min(3, #ops) do
                tinsert(opParts, format("%s(%d/%d)", ops[j].op, ops[j].tx, ops[j].rx))
            end

            local opText = #opParts > 0 and table.concat(opParts, ", ") or "-"
            tinsert(lines, format("  %2d. %-20s %.2f/s (Peak %.2f) | Sent:%d Recv:%d | %.1f KB | Dup:%d | Ops: %s", i, e.name, e.msgRate or 0, e.peakRate or 0, e.txTotal or 0, e.rxTotal or 0, e.totalBytes or 0, e.dupCount or 0, opText))
        end
    end

    if #data.spikes > 0 then
        tinsert(lines, "")
        tinsert(lines, "-- Recent Spikes --")
        for i = 1, math.min(15, #data.spikes) do
            local s = data.spikes[i]
            tinsert(lines, format("  [%s] %-3s %-20s %-16s (%s)", BlizzTrackerProfiler:FormatClock(s.t), s.kind, StripColor(s.title), s.detail, s.context or ""))
        end
    end

    local es = data.eventStorm
    if BlizzTrackerProfiler:Get("EVENTMONITOR") and #es.order > 0 then
        local evs = {}
        for _, ev in ipairs(es.order) do
            tinsert(evs, {ev = ev, rate = es.rates[ev] or 0, total = es.totals[ev] or 0})
        end

        table.sort(evs, function(a, b) return a.total > b.total end)
        tinsert(lines, "")
        tinsert(lines, "-- Top WoW Events --")
        for i = 1, math.min(10, #evs) do
            tinsert(lines, format("  %2d. %-32s %.1f/s | Total: %d", i, evs[i].ev, evs[i].rate, evs[i].total))
        end
    end

    tinsert(lines, "--- END OF BLIZZTRACKERPROFILER REPORT ---")

    return table.concat(lines, "\n")
end

function BlizzTrackerProfiler:OnInitialize(event, ...)
    if event == "ADDON_LOADED" then
        local addonName = ...
        if addonName == AddonName then
            BlizzTrackerProfiler:SetVersion()
            BTPTAB = BTPTAB or {}
            BlizzTrackerProfiler.Data.max = math.floor(GetClampedNumber("HISTORY", 10, 1800) + 0.5)
            BlizzTrackerProfiler:InitSettings()
            BlizzTrackerProfiler:InitMinimapButton()
            if BlizzTrackerProfiler.RegisterSharedSettings then
                BlizzTrackerProfiler:RegisterSharedSettings({
                    ["rawKeys"] = {"DESIGN"},
                    ["getDB"] = function() return BTPTAB end,
                    ["get"] = function() return BlizzTrackerProfiler:GetDesign() end,
                    ["set"] = function(_, value) BlizzTrackerProfiler:SetDesign(value, true) end,
                    ["onChange"] = function(_, value) BlizzTrackerProfiler:SetDesign(value, true) end,
                })
            end

            BlizzTrackerProfiler:ApplyEventMonitor()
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
        if BlizzTrackerProfiler.FlushPendingWhatsNew then BlizzTrackerProfiler:FlushPendingWhatsNew() end
    elseif event == "ENCOUNTER_START" then
        local _, encounterName = ...
        BlizzTrackerProfiler:AddEvent("ENC_START", SafeText(encounterName))
    elseif event == "ENCOUNTER_END" then
        local _, encounterName = ...
        BlizzTrackerProfiler:AddEvent("ENC_END", SafeText(encounterName))
    elseif event == "ZONE_CHANGED_NEW_AREA" then
        BlizzTrackerProfiler:AddEvent("ZONE", SafeText(GetRealZoneText and GetRealZoneText()))
    elseif event == "CHAT_MSG_SYSTEM" then
        local msg = ...
        if IsRecordingActive() and BlizzTrackerProfiler:CanAccessValue(msg) and msg == "" then
            local net = BlizzTrackerProfiler.Data.net
            if net.lastGuildTxPrefix and GetTime() - (net.lastGuildTxTime or 0) <= 1.5 then
                local entry = net.prefixes[net.lastGuildTxPrefix]
                if entry then entry.emptySys = (entry.emptySys or 0) + 1 end
                net.emptySysTotal = (net.emptySysTotal or 0) + 1
            end
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        BlizzTrackerProfiler:AddEvent("LOADING", SafeText(GetRealZoneText and GetRealZoneText()))
        if not loginWarned then
            loginWarned = true
            if C_Timer and C_Timer.After then
                C_Timer.After(2, function()
                    if BlizzTrackerProfiler.TryShowWhatsNew then BlizzTrackerProfiler:TryShowWhatsNew() end
                end)

                C_Timer.After(3, function() BlizzTrackerProfiler:PrintLoginWarning() end)
            else
                if BlizzTrackerProfiler.TryShowWhatsNew then BlizzTrackerProfiler:TryShowWhatsNew() end
                BlizzTrackerProfiler:PrintLoginWarning()
            end
        end
    elseif event == "CHAT_MSG_ADDON" or event == "CHAT_MSG_ADDON_LOGGED" then
        local prefix, message, chatType, sender = ...
        RecordNetMessage(false, prefix, message, chatType, sender)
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
BlizzTrackerProfiler:RegisterEvent(f, "ZONE_CHANGED_NEW_AREA")
BlizzTrackerProfiler:RegisterEvent(f, "CHAT_MSG_SYSTEM")
BlizzTrackerProfiler:RegisterEvent(f, "CHAT_MSG_ADDON")
BlizzTrackerProfiler:RegisterEvent(f, "CHAT_MSG_ADDON_LOGGED")
f:SetScript("OnEvent", BlizzTrackerProfiler.OnInitialize)
