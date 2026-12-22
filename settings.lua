local _, BlizzTrackerProfiler = ...
BlizzTrackerProfiler:SetAddonOutput()
local btp_settings = nil
local whatsNew = nil
local whatsNewPending = false
local designControl = nil
local eventMonitorControl = nil
local DEFAULT_WIDTH = 580
local DEFAULT_HEIGHT = 520
local MIN_WIDTH = 510
local MIN_HEIGHT = 260
local NAV_WIDTH = 150
local ADDED = "2026-11-28"
local ADDED_MODERN = "2026-12-22"
local function GetCollapsed(key)
    if key == nil then return nil end
    if type(BTPTAB["COLLAPSED"]) ~= "table" then return nil end

    return BTPTAB["COLLAPSED"][key]
end

local function SetCollapsed(key, collapsed)
    if key == nil then return end
    if type(BTPTAB["COLLAPSED"]) ~= "table" then BTPTAB["COLLAPSED"] = {} end
    if collapsed then
        BTPTAB["COLLAPSED"][key] = true
    else
        BTPTAB["COLLAPSED"][key] = nil
    end
end

local function AddToggle(key, label, tooltip, onChange, added)
    return btp_settings:AddCheckbox({
        ["label"] = label,
        ["tooltip"] = tooltip,
        ["search"] = key,
        ["added"] = added or ADDED,
        ["value"] = BlizzTrackerProfiler:Get(key),
        ["func"] = function(value)
            BlizzTrackerProfiler:Set(key, value)
            if onChange then onChange(value) end
            BlizzTrackerProfiler:RefreshWindow()
        end
    })
end

local function AddValueSlider(key, label, vmin, vmax, step, decimals, onChange)
    btp_settings:AddSlider({
        ["label"] = label,
        ["search"] = key,
        ["added"] = ADDED,
        ["value"] = BlizzTrackerProfiler:Get(key),
        ["min"] = vmin,
        ["max"] = vmax,
        ["step"] = step,
        ["decimals"] = decimals,
        ["func"] = function(value)
            if value == nil or value == BlizzTrackerProfiler:Get(key) then return end
            BlizzTrackerProfiler:Set(key, value)
            if onChange then onChange(value) end
        end
    })
end

function BlizzTrackerProfiler:SyncDesignControl(value)
    if designControl and designControl.SetValue then designControl:SetValue(value or BlizzTrackerProfiler:GetDesign()) end
end

function BlizzTrackerProfiler:SyncEventMonitorControl(value)
    if eventMonitorControl and eventMonitorControl.SetChecked then eventMonitorControl:SetChecked(value == true) end
end

function BlizzTrackerProfiler:TryShowWhatsNew()
    if whatsNew == nil then return end
    if InCombatLockdown and BlizzTrackerProfiler:CanAccessValue(InCombatLockdown()) and InCombatLockdown() == true then
        whatsNewPending = true

        return
    end

    whatsNewPending = false
    whatsNew:ShowIfNew()
end

function BlizzTrackerProfiler:FlushPendingWhatsNew()
    if whatsNewPending then BlizzTrackerProfiler:TryShowWhatsNew() end
end

function BlizzTrackerProfiler:InitSettings()
    if BTPTAB["MMBTN"] == nil then BTPTAB["MMBTN"] = true end
    if not BlizzTrackerProfiler:GV(BTPTAB, "NAVWIDENED", false) then
        local savedWidth = BlizzTrackerProfiler:GV(BTPTAB, "SETTINGSWIDTH", nil)
        if type(savedWidth) == "number" then BlizzTrackerProfiler:SV(BTPTAB, "SETTINGSWIDTH", savedWidth + NAV_WIDTH) end
        BlizzTrackerProfiler:SV(BTPTAB, "NAVWIDENED", true)
    end

    local title = format("|T%s:16:16:0:0|t BlizzTrackerProfiler v%s", BlizzTrackerProfiler:GetAddonIcon(), BlizzTrackerProfiler:GetVersion())
    btp_settings = BlizzTrackerProfiler:CreateUIWindow({
        ["name"] = "BlizzTrackerProfilerSettings",
        ["pTab"] = {"CENTER"},
        ["width"] = math.max(MIN_WIDTH, BlizzTrackerProfiler:GV(BTPTAB, "SETTINGSWIDTH", DEFAULT_WIDTH)),
        ["height"] = math.max(MIN_HEIGHT, BlizzTrackerProfiler:GV(BTPTAB, "SETTINGSHEIGHT", DEFAULT_HEIGHT)),
        ["minWidth"] = MIN_WIDTH,
        ["minHeight"] = MIN_HEIGHT,
        ["navigation"] = true,
        ["onResize"] = function(width, height)
            BlizzTrackerProfiler:SV(BTPTAB, "SETTINGSWIDTH", width)
            BlizzTrackerProfiler:SV(BTPTAB, "SETTINGSHEIGHT", height)
        end,
        ["getCollapsed"] = function(key) return GetCollapsed(key) end,
        ["setCollapsed"] = function(key, collapsed) SetCollapsed(key, collapsed) end,
        ["title"] = title
    })

    BTPTAB["WHATSNEW"] = BTPTAB["WHATSNEW"] or {}
    if BlizzTrackerProfiler.CreateUIWhatsNew then
        whatsNew = BlizzTrackerProfiler:CreateUIWhatsNew({
            ["name"] = "BlizzTrackerProfilerWhatsNew",
            ["title"] = title,
            ["db"] = BTPTAB["WHATSNEW"],
            ["since"] = ADDED_MODERN,
            ["getSettings"] = function() return btp_settings end
        })

        BlizzTrackerProfiler.WhatsNew = whatsNew
    end

    btp_settings:SuspendLayout()
    btp_settings:AddSearch()
    btp_settings:AddDiscordFooter("https://discord.gg/TqW9gHS84j")
    btp_settings:AddCategory({
        ["label"] = "LID_GENERAL",
        ["key"] = "GENERAL",
        ["search"] = "GENERAL"
    })

    designControl = btp_settings:AddDropdown({
        ["label"] = "LID_DESIGN",
        ["tooltip"] = "LID_DESIGN_TT",
        ["whatsNew"] = "LID_DESIGN_TT",
        ["search"] = "DESIGN MODERN MATERIAL FOREVER",
        ["added"] = ADDED_MODERN,
        ["value"] = BlizzTrackerProfiler:GetDesign(),
        ["choices"] = {
            {["value"] = "modern", ["label"] = "LID_DESIGNMODERN"},
            {["value"] = "materialdark", ["label"] = "LID_DESIGNMATERIALDARK"},
            {["value"] = "materiallight", ["label"] = "LID_DESIGNMATERIALLIGHT"},
            {["value"] = "forever", ["label"] = "LID_DESIGNFOREVER"},
        },
        ["func"] = function(value) BlizzTrackerProfiler:SetDesign(value) end
    })

    btp_settings:AddCheckbox({
        ["label"] = "LID_MMBTN",
        ["search"] = "MMBTN",
        ["added"] = ADDED,
        ["value"] = BTPTAB["MMBTN"],
        ["func"] = function(value)
            BTPTAB["MMBTN"] = value
            if value then
                BlizzTrackerProfiler:ShowMMBtn("BlizzTrackerProfiler")
            else
                BlizzTrackerProfiler:HideMMBtn("BlizzTrackerProfiler")
            end
        end
    })

    if AddonCompartmentFrame and AddonCompartmentFrame.RegisterAddon then
        btp_settings:AddCheckbox({
            ["label"] = "LID_ADDONCOMPARTMENT",
            ["search"] = "ADDONCOMPARTMENT",
            ["added"] = ADDED,
            ["value"] = BTPTAB["ADDONCOMPARTMENT"] ~= false,
            ["func"] = function(value)
                BTPTAB["ADDONCOMPARTMENT"] = value
                BlizzTrackerProfiler:SetAddonCompartmentEnabled("BlizzTrackerProfiler", value)
            end
        })
    end

    if whatsNew then whatsNew:AddSettingsCheckbox(btp_settings, ADDED_MODERN) end

    btp_settings:AddCategory({
        ["label"] = "LID_RECORDING",
        ["key"] = "RECORDING",
        ["search"] = "RECORDING"
    })

    AddToggle("BACKGROUND", "LID_BACKGROUND", "LID_BACKGROUND_TT", function(value)
        if value and not BlizzTrackerProfiler:IsWindowShown() and not BlizzTrackerProfiler.Data.paused then
            BlizzTrackerProfiler:ResetSampleClocks()
        end
    end)
    eventMonitorControl = AddToggle("EVENTMONITOR", "LID_EVENTMONITOR", "LID_EVENTMONITOR_TT", function() BlizzTrackerProfiler:ApplyEventMonitor() end, ADDED_MODERN)
    AddToggle("AUTOD4CAPTURE", "LID_AUTOD4CAPTURE", "LID_AUTOD4CAPTURE_TT", nil, ADDED_MODERN)
    AddValueSlider("INTERVAL", "LID_INTERVAL", 0.5, 10, 0.5, 1, function() BlizzTrackerProfiler:RestartTicker() end)
    AddValueSlider("MEMINTERVAL", "LID_MEMINTERVAL", 1, 60, 1, 0)
    AddValueSlider("HISTORY", "LID_HISTORY", 60, 1800, 60, 0, function() BlizzTrackerProfiler:ClearHistory() end)
    btp_settings:AddCategory({
        ["label"] = "LID_GRAPH",
        ["key"] = "GRAPH",
        ["search"] = "GRAPH"
    })

    AddValueSlider("GRAPHHEIGHT", "LID_GRAPHHEIGHT", 100, 400, 10, 0, function() BlizzTrackerProfiler:ApplyGraphHeight() end)
    btp_settings:AddCategory({
        ["label"] = "LID_MARKERS",
        ["key"] = "MARKERS",
        ["search"] = "MARKERS",
        ["level"] = 2
    })

    AddToggle("MK_COMBAT", "LID_MK_COMBAT")
    AddToggle("MK_MAP", "LID_MK_MAP")
    AddToggle("MK_ENCOUNTER", "LID_MK_ENCOUNTER")
    AddToggle("MK_LOADING", "LID_MK_LOADING")
    AddToggle("MK_ZONE", "LID_MK_ZONE", nil, nil, ADDED_MODERN)
    AddToggle("MK_GC", "LID_MK_GC", nil, nil, ADDED_MODERN)
    AddToggle("MK_SPIKE", "LID_MK_SPIKE", nil, nil, ADDED_MODERN)
    AddToggle("MK_MANUAL", "LID_MK_MANUAL", nil, nil, ADDED_MODERN)
    btp_settings:ResumeLayout()
end

function BlizzTrackerProfiler:ToggleSettings()
    if btp_settings == nil then return end
    btp_settings:Toggle()
end

function BlizzTrackerProfiler:InitMinimapButton()
    BTPTAB["MMBTNTAB"] = BTPTAB["MMBTNTAB"] or {}
    local icon = BlizzTrackerProfiler:GetAddonIcon()
    BlizzTrackerProfiler:CreateMinimapButton({
        ["name"] = "BlizzTrackerProfiler",
        ["icon"] = icon,
        ["dbtab"] = BTPTAB,
        ["vTT"] = {{format("|T%s:16:16:0:0|t BlizzTrackerProfiler", icon), "v" .. BlizzTrackerProfiler:GetVersion()}, {BlizzTrackerProfiler:Trans("LID_LEFTCLICK"), BlizzTrackerProfiler:Trans("LID_OPENPROFILER")}, {BlizzTrackerProfiler:Trans("LID_RIGHTCLICK"), BlizzTrackerProfiler:Trans("LID_OPENSETTINGS")}, {BlizzTrackerProfiler:Trans("LID_SHIFTRIGHTCLICK"), BlizzTrackerProfiler:Trans("LID_HIDEMINIMAPBUTTON")}},
        ["funcL"] = function() BlizzTrackerProfiler:ToggleWindow() end,
        ["funcR"] = function() BlizzTrackerProfiler:ToggleSettings() end,
        ["funcSR"] = function()
            BTPTAB["MMBTN"] = false
            BlizzTrackerProfiler:HideMMBtn("BlizzTrackerProfiler")
        end,
        ["addoncompEnabled"] = BTPTAB["ADDONCOMPARTMENT"] ~= false,
        ["dbkey"] = "MMBTN"
    })

    BlizzTrackerProfiler:AddSlash("btp", BlizzTrackerProfiler.ToggleWindow)
    BlizzTrackerProfiler:AddSlash("blizztrackerprofiler", BlizzTrackerProfiler.ToggleWindow)
end
