local _, BlizzTrackerProfiler = ...
local ROW_HEIGHT = 18
local HEADER_HEIGHT = 20
local TOOLBAR_HEIGHT = 26
local GAP = 6
local SWATCH = 10
local DEFAULT_WIDTH = 900
local DEFAULT_HEIGHT = 600
local WHEEL_ROWS = 3
local RESIZE_THROTTLE = 0.05
local TOTAL_COLOR = {1, 0.82, 0}
local TOTAL_KEY = "__TOTAL__"
local PALETTE = {{0.25, 0.8, 1}, {1, 0.5, 0.2}, {0.55, 1, 0.3}, {1, 0.35, 0.6}, {0.75, 0.6, 1}, {0.3, 1, 0.85}, {1, 0.25, 0.25}, {0.9, 0.9, 0.9}, {0.4, 0.5, 1}, {0.8, 0.65, 0.4}, {0.6, 0.85, 1}, {1, 0.75, 0.55}, {0.75, 1, 0.6}, {1, 0.65, 0.8}, {0.55, 0.35, 0.85}, {0.15, 0.65, 0.55}, {0.75, 0.15, 0.2}, {0.6, 0.6, 0.6}, {0.2, 0.35, 0.75}, {0.85, 0.85, 0.3}}
local COLUMNS = {
    {
        ["key"] = "name",
        ["label"] = "LID_COL_NAME",
        ["width"] = 0,
        ["align"] = "LEFT"
    },
    {
        ["key"] = "cpu",
        ["label"] = "LID_COL_CPU",
        ["tooltip"] = "LID_COL_CPU_TT",
        ["width"] = 60,
        ["format"] = "ms",
        ["cpu"] = true
    },
    {
        ["key"] = "share",
        ["label"] = "LID_COL_SHARE",
        ["tooltip"] = "LID_COL_SHARE_TT",
        ["width"] = 58,
        ["format"] = "pct",
        ["cpu"] = true
    },
    {
        ["key"] = "avg",
        ["label"] = "LID_COL_AVG",
        ["tooltip"] = "LID_COL_AVG_TT",
        ["width"] = 60,
        ["format"] = "ms",
        ["cpu"] = true
    },
    {
        ["key"] = "peak",
        ["label"] = "LID_COL_PEAK",
        ["tooltip"] = "LID_COL_PEAK_TT",
        ["width"] = 64,
        ["format"] = "ms",
        ["cpu"] = true
    },
    {
        ["key"] = "boss",
        ["label"] = "LID_COL_BOSS",
        ["tooltip"] = "LID_COL_BOSS_TT",
        ["width"] = 60,
        ["format"] = "ms",
        ["cpu"] = true
    },
    {
        ["key"] = "over5",
        ["label"] = "LID_COL_OVER5",
        ["tooltip"] = "LID_COL_OVER5_TT",
        ["width"] = 54,
        ["format"] = "int",
        ["cpu"] = true
    },
    {
        ["key"] = "over50",
        ["label"] = "LID_COL_OVER50",
        ["tooltip"] = "LID_COL_OVER50_TT",
        ["width"] = 54,
        ["format"] = "int",
        ["cpu"] = true,
        ["severe"] = true
    },
    {
        ["key"] = "over100",
        ["label"] = "LID_COL_OVER100",
        ["tooltip"] = "LID_COL_OVER100_TT",
        ["width"] = 58,
        ["format"] = "int",
        ["cpu"] = true,
        ["severe"] = true
    },
    {
        ["key"] = "over500",
        ["label"] = "LID_COL_OVER500",
        ["tooltip"] = "LID_COL_OVER500_TT",
        ["width"] = 58,
        ["format"] = "int",
        ["cpu"] = true,
        ["severe"] = true
    },
    {
        ["key"] = "mem",
        ["label"] = "LID_COL_MEM",
        ["tooltip"] = "LID_COL_MEM_TT",
        ["width"] = 72,
        ["format"] = "mem"
    },
    {
        ["key"] = "memPeak",
        ["label"] = "LID_COL_MEMPEAK",
        ["tooltip"] = "LID_COL_MEMPEAK_TT",
        ["width"] = 72,
        ["format"] = "mem"
    },
    {
        ["key"] = "memRate",
        ["label"] = "LID_COL_MEMRATE",
        ["tooltip"] = "LID_COL_MEMRATE_TT",
        ["width"] = 76,
        ["format"] = "rate"
    },
    {
        ["key"] = "msgRate",
        ["label"] = "LID_COL_MSGRATE",
        ["tooltip"] = "LID_COL_MSGRATE_TT",
        ["width"] = 66,
        ["format"] = "mps",
        ["net"] = true
    },
    {
        ["key"] = "txRate",
        ["label"] = "LID_COL_TXRATE",
        ["tooltip"] = "LID_COL_TXRATE_TT",
        ["width"] = 66,
        ["format"] = "mps",
        ["net"] = true
    },
    {
        ["key"] = "rxRate",
        ["label"] = "LID_COL_RXRATE",
        ["tooltip"] = "LID_COL_RXRATE_TT",
        ["width"] = 66,
        ["format"] = "mps",
        ["net"] = true
    },
    {
        ["key"] = "peakRate",
        ["label"] = "LID_COL_NETPEAK",
        ["tooltip"] = "LID_COL_NETPEAK_TT",
        ["width"] = 68,
        ["format"] = "mps",
        ["net"] = true
    },
    {
        ["key"] = "byteRate",
        ["label"] = "LID_COL_BYTERATE",
        ["tooltip"] = "LID_COL_BYTERATE_TT",
        ["width"] = 74,
        ["format"] = "bps",
        ["net"] = true
    },
    {
        ["key"] = "txTotal",
        ["label"] = "LID_COL_TXTOTAL",
        ["tooltip"] = "LID_COL_TXTOTAL_TT",
        ["width"] = 68,
        ["format"] = "int",
        ["net"] = true
    },
    {
        ["key"] = "rxTotal",
        ["label"] = "LID_COL_RXTOTAL",
        ["tooltip"] = "LID_COL_RXTOTAL_TT",
        ["width"] = 72,
        ["format"] = "int",
        ["net"] = true
    },
    {
        ["key"] = "totalBytes",
        ["label"] = "LID_COL_NETBYTES",
        ["tooltip"] = "LID_COL_NETBYTES_TT",
        ["width"] = 74,
        ["format"] = "mem",
        ["net"] = true
    },
}

local MODES = {
    ["CPU"] = {
        ["next"] = "MEM",
        ["label"] = "LID_MODECPU",
        ["sort"] = "cpu"
    },
    ["MEM"] = {
        ["next"] = "BOTH",
        ["label"] = "LID_MODEMEM",
        ["sort"] = "mem"
    },
    ["BOTH"] = {
        ["next"] = "NET",
        ["label"] = "LID_MODEBOTH",
        ["sort"] = "cpu"
    },
    ["NET"] = {
        ["next"] = "CPU",
        ["label"] = "LID_MODENET",
        ["sort"] = "msgRate"
    }
}

local NETDIRS = {
    ["ALL"] = {
        ["next"] = "TX",
        ["label"] = "LID_NETDIR_ALL",
        ["axis"] = "LID_AXISNET"
    },
    ["TX"] = {
        ["next"] = "RX",
        ["label"] = "LID_NETDIR_TX",
        ["axis"] = "LID_COL_TXRATE"
    },
    ["RX"] = {
        ["next"] = "ALL",
        ["label"] = "LID_NETDIR_RX",
        ["axis"] = "LID_COL_RXRATE"
    }
}

local function CurrentNetDir()
    local dir = BlizzTrackerProfiler:Get("NETDIR")
    if NETDIRS[dir] == nil then
        dir = "ALL"
        BlizzTrackerProfiler:Set("NETDIR", dir)
    end

    return dir
end

local function ColumnShown(column, mode)
    if column.key == "name" then return true end
    if mode == "NET" then return column.net == true end
    if column.net then return false end
    if mode == "BOTH" then return true end
    if mode == "CPU" then return column.cpu == true end

    return not column.cpu
end

local function CurrentMode()
    local mode = BlizzTrackerProfiler:Get("MODE")
    if MODES[mode] == nil then
        mode = "CPU"
        BlizzTrackerProfiler:Set("MODE", mode)
    end

    return mode
end

local function EnsureSortColumn()
    local mode = CurrentMode()
    local key = BlizzTrackerProfiler:Get("SORTKEY")
    for _, column in ipairs(COLUMNS) do
        if column.key == key and ColumnShown(column, mode) then return end
    end

    BlizzTrackerProfiler:Set("SORTKEY", MODES[mode].sort)
    BlizzTrackerProfiler:Set("SORTASC", false)
end

local win = nil
local list = {}
local SEPARATORS = {
    ["profiling"] = {
        ["separator"] = true,
        ["label"] = "LID_PROFILING",
        ["tooltip"] = "LID_PROFILING_TT"
    },
    ["graphed"] = {
        ["separator"] = true,
        ["label"] = "LID_GRAPHED",
        ["tooltip"] = "LID_GRAPHED_TT"
    },
    ["others"] = {
        ["separator"] = true,
        ["label"] = "LID_OTHERS"
    },
    ["tools"] = {
        ["separator"] = true,
        ["label"] = "LID_TOOLS",
        ["tooltip"] = "LID_TOOLS_TT"
    }
}
local function SetColor(texture, r, g, b, a)
    if texture.SetColorTexture then
        texture:SetColorTexture(r, g, b, a or 1)
    else
        texture:SetTexture(r, g, b, a or 1)
    end
end

local function FormatMs(v)
    if v == nil then return "-" end
    if v >= 100 then return format("%.0f", v) end
    if v >= 10 then return format("%.1f", v) end

    return format("%.2f", v)
end

local function FormatMem(v)
    if v == nil then return "-" end
    if v >= 1048576 then return format("%.2f GB", v / 1048576) end
    if v >= 1024 then return format("%.1f MB", v / 1024) end

    return format("%.0f KB", v)
end

local function FormatRate(v)
    if v == nil then return "-" end
    if v >= 1024 then return format("%.1f MB/s", v / 1024) end

    return format("%.1f KB/s", v)
end

local function FormatMps(v)
    if v == nil then return "-" end
    if v >= 100 then return format("%.0f/s", v) end
    if v >= 10 then return format("%.1f/s", v) end

    return format("%.2f/s", v)
end

local function FormatBps(v)
    if v == nil then return "-" end
    if v >= 1024 then return format("%.1f KB/s", v / 1024) end

    return format("%.0f B/s", v)
end

local FORMATTERS = {
    ["ms"] = FormatMs,
    ["pct"] = function(v)
        if v == nil then return "-" end

        return format("%.1f%%", v)
    end,
    ["int"] = function(v)
        if v == nil then return "-" end

        return tostring(math.floor(v + 0.5))
    end,
    ["mem"] = FormatMem,
    ["rate"] = FormatRate,
    ["mps"] = FormatMps,
    ["bps"] = FormatBps,
}

local function ValueColor(column, v)
    if v == nil then return 0.5, 0.5, 0.5 end
    local f = column.format
    if f == "ms" then
        if column.key == "peak" then
            if v >= 50 then return 1, 0.3, 0.3 end
            if v >= 10 then return 1, 0.8, 0.2 end

            return 1, 1, 1
        end

        if v >= 2 then return 1, 0.3, 0.3 end
        if v >= 0.5 then return 1, 0.8, 0.2 end
        if v < 0.01 then return 0.6, 0.6, 0.6 end

        return 1, 1, 1
    elseif f == "pct" then
        if v >= 25 then return 1, 0.3, 0.3 end
        if v >= 10 then return 1, 0.8, 0.2 end
    elseif f == "int" then
        if v >= 1 and column.severe then return 1, 0.3, 0.3 end
        if v >= 100 then return 1, 0.8, 0.2 end
        if v < 1 then return 0.6, 0.6, 0.6 end
    elseif f == "mem" then
        if v >= 51200 then return 1, 0.3, 0.3 end
        if v >= 10240 then return 1, 0.8, 0.2 end
    elseif f == "rate" then
        if v >= 100 then return 1, 0.3, 0.3 end
        if v >= 10 then return 1, 0.8, 0.2 end
        if v < 0.05 then return 0.6, 0.6, 0.6 end
    elseif f == "mps" then
        if v >= 5 then return 1, 0.3, 0.3 end
        if v >= 1 then return 1, 0.8, 0.2 end
        if v < 0.05 then return 0.6, 0.6, 0.6 end
    elseif f == "bps" then
        if v >= 1024 then return 1, 0.3, 0.3 end
        if v >= 256 then return 1, 0.8, 0.2 end
        if v < 1 then return 0.6, 0.6, 0.6 end
    end

    return 1, 1, 1
end

local function GetGraphed(mode)
    local key = (mode or CurrentMode()) == "NET" and "GRAPHED_NET" or "GRAPHED"
    BTPTAB[key] = BTPTAB[key] or {}

    return BTPTAB[key]
end

local function PaletteColor(idx)
    if PALETTE[idx] == nil then
        local h = (idx * 0.618034) % 1 * 6
        local s = idx % 2 == 0 and 0.55 or 0.75
        local f = h - math.floor(h)
        local p, q, t = 1 - s, 1 - s * f, 1 - s * (1 - f)
        local sector = math.floor(h)
        if sector == 0 then
            PALETTE[idx] = {1, t, p}
        elseif sector == 1 then
            PALETTE[idx] = {q, 1, p}
        elseif sector == 2 then
            PALETTE[idx] = {p, 1, t}
        elseif sector == 3 then
            PALETTE[idx] = {p, q, 1}
        elseif sector == 4 then
            PALETTE[idx] = {t, p, 1}
        else
            PALETTE[idx] = {1, p, q}
        end
    end

    return PALETTE[idx]
end

local function GraphColor(name)
    local idx = GetGraphed()[name]
    if idx == nil then return nil end

    return PaletteColor(idx)
end

local function ToggleGraphed(name)
    local mode = CurrentMode()
    local graphed = GetGraphed(mode)
    if graphed[name] then
        graphed[name] = nil
    else
        local pool = mode == "NET" and BlizzTrackerProfiler.Data.net.prefixes or BlizzTrackerProfiler.Data.addons
        local used = {}
        for other, idx in pairs(graphed) do
            if pool[other] == nil then
                graphed[other] = nil
            else
                used[idx] = true
            end
        end

        local i = 1
        while used[i] do
            i = i + 1
        end

        graphed[name] = i
    end
end

local function BuildList()
    local data = BlizzTrackerProfiler.Data
    local mode = CurrentMode()
    local isNet = mode == "NET"
    local filter = win and win.search and string.lower(strtrim(win.search:GetText() or "")) or ""
    wipe(list)
    if isNet then
        for _, prefix in ipairs(data.net.order) do
            local entry = data.net.prefixes[prefix]
            if filter == "" or string.find(entry.plain, filter, 1, true) or string.find(string.lower(prefix), filter, 1, true) then tinsert(list, entry) end
        end
    else
        for _, name in ipairs(data.order) do
            local entry = data.addons[name]
            if filter == "" or string.find(entry.plain, filter, 1, true) or string.find(string.lower(name), filter, 1, true) then tinsert(list, entry) end
        end
    end

    local key = BlizzTrackerProfiler:Get("SORTKEY")
    local asc = BlizzTrackerProfiler:Get("SORTASC")
    local graphed = GetGraphed(mode)
    local profiling = {}
    if not isNet then
        for _, entry in ipairs(list) do
            local addonProfiler = BlizzTrackerProfiler:GetAddonProfiler(entry.name)
            if addonProfiler and addonProfiler.IsActive() then profiling[entry.name] = true end
        end
    end

    local function Group(entry)
        if profiling[entry.name] then return 0 end
        if graphed[entry.name] then return 1 end
        if not isNet and entry.tool then return 3 end

        return 2
    end

    table.sort(
        list,
        function(a, b)
            local ga, gb = Group(a), Group(b)
            if ga ~= gb then return ga < gb end
            if key == "name" then
                if asc then return a.plain < b.plain end

                return a.plain > b.plain
            end

            local va = a[key] or -1
            local vb = b[key] or -1
            if va == vb then return a.plain < b.plain end
            if asc then return va < vb end

            return va > vb
        end
    )

    local grouped = {}
    local last = nil
    for _, entry in ipairs(list) do
        local group = Group(entry)
        if group ~= last then
            if group == 0 then
                tinsert(grouped, SEPARATORS.profiling)
            elseif group == 1 then
                tinsert(grouped, SEPARATORS.graphed)
            elseif group == 2 then
                if last ~= nil then tinsert(grouped, SEPARATORS.others) end
            else
                tinsert(grouped, SEPARATORS.tools)
            end

            last = group
        end

        tinsert(grouped, entry)
    end

    wipe(list)
    for i, entry in ipairs(grouped) do
        list[i] = entry
    end
end

local function GetTableWidth()
    return math.floor((win.table:GetWidth() or 0) + 0.5)
end

local function GetVisibleRows()
    return math.max(1, math.floor((win.table:GetHeight() - HEADER_HEIGHT) / ROW_HEIGHT))
end

local function LayoutColumns(widths)
    local total = win.table:GetWidth() - win.scrollGutter
    local mode = CurrentMode()
    local fixed = 0
    for _, column in ipairs(COLUMNS) do
        if ColumnShown(column, mode) then fixed = fixed + column.width end
    end

    local x = 0
    for i, column in ipairs(COLUMNS) do
        if ColumnShown(column, mode) then
            local w = column.width
            if w == 0 then w = math.max(80, total - fixed) end
            widths[i] = {x, w}
            x = x + w
        else
            widths[i] = false
        end
    end
end

local function PlaceCells(parent, cells, widths, inset)
    for i, cell in ipairs(cells) do
        local slot = widths[i]
        if slot then
            cell:ClearAllPoints()
            if i == 1 then
                cell:SetPoint("LEFT", parent, "LEFT", slot[1] + inset, 0)
                cell:SetWidth(slot[2] - inset - 4)
            else
                cell:SetPoint("LEFT", parent, "LEFT", slot[1], 0)
                cell:SetWidth(slot[2] - 4)
            end

            cell:Show()
        else
            cell:Hide()
        end
    end
end

local function EnsureColumnLayout(mode, tableWidth)
    win.columnWidths = win.columnWidths or {}
    local widths = win.columnWidths
    if win.headerLayoutMode ~= mode or win.headerLayoutWidth ~= tableWidth then
        LayoutColumns(widths)
        PlaceCells(win.headerBar, win.headerLabels, widths, 6)
        for i, button in ipairs(win.headers) do
            if widths[i] then
                button:ClearAllPoints()
                button:SetPoint("TOPLEFT", win.headerBar, "TOPLEFT", widths[i][1], 0)
                button:SetSize(widths[i][2], HEADER_HEIGHT)
                button:Show()
            else
                button:Hide()
            end
        end

        win.headerLayoutMode = mode
        win.headerLayoutWidth = tableWidth
    end

    return widths
end

local function UpdateHeader()
    local mode = CurrentMode()
    local key = BlizzTrackerProfiler:Get("SORTKEY")
    local asc = BlizzTrackerProfiler:Get("SORTASC")
    for i, column in ipairs(COLUMNS) do
        local button = win.headers[i]
        local labelKey = (column.key == "name" and mode == "NET") and "LID_COL_PREFIX" or column.label
        local text = BlizzTrackerProfiler:Trans(labelKey)
        if column.key == key then
            if asc then
                text = text .. " |cffffd100+|r"
            else
                text = text .. " |cffffd100-|r"
            end
        end

        button.Label:SetText(text)
        button:SetAlpha((column.cpu and not BlizzTrackerProfiler:HasProfiler()) and 0.4 or 1)
    end
end

local function ShowRowTooltip(row)
    local entry = row.entry
    if entry == nil then return end
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    if entry.separator then
        if entry.tooltip == nil then
            GameTooltip:Hide()

            return
        end

        GameTooltip:SetText(BlizzTrackerProfiler:Trans(entry.tooltip), 1, 1, 1, 1, true)
        GameTooltip:Show()

        return
    end

    GameTooltip:AddLine(entry.title, 1, 1, 1)
    if entry.title ~= entry.name then GameTooltip:AddLine(entry.name, 0.6, 0.6, 0.6) end
    local mode = CurrentMode()
    local isNet = mode == "NET"
    for i = 2, #COLUMNS do
        local column = COLUMNS[i]
        if (isNet and column.net) or (not isNet and not column.net and (not column.cpu or BlizzTrackerProfiler:HasProfiler())) then
            local v = entry[column.key]
            local r, g, b = ValueColor(column, v)
            GameTooltip:AddDoubleLine(BlizzTrackerProfiler:Trans(column.tooltip), FORMATTERS[column.format](v), 0.9, 0.82, 0.5, r, g, b)
        end
    end

    if isNet and type(entry.channels) == "table" and next(entry.channels) ~= nil then
        local chans = {}
        for ch in pairs(entry.channels) do
            tinsert(chans, ch)
        end

        table.sort(chans)
        GameTooltip:AddLine(" ")
        for _, ch in ipairs(chans) do
            GameTooltip:AddDoubleLine(ch, tostring(entry.channels[ch]), 0.65, 0.85, 1, 1, 1, 1)
        end
    end

    local addonProfiler = not isNet and BlizzTrackerProfiler:GetAddonProfiler(entry.name) or nil
    if addonProfiler then
        GameTooltip:AddLine(" ")
        local running = addonProfiler.IsActive()
        GameTooltip:AddDoubleLine(BlizzTrackerProfiler:Trans("LID_ADDONPROFILER"), BlizzTrackerProfiler:Trans(running and "LID_ADDONPROFILERRUNNING" or "LID_ADDONPROFILERSTOPPED"), 0.9, 0.82, 0.5, running and 0.25 or 0.6, running and 1 or 0.6, running and 0.25 or 0.6)
    end

    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(BlizzTrackerProfiler:Trans("LID_ROWHINT"), 0.6, 0.6, 0.6, true)
    if addonProfiler then GameTooltip:AddLine(BlizzTrackerProfiler:Trans("LID_ADDONPROFILERHINT"), 0.6, 0.6, 0.6, true) end
    GameTooltip:Show()
end

function BlizzTrackerProfiler:GetAddonProfiler(name)
    local registry = _G["D4ProfilerRegistry"]
    local entry = type(registry) == "table" and registry[name] or nil
    if type(entry) ~= "table" or type(entry.Command) ~= "function" or type(entry.IsActive) ~= "function" then return nil end

    return entry
end

local function ShowProfilerMenu(row)
    local entry = row.entry
    local addonProfiler = entry and BlizzTrackerProfiler:GetAddonProfiler(entry.name)
    if addonProfiler == nil then return end
    local running = addonProfiler.IsActive()
    local entries = {}
    if running then
        tinsert(entries, {text = BlizzTrackerProfiler:Trans("LID_ADDONPROFILERSTOP"), func = function()
            addonProfiler.Command("stop")
            BlizzTrackerProfiler:RefreshWindow()
        end})
    else
        tinsert(entries, {text = BlizzTrackerProfiler:Trans("LID_ADDONPROFILERSTART"), func = function()
            addonProfiler.Command("start")
            BlizzTrackerProfiler:RefreshWindow()
        end})
    end

    if type(addonProfiler.CanAutoStart) == "function" and addonProfiler.CanAutoStart() then
        tinsert(entries, {
            text = BlizzTrackerProfiler:Trans("LID_ADDONPROFILERRELOAD"),
            func = function()
                if not addonProfiler.IsActive() then addonProfiler.Command("start") end
                ReloadUI()
            end
        })
    end

    tinsert(entries, {text = BlizzTrackerProfiler:Trans("LID_ADDONPROFILERREPORT"), func = function() addonProfiler.Command("report") end})
    tinsert(entries, {text = BlizzTrackerProfiler:Trans("LID_ADDONPROFILERWINDOW"), func = function() addonProfiler.Command("") end})
    BlizzTrackerProfiler:ShowContextMenu(row, entries)
end

local function CreateRow(index)
    local row = CreateFrame("Button", nil, win.table)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint("TOPLEFT", win.table, "TOPLEFT", 0, -HEADER_HEIGHT - (index - 1) * ROW_HEIGHT)
    row:SetPoint("RIGHT", win.table, "RIGHT", -win.scrollGutter, 0)
    row.stripe = row:CreateTexture(nil, "BACKGROUND")
    row.stripe:SetAllPoints(row)
    SetColor(row.stripe, 1, 1, 1, index % 2 == 0 and 0.04 or 0)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.swatch = row:CreateTexture(nil, "ARTWORK")
    row.swatch:SetSize(SWATCH, SWATCH)
    row.swatch:SetPoint("LEFT", row, "LEFT", 3, 0)
    row.divider = row:CreateTexture(nil, "ARTWORK")
    row.divider:SetHeight(1)
    row.divider:SetPoint("LEFT", row, "LEFT", 3, 0)
    row.divider:SetPoint("RIGHT", row, "RIGHT", -3, 0)
    SetColor(row.divider, 1, 0.82, 0, 0.35)
    row.dividerLabel = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.dividerLabel:SetPoint("CENTER", row, "CENTER", 0, 0)
    row.dividerBg = row:CreateTexture(nil, "ARTWORK", nil, 1)
    row.dividerBg:SetPoint("TOPLEFT", row.dividerLabel, "TOPLEFT", -8, 2)
    row.dividerBg:SetPoint("BOTTOMRIGHT", row.dividerLabel, "BOTTOMRIGHT", 8, -2)
    SetColor(row.dividerBg, 0.05, 0.05, 0.05, 1)
    row.cells = {}
    for i, column in ipairs(COLUMNS) do
        local cell = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        cell:SetJustifyH(column.align or "RIGHT")
        cell:SetWordWrap(false)
        row.cells[i] = cell
    end

    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row:SetScript(
        "OnClick",
        function(sel, button)
            if sel.entry == nil or sel.entry.separator then return end
            if button == "RightButton" then
                if CurrentMode() ~= "NET" then ShowProfilerMenu(sel) end

                return
            end

            ToggleGraphed(sel.entry.name)
            BlizzTrackerProfiler:RefreshWindow()
        end
    )

    row:SetScript("OnEnter", ShowRowTooltip)
    row:SetScript("OnLeave", function() GameTooltip:Hide() end)

    return row
end

local function SyncScroll(total, visible)
    if win.rowBar == nil then
        FauxScrollFrame_Update(win.rowScroll, total, visible, ROW_HEIGHT)

        return FauxScrollFrame_GetOffset(win.rowScroll)
    end

    local maxOffset = math.max(0, total - visible)
    win.rowOffset = math.max(0, math.min(win.rowOffset or 0, maxOffset))
    win.syncing = true
    win.rowBar:SetVisibleExtentPercentage(total > 0 and math.min(1, visible / total) or 1)
    win.rowBar:SetPanExtentPercentage(maxOffset > 0 and 1 / maxOffset or 1)
    win.rowBar:SetScrollPercentage(maxOffset > 0 and win.rowOffset / maxOffset or 0, true)
    win.syncing = false
    win.maxOffset = maxOffset

    return win.rowOffset
end

local function UpdateRows()
    local visible = GetVisibleRows()
    win.lastVisibleRows = visible
    for i = #win.rows + 1, visible do
        win.rows[i] = CreateRow(i)
    end

    local mode = CurrentMode()
    local tableWidth = GetTableWidth()
    local widths = EnsureColumnLayout(mode, tableWidth)
    local offset = SyncScroll(#list, visible)
    local profiler = BlizzTrackerProfiler:HasProfiler()
    for i, row in ipairs(win.rows) do
        local entry = list[offset + i]
        if i <= visible and entry and entry.separator then
            row.entry = entry
            for _, cell in ipairs(row.cells) do
                cell:SetText("")
            end

            SetColor(row.swatch, 1, 1, 1, 0)
            row.dividerLabel:SetText(BlizzTrackerProfiler:Trans(entry.label))
            row.divider:Show()
            row.dividerBg:Show()
            row.dividerLabel:Show()
            row:Show()
            if GameTooltip:GetOwner() == row then ShowRowTooltip(row) end
        elseif i <= visible and entry then
            row.entry = entry
            row.divider:Hide()
            row.dividerBg:Hide()
            row.dividerLabel:Hide()
            if row.layoutMode ~= mode or row.layoutWidth ~= tableWidth then
                PlaceCells(row, row.cells, widths, SWATCH + 6)
                row.layoutMode = mode
                row.layoutWidth = tableWidth
            end

            local color = GraphColor(entry.name)
            if color then
                SetColor(row.swatch, color[1], color[2], color[3], 1)
            else
                SetColor(row.swatch, 1, 1, 1, 0.1)
            end

            local addonProfiler = mode ~= "NET" and BlizzTrackerProfiler:GetAddonProfiler(entry.name) or nil
            row.cells[1]:SetText((addonProfiler and addonProfiler.IsActive()) and (entry.title .. " |cff40ff40[P]|r") or entry.title)
            for c = 2, #COLUMNS do
                if widths[c] then
                    local column = COLUMNS[c]
                    local v = entry[column.key]
                    if column.cpu and not profiler then v = nil end
                    row.cells[c]:SetText(FORMATTERS[column.format](v))
                    row.cells[c]:SetTextColor(ValueColor(column, v))
                end
            end

            row:Show()
            if GameTooltip:GetOwner() == row then ShowRowTooltip(row) end
        else
            row.entry = nil
            row:Hide()
        end
    end
end

local function FormatDuration(seconds)
    seconds = math.max(0, math.floor(seconds + 0.5))
    if seconds < 60 then return format("%ds", seconds) end
    if seconds < 3600 then return format("%dm %02ds", math.floor(seconds / 60), seconds % 60) end

    return format("%dh %02dm", math.floor(seconds / 3600), math.floor(seconds % 3600 / 60))
end

local function UpdateStatus()
    local data = BlizzTrackerProfiler.Data
    local mode = CurrentMode()
    local text = ""
    if mode == "NET" then
        local net = data.net
        local totalKb = (net.txBytesTotal + net.rxBytesTotal) / 1024
        text = BlizzTrackerProfiler:Trans("LID_STATUSNET", nil, FormatMps(net.msgRate), tostring(net.txTotal), tostring(net.rxTotal), FormatMem(totalKb))
        text = text .. "   " .. BlizzTrackerProfiler:Trans("LID_STATUSPREFIXES", nil, #net.order)
    else
        if BlizzTrackerProfiler:HasProfiler() then
            local share = nil
            if data.overall and data.app and data.app > 0 then share = data.overall / data.app * 100 end
            text = BlizzTrackerProfiler:Trans("LID_STATUSCPU", nil, FormatMs(data.overall), share and format("%.1f%%", share) or "-", FormatMs(data.app))
        else
            text = "|cffff8080" .. BlizzTrackerProfiler:Trans("LID_NOPROFILER") .. "|r"
        end

        text = text .. "   " .. BlizzTrackerProfiler:Trans("LID_STATUSMEM", nil, FormatMem(data.memSum), FormatMem(data.lua))
        local counted = 0
        for _, name in ipairs(data.order) do
            if not data.addons[name].tool then counted = counted + 1 end
        end

        text = text .. "   " .. BlizzTrackerProfiler:Trans("LID_STATUSADDONS", nil, counted)
    end

    if data.paused then text = text .. "   |cffff4040" .. BlizzTrackerProfiler:Trans("LID_PAUSED") .. "|r" end
    win.status:SetText(text)
    local n = BlizzTrackerProfiler:GetSampleCount()
    if n > 0 and data.startTime then
        local newest = data.times[BlizzTrackerProfiler:GetIndex(n)]
        local oldest = data.times[BlizzTrackerProfiler:GetIndex(1)]
        win.runtime:SetText(BlizzTrackerProfiler:Trans("LID_RUNTIME", nil, FormatDuration(newest - data.startTime), FormatDuration(newest - oldest)))
    else
        win.runtime:SetText("")
    end
end

local function FormatGraphMs(v)
    return (v > 0 and v < 0.1 and format("%.3f", v) or FormatMs(v)) .. " ms"
end

local function UpdateGraph()
    local data = BlizzTrackerProfiler.Data
    local mode = CurrentMode()
    local isNet = mode == "NET"
    local both = mode == "BOTH"
    local cpuAxis = {
        ["title"] = BlizzTrackerProfiler:Trans("LID_AXISCPU"),
        ["format"] = FormatGraphMs,
        ["minimum"] = 0.01
    }

    local memAxis = {
        ["title"] = BlizzTrackerProfiler:Trans("LID_AXISMEM"),
        ["format"] = FormatMem,
        ["minimum"] = 64
    }

    local netDir = isNet and CurrentNetDir() or "ALL"
    local netAxis = {
        ["title"] = BlizzTrackerProfiler:Trans(NETDIRS[netDir].axis),
        ["format"] = FormatMps,
        ["minimum"] = 1
    }

    local axes = isNet and {netAxis} or (both and {cpuAxis, memAxis} or {mode == "CPU" and cpuAxis or memAxis})
    local series = {}
    local function AddSeries(key, label, color, cpuValues, memValues, off, txValues, rxValues)
        local main = {
            ["key"] = key,
            ["label"] = label,
            ["color"] = color,
            ["values"] = mode == "MEM" and memValues or cpuValues,
            ["txValues"] = txValues,
            ["rxValues"] = rxValues,
            ["off"] = off
        }

        if not off then
            tinsert(series, main)
            if both then
                tinsert(
                    series,
                    {
                        ["key"] = key,
                        ["label"] = label,
                        ["color"] = color,
                        ["values"] = memValues,
                        ["axis"] = 2,
                        ["alpha"] = 0.45,
                        ["thickness"] = 1
                    }
                )
            end
        end

        return main
    end

    local legend
    local graphed = GetGraphed(mode)
    if isNet then
        local totalVals = netDir == "TX" and data.net.totalTxRate or (netDir == "RX" and data.net.totalRxRate or data.net.totalRate)
        legend = {AddSeries(TOTAL_KEY, BlizzTrackerProfiler:Trans("LID_TOTALNET"), TOTAL_COLOR, totalVals, data.net.totalBytesRate, not BlizzTrackerProfiler:Get("SHOWTOTAL"), data.net.totalTxRate, data.net.totalRxRate)}
        for prefix, idx in pairs(graphed) do
            local entry = data.net.prefixes[prefix]
            if entry then
                local vals = netDir == "TX" and entry.hNetTx or (netDir == "RX" and entry.hNetRx or entry.hNet)
                tinsert(legend, AddSeries(prefix, entry.title, PaletteColor(idx), vals, entry.hNetBytes, false, entry.hNetTx, entry.hNetRx))
            end
        end
    else
        legend = {AddSeries(TOTAL_KEY, BlizzTrackerProfiler:Trans("LID_TOTAL"), TOTAL_COLOR, data.totalCpu, data.totalMem, not BlizzTrackerProfiler:Get("SHOWTOTAL"))}
        for name, idx in pairs(graphed) do
            local entry = data.addons[name]
            if entry then tinsert(legend, AddSeries(name, entry.title, PaletteColor(idx), entry.hCpu, entry.hMem, false)) end
        end
    end

    win.graph:SetLegend(legend, next(graphed) == nil and BlizzTrackerProfiler:Trans("LID_GRAPHHINT") or nil)
    local markers = ""
    for _, kind in ipairs({"COMBAT_START", "MAP_OPEN", "ENC_START", "LOADING"}) do
        local info = BlizzTrackerProfiler.EventKinds[kind]
        if BlizzTrackerProfiler:Get("MK_" .. info.group) then markers = markers .. format("|cff%02x%02x%02x%s|r   ", info.color[1] * 255, info.color[2] * 255, info.color[3] * 255, BlizzTrackerProfiler:Trans("LID_MK_" .. info.group)) end
    end

    win.graph.markerLegend:SetText(markers)
    win.graph:Render(series, axes)
end

function BlizzTrackerProfiler:IsWindowShown()
    return win ~= nil and win:IsShown()
end

function BlizzTrackerProfiler:RefreshWindow()
    if not BlizzTrackerProfiler:IsWindowShown() then return end
    EnsureSortColumn()
    BuildList()
    UpdateHeader()
    UpdateRows()
    UpdateStatus()
    UpdateGraph()
    win.pause:SetText(BlizzTrackerProfiler:Trans(BlizzTrackerProfiler.Data.paused and "LID_RESUME" or "LID_PAUSE"))
    win.mode:SetText(BlizzTrackerProfiler:Trans(MODES[CurrentMode()].label))
    local isNet = CurrentMode() == "NET"
    if win.netDir then
        win.netDir:SetShown(isNet)
        if isNet then win.netDir:SetText(BlizzTrackerProfiler:Trans(NETDIRS[CurrentNetDir()].label)) end
        win.total:ClearAllPoints()
        win.total:SetPoint("LEFT", isNet and win.netDir or win.mode, "RIGHT", 4, 0)
    end
    win.total:SetText(BlizzTrackerProfiler:Trans(BlizzTrackerProfiler:Get("SHOWTOTAL") and "LID_HIDETOTAL" or "LID_SHOWTOTAL"))
end

function BlizzTrackerProfiler:OnDataChanged()
    if win and win.resizing then
        win.dataDirtyDuringResize = true

        return
    end

    BlizzTrackerProfiler:RefreshWindow()
end

function BlizzTrackerProfiler:ApplyGraphHeight()
    if win == nil then return end
    win.applyingLayout = true
    win.graph:SetHeight(BlizzTrackerProfiler:Get("GRAPHHEIGHT"))
    win.applyingLayout = false
    if BlizzTrackerProfiler:IsWindowShown() then
        UpdateRows()
        UpdateGraph()
    end
end

local EnsureResizeUpdater

local function BeginResize()
    if win == nil then return end
    win.resizing = true
    win.resizeDirty = false
    win.tableResizeDirty = false
    win.dataDirtyDuringResize = false
    win.resizeElapsed = 0
    EnsureResizeUpdater()
end

local function UpdateTableForResize()
    if win == nil or not BlizzTrackerProfiler:IsWindowShown() then return end
    local visible = GetVisibleRows()
    if visible ~= win.lastVisibleRows then
        UpdateRows()

        return
    end

    local mode = CurrentMode()
    local tableWidth = GetTableWidth()
    if win.headerLayoutMode ~= mode or win.headerLayoutWidth ~= tableWidth then
        local widths = EnsureColumnLayout(mode, tableWidth)
        for i = 1, visible do
            local row = win.rows[i]
            if row and row.entry and not row.entry.separator then
                PlaceCells(row, row.cells, widths, SWATCH + 6)
                row.layoutMode = mode
                row.layoutWidth = tableWidth
            end
        end
    end
end

local function FinishResize(refresh)
    if win == nil or not win.resizing then return end
    local needsFull = win.dataDirtyDuringResize
    local needsLayout = win.resizeDirty
    win.resizing = false
    win.resizeDirty = false
    win.tableResizeDirty = false
    win.dataDirtyDuringResize = false
    win.resizeElapsed = 0
    if win.table then win.table:SetScript("OnUpdate", nil) end
    if not refresh or not BlizzTrackerProfiler:IsWindowShown() then return end
    if needsFull then
        BlizzTrackerProfiler:RefreshWindow()
    elseif needsLayout then
        UpdateRows()
        UpdateGraph()
    end
end

local function OnTableResizeUpdate(_, elapsed)
    if win == nil or not win.resizing then
        if win and win.table then win.table:SetScript("OnUpdate", nil) end

        return
    end

    local isDown = _G["IsMouseButtonDown"]
    if isDown and not isDown() then
        FinishResize(true)

        return
    end

    win.resizeElapsed = (win.resizeElapsed or 0) + (elapsed or 0)
    if win.resizeElapsed < RESIZE_THROTTLE then return end
    win.resizeElapsed = 0
    if not win.tableResizeDirty then return end
    win.tableResizeDirty = false
    UpdateTableForResize()
end

EnsureResizeUpdater = function()
    if win and win.table and win.table:GetScript("OnUpdate") == nil then win.table:SetScript("OnUpdate", OnTableResizeUpdate) end
end

local function AddToolbarButton(key, width, anchor, func)
    local button = BlizzTrackerProfiler:CreateButton(nil, win.body)
    button:SetSize(width, TOOLBAR_HEIGHT - 4)
    if anchor then
        button:SetPoint("LEFT", anchor, "RIGHT", 4, 0)
    else
        button:SetPoint("TOPLEFT", win.body, "TOPLEFT", 0, -2)
    end

    button:SetText(BlizzTrackerProfiler:Trans(key))
    button:SetScript("OnClick", func)

    return button
end

local function HasModernScrollBar()
    return ScrollBarMixin ~= nil and BlizzTrackerProfiler:CheckTemplates("MinimalScrollBar")
end

local function ScrollToTop()
    if win.rowBar then
        win.rowOffset = 0
    else
        FauxScrollFrame_OnVerticalScroll(win.rowScroll, 0, ROW_HEIGHT)
    end
end

local function ScrollBy(rows)
    win.rowOffset = math.max(0, math.min((win.rowOffset or 0) + rows, win.maxOffset or 0))
    UpdateRows()
end

local function CreateRowScroll()
    if HasModernScrollBar() then
        win.rowOffset = 0
        win.rowBar = CreateFrame("EventFrame", "BlizzTrackerProfilerScrollBar", win.table, "MinimalScrollBar")
        win.rowBar:SetPoint("TOPRIGHT", win.table, "TOPRIGHT", -4, -HEADER_HEIGHT - 2)
        win.rowBar:SetPoint("BOTTOMRIGHT", win.table, "BOTTOMRIGHT", -4, 2)
        win.rowBar:RegisterCallback(
            ScrollBarMixin.Event.OnScroll,
            function(_, percentage)
                if win.syncing then return end
                local offset = math.floor(percentage * (win.maxOffset or 0) + 0.5)
                if offset == win.rowOffset then return end
                win.rowOffset = offset
                UpdateRows()
            end,
            win
        )

        win.table:EnableMouseWheel(true)
        win.table:SetScript("OnMouseWheel", function(_, delta) ScrollBy(-delta * WHEEL_ROWS) end)

        return
    end

    win.rowScroll = CreateFrame("ScrollFrame", "BlizzTrackerProfilerScroll", win.table, "FauxScrollFrameTemplate")
    win.rowScroll:SetPoint("TOPLEFT", win.table, "TOPLEFT", 0, -HEADER_HEIGHT)
    win.rowScroll:SetPoint("BOTTOMRIGHT", win.table, "BOTTOMRIGHT", -22, 0)
    win.rowScroll:SetScript("OnVerticalScroll", function(sel, offset) FauxScrollFrame_OnVerticalScroll(sel, offset, ROW_HEIGHT, UpdateRows) end)
end

local function CreateSearch()
    local search = nil
    if BlizzTrackerProfiler:CheckTemplates("SearchBoxTemplate") then
        search = CreateFrame("EditBox", "BlizzTrackerProfilerSearch", win.body, "SearchBoxTemplate")
    else
        search = CreateFrame("EditBox", "BlizzTrackerProfilerSearch", win.body, "InputBoxTemplate")
    end

    search:SetSize(154, 20)
    search:SetPoint("TOPRIGHT", win.body, "TOPRIGHT", -4, -3)
    search:SetAutoFocus(false)
    if search.Instructions then search.Instructions:SetText(BlizzTrackerProfiler:Trans("LID_SEARCH")) end
    search:HookScript(
        "OnTextChanged",
        function()
            ScrollToTop()
            BlizzTrackerProfiler:RefreshWindow()
        end
    )

    search:HookScript("OnEscapePressed", function(sel) sel:ClearFocus() end)
    search:HookScript("OnEnterPressed", function(sel) sel:ClearFocus() end)

    return search
end

local function CreateHeaders()
    win.headerBar = CreateFrame("Frame", nil, win.table)
    win.headerBar:SetPoint("TOPLEFT", win.table, "TOPLEFT", 0, 0)
    win.headerBar:SetPoint("TOPRIGHT", win.table, "TOPRIGHT", -win.scrollGutter, 0)
    win.headerBar:SetHeight(HEADER_HEIGHT)
    local bg = win.headerBar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(win.headerBar)
    SetColor(bg, 1, 0.82, 0, 0.08)
    win.headers = {}
    win.headerLabels = {}
    for i, column in ipairs(COLUMNS) do
        local button = CreateFrame("Button", nil, win.headerBar)
        button:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        button.Label = win.headerBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        button.Label:SetJustifyH(column.align or "RIGHT")
        button.Label:SetWordWrap(false)
        win.headerLabels[i] = button.Label
        button:SetScript(
            "OnClick",
            function()
                if BlizzTrackerProfiler:Get("SORTKEY") == column.key then
                    BlizzTrackerProfiler:Set("SORTASC", not BlizzTrackerProfiler:Get("SORTASC"))
                else
                    BlizzTrackerProfiler:Set("SORTKEY", column.key)
                    BlizzTrackerProfiler:Set("SORTASC", column.key == "name")
                end

                BlizzTrackerProfiler:RefreshWindow()
            end
        )

        button:SetScript(
            "OnEnter",
            function(sel)
                if column.tooltip == nil then return end
                GameTooltip:SetOwner(sel, "ANCHOR_TOP")
                GameTooltip:SetText(BlizzTrackerProfiler:Trans(column.tooltip), 1, 1, 1, 1, true)
                GameTooltip:Show()
            end
        )

        button:SetScript("OnLeave", function() GameTooltip:Hide() end)
        win.headers[i] = button
    end
end

function BlizzTrackerProfiler:InitWindow()
    if win then return end
    win = BlizzTrackerProfiler:CreateUIWindow({
        ["name"] = "BlizzTrackerProfilerWindow",
        ["pTab"] = {"CENTER"},
        ["width"] = BlizzTrackerProfiler:GV(BTPTAB, "WINDOWWIDTH", DEFAULT_WIDTH),
        ["height"] = BlizzTrackerProfiler:GV(BTPTAB, "WINDOWHEIGHT", DEFAULT_HEIGHT),
        ["minWidth"] = 840,
        ["minHeight"] = 420,
        ["onResize"] = function(width, height)
            BlizzTrackerProfiler:SV(BTPTAB, "WINDOWWIDTH", width)
            BlizzTrackerProfiler:SV(BTPTAB, "WINDOWHEIGHT", height)
            FinishResize(true)
        end,
        ["title"] = format("|T%s:16:16:0:0|t BlizzTrackerProfiler v%s", BlizzTrackerProfiler:GetAddonIcon(), BlizzTrackerProfiler:GetVersion())
    })

    if win.scrollFrame then win.scrollFrame:Hide() end
    if win.scrollBar then win.scrollBar:Hide() end
    if win.scroll then win.scroll:Hide() end
    win.layoutSuspended = true
    if win.grip then
        win.grip:HookScript("OnMouseDown", BeginResize)
        win.grip:HookScript("OnMouseUp", function() FinishResize(true) end)
    end
    win.body = CreateFrame("Frame", nil, win)
    win.body:SetPoint("TOPLEFT", win, "TOPLEFT", (win.leftInset or 4) + 6, -30)
    win.body:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -8, 28)
    win.pause = AddToolbarButton("LID_PAUSE", 74, nil, function() BlizzTrackerProfiler:SetPaused(not BlizzTrackerProfiler.Data.paused) end)
    win.clear = AddToolbarButton("LID_CLEAR", 70, win.pause, function() BlizzTrackerProfiler:ClearHistory() end)
    win.mode = AddToolbarButton(
        "LID_MODECPU",
        104,
        win.clear,
        function()
            BlizzTrackerProfiler:Set("MODE", MODES[CurrentMode()].next)
            BlizzTrackerProfiler:RefreshWindow()
        end
    )

    win.netDir = AddToolbarButton(
        "LID_NETDIR_ALL",
        100,
        win.mode,
        function()
            BlizzTrackerProfiler:Set("NETDIR", NETDIRS[CurrentNetDir()].next)
            BlizzTrackerProfiler:RefreshWindow()
        end
    )
    win.netDir:Hide()

    win.total = AddToolbarButton(
        "LID_HIDETOTAL",
        102,
        win.mode,
        function()
            BlizzTrackerProfiler:Set("SHOWTOTAL", not BlizzTrackerProfiler:Get("SHOWTOTAL"))
            BlizzTrackerProfiler:RefreshWindow()
        end
    )

    win.reset = AddToolbarButton(
        "LID_CLEARGRAPH",
        102,
        win.total,
        function()
            BTPTAB[CurrentMode() == "NET" and "GRAPHED_NET" or "GRAPHED"] = {}
            BlizzTrackerProfiler:RefreshWindow()
        end
    )

    win.settings = AddToolbarButton("LID_SETTINGS", 84, win.reset, function() BlizzTrackerProfiler:ToggleSettings() end)
    win.search = CreateSearch()
    win.runtime = win.body:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.runtime:SetPoint("LEFT", win.settings, "RIGHT", 8, 0)
    win.runtime:SetPoint("RIGHT", win.search, "LEFT", -12, 0)
    win.runtime:SetJustifyH("RIGHT")
    win.runtime:SetWordWrap(false)
    win.graph = BlizzTrackerProfiler:CreateGraph(win.body)
    win.graph:SetPoint("TOPLEFT", win.body, "TOPLEFT", 0, -(TOOLBAR_HEIGHT + GAP))
    win.graph:SetPoint("TOPRIGHT", win.body, "TOPRIGHT", 0, -(TOOLBAR_HEIGHT + GAP))
    win.graph:SetHeight(BlizzTrackerProfiler:Get("GRAPHHEIGHT"))
    win.graph.onResize = function()
        if win.applyingLayout or not BlizzTrackerProfiler:IsWindowShown() then return end
        if win.resizing then
            win.resizeDirty = true

            return
        end

        UpdateGraph()
    end
    win.graph.legendTooltip = BlizzTrackerProfiler:Trans("LID_LEGENDCLICK")
    win.graph.onLegendClick = function(key)
        if key == TOTAL_KEY then
            BlizzTrackerProfiler:Set("SHOWTOTAL", not BlizzTrackerProfiler:Get("SHOWTOTAL"))
        else
            ToggleGraphed(key)
        end

        BlizzTrackerProfiler:RefreshWindow()
    end
    win.table = CreateFrame("Frame", nil, win.body)
    win.table:SetPoint("TOPLEFT", win.graph, "BOTTOMLEFT", 0, -GAP)
    win.table:SetPoint("BOTTOMRIGHT", win.body, "BOTTOMRIGHT", 0, 0)
    local tableBg = win.table:CreateTexture(nil, "BACKGROUND")
    tableBg:SetAllPoints(win.table)
    SetColor(tableBg, 0, 0, 0, 0.3)
    win.rows = {}
    win.scrollGutter = HasModernScrollBar() and 14 or 22
    CreateHeaders()
    CreateRowScroll()
    win.table:SetScript(
        "OnSizeChanged",
        function()
            if win.applyingLayout or not BlizzTrackerProfiler:IsWindowShown() then return end
            if win.resizing then
                win.resizeDirty = true
                win.tableResizeDirty = true
                EnsureResizeUpdater()

                return
            end

            UpdateRows()
        end
    )
    win.status = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.status:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", (win.leftInset or 4) + 8, 10)
    win.status:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -34, 10)
    win.status:SetJustifyH("LEFT")
    win:HookScript("OnShow", function() BlizzTrackerProfiler:RefreshWindow() end)
    win:HookScript("OnHide", function() FinishResize(false) end)
end

function BlizzTrackerProfiler:ToggleWindow()
    BlizzTrackerProfiler:InitWindow()
    win:Toggle()
end
