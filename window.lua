local _, BlizzTrackerProfiler = ...
local ROW_HEIGHT = 18
local HEADER_HEIGHT = 22
local TOP_BAR_HEIGHT = 28
local GRAPH_HEADER_HEIGHT = 26
local TABLE_TOP_HEIGHT = 26
local STATUS_BAR_HEIGHT = 24
local GAP = 6
local SWATCH = 10
local DEFAULT_WIDTH = 920
local DEFAULT_HEIGHT = 620
local WHEEL_ROWS = 3
local RESIZE_THROTTLE = 0.05
local TOTAL_COLOR = {1, 0.82, 0}
local TOTAL_KEY = "__TOTAL__"
local WINDOW_CHROME_KEYS = {"NineSlice", "Bg", "TopTileStreaks", "TitleBg", "PortraitContainer", "portrait", "PortraitFrame", "TopLeftCorner", "TopRightCorner", "TopBorder", "LeftBorder", "RightBorder", "BottomBorder", "BotLeftCorner", "BotRightCorner", "BottomLeftCorner", "BottomRightCorner", "BtnCornerLeft", "BtnCornerRight", "ButtonBottomBorder", "fallbackBackground", "Inset", "InsetBg"}
local BUTTON_CHROME_KEYS = {"Left", "Middle", "Right", "Center", "Background"}
local BUTTON_TEX_GETTERS = {"GetNormalTexture", "GetPushedTexture", "GetHighlightTexture", "GetDisabledTexture"}
local SEARCH_CHROME_KEYS = {"Left", "Middle", "Right", "LeftTexture", "MiddleTexture", "RightTexture"}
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

local MODE_ORDER = {"CPU", "MEM", "BOTH", "NET"}
local MODES = {
    ["CPU"] = {
        ["label"] = "LID_TAB_CPU",
        ["tooltip"] = "LID_TAB_CPU_TT",
        ["minWidth"] = 52,
        ["sort"] = "cpu"
    },
    ["MEM"] = {
        ["label"] = "LID_TAB_MEM",
        ["tooltip"] = "LID_TAB_MEM_TT",
        ["minWidth"] = 52,
        ["sort"] = "mem"
    },
    ["BOTH"] = {
        ["label"] = "LID_TAB_BOTH",
        ["tooltip"] = "LID_TAB_BOTH_TT",
        ["minWidth"] = 80,
        ["sort"] = "cpu"
    },
    ["NET"] = {
        ["label"] = "LID_TAB_NET",
        ["tooltip"] = "LID_TAB_NET_TT",
        ["minWidth"] = 52,
        ["sort"] = "msgRate"
    }
}

local NETDIR_ORDER = {"ALL", "TX", "RX", "BOTH"}
local NETDIRS = {
    ["ALL"] = {
        ["label"] = "LID_NETDIR_ALL_SHORT",
        ["tooltip"] = "LID_NETDIR_ALL_TT",
        ["minWidth"] = 66,
        ["axis"] = "LID_AXISNET"
    },
    ["TX"] = {
        ["label"] = "LID_COL_TXTOTAL",
        ["tooltip"] = "LID_NETDIR_TX_TT",
        ["minWidth"] = 54,
        ["axis"] = "LID_COL_TXRATE"
    },
    ["RX"] = {
        ["label"] = "LID_COL_RXTOTAL",
        ["tooltip"] = "LID_NETDIR_RX_TT",
        ["minWidth"] = 54,
        ["axis"] = "LID_COL_RXRATE"
    },
    ["BOTH"] = {
        ["label"] = "LID_NETDIR_BOTH_SHORT",
        ["tooltip"] = "LID_NETDIR_BOTH_TT",
        ["minWidth"] = 84,
        ["axis"] = "LID_AXISNET"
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
    if texture == nil then return end
    if texture.SetColorTexture then
        texture:SetColorTexture(r, g, b, a or 1)
    else
        texture:SetTexture(r, g, b, a or 1)
    end
end

local function SetColorTable(texture, color, alphaOverride)
    if texture == nil or color == nil then return end
    SetColor(texture, color[1], color[2], color[3], alphaOverride or color[4] or 1)
end

local function CreateBorderEdges(frame, layer, sublevel)
    local edges = {}
    local top = frame:CreateTexture(nil, layer or "BORDER", nil, sublevel or 1)
    top:SetHeight(1)
    top:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    top:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
    edges.top = top
    local bottom = frame:CreateTexture(nil, layer or "BORDER", nil, sublevel or 1)
    bottom:SetHeight(1)
    bottom:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
    bottom:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    edges.bottom = bottom
    local left = frame:CreateTexture(nil, layer or "BORDER", nil, sublevel or 1)
    left:SetWidth(1)
    left:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    left:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
    edges.left = left
    local right = frame:CreateTexture(nil, layer or "BORDER", nil, sublevel or 1)
    right:SetWidth(1)
    right:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
    right:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    edges.right = right
    return edges
end

local function PaintBorderEdges(edges, color, shown)
    if edges == nil then return end
    for _, edge in pairs(edges) do
        if shown == false then
            edge:Hide()
        else
            if color then SetColorTable(edge, color) end
            edge:Show()
        end
    end
end

local function SetChromeVisible(frame, keys, visible)
    if frame == nil then return end
    frame.btpChromeHidden = frame.btpChromeHidden or {}
    for _, key in ipairs(keys) do
        local region = frame[key]
        if region == nil and frame.GetName and frame:GetName() then region = _G[frame:GetName() .. key] end
        if region ~= nil then
            if visible then
                if frame.btpChromeHidden[key] then
                    if region.SetAlpha then region:SetAlpha(1) end
                    if region.Show then region:Show() end
                    frame.btpChromeHidden[key] = nil
                end
            else
                if region.IsShown == nil or region:IsShown() then
                    frame.btpChromeHidden[key] = true
                    if region.SetAlpha then region:SetAlpha(0) end
                    if region.Hide then region:Hide() end
                end
            end
        end
    end
end

local function SetButtonChromeVisible(button, visible)
    SetChromeVisible(button, BUTTON_CHROME_KEYS, visible)
    button.btpTexAlpha = button.btpTexAlpha or {}
    for _, getter in ipairs(BUTTON_TEX_GETTERS) do
        local fn = button[getter]
        if type(fn) == "function" then
            local tex = fn(button)
            if tex and tex.SetAlpha then
                if visible then
                    if button.btpTexAlpha[getter] then
                        tex:SetAlpha(1)
                        button.btpTexAlpha[getter] = nil
                    end
                else
                    button.btpTexAlpha[getter] = true
                    tex:SetAlpha(0)
                end
            end
        end
    end
end

local function PaintStyledButton(button)
    if button == nil then return end
    local palette = BlizzTrackerProfiler:GetDesignPalette()
    local active = button.btpActive == true
    local danger = button.btpDanger == true
    local hovered = button.btpHovered == true
    local disabled = button.btpDisabled == true
    local fs = button.GetFontString and button:GetFontString() or nil
    if palette then
        SetButtonChromeVisible(button, false)
        local bg = palette.control
        local border = palette.border
        local text = palette.text
        if disabled then
            bg = palette.panel
            border = palette.divider
            text = palette.muted
        elseif danger then
            bg = hovered and palette.danger or palette.dangerBg
            border = palette.danger
            text = {1, 1, 1, 1}
        elseif active then
            bg = hovered and palette.hover or palette.selected
            border = palette.accent
            text = {1, 1, 1, 1}
        elseif hovered then
            bg = palette.hover
            border = palette.accent
            text = {1, 1, 1, 1}
        elseif button.btpSubtle then
            bg = palette.panel
            border = palette.divider
            text = palette.muted
        end

        SetColorTable(button.flatBg, bg)
        button.flatBg:Show()
        PaintBorderEdges(button.flatBorder, border, true)
        if button.flatAccent then
            if active and not disabled then
                SetColorTable(button.flatAccent, danger and palette.danger or palette.accent)
                button.flatAccent:Show()
            else
                button.flatAccent:Hide()
            end
        end

        if fs then fs:SetTextColor(text[1], text[2], text[3], disabled and 0.55 or (text[4] or 1)) end
        button:SetAlpha(disabled and 0.65 or 1)
    else
        SetButtonChromeVisible(button, true)
        if button.flatBg then button.flatBg:Hide() end
        PaintBorderEdges(button.flatBorder, nil, false)
        if button.flatAccent then
            if active and not disabled then
                SetColor(button.flatAccent, danger and 1 or 1, danger and 0.28 or 0.82, danger and 0.28 or 0, 1)
                button.flatAccent:Show()
            else
                button.flatAccent:Hide()
            end
        end

        if fs then
            if disabled then
                fs:SetTextColor(0.55, 0.55, 0.55, 1)
            elseif danger then
                fs:SetTextColor(1, 0.45, 0.45, 1)
            elseif active then
                fs:SetTextColor(1, 1, 1, 1)
            else
                fs:SetTextColor(1, 0.82, 0, 1)
            end
        end

        button:SetAlpha(disabled and 0.55 or 1)
    end
end

local function FitButtonWidth(button, minWidth, padding)
    if button == nil then return end
    local fs = button.GetFontString and button:GetFontString() or nil
    local textW = fs and fs.GetStringWidth and fs:GetStringWidth() or 0
    button:SetWidth(math.max(minWidth or 50, math.ceil(textW + (padding or 20))))
end

local function CreateStyledButton(parent, height, minWidth, labelKey, tooltipKey, func, opts)
    opts = opts or {}
    local button = BlizzTrackerProfiler:CreateButton(nil, parent)
    button:SetHeight(height)
    button.btpSubtle = opts.subtle == true
    button.btpMinWidth = minWidth or 56
    button.btpPadding = opts.padding or 18
    button.btpTooltipKey = tooltipKey
    button.flatBg = button:CreateTexture(nil, "BACKGROUND", nil, 0)
    button.flatBg:SetAllPoints(button)
    button.flatBg:Hide()
    button.flatBorder = CreateBorderEdges(button, "BORDER", 1)
    PaintBorderEdges(button.flatBorder, nil, false)
    if opts.accentBar then
        button.flatAccent = button:CreateTexture(nil, "OVERLAY", nil, 2)
        button.flatAccent:SetHeight(2)
        button.flatAccent:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 1, 1)
        button.flatAccent:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, 1)
        button.flatAccent:Hide()
    end

    if labelKey then button:SetText(BlizzTrackerProfiler:Trans(labelKey)) end
    FitButtonWidth(button, button.btpMinWidth, button.btpPadding)
    button:SetScript("OnClick", function(sel)
        if sel.btpDisabled then return end
        if func then func(sel) end
    end)

    button:SetScript("OnEnter", function(sel)
        sel.btpHovered = true
        PaintStyledButton(sel)
        if sel.btpTooltipKey and GameTooltip then
            GameTooltip:SetOwner(sel, "ANCHOR_TOP")
            local text = sel.GetText and sel:GetText() or ""
            if text ~= "" then GameTooltip:AddLine(text, 1, 0.82, 0) end
            GameTooltip:AddLine(BlizzTrackerProfiler:Trans(sel.btpTooltipKey), 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)

    button:SetScript("OnLeave", function(sel)
        sel.btpHovered = false
        PaintStyledButton(sel)
        if GameTooltip then GameTooltip:Hide() end
    end)

    if win and win.styledButtons then tinsert(win.styledButtons, button) end
    PaintStyledButton(button)

    return button
end

local function SetButtonState(button, active, danger, disabled)
    if button == nil then return end
    button.btpActive = active == true
    button.btpDanger = danger == true
    button.btpDisabled = disabled == true
    if button.SetEnabled then button:SetEnabled(not button.btpDisabled) end
    PaintStyledButton(button)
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
    local palette = BlizzTrackerProfiler:GetDesignPalette()
    for i, column in ipairs(COLUMNS) do
        local button = win.headers[i]
        local labelKey = (column.key == "name" and mode == "NET") and "LID_COL_PREFIX" or column.label
        local text = BlizzTrackerProfiler:Trans(labelKey)
        local isSorted = column.key == key
        if isSorted then
            if asc then
                text = text .. " +"
            else
                text = text .. " -"
            end
        end

        button.Label:SetText(text)
        if palette then
            local col = isSorted and palette.accent or palette.text
            button.Label:SetTextColor(col[1], col[2], col[3], 1)
        else
            if isSorted then
                button.Label:SetTextColor(1, 0.82, 0, 1)
            else
                button.Label:SetTextColor(1, 0.82, 0, 0.88)
            end
        end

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

local function StyleRow(row, index)
    if row == nil then return end
    local palette = BlizzTrackerProfiler:GetDesignPalette()
    if palette then
        SetColorTable(row.stripe, palette.stripe, index % 2 == 0 and palette.stripe[4] or 0)
        SetColorTable(row.hoverTex, palette.rowHover)
        SetColorTable(row.divider, palette.accent, 0.4)
        SetColorTable(row.dividerBg, palette.panel)
        row.dividerLabel:SetTextColor(palette.accent[1], palette.accent[2], palette.accent[3], 1)
    else
        SetColor(row.stripe, 1, 1, 1, index % 2 == 0 and 0.04 or 0)
        SetColor(row.hoverTex, 1, 1, 1, 0.08)
        SetColor(row.divider, 1, 0.82, 0, 0.35)
        SetColor(row.dividerBg, 0.05, 0.05, 0.05, 1)
        row.dividerLabel:SetTextColor(1, 0.82, 0, 1)
    end
end

local function CreateRow(index)
    local row = CreateFrame("Button", nil, win.table)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint("TOPLEFT", win.table, "TOPLEFT", 0, -HEADER_HEIGHT - (index - 1) * ROW_HEIGHT)
    row:SetPoint("RIGHT", win.table, "RIGHT", -win.scrollGutter, 0)
    row.stripe = row:CreateTexture(nil, "BACKGROUND")
    row.stripe:SetAllPoints(row)
    row.hoverTex = row:CreateTexture(nil, "HIGHLIGHT")
    row.hoverTex:SetAllPoints(row)
    row.swatch = row:CreateTexture(nil, "ARTWORK")
    row.swatch:SetSize(SWATCH, SWATCH)
    row.swatch:SetPoint("LEFT", row, "LEFT", 4, 0)
    row.divider = row:CreateTexture(nil, "ARTWORK")
    row.divider:SetHeight(1)
    row.divider:SetPoint("LEFT", row, "LEFT", 4, 0)
    row.divider:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.dividerLabel = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.dividerLabel:SetPoint("CENTER", row, "CENTER", 0, 0)
    row.dividerBg = row:CreateTexture(nil, "ARTWORK", nil, 1)
    row.dividerBg:SetPoint("TOPLEFT", row.dividerLabel, "TOPLEFT", -8, 2)
    row.dividerBg:SetPoint("BOTTOMRIGHT", row.dividerLabel, "BOTTOMRIGHT", 8, -2)
    StyleRow(row, index)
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
            row.cells[1]:SetText((addonProfiler and addonProfiler.IsActive()) and (entry.title .. " |cff2dd4bf[P]|r") or entry.title)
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
    local splitNet = isNet and netDir == "BOTH"
    local function AddSeries(key, label, color, cpuValues, memValues, off, txValues, rxValues, sortValues)
        local main = {
            ["key"] = key,
            ["label"] = label,
            ["color"] = color,
            ["values"] = mode == "MEM" and memValues or cpuValues,
            ["txValues"] = txValues,
            ["rxValues"] = rxValues,
            ["sortValues"] = sortValues,
            ["splitNet"] = splitNet,
            ["thickness"] = splitNet and 1.8 or 1.5,
            ["off"] = off
        }

        if not off then
            tinsert(series, main)
            if splitNet and rxValues then
                tinsert(
                    series,
                    {
                        ["key"] = key,
                        ["label"] = label,
                        ["color"] = color,
                        ["values"] = rxValues,
                        ["dashed"] = true,
                        ["alpha"] = 0.85,
                        ["thickness"] = 1.3,
                        ["skipTooltip"] = true
                    }
                )
            elseif both then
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
        local totalVals = (netDir == "TX" or splitNet) and data.net.totalTxRate or (netDir == "RX" and data.net.totalRxRate or data.net.totalRate)
        legend = {AddSeries(TOTAL_KEY, BlizzTrackerProfiler:Trans("LID_TOTALNET"), TOTAL_COLOR, totalVals, data.net.totalBytesRate, not BlizzTrackerProfiler:Get("SHOWTOTAL"), data.net.totalTxRate, data.net.totalRxRate, data.net.totalRate)}
        for prefix, idx in pairs(graphed) do
            local entry = data.net.prefixes[prefix]
            if entry then
                local vals = (netDir == "TX" or splitNet) and entry.hNetTx or (netDir == "RX" and entry.hNetRx or entry.hNet)
                tinsert(legend, AddSeries(prefix, entry.title, PaletteColor(idx), vals, entry.hNetBytes, false, entry.hNetTx, entry.hNetRx, entry.hNet))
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

    if win.markerLegend then win.markerLegend:SetText(markers) end
    win.graph:Render(series, axes)
end

local function CountGraphed(mode)
    local graphed = GetGraphed(mode)
    local n = 0
    for _ in pairs(graphed) do
        n = n + 1
    end

    return n
end

local function UpdateTableTopBar()
    if win == nil or win.tableTitle == nil then return end
    local mode = CurrentMode()
    local count = 0
    for _, entry in ipairs(list) do
        if not entry.separator then count = count + 1 end
    end

    local key = mode == "NET" and "LID_TABLE_PREFIXES" or "LID_TABLE_ADDONS"
    win.tableTitle:SetText(BlizzTrackerProfiler:Trans(key, nil, count))
end

local function UpdateControls()
    if win == nil then return end
    local mode = CurrentMode()
    local isNet = mode == "NET"
    local netDir = CurrentNetDir()
    local paused = BlizzTrackerProfiler.Data.paused == true
    local showTotal = BlizzTrackerProfiler:Get("SHOWTOTAL") == true
    local graphedCount = CountGraphed(mode)
    for _, modeKey in ipairs(MODE_ORDER) do
        local tab = win.modeTabs and win.modeTabs[modeKey]
        if tab then SetButtonState(tab, modeKey == mode, false, false) end
    end

    if win.pause then
        win.pause:SetText(BlizzTrackerProfiler:Trans(paused and "LID_RESUME" or "LID_PAUSE"))
        FitButtonWidth(win.pause, 74, 18)
        SetButtonState(win.pause, paused, paused, false)
    end

    if win.netDirBar then win.netDirBar:SetShown(isNet) end
    if win.markerLegend then win.markerLegend:SetShown(not isNet) end
    if win.netDirTabs then
        for _, dirKey in ipairs(NETDIR_ORDER) do
            local btn = win.netDirTabs[dirKey]
            if btn then SetButtonState(btn, dirKey == netDir, false, false) end
        end
    end

    if win.netSplitHint then win.netSplitHint:SetShown(isNet and netDir == "BOTH") end
    if win.total then SetButtonState(win.total, showTotal, false, false) end
    if win.clearLines then SetButtonState(win.clearLines, false, false, graphedCount == 0) end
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
    UpdateTableTopBar()
    UpdateStatus()
    UpdateGraph()
    UpdateControls()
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
    local h = BlizzTrackerProfiler:Get("GRAPHHEIGHT")
    win.graph:SetHeight(h)
    if win.graphCard then win.graphCard:SetHeight(GRAPH_HEADER_HEIGHT + 2 + h) end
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

local function CreateSearch(parent)
    local search = nil
    if BlizzTrackerProfiler:CheckTemplates("SearchBoxTemplate") then
        search = CreateFrame("EditBox", "BlizzTrackerProfilerSearch", parent, "SearchBoxTemplate")
    else
        search = CreateFrame("EditBox", "BlizzTrackerProfilerSearch", parent, "InputBoxTemplate")
    end

    search:SetSize(184, 20)
    search:SetPoint("RIGHT", parent, "RIGHT", -6, 0)
    search:SetAutoFocus(false)
    search.flatBg = search:CreateTexture(nil, "BACKGROUND", nil, 0)
    search.flatBg:SetPoint("TOPLEFT", search, "TOPLEFT", -4, 1)
    search.flatBg:SetPoint("BOTTOMRIGHT", search, "BOTTOMRIGHT", 2, -1)
    search.flatBg:Hide()
    search.flatBorderFrame = CreateFrame("Frame", nil, search)
    search.flatBorderFrame:SetPoint("TOPLEFT", search, "TOPLEFT", -4, 1)
    search.flatBorderFrame:SetPoint("BOTTOMRIGHT", search, "BOTTOMRIGHT", 2, -1)
    search.flatBorder = CreateBorderEdges(search.flatBorderFrame, "BORDER", 1)
    PaintBorderEdges(search.flatBorder, nil, false)
    if search.Instructions then search.Instructions:SetText(BlizzTrackerProfiler:Trans("LID_SEARCH")) end
    search:HookScript(
        "OnTextChanged",
        function()
            ScrollToTop()
            BlizzTrackerProfiler:RefreshWindow()
        end
    )

    search:HookScript("OnEditFocusGained", function(sel)
        local palette = BlizzTrackerProfiler:GetDesignPalette()
        if palette then PaintBorderEdges(sel.flatBorder, palette.accent, true) end
    end)

    search:HookScript("OnEditFocusLost", function(sel)
        local palette = BlizzTrackerProfiler:GetDesignPalette()
        if palette then PaintBorderEdges(sel.flatBorder, palette.border, true) end
    end)

    search:HookScript("OnEscapePressed", function(sel) sel:ClearFocus() end)
    search:HookScript("OnEnterPressed", function(sel) sel:ClearFocus() end)

    return search
end

local function CreateHeaders()
    win.headerBar = CreateFrame("Frame", nil, win.table)
    win.headerBar:SetPoint("TOPLEFT", win.table, "TOPLEFT", 0, 0)
    win.headerBar:SetPoint("TOPRIGHT", win.table, "TOPRIGHT", -win.scrollGutter, 0)
    win.headerBar:SetHeight(HEADER_HEIGHT)
    win.headerBg = win.headerBar:CreateTexture(nil, "BACKGROUND")
    win.headerBg:SetAllPoints(win.headerBar)
    SetColor(win.headerBg, 1, 0.82, 0, 0.08)
    win.headerLine = win.headerBar:CreateTexture(nil, "BORDER")
    win.headerLine:SetHeight(1)
    win.headerLine:SetPoint("BOTTOMLEFT", win.headerBar, "BOTTOMLEFT", 0, 0)
    win.headerLine:SetPoint("BOTTOMRIGHT", win.headerBar, "BOTTOMRIGHT", 0, 0)
    SetColor(win.headerLine, 1, 1, 1, 0.08)
    win.headers = {}
    win.headerLabels = {}
    for i, column in ipairs(COLUMNS) do
        local button = CreateFrame("Button", nil, win.headerBar)
        button.hoverTex = button:CreateTexture(nil, "HIGHLIGHT")
        button.hoverTex:SetAllPoints(button)
        SetColor(button.hoverTex, 1, 1, 1, 0.08)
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

local function CreateModernChrome()
    local chrome = CreateFrame("Frame", nil, win)
    chrome:SetAllPoints(win)
    chrome:SetFrameLevel(math.max(0, win:GetFrameLevel() - 1))
    chrome.bg = chrome:CreateTexture(nil, "BACKGROUND", nil, 0)
    chrome.bg:SetAllPoints(chrome)
    chrome.headerBg = chrome:CreateTexture(nil, "BACKGROUND", nil, 1)
    chrome.headerBg:SetPoint("TOPLEFT", chrome, "TOPLEFT", 1, -1)
    chrome.headerBg:SetPoint("TOPRIGHT", chrome, "TOPRIGHT", -1, -1)
    chrome.headerBg:SetHeight(27)
    chrome.headerLine = chrome:CreateTexture(nil, "BORDER", nil, 1)
    chrome.headerLine:SetHeight(1)
    chrome.headerLine:SetPoint("TOPLEFT", chrome, "TOPLEFT", 1, -28)
    chrome.headerLine:SetPoint("TOPRIGHT", chrome, "TOPRIGHT", -1, -28)
    chrome.edges = CreateBorderEdges(chrome, "BORDER", 2)
    win.modernChrome = chrome

    local close = CreateFrame("Button", nil, win)
    close:SetSize(22, 22)
    close:SetPoint("TOPRIGHT", win, "TOPRIGHT", -4, -3)
    close:SetFrameLevel(win:GetFrameLevel() + 520)
    close.bg = close:CreateTexture(nil, "BACKGROUND")
    close.bg:SetAllPoints(close)
    close.text = close:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    close.text:SetPoint("CENTER", close, "CENTER", 0, 0)
    close.text:SetText("X")
    close:SetScript("OnClick", function() win:Hide() end)
    close:SetScript("OnEnter", function(sel)
        local palette = BlizzTrackerProfiler:GetDesignPalette()
        if palette then SetColorTable(sel.bg, palette.danger) end
        sel.text:SetTextColor(1, 1, 1, 1)
    end)

    close:SetScript("OnLeave", function(sel)
        local palette = BlizzTrackerProfiler:GetDesignPalette()
        if palette then
            SetColorTable(sel.bg, palette.header, 0)
            sel.text:SetTextColor(palette.muted[1], palette.muted[2], palette.muted[3], 1)
        end
    end)

    win.modernClose = close
end

function BlizzTrackerProfiler:ApplyWindowDesign()
    if win == nil then return end
    local palette = BlizzTrackerProfiler:GetDesignPalette()
    local modern = palette ~= nil
    SetChromeVisible(win, WINDOW_CHROME_KEYS, not modern)
    if win.CloseButton then win.CloseButton:SetShown(not modern) end
    if win.modernChrome then
        win.modernChrome:SetShown(modern)
        if modern then
            SetColorTable(win.modernChrome.bg, palette.window)
            SetColorTable(win.modernChrome.headerBg, palette.header)
            SetColorTable(win.modernChrome.headerLine, palette.divider)
            PaintBorderEdges(win.modernChrome.edges, palette.edge, true)
        end
    end

    if win.modernClose then
        win.modernClose:SetShown(modern)
        if modern then
            SetColorTable(win.modernClose.bg, palette.header, 0)
            win.modernClose.text:SetTextColor(palette.muted[1], palette.muted[2], palette.muted[3], 1)
        end
    end

    if win.titleBar then
        if modern then
            win.titleBar.Title:SetTextColor(palette.title[1], palette.title[2], palette.title[3], 1)
            win.titleBar.Version:SetTextColor(palette.muted[1], palette.muted[2], palette.muted[3], 1)
            win.titleBar.Version:ClearAllPoints()
            win.titleBar.Version:SetPoint("RIGHT", win.modernClose, "LEFT", -6, 0)
        else
            win.titleBar.Title:SetTextColor(1, 0.82, 0, 1)
            win.titleBar.Version:SetTextColor(0.6, 0.6, 0.6, 1)
            win.titleBar.Version:ClearAllPoints()
            if win.CloseButton then
                win.titleBar.Version:SetPoint("RIGHT", win.CloseButton, "LEFT", -4, 0)
            else
                win.titleBar.Version:SetPoint("RIGHT", win.titleBar, "RIGHT", -8, 0)
            end
        end
    end

    if win.body then
        win.body:ClearAllPoints()
        if modern then
            win.body:SetPoint("TOPLEFT", win, "TOPLEFT", 10, -34)
            win.body:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -10, STATUS_BAR_HEIGHT + 4)
        else
            win.body:SetPoint("TOPLEFT", win, "TOPLEFT", (win.leftInset or 4) + 6, -32)
            win.body:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -8, STATUS_BAR_HEIGHT + 4)
        end
    end

    if win.graphCard then
        if modern then
            SetColorTable(win.graphCardBg, palette.panel)
            PaintBorderEdges(win.graphCardBorder, palette.border, true)
            SetColorTable(win.graphHeaderBg, palette.header)
            SetColorTable(win.graphHeaderLine, palette.divider)
        else
            SetColor(win.graphCardBg, 0, 0, 0, 0.35)
            PaintBorderEdges(win.graphCardBorder, {1, 1, 1, 0.12}, true)
            SetColor(win.graphHeaderBg, 0, 0, 0, 0.28)
            SetColor(win.graphHeaderLine, 1, 1, 1, 0.1)
        end
    end

    if win.tableCard then
        if modern then
            SetColorTable(win.tableCardBg, palette.panel)
            PaintBorderEdges(win.tableCardBorder, palette.border, true)
            SetColorTable(win.tableTopBg, palette.header)
            SetColorTable(win.tableTopLine, palette.divider)
            SetColorTable(win.tableBg, palette.panel)
            SetColorTable(win.headerBg, palette.control)
            SetColorTable(win.headerLine, palette.divider)
            win.tableTitle:SetTextColor(palette.title[1], palette.title[2], palette.title[3], 1)
            win.tableHint:SetTextColor(palette.muted[1], palette.muted[2], palette.muted[3], 1)
        else
            SetColor(win.tableCardBg, 0, 0, 0, 0.25)
            PaintBorderEdges(win.tableCardBorder, {1, 1, 1, 0.12}, true)
            SetColor(win.tableTopBg, 0, 0, 0, 0.22)
            SetColor(win.tableTopLine, 1, 1, 1, 0.1)
            SetColor(win.tableBg, 0, 0, 0, 0.28)
            SetColor(win.headerBg, 1, 0.82, 0, 0.08)
            SetColor(win.headerLine, 1, 0.82, 0, 0.18)
            win.tableTitle:SetTextColor(1, 0.82, 0, 1)
            win.tableHint:SetTextColor(0.65, 0.65, 0.65, 1)
        end
    end

    if win.headers then
        for _, button in ipairs(win.headers) do
            if modern then
                SetColorTable(button.hoverTex, palette.rowHover)
            else
                SetColor(button.hoverTex, 1, 1, 1, 0.08)
            end
        end
    end

    if win.statusBar then
        if modern then
            SetColorTable(win.statusBarBg, palette.header)
            SetColorTable(win.statusBarLine, palette.divider)
            win.statusBarBg:Show()
            win.statusBarLine:Show()
            win.status:SetTextColor(palette.text[1], palette.text[2], palette.text[3], 1)
            win.runtime:SetTextColor(palette.muted[1], palette.muted[2], palette.muted[3], 1)
            if win.netSplitHint then win.netSplitHint:SetTextColor(palette.muted[1], palette.muted[2], palette.muted[3], 1) end
        else
            win.statusBarBg:Hide()
            win.statusBarLine:Hide()
            win.status:SetTextColor(1, 1, 1, 1)
            win.runtime:SetTextColor(0.85, 0.85, 0.85, 1)
            if win.netSplitHint then win.netSplitHint:SetTextColor(0.7, 0.7, 0.7, 1) end
        end
    end

    if win.search then
        SetChromeVisible(win.search, SEARCH_CHROME_KEYS, not modern)
        if modern then
            SetColorTable(win.search.flatBg, palette.control)
            win.search.flatBg:Show()
            PaintBorderEdges(win.search.flatBorder, palette.border, true)
            win.search:SetTextColor(palette.text[1], palette.text[2], palette.text[3], 1)
            if win.search.Instructions then win.search.Instructions:SetTextColor(palette.muted[1], palette.muted[2], palette.muted[3], 1) end
        else
            win.search.flatBg:Hide()
            PaintBorderEdges(win.search.flatBorder, nil, false)
            win.search:SetTextColor(1, 1, 1, 1)
            if win.search.Instructions then win.search.Instructions:SetTextColor(0.5, 0.5, 0.5, 1) end
        end
    end

    if win.graph and win.graph.ApplyDesign then win.graph:ApplyDesign(palette) end
    for _, button in ipairs(win.styledButtons or {}) do
        PaintStyledButton(button)
    end

    for i, row in ipairs(win.rows or {}) do
        StyleRow(row, i)
    end

    UpdateHeader()
    UpdateControls()
end

function BlizzTrackerProfiler:InitWindow()
    if win then return end
    win = BlizzTrackerProfiler:CreateUIWindow({
        ["name"] = "BlizzTrackerProfilerWindow",
        ["pTab"] = {"CENTER"},
        ["width"] = BlizzTrackerProfiler:GV(BTPTAB, "WINDOWWIDTH", DEFAULT_WIDTH),
        ["height"] = BlizzTrackerProfiler:GV(BTPTAB, "WINDOWHEIGHT", DEFAULT_HEIGHT),
        ["minWidth"] = 840,
        ["minHeight"] = 460,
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
    win.styledButtons = {}
    CreateModernChrome()
    if win.grip then
        win.grip:HookScript("OnMouseDown", BeginResize)
        win.grip:HookScript("OnMouseUp", function() FinishResize(true) end)
    end

    win.body = CreateFrame("Frame", nil, win)
    win.body:SetPoint("TOPLEFT", win, "TOPLEFT", 10, -34)
    win.body:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -10, STATUS_BAR_HEIGHT + 4)

    win.topBar = CreateFrame("Frame", nil, win.body)
    win.topBar:SetPoint("TOPLEFT", win.body, "TOPLEFT", 0, 0)
    win.topBar:SetPoint("TOPRIGHT", win.body, "TOPRIGHT", 0, 0)
    win.topBar:SetHeight(TOP_BAR_HEIGHT)

    win.modeTabs = {}
    local prevTab = nil
    for _, modeKey in ipairs(MODE_ORDER) do
        local info = MODES[modeKey]
        local tab = CreateStyledButton(
            win.topBar,
            24,
            info.minWidth,
            info.label,
            info.tooltip,
            function()
                if CurrentMode() == modeKey then return end
                BlizzTrackerProfiler:Set("MODE", modeKey)
                ScrollToTop()
                BlizzTrackerProfiler:RefreshWindow()
            end,
            {["accentBar"] = true, ["padding"] = 20}
        )

        if prevTab then
            tab:SetPoint("LEFT", prevTab, "RIGHT", 4, 0)
        else
            tab:SetPoint("LEFT", win.topBar, "LEFT", 0, 0)
        end

        win.modeTabs[modeKey] = tab
        prevTab = tab
    end

    win.settings = CreateStyledButton(win.topBar, 24, 78, "LID_SETTINGS", nil, function() BlizzTrackerProfiler:ToggleSettings() end)
    win.settings:SetPoint("RIGHT", win.topBar, "RIGHT", 0, 0)

    win.resetData = CreateStyledButton(win.topBar, 24, 96, "LID_RESETDATA", "LID_RESETDATA_TT", function() BlizzTrackerProfiler:ClearHistory() end)
    win.resetData:SetPoint("RIGHT", win.settings, "LEFT", -6, 0)

    win.pause = CreateStyledButton(win.topBar, 24, 74, "LID_PAUSE", "LID_PAUSE_TT", function() BlizzTrackerProfiler:SetPaused(not BlizzTrackerProfiler.Data.paused) end, {["accentBar"] = true})
    win.pause:SetPoint("RIGHT", win.resetData, "LEFT", -6, 0)

    win.runtime = win.topBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.runtime:SetPoint("LEFT", prevTab, "RIGHT", 10, 0)
    win.runtime:SetPoint("RIGHT", win.pause, "LEFT", -10, 0)
    win.runtime:SetJustifyH("RIGHT")
    win.runtime:SetWordWrap(false)

    local graphHeight = BlizzTrackerProfiler:Get("GRAPHHEIGHT")
    win.graphCard = CreateFrame("Frame", nil, win.body)
    win.graphCard:SetPoint("TOPLEFT", win.topBar, "BOTTOMLEFT", 0, -GAP)
    win.graphCard:SetPoint("TOPRIGHT", win.topBar, "BOTTOMRIGHT", 0, -GAP)
    win.graphCard:SetHeight(GRAPH_HEADER_HEIGHT + 2 + graphHeight)
    win.graphCardBg = win.graphCard:CreateTexture(nil, "BACKGROUND")
    win.graphCardBg:SetAllPoints(win.graphCard)
    win.graphCardBorder = CreateBorderEdges(win.graphCard, "BORDER", 2)

    win.graphHeader = CreateFrame("Frame", nil, win.graphCard)
    win.graphHeader:SetPoint("TOPLEFT", win.graphCard, "TOPLEFT", 1, -1)
    win.graphHeader:SetPoint("TOPRIGHT", win.graphCard, "TOPRIGHT", -1, -1)
    win.graphHeader:SetHeight(GRAPH_HEADER_HEIGHT)
    win.graphHeaderBg = win.graphHeader:CreateTexture(nil, "BACKGROUND")
    win.graphHeaderBg:SetAllPoints(win.graphHeader)
    win.graphHeaderLine = win.graphHeader:CreateTexture(nil, "BORDER")
    win.graphHeaderLine:SetHeight(1)
    win.graphHeaderLine:SetPoint("BOTTOMLEFT", win.graphHeader, "BOTTOMLEFT", 0, 0)
    win.graphHeaderLine:SetPoint("BOTTOMRIGHT", win.graphHeader, "BOTTOMRIGHT", 0, 0)

    win.clearLines = CreateStyledButton(
        win.graphHeader,
        20,
        96,
        "LID_DESELECTLINES",
        "LID_DESELECTLINES_TT",
        function()
            BTPTAB[CurrentMode() == "NET" and "GRAPHED_NET" or "GRAPHED"] = {}
            BlizzTrackerProfiler:RefreshWindow()
        end,
        {["subtle"] = true, ["padding"] = 16}
    )
    win.clearLines:SetPoint("RIGHT", win.graphHeader, "RIGHT", -6, 0)

    win.total = CreateStyledButton(
        win.graphHeader,
        20,
        58,
        "LID_TOTAL_SHORT",
        "LID_TOTAL_TT",
        function()
            BlizzTrackerProfiler:Set("SHOWTOTAL", not BlizzTrackerProfiler:Get("SHOWTOTAL"))
            BlizzTrackerProfiler:RefreshWindow()
        end,
        {["accentBar"] = true, ["padding"] = 16}
    )
    win.total:SetPoint("RIGHT", win.clearLines, "LEFT", -6, 0)

    win.markerLegend = win.graphHeader:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    win.markerLegend:SetPoint("LEFT", win.graphHeader, "LEFT", 8, 0)
    win.markerLegend:SetPoint("RIGHT", win.total, "LEFT", -8, 0)
    win.markerLegend:SetJustifyH("LEFT")
    win.markerLegend:SetWordWrap(false)

    win.netDirBar = CreateFrame("Frame", nil, win.graphHeader)
    win.netDirBar:SetPoint("TOPLEFT", win.graphHeader, "TOPLEFT", 6, 0)
    win.netDirBar:SetPoint("BOTTOMRIGHT", win.total, "BOTTOMLEFT", -8, 0)
    win.netDirTabs = {}
    local prevDir = nil
    for _, dirKey in ipairs(NETDIR_ORDER) do
        local info = NETDIRS[dirKey]
        local btn = CreateStyledButton(
            win.netDirBar,
            20,
            info.minWidth,
            info.label,
            info.tooltip,
            function()
                if CurrentNetDir() == dirKey then return end
                BlizzTrackerProfiler:Set("NETDIR", dirKey)
                BlizzTrackerProfiler:RefreshWindow()
            end,
            {["accentBar"] = true, ["padding"] = 16}
        )

        if prevDir then
            btn:SetPoint("LEFT", prevDir, "RIGHT", 4, 0)
        else
            btn:SetPoint("LEFT", win.netDirBar, "LEFT", 0, 0)
        end

        win.netDirTabs[dirKey] = btn
        prevDir = btn
    end

    win.netSplitHint = win.netDirBar:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    win.netSplitHint:SetPoint("LEFT", prevDir, "RIGHT", 10, 0)
    win.netSplitHint:SetPoint("RIGHT", win.netDirBar, "RIGHT", 0, 0)
    win.netSplitHint:SetJustifyH("LEFT")
    win.netSplitHint:SetWordWrap(false)
    win.netSplitHint:SetText(BlizzTrackerProfiler:Trans("LID_NETSPLIT_LEGEND"))
    win.netSplitHint:Hide()
    win.netDirBar:Hide()

    win.graph = BlizzTrackerProfiler:CreateGraph(win.graphCard)
    win.graph:SetPoint("TOPLEFT", win.graphHeader, "BOTTOMLEFT", 0, 0)
    win.graph:SetPoint("TOPRIGHT", win.graphHeader, "BOTTOMRIGHT", 0, 0)
    win.graph:SetHeight(graphHeight)
    win.graph:SetTopMargin(12)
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

    win.tableCard = CreateFrame("Frame", nil, win.body)
    win.tableCard:SetPoint("TOPLEFT", win.graphCard, "BOTTOMLEFT", 0, -GAP)
    win.tableCard:SetPoint("BOTTOMRIGHT", win.body, "BOTTOMRIGHT", 0, 0)
    win.tableCardBg = win.tableCard:CreateTexture(nil, "BACKGROUND")
    win.tableCardBg:SetAllPoints(win.tableCard)
    win.tableCardBorder = CreateBorderEdges(win.tableCard, "BORDER", 2)

    win.tableTopBar = CreateFrame("Frame", nil, win.tableCard)
    win.tableTopBar:SetPoint("TOPLEFT", win.tableCard, "TOPLEFT", 1, -1)
    win.tableTopBar:SetPoint("TOPRIGHT", win.tableCard, "TOPRIGHT", -1, -1)
    win.tableTopBar:SetHeight(TABLE_TOP_HEIGHT)
    win.tableTopBg = win.tableTopBar:CreateTexture(nil, "BACKGROUND")
    win.tableTopBg:SetAllPoints(win.tableTopBar)
    win.tableTopLine = win.tableTopBar:CreateTexture(nil, "BORDER")
    win.tableTopLine:SetHeight(1)
    win.tableTopLine:SetPoint("BOTTOMLEFT", win.tableTopBar, "BOTTOMLEFT", 0, 0)
    win.tableTopLine:SetPoint("BOTTOMRIGHT", win.tableTopBar, "BOTTOMRIGHT", 0, 0)

    win.search = CreateSearch(win.tableTopBar)
    win.tableTitle = win.tableTopBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    win.tableTitle:SetPoint("LEFT", win.tableTopBar, "LEFT", 8, 0)
    win.tableTitle:SetJustifyH("LEFT")
    win.tableHint = win.tableTopBar:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    win.tableHint:SetPoint("LEFT", win.tableTitle, "RIGHT", 10, 0)
    win.tableHint:SetPoint("RIGHT", win.search, "LEFT", -10, 0)
    win.tableHint:SetJustifyH("LEFT")
    win.tableHint:SetWordWrap(false)
    win.tableHint:SetText(BlizzTrackerProfiler:Trans("LID_GRAPHHINT"))

    win.table = CreateFrame("Frame", nil, win.tableCard)
    win.table:SetPoint("TOPLEFT", win.tableTopBar, "BOTTOMLEFT", 0, 0)
    win.table:SetPoint("BOTTOMRIGHT", win.tableCard, "BOTTOMRIGHT", -1, 1)
    win.tableBg = win.table:CreateTexture(nil, "BACKGROUND")
    win.tableBg:SetAllPoints(win.table)
    SetColor(win.tableBg, 0, 0, 0, 0.3)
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

    win.statusBar = CreateFrame("Frame", nil, win)
    win.statusBar:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 1, 1)
    win.statusBar:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -1, 1)
    win.statusBar:SetHeight(STATUS_BAR_HEIGHT)
    win.statusBarBg = win.statusBar:CreateTexture(nil, "BACKGROUND")
    win.statusBarBg:SetAllPoints(win.statusBar)
    win.statusBarLine = win.statusBar:CreateTexture(nil, "BORDER")
    win.statusBarLine:SetHeight(1)
    win.statusBarLine:SetPoint("TOPLEFT", win.statusBar, "TOPLEFT", 0, 0)
    win.statusBarLine:SetPoint("TOPRIGHT", win.statusBar, "TOPRIGHT", 0, 0)
    win.status = win.statusBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.status:SetPoint("LEFT", win.statusBar, "LEFT", 10, 0)
    win.status:SetPoint("RIGHT", win.statusBar, "RIGHT", -34, 0)
    win.status:SetJustifyH("LEFT")
    win.status:SetWordWrap(false)
    if win.grip then win.grip:SetFrameLevel(win.statusBar:GetFrameLevel() + 10) end
    BlizzTrackerProfiler:ApplyWindowDesign()
    win:HookScript("OnShow", function() BlizzTrackerProfiler:RefreshWindow() end)
    win:HookScript("OnHide", function() FinishResize(false) end)
end

function BlizzTrackerProfiler:ToggleWindow()
    BlizzTrackerProfiler:InitWindow()
    win:Toggle()
end
