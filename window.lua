local _, BlizzTrackerProfiler = ...
local ROW_HEIGHT = 18
local HEADER_HEIGHT = 22
local TOP_BAR_HEIGHT = 28
local GRAPH_HEADER_HEIGHT = 26
local TABLE_TOP_HEIGHT = 26
local STATUS_BAR_HEIGHT = 24
local GAP = 6
local SWATCH = 10
local DEFAULT_WIDTH = 960
local DEFAULT_HEIGHT = 640
local MIN_WIDTH = 880
local MIN_HEIGHT = 480
local NET_INSPECTOR_HEIGHT = 132
local SPIKE_ROW_HEIGHT = 18
local MAX_SPIKE_ROWS = 14
local MAX_EVENT_ROWS = 10
local APP_FRAME_COLOR = {0.5, 0.78, 0.98}
local APP_FRAME_KEY = "__APP__"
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

local MODE_ORDER = {"CPU", "MEM", "BOTH", "NET", "SPIKES"}
local MODES = {
    ["CPU"] = {
        ["label"] = "LID_TAB_CPU",
        ["tooltip"] = "LID_TAB_CPU_TT",
        ["minWidth"] = 48,
        ["sort"] = "cpu"
    },
    ["MEM"] = {
        ["label"] = "LID_TAB_MEM",
        ["tooltip"] = "LID_TAB_MEM_TT",
        ["minWidth"] = 48,
        ["sort"] = "mem"
    },
    ["BOTH"] = {
        ["label"] = "LID_TAB_BOTH",
        ["tooltip"] = "LID_TAB_BOTH_TT",
        ["minWidth"] = 76,
        ["sort"] = "cpu"
    },
    ["NET"] = {
        ["label"] = "LID_TAB_NET",
        ["tooltip"] = "LID_TAB_NET_TT",
        ["minWidth"] = 48,
        ["sort"] = "msgRate"
    },
    ["SPIKES"] = {
        ["label"] = "LID_TAB_SPIKES",
        ["tooltip"] = "LID_TAB_SPIKES_TT",
        ["minWidth"] = 68,
        ["sort"] = "cpu"
    }
}

local TIMEWINDOWS = {
    {["sec"] = 30, ["label"] = "30s"},
    {["sec"] = 120, ["label"] = "2m"},
    {["sec"] = 300, ["label"] = "5m"},
    {["sec"] = 0, ["label"] = "LID_WINDOW_ALL"},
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

    if labelKey then
        local txt = string.sub(labelKey, 1, 4) == "LID_" and BlizzTrackerProfiler:Trans(labelKey) or labelKey
        button:SetText(txt)
    end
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
                cell:SetWidth(math.max(1, slot[2] - inset - 4))
            else
                cell:SetPoint("LEFT", parent, "LEFT", slot[1], 0)
                cell:SetWidth(math.max(1, slot[2] - 4))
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

local reportPopup = nil
local SetInspectedPrefix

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

    if isNet then
        if (entry.dupCount or 0) > 0 then
            GameTooltip:AddDoubleLine(BlizzTrackerProfiler:Trans("LID_SPIKE_DUP"), tostring(entry.dupCount), 1, 0.65, 0.25, 1, 0.4, 0.4)
        end

        if (entry.emptySys or 0) > 0 then
            GameTooltip:AddDoubleLine(BlizzTrackerProfiler:Trans("LID_NET_EMPTYSYS"), tostring(entry.emptySys), 1, 0.65, 0.25, 1, 0.85, 0.4)
        end

        if type(entry.channels) == "table" and next(entry.channels) ~= nil then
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
    end

    local addonProfiler = not isNet and BlizzTrackerProfiler:GetAddonProfiler(entry.name) or nil
    if addonProfiler then
        GameTooltip:AddLine(" ")
        local running = addonProfiler.IsActive()
        GameTooltip:AddDoubleLine(BlizzTrackerProfiler:Trans("LID_ADDONPROFILER"), BlizzTrackerProfiler:Trans(running and "LID_ADDONPROFILERRUNNING" or "LID_ADDONPROFILERSTOPPED"), 0.9, 0.82, 0.5, running and 0.18 or 0.6, running and 0.83 or 0.6, running and 0.75 or 0.6)
    end

    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(BlizzTrackerProfiler:Trans("LID_ROWHINT"), 0.6, 0.6, 0.6, true)
    if isNet then GameTooltip:AddLine(BlizzTrackerProfiler:Trans("LID_NET_INSPECTHINT"), 0.6, 0.6, 0.6, true) end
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
                if C_UI and C_UI.Reload then
                    C_UI.Reload()
                elseif ReloadUI then
                    ReloadUI()
                end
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
    row.profBtn = CreateFrame("Button", nil, row)
    row.profBtn:SetSize(18, 14)
    row.profBtn:SetPoint("LEFT", row.swatch, "RIGHT", 4, 0)
    row.profBtn.bg = row.profBtn:CreateTexture(nil, "BACKGROUND")
    row.profBtn.bg:SetAllPoints(row.profBtn)
    row.profBtn.text = row.profBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.profBtn.text:SetPoint("CENTER", row.profBtn, "CENTER", 0, 0)
    row.profBtn.text:SetText("P")
    row.profBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row.profBtn:SetScript("OnClick", function(sel, btn)
        local parentRow = sel:GetParent()
        local entry = parentRow and parentRow.entry
        local prof = entry and BlizzTrackerProfiler:GetAddonProfiler(entry.name)
        if prof == nil then return end
        if btn == "RightButton" then
            ShowProfilerMenu(parentRow)

            return
        end

        prof.Command(prof.IsActive() and "stop" or "start")
        BlizzTrackerProfiler:RefreshWindow()
    end)

    row.profBtn:SetScript("OnEnter", function(sel)
        local parentRow = sel:GetParent()
        local entry = parentRow and parentRow.entry
        local prof = entry and BlizzTrackerProfiler:GetAddonProfiler(entry.name)
        if prof == nil or GameTooltip == nil then return end
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:AddLine(entry.title .. " - " .. BlizzTrackerProfiler:Trans("LID_ADDONPROFILER"), 1, 0.82, 0)
        GameTooltip:AddLine(BlizzTrackerProfiler:Trans("LID_PROFILER_QUICK_TT"), 1, 1, 1, true)
        GameTooltip:Show()
    end)

    row.profBtn:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)

    row.profBtn:Hide()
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
                if CurrentMode() == "NET" then
                    SetInspectedPrefix(sel.entry.name)
                else
                    ShowProfilerMenu(sel)
                end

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
            if row.profBtn then row.profBtn:Hide() end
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
            local addonProfiler = mode ~= "NET" and BlizzTrackerProfiler:GetAddonProfiler(entry.name) or nil
            local inset = addonProfiler and (SWATCH + 28) or (SWATCH + 6)
            if row.layoutMode ~= mode or row.layoutWidth ~= tableWidth or row.layoutInset ~= inset then
                PlaceCells(row, row.cells, widths, inset)
                row.layoutMode = mode
                row.layoutWidth = tableWidth
                row.layoutInset = inset
            end

            if row.profBtn then
                if addonProfiler then
                    local running = addonProfiler.IsActive()
                    if running then
                        SetColor(row.profBtn.bg, 0.14, 0.52, 0.48, 0.95)
                        row.profBtn.text:SetTextColor(1, 1, 1, 1)
                    else
                        SetColor(row.profBtn.bg, 1, 1, 1, 0.12)
                        row.profBtn.text:SetTextColor(0.65, 0.68, 0.74, 1)
                    end

                    row.profBtn:Show()
                else
                    row.profBtn:Hide()
                end
            end

            local color = GraphColor(entry.name)
            if color then
                SetColor(row.swatch, color[1], color[2], color[3], 1)
            else
                SetColor(row.swatch, 1, 1, 1, 0.1)
            end

            local dupTag = (mode == "NET" and (entry.dupCount or 0) > 0) and format(" |cffff9030[x%d]|r", entry.dupCount) or ""
            row.cells[1]:SetText(entry.title .. dupTag)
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

local function GetGraphHeight()
    local h = tonumber(BlizzTrackerProfiler:Get("GRAPHHEIGHT")) or BlizzTrackerProfiler.Defaults["GRAPHHEIGHT"]
    if h ~= h then h = BlizzTrackerProfiler.Defaults["GRAPHHEIGHT"] end

    return math.max(100, math.min(400, math.floor(h + 0.5)))
end

local function CountGraphed(mode)
    local activeMode = mode or CurrentMode()
    local graphed = GetGraphed(activeMode)
    local pool = activeMode == "NET" and BlizzTrackerProfiler.Data.net.prefixes or BlizzTrackerProfiler.Data.addons
    local n = 0
    for key in pairs(graphed) do
        if pool[key] ~= nil then n = n + 1 end
    end

    return n
end

local function UpdateGraph()
    local data = BlizzTrackerProfiler.Data
    local mode = CurrentMode()
    if mode == "SPIKES" then return end
    local isNet = mode == "NET"
    local both = mode == "BOTH"
    local isRamRate = mode == "MEM" and BlizzTrackerProfiler:Get("RAMMODE") == "RATE"
    local isNetBytes = isNet and BlizzTrackerProfiler:Get("NETUNIT") == "BYTES"
    local cpuRefs = nil
    if BlizzTrackerProfiler:Get("CPUFPSLINE") then
        cpuRefs = {
            {["value"] = 16.7, ["label"] = "60 FPS (16.7 ms)", ["color"] = {0.18, 0.83, 0.75, 0.55}},
            {["value"] = 33.3, ["label"] = "30 FPS (33.3 ms)", ["color"] = {1, 0.55, 0.25, 0.5}},
        }
    end

    local cpuAxis = {
        ["title"] = BlizzTrackerProfiler:Trans("LID_AXISCPU"),
        ["format"] = FormatGraphMs,
        ["minimum"] = 0.01,
        ["refLines"] = cpuRefs,
    }

    local memAxis = {
        ["title"] = BlizzTrackerProfiler:Trans(isRamRate and "LID_COL_MEMRATE" or "LID_AXISMEM"),
        ["format"] = isRamRate and FormatRate or FormatMem,
        ["minimum"] = isRamRate and 10 or 64,
    }

    local netDir = isNet and CurrentNetDir() or "ALL"
    local netAxis = {
        ["title"] = BlizzTrackerProfiler:Trans(isNetBytes and "LID_COL_BYTERATE" or NETDIRS[netDir].axis),
        ["format"] = isNetBytes and FormatBps or FormatMps,
        ["minimum"] = isNetBytes and 64 or 1,
        ["refLines"] = not isNetBytes and {{["value"] = 10, ["label"] = "10/s", ["color"] = {1, 0.45, 0.35, 0.55}}} or nil,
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
        local totalAll = isNetBytes and data.net.totalBytesRate or data.net.totalRate
        local totalTx = isNetBytes and data.net.totalTxBytesRate or data.net.totalTxRate
        local totalRx = isNetBytes and data.net.totalRxBytesRate or data.net.totalRxRate
        local totalVals = (netDir == "TX" or splitNet) and totalTx or (netDir == "RX" and totalRx or totalAll)
        legend = {AddSeries(TOTAL_KEY, BlizzTrackerProfiler:Trans("LID_TOTALNET"), TOTAL_COLOR, totalVals, data.net.totalBytesRate, not BlizzTrackerProfiler:Get("SHOWTOTAL"), totalTx, totalRx, totalAll)}
        for prefix, idx in pairs(graphed) do
            local entry = data.net.prefixes[prefix]
            if entry then
                local eAll = isNetBytes and entry.hNetBytes or entry.hNet
                local eTx = isNetBytes and entry.hNetTxBytes or entry.hNetTx
                local eRx = isNetBytes and entry.hNetRxBytes or entry.hNetRx
                local vals = (netDir == "TX" or splitNet) and eTx or (netDir == "RX" and eRx or eAll)
                tinsert(legend, AddSeries(prefix, entry.title, PaletteColor(idx), vals, entry.hNetBytes, false, eTx, eRx, eAll))
            end
        end
    else
        local totalMemVals = isRamRate and data.totalMemRate or data.totalMem
        legend = {AddSeries(TOTAL_KEY, BlizzTrackerProfiler:Trans("LID_TOTAL"), TOTAL_COLOR, data.totalCpu, totalMemVals, not BlizzTrackerProfiler:Get("SHOWTOTAL"))}
        if mode == "CPU" and BlizzTrackerProfiler:Get("CPUFRAME") then
            local appSeries = {
                ["key"] = APP_FRAME_KEY,
                ["label"] = BlizzTrackerProfiler:Trans("LID_CPU_FRAME"),
                ["color"] = APP_FRAME_COLOR,
                ["values"] = data.totalApp,
                ["dashed"] = true,
                ["alpha"] = 0.78,
                ["thickness"] = 1.2,
            }

            tinsert(series, appSeries)
            tinsert(legend, appSeries)
        end

        for name, idx in pairs(graphed) do
            local entry = data.addons[name]
            if entry then
                local memVals = isRamRate and entry.hMemRate or entry.hMem
                tinsert(legend, AddSeries(name, entry.title, PaletteColor(idx), entry.hCpu, memVals, false))
            end
        end
    end

    win.graph.timeWindow = BlizzTrackerProfiler:Get("TIMEWINDOW") or 0
    win.graph.showSpikes = mode == "CPU" or mode == "BOTH"
    win.graph:SetLegend(legend, CountGraphed(mode) == 0 and BlizzTrackerProfiler:Trans("LID_GRAPHHINT") or nil)
    local markers = ""
    for _, kind in ipairs({"COMBAT_START", "MAP_OPEN", "ENC_START", "ZONE", "GC", "MANUAL", "LOADING"}) do
        local info = BlizzTrackerProfiler.EventKinds[kind]
        if BlizzTrackerProfiler:Get("MK_" .. info.group) then markers = markers .. format("|cff%02x%02x%02x%s|r  ", info.color[1] * 255, info.color[2] * 255, info.color[3] * 255, BlizzTrackerProfiler:Trans("LID_MK_" .. info.group)) end
    end

    if win.markerLegend then win.markerLegend:SetText(markers) end
    win.graph:Render(series, axes)
end

local function UpdateNetInspector()
    if win == nil or win.netInspector == nil then return end
    local show = CurrentMode() == "NET" and win.inspectedPrefix ~= nil
    local entry = show and BlizzTrackerProfiler.Data.net.prefixes[win.inspectedPrefix] or nil
    local wantOpen = entry ~= nil
    if win.netInspectorOpen ~= wantOpen then
        win.netInspectorOpen = wantOpen
        win.applyingLayout = true
        win.table:ClearAllPoints()
        win.table:SetPoint("TOPLEFT", win.tableTopBar, "BOTTOMLEFT", 0, 0)
        if wantOpen then
            win.netInspector:Show()
            win.table:SetPoint("BOTTOMRIGHT", win.netInspector, "TOPRIGHT", 0, 1)
        else
            win.netInspector:Hide()
            win.table:SetPoint("BOTTOMRIGHT", win.tableCard, "BOTTOMRIGHT", -1, 1)
        end

        win.applyingLayout = false
    end

    if not wantOpen then return end
    local title = BlizzTrackerProfiler:Trans("LID_INSPECT_TITLE", nil, entry.title)
    if (entry.dupCount or 0) > 0 then title = title .. format("   |cffff9030%s: %d|r", BlizzTrackerProfiler:Trans("LID_SPIKE_DUP"), entry.dupCount) end
    if (entry.emptySys or 0) > 0 then title = title .. format("   |cffffd166%s: %d|r", BlizzTrackerProfiler:Trans("LID_NET_EMPTYSYS"), entry.emptySys) end
    win.netInspector.title:SetText(title)

    local ops = {}
    for op, st in pairs(entry.opcodes or {}) do
        tinsert(ops, {op = op, n = st.tx + st.rx, tx = st.tx, rx = st.rx, bytes = st.bytes})
    end

    table.sort(ops, function(a, b) return a.n > b.n end)
    local opLines = {}
    for i = 1, math.min(6, #ops) do
        local o = ops[i]
        tinsert(opLines, format("|cff5cc7fa%s|r  %d/%d  |cff999999(%s)|r", o.op, o.tx, o.rx, FormatMem(o.bytes / 1024)))
    end

    win.netInspector.col1Body:SetText(#opLines > 0 and table.concat(opLines, "\n") or "-")

    local metaLines = {}
    local chans = {}
    for ch, cnt in pairs(entry.channels or {}) do
        tinsert(chans, {k = ch, n = cnt})
    end

    table.sort(chans, function(a, b) return a.n > b.n end)
    local chParts = {}
    for i = 1, math.min(4, #chans) do
        tinsert(chParts, format("%s:%d", chans[i].k, chans[i].n))
    end

    if #chParts > 0 then tinsert(metaLines, table.concat(chParts, "  ")) end
    local senders = {}
    for s, cnt in pairs(entry.senders or {}) do
        tinsert(senders, {k = s, n = cnt})
    end

    table.sort(senders, function(a, b) return a.n > b.n end)
    for i = 1, math.min(4, #senders) do
        tinsert(metaLines, format("%s (%d)", senders[i].k, senders[i].n))
    end

    win.netInspector.col2Body:SetText(#metaLines > 0 and table.concat(metaLines, "\n") or "-")

    local recLines = {}
    for i = 1, math.min(6, #(entry.recent or {})) do
        local r = entry.recent[i]
        local dir = r.tx and "|cff5cc7faTX|r" or "|cff2dd4bfRX|r"
        local dup = r.dup and " |cffff6040DUP|r" or ""
        tinsert(recLines, format("|cff888888%s|r %s |cffffffff%s|r %dB [%s]%s", BlizzTrackerProfiler:FormatClock(r.t), dir, r.op, r.bytes, r.ch, dup))
    end

    win.netInspector.col3Body:SetText(#recLines > 0 and table.concat(recLines, "\n") or "-")
end

SetInspectedPrefix = function(prefix)
    if win == nil then return end
    if win.inspectedPrefix == prefix then
        win.inspectedPrefix = nil
    else
        win.inspectedPrefix = prefix
    end

    UpdateNetInspector()
    UpdateRows()
end

local function UpdateSpikesPanel()
    if win == nil or win.spikesPanel == nil or not win.spikesPanel:IsShown() then return end
    local panelH = win.spikesPanel:GetHeight()
    if panelH and panelH > 0 then
        local targetH = math.max(150, math.floor(panelH * 0.56))
        if math.abs((win.spikesCard:GetHeight() or 0) - targetH) > 1 then win.spikesCard:SetHeight(targetH) end
    end

    local data = BlizzTrackerProfiler.Data
    local spikes = data.spikes
    win.spikesTitle:SetText(BlizzTrackerProfiler:Trans("LID_SPIKES_TITLE", nil, #spikes))
    win.spikesEmpty:SetShown(#spikes == 0)
    local maxSpikeVisible = math.min(MAX_SPIKE_ROWS, math.max(1, math.floor(((win.spikesCard:GetHeight() or 220) - TABLE_TOP_HEIGHT - 6) / SPIKE_ROW_HEIGHT)))
    for i = 1, MAX_SPIKE_ROWS do
        local row = win.spikeRows[i]
        local s = i <= maxSpikeVisible and spikes[i] or nil
        if s then
            row.spike = s
            row.timeText:SetText(BlizzTrackerProfiler:FormatClock(s.t))
            local kindColor = s.kind == "CPU" and "|cffff5555" or (s.kind == "NET" and "|cff5cc7fa" or (s.kind == "RAM" and "|cffffae33" or "|cffffd166"))
            row.kindText:SetText(kindColor .. s.kind .. "|r")
            row.targetText:SetText(s.title)
            row.detailText:SetText(s.detail)
            row.detailText:SetTextColor(1, s.severe and 0.35 or 0.82, s.severe and 0.35 or 0.4, 1)
            row.ctxText:SetText(s.context or "")
            row:Show()
        else
            row.spike = nil
            row:Hide()
        end
    end

    local monOn = BlizzTrackerProfiler:Get("EVENTMONITOR") == true
    SetButtonState(win.eventMonBtn, monOn, false, false)
    local es = data.eventStorm
    local evs = {}
    if monOn then
        for _, ev in ipairs(es.order) do
            tinsert(evs, {ev = ev, rate = es.rates[ev] or 0, total = es.totals[ev] or 0})
        end

        table.sort(evs, function(a, b)
            if a.rate ~= b.rate then return a.rate > b.rate end

            return a.total > b.total
        end)
    end

    win.eventEmpty:SetText(BlizzTrackerProfiler:Trans(monOn and "LID_EVENTMON_NONE" or "LID_EVENTMON_OFF"))
    win.eventEmpty:SetShown(#evs == 0)
    local maxEventVisible = math.min(MAX_EVENT_ROWS, math.max(1, math.floor(((win.eventCard:GetHeight() or 150) - TABLE_TOP_HEIGHT - 6) / SPIKE_ROW_HEIGHT)))
    for i = 1, MAX_EVENT_ROWS do
        local row = win.eventRows[i]
        local e = i <= maxEventVisible and evs[i] or nil
        if e then
            row.nameText:SetText(e.ev)
            row.rateText:SetText(format("%.1f/s", e.rate))
            row.rateText:SetTextColor(e.rate >= 20 and 1 or (e.rate >= 5 and 1 or 0.9), e.rate >= 20 and 0.35 or (e.rate >= 5 and 0.8 or 0.92), e.rate >= 20 and 0.35 or (e.rate >= 5 and 0.25 or 0.95), 1)
            row.totalText:SetText(tostring(e.total))
            row:Show()
        else
            row:Hide()
        end
    end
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
    if win.tableHint then
        win.tableHint:SetText(BlizzTrackerProfiler:Trans(mode == "NET" and "LID_NET_TABLEHINT" or "LID_GRAPHHINT"))
    end
end

local function UpdateControls()
    if win == nil then return end
    local mode = CurrentMode()
    local isNet = mode == "NET"
    local isCpu = mode == "CPU"
    local isRam = mode == "MEM"
    local isSpikes = mode == "SPIKES"
    local netDir = CurrentNetDir()
    local netUnit = BlizzTrackerProfiler:Get("NETUNIT") == "BYTES" and "BYTES" or "MSG"
    local ramMode = BlizzTrackerProfiler:Get("RAMMODE") == "RATE" and "RATE" or "ABS"
    local timeWindow = BlizzTrackerProfiler:Get("TIMEWINDOW") or 0
    local paused = BlizzTrackerProfiler.Data.paused == true
    local showTotal = BlizzTrackerProfiler:Get("SHOWTOTAL") == true
    local graphedCount = CountGraphed(mode)
    local spikeCount = #BlizzTrackerProfiler.Data.spikes
    if win.modeTabs and win.modeTabs.SPIKES then
        local base = BlizzTrackerProfiler:Trans("LID_TAB_SPIKES")
        win.modeTabs.SPIKES:SetText(spikeCount > 0 and format("%s (%d)", base, spikeCount) or base)
        FitButtonWidth(win.modeTabs.SPIKES, 68, 18)
    end

    for _, modeKey in ipairs(MODE_ORDER) do
        local tab = win.modeTabs and win.modeTabs[modeKey]
        if tab then SetButtonState(tab, modeKey == mode, false, false) end
    end

    if win.pause then
        win.pause:SetText(BlizzTrackerProfiler:Trans(paused and "LID_RESUME" or "LID_PAUSE"))
        FitButtonWidth(win.pause, 68, 16)
        SetButtonState(win.pause, paused, paused, false)
    end

    if win.graphCard then win.graphCard:SetShown(not isSpikes) end
    if win.tableCard then win.tableCard:SetShown(not isSpikes) end
    if win.spikesPanel then win.spikesPanel:SetShown(isSpikes) end
    if win.netDirBar then win.netDirBar:SetShown(isNet) end
    if win.cpuOptBar then win.cpuOptBar:SetShown(isCpu) end
    if win.ramOptBar then win.ramOptBar:SetShown(isRam) end
    if win.markerLegend then
        win.markerLegend:SetShown(not isNet and not isSpikes)
        win.markerLegend:ClearAllPoints()
        if isCpu and win.cpuOptBar then
            win.markerLegend:SetPoint("LEFT", win.cpuFrameBtn, "RIGHT", 8, 0)
        elseif isRam and win.ramOptBar then
            win.markerLegend:SetPoint("LEFT", win.ramRateBtn, "RIGHT", 8, 0)
        else
            win.markerLegend:SetPoint("LEFT", win.graphHeader, "LEFT", 8, 0)
        end

        win.markerLegend:SetPoint("RIGHT", win.zoomFirst, "LEFT", -8, 0)
    end

    if win.cpuFpsBtn then SetButtonState(win.cpuFpsBtn, BlizzTrackerProfiler:Get("CPUFPSLINE") == true, false, false) end
    if win.cpuFrameBtn then SetButtonState(win.cpuFrameBtn, BlizzTrackerProfiler:Get("CPUFRAME") == true, false, false) end
    if win.ramAbsBtn then SetButtonState(win.ramAbsBtn, ramMode == "ABS", false, false) end
    if win.ramRateBtn then SetButtonState(win.ramRateBtn, ramMode == "RATE", false, false) end
    if win.netDirTabs then
        for _, dirKey in ipairs(NETDIR_ORDER) do
            local btn = win.netDirTabs[dirKey]
            if btn then SetButtonState(btn, dirKey == netDir, false, false) end
        end
    end

    if win.netUnitBtn then
        win.netUnitBtn:SetText(BlizzTrackerProfiler:Trans(netUnit == "BYTES" and "LID_COL_BYTERATE" or "LID_AXISNET"))
        FitButtonWidth(win.netUnitBtn, 46, 14)
        SetButtonState(win.netUnitBtn, netUnit == "BYTES", false, false)
    end

    if win.netSplitHint then win.netSplitHint:SetShown(isNet and netDir == "BOTH") end
    if win.zoomBtns then
        for _, entry in ipairs(TIMEWINDOWS) do
            local btn = win.zoomBtns[entry.sec]
            if btn then SetButtonState(btn, timeWindow == entry.sec, false, false) end
        end
    end

    if win.total then SetButtonState(win.total, showTotal, false, false) end
    if win.clearLines then SetButtonState(win.clearLines, false, false, graphedCount == 0) end
end

function BlizzTrackerProfiler:IsWindowShown()
    return win ~= nil and win:IsShown()
end

function BlizzTrackerProfiler:RefreshWindow()
    if not BlizzTrackerProfiler:IsWindowShown() then return end
    UpdateControls()
    UpdateStatus()
    if CurrentMode() == "SPIKES" then
        UpdateSpikesPanel()

        return
    end

    EnsureSortColumn()
    BuildList()
    UpdateHeader()
    UpdateNetInspector()
    UpdateRows()
    UpdateTableTopBar()
    UpdateGraph()
end

function BlizzTrackerProfiler:OnHistoryCleared()
    if win then win.inspectedPrefix = nil end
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
    local h = GetGraphHeight()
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
                local inset = (row.profBtn and row.profBtn:IsShown()) and (SWATCH + 28) or (SWATCH + 6)
                PlaceCells(row, row.cells, widths, inset)
                row.layoutMode = mode
                row.layoutWidth = tableWidth
                row.layoutInset = inset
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
    if win == nil then return end
    if win.rowBar then
        win.rowOffset = 0
    elseif win.rowScroll and FauxScrollFrame_OnVerticalScroll then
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
    win.table:EnableMouseWheel(true)
    win.table:SetScript(
        "OnMouseWheel",
        function(_, delta)
            if ScrollFrameTemplate_OnMouseWheel then ScrollFrameTemplate_OnMouseWheel(win.rowScroll, delta) end
        end
    )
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

                ScrollToTop()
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

local function ApplyReportPopupDesign()
    if reportPopup == nil then return end
    local palette = BlizzTrackerProfiler:GetDesignPalette()
    if palette then
        SetColorTable(reportPopup.bg, palette.window)
        SetColorTable(reportPopup.scrollBg, palette.plot)
        PaintBorderEdges(reportPopup.edges, palette.accent, true)
        reportPopup.title:SetTextColor(palette.title[1], palette.title[2], palette.title[3], 1)
        reportPopup.hint:SetTextColor(palette.muted[1], palette.muted[2], palette.muted[3], 1)
    else
        SetColor(reportPopup.bg, 0.05, 0.05, 0.07, 0.96)
        SetColor(reportPopup.scrollBg, 0, 0, 0, 0.45)
        PaintBorderEdges(reportPopup.edges, {1, 0.82, 0, 0.55}, true)
        reportPopup.title:SetTextColor(1, 0.82, 0, 1)
        reportPopup.hint:SetTextColor(0.6, 0.6, 0.6, 1)
    end
end

local function SetReportScrollOffset(scroll, value)
    if scroll == nil then return end
    local sb = scroll.ScrollBar or (scroll.GetName and scroll:GetName() and _G[scroll:GetName() .. "ScrollBar"])
    if sb and sb.SetValue then
        sb:SetValue(value)
    elseif scroll.SetVerticalScroll then
        scroll:SetVerticalScroll(value)
    end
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
    if win.netInspector then
        if modern then
            SetColorTable(win.netInspector.bg, palette.header)
            SetColorTable(win.netInspector.topLine, palette.accent, 0.5)
            win.netInspector.col1Head:SetTextColor(palette.title[1], palette.title[2], palette.title[3], 1)
            win.netInspector.col2Head:SetTextColor(palette.title[1], palette.title[2], palette.title[3], 1)
            win.netInspector.col3Head:SetTextColor(palette.title[1], palette.title[2], palette.title[3], 1)
        else
            SetColor(win.netInspector.bg, 0.04, 0.04, 0.06, 0.92)
            SetColor(win.netInspector.topLine, 1, 0.82, 0, 0.45)
            win.netInspector.col1Head:SetTextColor(1, 0.82, 0, 1)
            win.netInspector.col2Head:SetTextColor(1, 0.82, 0, 1)
            win.netInspector.col3Head:SetTextColor(1, 0.82, 0, 1)
        end
    end

    if win.spikesPanel then
        if modern then
            SetColorTable(win.spikesCardBg, palette.panel)
            PaintBorderEdges(win.spikesCardBorder, palette.border, true)
            SetColorTable(win.spikesHeadBg, palette.header)
            SetColorTable(win.spikesHeadLine, palette.divider)
            win.spikesTitle:SetTextColor(palette.title[1], palette.title[2], palette.title[3], 1)
            win.spikesHint:SetTextColor(palette.muted[1], palette.muted[2], palette.muted[3], 1)
            win.spikesEmpty:SetTextColor(palette.muted[1], palette.muted[2], palette.muted[3], 1)
            SetColorTable(win.eventCardBg, palette.panel)
            PaintBorderEdges(win.eventCardBorder, palette.border, true)
            SetColorTable(win.eventHeadBg, palette.header)
            SetColorTable(win.eventHeadLine, palette.divider)
            win.eventTitle:SetTextColor(palette.title[1], palette.title[2], palette.title[3], 1)
            win.eventEmpty:SetTextColor(palette.muted[1], palette.muted[2], palette.muted[3], 1)
            for _, r in ipairs(win.spikeRows or {}) do
                SetColorTable(r.hover, palette.rowHover)
            end
        else
            SetColor(win.spikesCardBg, 0, 0, 0, 0.35)
            PaintBorderEdges(win.spikesCardBorder, {1, 1, 1, 0.12}, true)
            SetColor(win.spikesHeadBg, 0, 0, 0, 0.25)
            SetColor(win.spikesHeadLine, 1, 1, 1, 0.1)
            win.spikesTitle:SetTextColor(1, 0.82, 0, 1)
            win.spikesHint:SetTextColor(0.65, 0.65, 0.65, 1)
            win.spikesEmpty:SetTextColor(0.55, 0.55, 0.55, 1)
            SetColor(win.eventCardBg, 0, 0, 0, 0.35)
            PaintBorderEdges(win.eventCardBorder, {1, 1, 1, 0.12}, true)
            SetColor(win.eventHeadBg, 0, 0, 0, 0.25)
            SetColor(win.eventHeadLine, 1, 1, 1, 0.1)
            win.eventTitle:SetTextColor(1, 0.82, 0, 1)
            win.eventEmpty:SetTextColor(0.55, 0.55, 0.55, 1)
            for _, r in ipairs(win.spikeRows or {}) do
                SetColor(r.hover, 1, 1, 1, 0.08)
            end
        end
    end

    ApplyReportPopupDesign()

    for _, button in ipairs(win.styledButtons or {}) do
        PaintStyledButton(button)
    end

    for i, row in ipairs(win.rows or {}) do
        StyleRow(row, i)
    end

    UpdateHeader()
    UpdateControls()
end

local function CreateNetInspector()
    local panel = CreateFrame("Frame", nil, win.tableCard)
    panel:SetPoint("BOTTOMLEFT", win.tableCard, "BOTTOMLEFT", 1, 1)
    panel:SetPoint("BOTTOMRIGHT", win.tableCard, "BOTTOMRIGHT", -1, 1)
    panel:SetHeight(NET_INSPECTOR_HEIGHT)
    panel.bg = panel:CreateTexture(nil, "BACKGROUND")
    panel.bg:SetAllPoints(panel)
    panel.topLine = panel:CreateTexture(nil, "BORDER")
    panel.topLine:SetHeight(1)
    panel.topLine:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    panel.topLine:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, 0)
    panel.title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    panel.title:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -6)
    panel.title:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -32, -6)
    panel.title:SetJustifyH("LEFT")
    panel.title:SetWordWrap(false)
    panel.close = CreateStyledButton(panel, 18, 22, nil, nil, function() SetInspectedPrefix(nil) end, {["subtle"] = true, ["padding"] = 6})
    panel.close:SetText("X")
    panel.close:SetWidth(22)
    panel.close:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -4, -3)

    local function MakeCol(headKey)
        local head = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        head:SetJustifyH("LEFT")
        head:SetText(BlizzTrackerProfiler:Trans(headKey))
        local body = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        body:SetJustifyH("LEFT")
        body:SetJustifyV("TOP")
        body:SetWordWrap(false)

        return head, body
    end

    local h1, b1 = MakeCol("LID_INSPECT_OPCODES")
    local h2, b2 = MakeCol("LID_INSPECT_CHANNELS")
    local h3, b3 = MakeCol("LID_INSPECT_RECENT")
    panel.col1Head, panel.col1Body = h1, b1
    panel.col2Head, panel.col2Body = h2, b2
    panel.col3Head, panel.col3Body = h3, b3
    local function LayoutCols()
        local w = math.max(300, (panel:GetWidth() or 860) - 24)
        local w1 = math.floor(w * 0.30)
        local w2 = math.floor(w * 0.28)
        local w3 = math.max(120, w - w1 - w2 - 16)
        h1:ClearAllPoints()
        h1:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -24)
        h1:SetWidth(w1)
        b1:ClearAllPoints()
        b1:SetPoint("TOPLEFT", h1, "BOTTOMLEFT", 0, -4)
        b1:SetSize(w1, NET_INSPECTOR_HEIGHT - 44)
        h2:ClearAllPoints()
        h2:SetPoint("TOPLEFT", panel, "TOPLEFT", 16 + w1, -24)
        h2:SetWidth(w2)
        b2:ClearAllPoints()
        b2:SetPoint("TOPLEFT", h2, "BOTTOMLEFT", 0, -4)
        b2:SetSize(w2, NET_INSPECTOR_HEIGHT - 44)
        h3:ClearAllPoints()
        h3:SetPoint("TOPLEFT", panel, "TOPLEFT", 24 + w1 + w2, -24)
        h3:SetWidth(w3)
        b3:ClearAllPoints()
        b3:SetPoint("TOPLEFT", h3, "BOTTOMLEFT", 0, -4)
        b3:SetSize(w3, NET_INSPECTOR_HEIGHT - 44)
    end

    panel:SetScript("OnSizeChanged", LayoutCols)
    LayoutCols()
    panel:Hide()
    win.netInspector = panel
end

local function CreateSpikesPanel()
    local panel = CreateFrame("Frame", nil, win.body)
    panel:SetPoint("TOPLEFT", win.topBar, "BOTTOMLEFT", 0, -GAP)
    panel:SetPoint("BOTTOMRIGHT", win.body, "BOTTOMRIGHT", 0, 0)
    panel:Hide()
    win.spikesPanel = panel

    local spikeCard = CreateFrame("Frame", nil, panel)
    spikeCard:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    spikeCard:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, 0)
    spikeCard:SetHeight(240)
    if spikeCard.SetClipsChildren then spikeCard:SetClipsChildren(true) end
    win.spikesCard = spikeCard
    win.spikesCardBg = spikeCard:CreateTexture(nil, "BACKGROUND")
    win.spikesCardBg:SetAllPoints(spikeCard)
    win.spikesCardBorder = CreateBorderEdges(spikeCard, "BORDER", 2)

    local sHead = CreateFrame("Frame", nil, spikeCard)
    sHead:SetPoint("TOPLEFT", spikeCard, "TOPLEFT", 1, -1)
    sHead:SetPoint("TOPRIGHT", spikeCard, "TOPRIGHT", -1, -1)
    sHead:SetHeight(TABLE_TOP_HEIGHT)
    win.spikesHeadBg = sHead:CreateTexture(nil, "BACKGROUND")
    win.spikesHeadBg:SetAllPoints(sHead)
    win.spikesHeadLine = sHead:CreateTexture(nil, "BORDER")
    win.spikesHeadLine:SetHeight(1)
    win.spikesHeadLine:SetPoint("BOTTOMLEFT", sHead, "BOTTOMLEFT", 0, 0)
    win.spikesHeadLine:SetPoint("BOTTOMRIGHT", sHead, "BOTTOMRIGHT", 0, 0)
    win.spikesTitle = sHead:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    win.spikesTitle:SetPoint("LEFT", sHead, "LEFT", 8, 0)
    win.spikesHint = sHead:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    win.spikesHint:SetPoint("RIGHT", sHead, "RIGHT", -8, 0)
    win.spikesHint:SetText(BlizzTrackerProfiler:Trans("LID_SPIKES_HINT"))

    win.spikesEmpty = spikeCard:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    win.spikesEmpty:SetPoint("CENTER", spikeCard, "CENTER", 0, -10)
    win.spikesEmpty:SetText(BlizzTrackerProfiler:Trans("LID_SPIKES_EMPTY"))

    win.spikeRows = {}
    for i = 1, MAX_SPIKE_ROWS do
        local row = CreateFrame("Button", nil, spikeCard)
        row:SetHeight(SPIKE_ROW_HEIGHT)
        row:SetPoint("TOPLEFT", sHead, "BOTTOMLEFT", 4, -2 - (i - 1) * SPIKE_ROW_HEIGHT)
        row:SetPoint("TOPRIGHT", sHead, "BOTTOMRIGHT", -4, -2 - (i - 1) * SPIKE_ROW_HEIGHT)
        row.hover = row:CreateTexture(nil, "HIGHLIGHT")
        row.hover:SetAllPoints(row)
        SetColor(row.hover, 0.36, 0.78, 0.98, 0.12)
        row.timeText = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        row.timeText:SetPoint("LEFT", row, "LEFT", 4, 0)
        row.timeText:SetWidth(60)
        row.timeText:SetJustifyH("LEFT")
        row.kindText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.kindText:SetPoint("LEFT", row.timeText, "RIGHT", 6, 0)
        row.kindText:SetWidth(42)
        row.kindText:SetJustifyH("LEFT")
        row.targetText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.targetText:SetPoint("LEFT", row.kindText, "RIGHT", 6, 0)
        row.targetText:SetWidth(210)
        row.targetText:SetJustifyH("LEFT")
        row.targetText:SetWordWrap(false)
        row.detailText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.detailText:SetPoint("LEFT", row.targetText, "RIGHT", 8, 0)
        row.detailText:SetWidth(150)
        row.detailText:SetJustifyH("LEFT")
        row.detailText:SetWordWrap(false)
        row.ctxText = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        row.ctxText:SetPoint("LEFT", row.detailText, "RIGHT", 8, 0)
        row.ctxText:SetPoint("RIGHT", row, "RIGHT", -4, 0)
        row.ctxText:SetJustifyH("LEFT")
        row.ctxText:SetWordWrap(false)
        row:SetScript("OnClick", function(sel)
            local sp = sel.spike
            if sp == nil then return end
            if sp.kind == "NET" then
                BlizzTrackerProfiler:Set("MODE", "NET")
                local g = GetGraphed("NET")
                if g[sp.key] == nil then ToggleGraphed(sp.key) end
                win.inspectedPrefix = sp.key
            elseif sp.kind == "RAM" then
                BlizzTrackerProfiler:Set("MODE", "MEM")
                BlizzTrackerProfiler:Set("RAMMODE", "RATE")
                local g = GetGraphed("MEM")
                if g[sp.key] == nil then ToggleGraphed(sp.key) end
            elseif sp.kind == "CPU" then
                BlizzTrackerProfiler:Set("MODE", "CPU")
                local g = GetGraphed("CPU")
                if g[sp.key] == nil then ToggleGraphed(sp.key) end
            else
                BlizzTrackerProfiler:Set("MODE", "MEM")
            end

            ScrollToTop()
            BlizzTrackerProfiler:RefreshWindow()
        end)

        row:Hide()
        win.spikeRows[i] = row
    end

    local eventCard = CreateFrame("Frame", nil, panel)
    eventCard:SetPoint("TOPLEFT", spikeCard, "BOTTOMLEFT", 0, -GAP)
    eventCard:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 0)
    if eventCard.SetClipsChildren then eventCard:SetClipsChildren(true) end
    win.eventCard = eventCard
    win.eventCardBg = eventCard:CreateTexture(nil, "BACKGROUND")
    win.eventCardBg:SetAllPoints(eventCard)
    win.eventCardBorder = CreateBorderEdges(eventCard, "BORDER", 2)

    local eHead = CreateFrame("Frame", nil, eventCard)
    eHead:SetPoint("TOPLEFT", eventCard, "TOPLEFT", 1, -1)
    eHead:SetPoint("TOPRIGHT", eventCard, "TOPRIGHT", -1, -1)
    eHead:SetHeight(TABLE_TOP_HEIGHT)
    win.eventHeadBg = eHead:CreateTexture(nil, "BACKGROUND")
    win.eventHeadBg:SetAllPoints(eHead)
    win.eventHeadLine = eHead:CreateTexture(nil, "BORDER")
    win.eventHeadLine:SetHeight(1)
    win.eventHeadLine:SetPoint("BOTTOMLEFT", eHead, "BOTTOMLEFT", 0, 0)
    win.eventHeadLine:SetPoint("BOTTOMRIGHT", eHead, "BOTTOMRIGHT", 0, 0)
    win.eventTitle = eHead:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    win.eventTitle:SetPoint("LEFT", eHead, "LEFT", 8, 0)
    win.eventTitle:SetText(BlizzTrackerProfiler:Trans("LID_EVENTMON_TITLE"))
    win.eventMonBtn = CreateStyledButton(
        eHead,
        20,
        112,
        "LID_EVENTMONITOR",
        "LID_EVENTMONITOR_TT",
        function()
            local nextVal = not BlizzTrackerProfiler:Get("EVENTMONITOR")
            BlizzTrackerProfiler:Set("EVENTMONITOR", nextVal)
            BlizzTrackerProfiler:ApplyEventMonitor()
            if BlizzTrackerProfiler.SyncEventMonitorControl then BlizzTrackerProfiler:SyncEventMonitorControl(nextVal) end
            BlizzTrackerProfiler:RefreshWindow()
        end,
        {["accentBar"] = true, ["padding"] = 16}
    )
    win.eventMonBtn:SetPoint("RIGHT", eHead, "RIGHT", -6, 0)

    win.eventEmpty = eventCard:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    win.eventEmpty:SetPoint("CENTER", eventCard, "CENTER", 0, -10)
    win.eventRows = {}
    for i = 1, MAX_EVENT_ROWS do
        local row = CreateFrame("Frame", nil, eventCard)
        row:SetHeight(SPIKE_ROW_HEIGHT)
        row:SetPoint("TOPLEFT", eHead, "BOTTOMLEFT", 8, -2 - (i - 1) * SPIKE_ROW_HEIGHT)
        row:SetPoint("TOPRIGHT", eHead, "BOTTOMRIGHT", -8, -2 - (i - 1) * SPIKE_ROW_HEIGHT)
        row.nameText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.nameText:SetPoint("LEFT", row, "LEFT", 0, 0)
        row.nameText:SetPoint("RIGHT", row, "RIGHT", -160, 0)
        row.nameText:SetJustifyH("LEFT")
        row.nameText:SetWordWrap(false)
        row.rateText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.rateText:SetPoint("RIGHT", row, "RIGHT", -80, 0)
        row.rateText:SetWidth(70)
        row.rateText:SetJustifyH("RIGHT")
        row.totalText = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        row.totalText:SetPoint("RIGHT", row, "RIGHT", 0, 0)
        row.totalText:SetWidth(70)
        row.totalText:SetJustifyH("RIGHT")
        row:Hide()
        win.eventRows[i] = row
    end

    panel:SetScript("OnSizeChanged", function(sel)
        local h = sel:GetHeight() or 400
        spikeCard:SetHeight(math.max(150, math.floor(h * 0.56)))
        UpdateSpikesPanel()
    end)
end

function BlizzTrackerProfiler:ShowReportPopup()
    if reportPopup == nil then
        local pop = CreateFrame("Frame", "BlizzTrackerProfilerReportPopup", UIParent)
        pop:SetSize(640, 440)
        pop:SetPoint("CENTER")
        pop:SetFrameStrata("DIALOG")
        pop:SetToplevel(true)
        pop:EnableMouse(true)
        pop:SetMovable(true)
        pop:RegisterForDrag("LeftButton")
        pop:SetScript("OnDragStart", pop.StartMoving)
        pop:SetScript("OnDragStop", pop.StopMovingOrSizing)
        if pop.SetClampedToScreen then pop:SetClampedToScreen(true) end
        pop.bg = pop:CreateTexture(nil, "BACKGROUND")
        pop.bg:SetAllPoints(pop)
        pop.edges = CreateBorderEdges(pop, "BORDER", 2)
        pop.title = pop:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        pop.title:SetPoint("TOPLEFT", pop, "TOPLEFT", 12, -10)
        pop.title:SetText(BlizzTrackerProfiler:Trans("LID_REPORT_TITLE"))
        pop.hint = pop:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        pop.hint:SetPoint("TOPRIGHT", pop, "TOPRIGHT", -14, -12)
        pop.hint:SetText(BlizzTrackerProfiler:Trans("LID_REPORT_HINT"))

        local scroll = CreateFrame("ScrollFrame", "BlizzTrackerProfilerReportScroll", pop, BlizzTrackerProfiler:CheckTemplates("UIPanelScrollFrameTemplate") and "UIPanelScrollFrameTemplate" or nil)
        scroll:SetPoint("TOPLEFT", pop, "TOPLEFT", 12, -32)
        scroll:SetPoint("BOTTOMRIGHT", pop, "BOTTOMRIGHT", -32, 40)
        pop.scrollBg = pop:CreateTexture(nil, "BACKGROUND", nil, 1)
        pop.scrollBg:SetPoint("TOPLEFT", scroll, "TOPLEFT", -4, 4)
        pop.scrollBg:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", 4, -4)
        scroll:EnableMouseWheel(true)
        scroll:SetScript("OnMouseWheel", function(sel, delta)
            local cur = sel.GetVerticalScroll and sel:GetVerticalScroll() or 0
            local maxScroll = sel.GetVerticalScrollRange and sel:GetVerticalScrollRange() or 0
            local nextScroll = math.max(0, math.min(maxScroll, cur - delta * 36))
            SetReportScrollOffset(sel, nextScroll)
        end)

        local box = CreateFrame("EditBox", "BlizzTrackerProfilerReportBox", scroll)
        box:SetMultiLine(true)
        box:SetAutoFocus(false)
        box:SetFontObject("ChatFontNormal")
        box:SetWidth(580)
        box:SetScript("OnEscapePressed", function() pop:Hide() end)
        box:SetScript("OnTextChanged", function()
            if scroll.UpdateScrollChildRect then scroll:UpdateScrollChildRect() end
        end)

        scroll:SetScrollChild(box)
        pop.scroll = scroll
        pop.box = box

        local refreshBtn = CreateStyledButton(pop, 22, 92, "LID_REPORT_REFRESH", nil, function()
            box:SetText(BlizzTrackerProfiler:BuildReport())
            SetReportScrollOffset(scroll, 0)
            box:SetFocus()
            box:HighlightText()
        end)
        refreshBtn:SetPoint("BOTTOMLEFT", pop, "BOTTOMLEFT", 12, 10)

        local closeBtn = CreateStyledButton(pop, 22, 80, nil, nil, function() pop:Hide() end)
        closeBtn:SetText(CLOSE or "Close")
        FitButtonWidth(closeBtn, 80, 18)
        closeBtn:SetPoint("BOTTOMRIGHT", pop, "BOTTOMRIGHT", -12, 10)

        if not BlizzTrackerProfiler:IsGamepadUI() and UISpecialFrames and not tContains(UISpecialFrames, "BlizzTrackerProfilerReportPopup") then
            tinsert(UISpecialFrames, "BlizzTrackerProfilerReportPopup")
        end

        reportPopup = pop
    end

    ApplyReportPopupDesign()
    reportPopup.box:SetText(BlizzTrackerProfiler:BuildReport())
    SetReportScrollOffset(reportPopup.scroll, 0)
    reportPopup:Show()
    reportPopup:Raise()
    reportPopup.box:SetFocus()
    reportPopup.box:HighlightText()
end

function BlizzTrackerProfiler:InitWindow()
    if win then return end
    local savedW = tonumber(BlizzTrackerProfiler:GV(BTPTAB, "WINDOWWIDTH", DEFAULT_WIDTH)) or DEFAULT_WIDTH
    local savedH = tonumber(BlizzTrackerProfiler:GV(BTPTAB, "WINDOWHEIGHT", DEFAULT_HEIGHT)) or DEFAULT_HEIGHT
    win = BlizzTrackerProfiler:CreateUIWindow({
        ["name"] = "BlizzTrackerProfilerWindow",
        ["pTab"] = {"CENTER"},
        ["width"] = math.max(MIN_WIDTH, savedW),
        ["height"] = math.max(MIN_HEIGHT, savedH),
        ["minWidth"] = MIN_WIDTH,
        ["minHeight"] = MIN_HEIGHT,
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
            {["accentBar"] = true, ["padding"] = 18}
        )

        if prevTab then
            tab:SetPoint("LEFT", prevTab, "RIGHT", 4, 0)
        else
            tab:SetPoint("LEFT", win.topBar, "LEFT", 0, 0)
        end

        win.modeTabs[modeKey] = tab
        prevTab = tab
    end

    win.settings = CreateStyledButton(win.topBar, 24, 74, "LID_SETTINGS", nil, function() BlizzTrackerProfiler:ToggleSettings() end, {["padding"] = 16})
    win.settings:SetPoint("RIGHT", win.topBar, "RIGHT", 0, 0)

    win.resetData = CreateStyledButton(win.topBar, 24, 92, "LID_RESETDATA", "LID_RESETDATA_TT", function() BlizzTrackerProfiler:ClearHistory() end, {["padding"] = 16})
    win.resetData:SetPoint("RIGHT", win.settings, "LEFT", -4, 0)

    win.pause = CreateStyledButton(win.topBar, 24, 68, "LID_PAUSE", "LID_PAUSE_TT", function() BlizzTrackerProfiler:SetPaused(not BlizzTrackerProfiler.Data.paused) end, {["accentBar"] = true, ["padding"] = 16})
    win.pause:SetPoint("RIGHT", win.resetData, "LEFT", -4, 0)

    win.reportBtn = CreateStyledButton(win.topBar, 24, 62, "LID_REPORT", "LID_REPORT_TT", function() BlizzTrackerProfiler:ShowReportPopup() end, {["padding"] = 14})
    win.reportBtn:SetPoint("RIGHT", win.pause, "LEFT", -4, 0)

    win.markBtn = CreateStyledButton(win.topBar, 24, 52, "LID_MARK", "LID_MARK_TT", function() BlizzTrackerProfiler:AddManualMarker() end, {["padding"] = 14})
    win.markBtn:SetPoint("RIGHT", win.reportBtn, "LEFT", -4, 0)

    local graphHeight = GetGraphHeight()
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
        90,
        "LID_DESELECTLINES",
        "LID_DESELECTLINES_TT",
        function()
            BTPTAB[CurrentMode() == "NET" and "GRAPHED_NET" or "GRAPHED"] = {}
            BlizzTrackerProfiler:RefreshWindow()
        end,
        {["subtle"] = true, ["padding"] = 14}
    )
    win.clearLines:SetPoint("RIGHT", win.graphHeader, "RIGHT", -6, 0)

    win.total = CreateStyledButton(
        win.graphHeader,
        20,
        52,
        "LID_TOTAL_SHORT",
        "LID_TOTAL_TT",
        function()
            BlizzTrackerProfiler:Set("SHOWTOTAL", not BlizzTrackerProfiler:Get("SHOWTOTAL"))
            BlizzTrackerProfiler:RefreshWindow()
        end,
        {["accentBar"] = true, ["padding"] = 14}
    )
    win.total:SetPoint("RIGHT", win.clearLines, "LEFT", -4, 0)

    win.zoomBtns = {}
    local rightAnchor = win.total
    for i = #TIMEWINDOWS, 1, -1 do
        local entry = TIMEWINDOWS[i]
        local zBtn = CreateStyledButton(
            win.graphHeader,
            20,
            30,
            entry.label,
            "LID_WINDOW_TT",
            function()
                BlizzTrackerProfiler:Set("TIMEWINDOW", entry.sec)
                BlizzTrackerProfiler:RefreshWindow()
            end,
            {["accentBar"] = true, ["subtle"] = true, ["padding"] = 10}
        )

        zBtn:SetPoint("RIGHT", rightAnchor, "LEFT", i == #TIMEWINDOWS and -8 or -2, 0)
        win.zoomBtns[entry.sec] = zBtn
        rightAnchor = zBtn
    end

    win.zoomFirst = rightAnchor

    win.cpuOptBar = CreateFrame("Frame", nil, win.graphHeader)
    win.cpuOptBar:SetPoint("TOPLEFT", win.graphHeader, "TOPLEFT", 6, 0)
    win.cpuOptBar:SetPoint("BOTTOMLEFT", win.graphHeader, "BOTTOMLEFT", 6, 0)
    win.cpuOptBar:SetWidth(140)
    win.cpuFpsBtn = CreateStyledButton(
        win.cpuOptBar,
        20,
        50,
        "LID_CPU_FPSLINE",
        "LID_CPU_FPSLINE_TT",
        function()
            BlizzTrackerProfiler:Set("CPUFPSLINE", not BlizzTrackerProfiler:Get("CPUFPSLINE"))
            BlizzTrackerProfiler:RefreshWindow()
        end,
        {["accentBar"] = true, ["subtle"] = true, ["padding"] = 12}
    )
    win.cpuFpsBtn:SetPoint("LEFT", win.cpuOptBar, "LEFT", 0, 0)
    win.cpuFrameBtn = CreateStyledButton(
        win.cpuOptBar,
        20,
        52,
        "LID_CPU_FRAME",
        "LID_CPU_FRAME_TT",
        function()
            BlizzTrackerProfiler:Set("CPUFRAME", not BlizzTrackerProfiler:Get("CPUFRAME"))
            BlizzTrackerProfiler:RefreshWindow()
        end,
        {["accentBar"] = true, ["subtle"] = true, ["padding"] = 12}
    )
    win.cpuFrameBtn:SetPoint("LEFT", win.cpuFpsBtn, "RIGHT", 4, 0)

    win.ramOptBar = CreateFrame("Frame", nil, win.graphHeader)
    win.ramOptBar:SetPoint("TOPLEFT", win.graphHeader, "TOPLEFT", 6, 0)
    win.ramOptBar:SetPoint("BOTTOMLEFT", win.graphHeader, "BOTTOMLEFT", 6, 0)
    win.ramOptBar:SetWidth(110)
    win.ramAbsBtn = CreateStyledButton(
        win.ramOptBar,
        20,
        40,
        "LID_RAM_ABS",
        "LID_RAM_ABS_TT",
        function()
            BlizzTrackerProfiler:Set("RAMMODE", "ABS")
            BlizzTrackerProfiler:RefreshWindow()
        end,
        {["accentBar"] = true, ["padding"] = 12}
    )
    win.ramAbsBtn:SetPoint("LEFT", win.ramOptBar, "LEFT", 0, 0)
    win.ramRateBtn = CreateStyledButton(
        win.ramOptBar,
        20,
        46,
        "LID_COL_MEMRATE",
        "LID_RAM_RATE_TT",
        function()
            BlizzTrackerProfiler:Set("RAMMODE", "RATE")
            BlizzTrackerProfiler:RefreshWindow()
        end,
        {["accentBar"] = true, ["padding"] = 12}
    )
    win.ramRateBtn:SetPoint("LEFT", win.ramAbsBtn, "RIGHT", 4, 0)
    win.ramOptBar:Hide()

    win.markerLegend = win.graphHeader:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    win.markerLegend:SetPoint("LEFT", win.cpuFrameBtn, "RIGHT", 8, 0)
    win.markerLegend:SetPoint("RIGHT", win.zoomFirst, "LEFT", -8, 0)
    win.markerLegend:SetJustifyH("LEFT")
    win.markerLegend:SetWordWrap(false)

    win.netDirBar = CreateFrame("Frame", nil, win.graphHeader)
    win.netDirBar:SetPoint("TOPLEFT", win.graphHeader, "TOPLEFT", 6, 0)
    win.netDirBar:SetPoint("BOTTOMRIGHT", win.zoomFirst, "BOTTOMLEFT", -8, 0)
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
            {["accentBar"] = true, ["padding"] = 14}
        )

        if prevDir then
            btn:SetPoint("LEFT", prevDir, "RIGHT", 3, 0)
        else
            btn:SetPoint("LEFT", win.netDirBar, "LEFT", 0, 0)
        end

        win.netDirTabs[dirKey] = btn
        prevDir = btn
    end

    win.netUnitBtn = CreateStyledButton(
        win.netDirBar,
        20,
        46,
        "LID_AXISNET",
        "LID_NETUNIT_TT",
        function()
            local nextUnit = BlizzTrackerProfiler:Get("NETUNIT") == "BYTES" and "MSG" or "BYTES"
            BlizzTrackerProfiler:Set("NETUNIT", nextUnit)
            BlizzTrackerProfiler:RefreshWindow()
        end,
        {["accentBar"] = true, ["subtle"] = true, ["padding"] = 14}
    )
    win.netUnitBtn:SetPoint("LEFT", prevDir, "RIGHT", 6, 0)

    win.netSplitHint = win.netDirBar:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    win.netSplitHint:SetPoint("LEFT", win.netUnitBtn, "RIGHT", 8, 0)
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
        elseif key == APP_FRAME_KEY then
            BlizzTrackerProfiler:Set("CPUFRAME", false)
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
    CreateNetInspector()
    CreateSpikesPanel()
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
    win.runtime = win.statusBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.runtime:SetPoint("RIGHT", win.statusBar, "RIGHT", -32, 0)
    win.runtime:SetJustifyH("RIGHT")
    win.runtime:SetWordWrap(false)
    win.status = win.statusBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.status:SetPoint("LEFT", win.statusBar, "LEFT", 10, 0)
    win.status:SetPoint("RIGHT", win.runtime, "LEFT", -12, 0)
    win.status:SetJustifyH("LEFT")
    win.status:SetWordWrap(false)
    if win.grip then win.grip:SetFrameLevel(win.statusBar:GetFrameLevel() + 10) end
    BlizzTrackerProfiler:ApplyWindowDesign()
    win:HookScript("OnShow", function()
        if not BlizzTrackerProfiler:Get("BACKGROUND") and not BlizzTrackerProfiler.Data.paused then
            BlizzTrackerProfiler:ResetSampleClocks()
        end

        BlizzTrackerProfiler:RefreshWindow()
    end)
    win:HookScript("OnHide", function() FinishResize(false) end)
end

function BlizzTrackerProfiler:ToggleWindow()
    BlizzTrackerProfiler:InitWindow()
    win:Toggle()
end
