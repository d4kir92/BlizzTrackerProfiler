local _, BlizzTrackerProfiler = ...
local LEFT = 52
local BOTTOM = 16
local TOP = 18
local RIGHT = 8
local AXIS2 = 50
local LEGEND_WIDTH = 124
local LEGEND_LINE = 14
local LEGEND_SWATCH = 8
local GRIDLINES = 4
local XLABELS = 5
local DASH_LEN = 6
local GAP_LEN = 4
local DASH_PERIOD = DASH_LEN + GAP_LEN
local MAX_DASHES = 240
local NICE = {1, 2, 2.5, 5, 10}
local GraphMixin = {}
local function NiceCeil(value, minimum)
    minimum = (type(minimum) == "number" and minimum > 0) and minimum or 1
    if type(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then value = minimum end
    value = math.max(value, minimum)
    local pow = 10 ^ math.floor(math.log10(value))
    for _, m in ipairs(NICE) do
        if value <= m * pow + 1e-12 then return m * pow end
    end

    return 10 * pow
end

local function SetColor(texture, r, g, b, a)
    if texture.SetColorTexture then
        texture:SetColorTexture(r, g, b, a or 1)
    else
        texture:SetTexture(r, g, b, a or 1)
    end
end

function GraphMixin:GetLegendEntry(index)
    local entry = self.legend[index]
    if entry then return entry end
    entry = CreateFrame("Button", nil, self)
    entry:SetSize(LEGEND_WIDTH, LEGEND_LINE)
    entry:SetPoint("TOPRIGHT", self, "TOPRIGHT", -RIGHT, -2 - (index - 1) * LEGEND_LINE)
    entry:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    entry.swatch = entry:CreateTexture(nil, "OVERLAY")
    entry.swatch:SetSize(LEGEND_SWATCH, LEGEND_SWATCH)
    entry.swatch:SetPoint("LEFT", entry, "LEFT", 2, 0)
    entry.text = entry:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    entry.text:SetPoint("LEFT", entry.swatch, "RIGHT", 4, 0)
    entry.text:SetPoint("RIGHT", entry, "RIGHT", -2, 0)
    entry.text:SetJustifyH("LEFT")
    entry.text:SetWordWrap(false)
    entry:SetScript(
        "OnClick",
        function(sel)
            if sel.key and self.onLegendClick then self.onLegendClick(sel.key) end
        end
    )

    entry:SetScript(
        "OnEnter",
        function(sel)
            if sel.key == nil then return end
            GameTooltip:SetOwner(sel, "ANCHOR_LEFT")
            GameTooltip:AddLine(sel.label, sel.r, sel.g, sel.b)
            if self.legendTooltip then GameTooltip:AddLine(self.legendTooltip, 0.6, 0.6, 0.6, true) end
            GameTooltip:Show()
        end
    )

    entry:SetScript("OnLeave", function() GameTooltip:Hide() end)
    self.legend[index] = entry

    return entry
end

function GraphMixin:SetLegend(series, hint)
    self.legendSeries = series
    self.legendHintText = hint
    local slots = math.max(1, math.floor((self:GetHeight() - 4) / LEGEND_LINE))
    local count = #series
    local shown = count > slots and slots - 1 or count
    for i = 1, shown do
        local entry = self:GetLegendEntry(i)
        local s = series[i]
        local alpha = s.off and 0.35 or 1
        entry.key = s.key
        entry.label = s.label
        entry.r, entry.g, entry.b = s.color[1], s.color[2], s.color[3]
        SetColor(entry.swatch, s.color[1], s.color[2], s.color[3], alpha)
        entry.swatch:Show()
        entry.text:SetText(s.label)
        entry.text:SetTextColor(s.color[1], s.color[2], s.color[3], alpha)
        entry:Show()
    end

    local used = shown
    if count > shown then
        used = used + 1
        local entry = self:GetLegendEntry(used)
        entry.key = nil
        entry.swatch:Hide()
        entry.text:SetText("+" .. (count - shown))
        entry.text:SetTextColor(0.6, 0.6, 0.6, 1)
        entry:Show()
    end

    for i = used + 1, #self.legend do
        self.legend[i].key = nil
        self.legend[i]:Hide()
    end

    self.legendHint:ClearAllPoints()
    self.legendHint:SetPoint("TOPRIGHT", self, "TOPRIGHT", -RIGHT, -6 - used * LEGEND_LINE)
    self.legendHint:SetText(hint or "")
end

function GraphMixin:Acquire(poolName, factory)
    local pool = self[poolName]
    pool.used = pool.used + 1
    local obj = pool[pool.used]
    if obj == nil then
        obj = factory(self)
        pool[pool.used] = obj
    end

    obj:Show()

    return obj
end

function GraphMixin:ReleaseAll()
    for _, poolName in ipairs({"lines", "markers", "shades", "spikePins", "refLabels"}) do
        local pool = self[poolName]
        if pool then
            for i = 1, pool.used do
                pool[i]:Hide()
            end

            pool.used = 0
        end
    end
end

local function NewLine(g)
    return g.plot:CreateLine(nil, "ARTWORK")
end

local function NewMarker(g)
    local marker = g.plot:CreateTexture(nil, "OVERLAY")
    marker:SetWidth(1)

    return marker
end

local function NewShade(g)
    return g.plot:CreateTexture(nil, "BORDER")
end

local function NewSpikePin(g)
    local pin = g.plot:CreateTexture(nil, "OVERLAY", nil, 3)
    pin:SetSize(5, 5)

    return pin
end

local function NewRefLabel(g)
    local fs = g.plot:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetJustifyH("RIGHT")

    return fs
end

function GraphMixin:TimeToX(t)
    if self.tMax == self.tMin then return 0 end

    return (t - self.tMin) / (self.tMax - self.tMin) * self.plotWidth
end

function GraphMixin:XToTime(x)
    return self.tMin + x / math.max(1, self.plotWidth) * (self.tMax - self.tMin)
end

function GraphMixin:ValueToY(v, axis)
    return math.min(1, v / self.yMax[axis or 1]) * self.plotHeight
end

function GraphMixin:LayoutAxes()
    local dual = self.dual == true
    local top = self.topMargin or TOP
    local rightInset = LEGEND_WIDTH + RIGHT * 2 + (dual and AXIS2 or 0)
    local h = self:GetHeight() - top - BOTTOM
    local w = self:GetWidth() - LEFT - rightInset
    if self.layoutDual ~= dual or self.layoutTop ~= top then
        self.layoutDual = dual
        self.layoutTop = top
        self.rightInset = rightInset
        self.plot:ClearAllPoints()
        self.plot:SetPoint("TOPLEFT", self, "TOPLEFT", LEFT, -top)
        self.plot:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", -self.rightInset, BOTTOM)
        if not dual then
            for i = 0, GRIDLINES do
                self.ylabels2[i]:SetText("")
            end
        end
    end

    if self.layoutHeight ~= h then
        self.layoutHeight = h
        for i = 0, GRIDLINES do
            local y = h * i / GRIDLINES
            self.ylabels[i].grid:ClearAllPoints()
            self.ylabels[i].grid:SetPoint("BOTTOMLEFT", self.plot, "BOTTOMLEFT", 0, y)
            self.ylabels[i].grid:SetPoint("BOTTOMRIGHT", self.plot, "BOTTOMRIGHT", 0, y)
            self.ylabels[i]:ClearAllPoints()
            self.ylabels[i]:SetPoint("RIGHT", self.plot, "BOTTOMLEFT", -4, y)
            self.ylabels2[i]:ClearAllPoints()
            self.ylabels2[i]:SetPoint("LEFT", self.plot, "BOTTOMRIGHT", 4, y)
        end
    end

    if self.layoutWidth ~= w then
        self.layoutWidth = w
        for i = 1, XLABELS do
            local label = self.xlabels[i]
            label:ClearAllPoints()
            local x = w * (i - 1) / (XLABELS - 1)
            if i == 1 then
                label:SetPoint("TOPLEFT", self.plot, "BOTTOMLEFT", x, -2)
            elseif i == XLABELS then
                label:SetPoint("TOPRIGHT", self.plot, "BOTTOMLEFT", x, -2)
            else
                label:SetPoint("TOP", self.plot, "BOTTOMLEFT", x, -2)
            end
        end
    end
end

function GraphMixin:DrawSegment(x1, y1, x2, y2, thickness, color, alpha)
    local line = self:Acquire("lines", NewLine)
    line:SetThickness(thickness)
    SetColor(line, color[1], color[2], color[3], alpha)
    line:SetStartPoint("BOTTOMLEFT", self.plot, x1, y1)
    line:SetEndPoint("BOTTOMLEFT", self.plot, x2, y2)
end

function GraphMixin:DrawDashedSegment(px, py, x, y, thickness, color, alpha, dashPhase, dashCount)
    local dx = x - px
    local dy = y - py
    local dist = math.sqrt(dx * dx + dy * dy)
    if dist <= 0.01 then return dashPhase, dashCount end
    local pos = 0
    while pos < dist do
        local inPeriod = (dashPhase + pos) % DASH_PERIOD
        if inPeriod < DASH_LEN then
            local segEnd = math.min(dist, pos + (DASH_LEN - inPeriod))
            if segEnd - pos >= 0.4 then
                local t1 = pos / dist
                local t2 = segEnd / dist
                self:DrawSegment(px + dx * t1, py + dy * t1, px + dx * t2, py + dy * t2, thickness, color, alpha)
                dashCount = dashCount + 1
                if dashCount >= MAX_DASHES then
                    if segEnd < dist then self:DrawSegment(px + dx * t2, py + dy * t2, x, y, thickness, color, alpha * 0.65) end
                    break
                end
            end

            pos = segEnd
        else
            pos = math.min(dist, pos + (DASH_PERIOD - inPeriod))
        end
    end

    return (dashPhase + dist) % DASH_PERIOD, dashCount
end

function GraphMixin:DrawSeries(series, startK, n)
    local data = BlizzTrackerProfiler.Data
    local spanCount = n - startK + 1
    local buckets = math.max(2, math.floor(self.plotWidth / 2))
    local step = math.max(1, spanCount / buckets)
    local px, py = nil, nil
    local dashed = series.dashed == true
    local thickness = series.thickness or 1.5
    local color = series.color
    local alpha = series.alpha or 1
    local dashPhase = 0
    local dashCount = 0
    local k = startK
    while k <= n do
        local last = math.min(n, math.floor(k + step - 1))
        local best = nil
        local bestT = nil
        for j = k, last do
            local idx = BlizzTrackerProfiler:GetIndex(j)
            local v = series.values[idx] or 0
            if best == nil or v > best then
                best = v
                bestT = data.times[idx]
            end
        end

        if bestT ~= nil then
            local x = self:TimeToX(bestT)
            local y = self:ValueToY(best, series.axis)
            if px then
                if not dashed or dashCount >= MAX_DASHES then
                    self:DrawSegment(px, py, x, y, thickness, color, dashed and (alpha * 0.65) or alpha)
                else
                    dashPhase, dashCount = self:DrawDashedSegment(px, py, x, y, thickness, color, alpha, dashPhase, dashCount)
                end
            end

            px, py = x, y
        end

        k = last + 1
    end
end

function GraphMixin:DrawRefLines(axes)
    for a, axis in ipairs(axes) do
        if type(axis.refLines) == "table" then
            for _, ref in ipairs(axis.refLines) do
                if ref.value and ref.value > 0 and ref.value <= self.yMax[a] then
                    local y = self:ValueToY(ref.value, a)
                    local color = ref.color or {0.2, 0.85, 0.78, 0.55}
                    self:DrawDashedSegment(0, y, self.plotWidth, y, 1, color, color[4] or 0.55, 0, 0)
                    if ref.label and ref.label ~= "" then
                        local fs = self:Acquire("refLabels", NewRefLabel)
                        fs:ClearAllPoints()
                        fs:SetPoint("BOTTOMRIGHT", self.plot, "BOTTOMLEFT", self.plotWidth - 4, y + 2)
                        fs:SetText(ref.label)
                        fs:SetTextColor(color[1], color[2], color[3], 0.9)
                    end
                end
            end
        end
    end
end

function GraphMixin:DrawSpikes(startK, n)
    if not self.showSpikes or not BlizzTrackerProfiler:Get("MK_SPIKE") then return end
    local data = BlizzTrackerProfiler.Data
    for k = startK, n do
        local idx = BlizzTrackerProfiler:GetIndex(k)
        local list = data.sampleSpikes[idx]
        if list and #list > 0 then
            local severe = false
            for _, s in ipairs(list) do
                if s.severe then
                    severe = true
                    break
                end
            end

            local x = self:TimeToX(data.times[idx])
            local marker = self:Acquire("markers", NewMarker)
            SetColor(marker, 1, severe and 0.2 or 0.72, severe and 0.2 or 0.2, severe and 0.75 or 0.55)
            marker:ClearAllPoints()
            marker:SetPoint("TOPLEFT", self.plot, "TOPLEFT", x, 0)
            marker:SetPoint("BOTTOMLEFT", self.plot, "BOTTOMLEFT", x, 0)
            local pin = self:Acquire("spikePins", NewSpikePin)
            SetColor(pin, 1, severe and 0.22 or 0.78, severe and 0.22 or 0.2, 1)
            pin:ClearAllPoints()
            pin:SetPoint("TOP", self.plot, "TOPLEFT", x, -1)
        end
    end
end

function GraphMixin:DrawShade(group, t1, t2)
    local shade = BlizzTrackerProfiler.GroupShade[group]
    if shade == nil then return end
    local x1 = self:TimeToX(math.max(self.tMin, t1))
    local x2 = self:TimeToX(math.min(self.tMax, t2))
    if x2 - x1 < 1 then return end
    local tex = self:Acquire("shades", NewShade)
    SetColor(tex, shade[1], shade[2], shade[3], shade[4])
    tex:ClearAllPoints()
    tex:SetPoint("TOPLEFT", self.plot, "TOPLEFT", x1, 0)
    tex:SetPoint("BOTTOMLEFT", self.plot, "BOTTOMLEFT", x1, 0)
    tex:SetWidth(x2 - x1)
end

function GraphMixin:DrawEvents()
    local open = {}
    for _, event in ipairs(BlizzTrackerProfiler.Data.events) do
        local info = BlizzTrackerProfiler.EventKinds[event.kind]
        if info and BlizzTrackerProfiler:Get("MK_" .. info.group) then
            if event.t >= self.tMin and event.t <= self.tMax then
                local marker = self:Acquire("markers", NewMarker)
                SetColor(marker, info.color[1], info.color[2], info.color[3], 0.8)
                marker:ClearAllPoints()
                local x = self:TimeToX(event.t)
                marker:SetPoint("TOPLEFT", self.plot, "TOPLEFT", x, 0)
                marker:SetPoint("BOTTOMLEFT", self.plot, "BOTTOMLEFT", x, 0)
            end

            if info.opens then
                open[info.opens] = event.t
            elseif info.closes then
                self:DrawShade(info.closes, open[info.closes] or self.tMin, event.t)
                open[info.closes] = nil
            end
        end
    end

    for group, t in pairs(open) do
        self:DrawShade(group, t, self.tMax)
    end
end

function GraphMixin:Render(series, axes)
    self.series = series
    self.axes = axes
    local dual = #axes > 1
    self.dual = dual
    self:LayoutAxes()

    self.axisTitle1:SetText(dual and axes[1].title or "")
    self.axisTitle2:SetText(dual and axes[2].title or "")
    self:ReleaseAll()
    self.plotWidth = self:GetWidth() - LEFT - self.rightInset
    self.plotHeight = self:GetHeight() - (self.topMargin or TOP) - BOTTOM
    local data = BlizzTrackerProfiler.Data
    local n = BlizzTrackerProfiler:GetSampleCount()
    self.n = n
    if n < 2 or self.plotWidth < 10 or self.plotHeight < 10 then
        self.empty:Show()
        for i = 0, GRIDLINES do
            self.ylabels[i]:SetText("")
            self.ylabels2[i]:SetText("")
        end

        for i = 1, XLABELS do
            self.xlabels[i]:SetText("")
        end

        return
    end

    self.empty:Hide()
    local newestT = data.times[BlizzTrackerProfiler:GetIndex(n)]
    local startK = 1
    local tw = self.timeWindow or 0
    if tw > 0 then
        local cutoff = newestT - tw
        while startK < n - 1 and data.times[BlizzTrackerProfiler:GetIndex(startK)] < cutoff do
            startK = startK + 1
        end
    end

    self.startK = startK
    self.tMin = data.times[BlizzTrackerProfiler:GetIndex(startK)]
    self.tMax = newestT
    local peaks = {}
    for a = 1, #axes do
        peaks[a] = 0
    end

    for _, s in ipairs(series) do
        local a = s.axis or 1
        for k = startK, n do
            local v = s.values[BlizzTrackerProfiler:GetIndex(k)] or 0
            if v > peaks[a] then peaks[a] = v end
        end
    end

    self.yMax = {}
    for a, axis in ipairs(axes) do
        self.yMax[a] = NiceCeil(peaks[a] * 1.1, axis.minimum)
    end

    for i = 0, GRIDLINES do
        self.ylabels[i]:SetText(axes[1].format(self.yMax[1] * i / GRIDLINES))
        self.ylabels2[i]:SetText(dual and axes[2].format(self.yMax[2] * i / GRIDLINES) or "")
    end

    for i = 1, XLABELS do
        local t = self.tMin + (self.tMax - self.tMin) * (i - 1) / (XLABELS - 1)
        self.xlabels[i]:SetText(BlizzTrackerProfiler:FormatClock(t))
    end

    self:DrawEvents()
    self:DrawRefLines(axes)
    for _, s in ipairs(series) do
        self:DrawSeries(s, startK, n)
    end

    self:DrawSpikes(startK, n)
    if self.hovering then self:UpdateHover(true) end
end

function GraphMixin:FindSample(t)
    local lo, hi = self.startK or 1, self.n
    local times = BlizzTrackerProfiler.Data.times
    while hi - lo > 1 do
        local mid = math.floor((lo + hi) / 2)
        if times[BlizzTrackerProfiler:GetIndex(mid)] < t then
            lo = mid
        else
            hi = mid
        end
    end

    local tLo = times[BlizzTrackerProfiler:GetIndex(lo)]
    local tHi = times[BlizzTrackerProfiler:GetIndex(hi)]
    if math.abs(tHi - t) < math.abs(t - tLo) then return hi end

    return lo
end

function GraphMixin:AddHoverSpikes(t, range)
    if not self.showSpikes or not BlizzTrackerProfiler:Get("MK_SPIKE") then return end
    local data = BlizzTrackerProfiler.Data
    local shown = 0
    for sk = self.startK or 1, self.n do
        local sidx = BlizzTrackerProfiler:GetIndex(sk)
        local st = data.times[sidx]
        local slist = (st and math.abs(st - t) <= range) and data.sampleSpikes[sidx] or nil
        if slist then
            for _, sp in ipairs(slist) do
                shown = shown + 1
                if shown > 6 then return end
                local peakStr = sp.peak and format(" (Peak %.1f ms)", sp.peak) or ""
                GameTooltip:AddDoubleLine("SPIKE: " .. sp.title, sp.detail .. peakStr, 1, sp.severe and 0.25 or 0.78, 0.25, 1, 0.9, 0.8)
            end
        end
    end
end

function GraphMixin:UpdateHover(force)
    if self.n == nil or self.n < 2 or self.empty:IsShown() then
        self.cursor:Hide()
        GameTooltip:Hide()

        return
    end

    local scale = self.plot:GetEffectiveScale()
    local left = self.plot:GetLeft()
    if scale == nil or scale <= 0 or left == nil then return end
    local cx = GetCursorPosition() / scale - left
    cx = math.max(0, math.min(self.plotWidth, cx))
    if not force and self.lastCursor == cx then return end
    self.lastCursor = cx
    local k = self:FindSample(self:XToTime(cx))
    local idx = BlizzTrackerProfiler:GetIndex(k)
    if idx == nil then return end
    local t = BlizzTrackerProfiler.Data.times[idx]
    if t == nil then return end
    local x = self:TimeToX(t)
    self.cursor:ClearAllPoints()
    self.cursor:SetPoint("TOPLEFT", self.plot, "TOPLEFT", x, 0)
    self.cursor:SetPoint("BOTTOMLEFT", self.plot, "BOTTOMLEFT", x, 0)
    self.cursor:Show()
    GameTooltip:SetOwner(self.plot, "ANCHOR_CURSOR")
    GameTooltip:AddLine(BlizzTrackerProfiler:FormatClock(t), 1, 1, 1)
    local order = self.tooltipOrder or {}
    self.tooltipOrder = order
    wipe(order)
    for _, s in ipairs(self.series) do
        if not s.skipTooltip then tinsert(order, s) end
    end

    table.sort(
        order,
        function(a, b)
            local aa, ab = a.axis or 1, b.axis or 1
            if aa ~= ab then return aa < ab end
            local va = a.sortValues and (a.sortValues[idx] or 0) or (a.values[idx] or 0)
            local vb = b.sortValues and (b.sortValues[idx] or 0) or (b.values[idx] or 0)

            return va > vb
        end
    )

    local lastAxis = nil
    for _, s in ipairs(order) do
        local axis = s.axis or 1
        if self.dual and axis ~= lastAxis then
            GameTooltip:AddLine(self.axes[axis].title, 0.9, 0.82, 0.5)
            lastAxis = axis
        end

        local val
        if s.splitNet and s.txValues and s.rxValues then
            val = format(
                "%s: %s   %s: %s",
                BlizzTrackerProfiler:Trans("LID_COL_TXTOTAL"),
                self.axes[axis].format(s.txValues[idx] or 0),
                BlizzTrackerProfiler:Trans("LID_COL_RXTOTAL"),
                self.axes[axis].format(s.rxValues[idx] or 0)
            )
        else
            val = self.axes[axis].format(s.values[idx] or 0)
            if s.txValues and s.rxValues then
                val = format(
                    "%s  |cff999999(%s: %s, %s: %s)|r",
                    val,
                    BlizzTrackerProfiler:Trans("LID_COL_TXTOTAL"),
                    self.axes[axis].format(s.txValues[idx] or 0),
                    BlizzTrackerProfiler:Trans("LID_COL_RXTOTAL"),
                    self.axes[axis].format(s.rxValues[idx] or 0)
                )
            end
        end

        GameTooltip:AddDoubleLine(s.label, val, s.color[1], s.color[2], s.color[3], 1, 1, 1)
    end

    local range = (self.tMax - self.tMin) / math.max(1, self.plotWidth) * 6
    self:AddHoverSpikes(t, range)
    for _, event in ipairs(BlizzTrackerProfiler.Data.events) do
        local info = BlizzTrackerProfiler.EventKinds[event.kind]
        if info and BlizzTrackerProfiler:Get("MK_" .. info.group) and math.abs(event.t - t) <= range then
            GameTooltip:AddDoubleLine(BlizzTrackerProfiler:GetEventText(event), BlizzTrackerProfiler:FormatClock(event.t), info.color[1], info.color[2], info.color[3], 0.7, 0.7, 0.7)
        end
    end

    GameTooltip:Show()
end

function GraphMixin:SetTopMargin(top)
    self.topMargin = top
    if top and top < TOP and self.markerLegend then self.markerLegend:Hide() end
    self:LayoutAxes()
end

function GraphMixin:ApplyDesign(palette)
    if palette then
        SetColor(self.bg, palette.panel[1], palette.panel[2], palette.panel[3], palette.panel[4])
        if self.plotBg then
            SetColor(self.plotBg, palette.plot[1], palette.plot[2], palette.plot[3], palette.plot[4])
            self.plotBg:Show()
        end

        for i = 0, GRIDLINES do
            local gc = i == 0 and palette.gridZero or palette.grid
            SetColor(self.ylabels[i].grid, gc[1], gc[2], gc[3], gc[4])
            self.ylabels[i]:SetTextColor(palette.text[1], palette.text[2], palette.text[3], 0.9)
            self.ylabels2[i]:SetTextColor(palette.text[1], palette.text[2], palette.text[3], 0.9)
        end

        for i = 1, XLABELS do
            self.xlabels[i]:SetTextColor(palette.muted[1], palette.muted[2], palette.muted[3], 1)
        end

        SetColor(self.legendSep, palette.divider[1], palette.divider[2], palette.divider[3], palette.divider[4])
        SetColor(self.cursor, palette.cursor[1], palette.cursor[2], palette.cursor[3], palette.cursor[4])
        self.legendHint:SetTextColor(palette.muted[1], palette.muted[2], palette.muted[3], 1)
        self.axisTitle1:SetTextColor(palette.title[1], palette.title[2], palette.title[3], 1)
        self.axisTitle2:SetTextColor(palette.title[1], palette.title[2], palette.title[3], 1)
        self.empty:SetTextColor(palette.muted[1], palette.muted[2], palette.muted[3], 1)
    else
        SetColor(self.bg, 0, 0, 0, 0.45)
        if self.plotBg then self.plotBg:Hide() end
        for i = 0, GRIDLINES do
            SetColor(self.ylabels[i].grid, 1, 1, 1, i == 0 and 0.25 or 0.08)
            self.ylabels[i]:SetTextColor(1, 1, 1, 1)
            self.ylabels2[i]:SetTextColor(1, 1, 1, 1)
        end

        for i = 1, XLABELS do
            self.xlabels[i]:SetTextColor(0.5, 0.5, 0.5, 1)
        end

        SetColor(self.legendSep, 1, 1, 1, 0.1)
        SetColor(self.cursor, 1, 1, 1, 0.5)
        self.legendHint:SetTextColor(0.5, 0.5, 0.5, 1)
        self.axisTitle1:SetTextColor(1, 0.82, 0, 1)
        self.axisTitle2:SetTextColor(1, 0.82, 0, 1)
        self.empty:SetTextColor(0.5, 0.5, 0.5, 1)
    end
end

function BlizzTrackerProfiler:CreateGraph(parent)
    local g = CreateFrame("Frame", nil, parent)
    for key, value in pairs(GraphMixin) do
        g[key] = value
    end

    g.lines = {
        ["used"] = 0
    }

    g.markers = {
        ["used"] = 0
    }

    g.shades = {
        ["used"] = 0
    }

    g.spikePins = {
        ["used"] = 0
    }

    g.refLabels = {
        ["used"] = 0
    }

    g.bg = g:CreateTexture(nil, "BACKGROUND", nil, 0)
    g.bg:SetAllPoints(g)
    SetColor(g.bg, 0, 0, 0, 0.45)
    g.plot = CreateFrame("Frame", nil, g)
    g.plot:SetClipsChildren(true)
    g.plotBg = g:CreateTexture(nil, "BACKGROUND", nil, 1)
    g.plotBg:SetAllPoints(g.plot)
    g.plotBg:Hide()
    g.ylabels = {}
    g.ylabels2 = {}
    for i = 0, GRIDLINES do
        g.ylabels2[i] = g:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        g.ylabels2[i]:SetJustifyH("LEFT")
        local grid = g:CreateTexture(nil, "BACKGROUND", nil, 2)
        SetColor(grid, 1, 1, 1, i == 0 and 0.25 or 0.08)
        grid:SetHeight(1)
        grid:SetPoint("LEFT", g.plot, "BOTTOMLEFT", 0, 0)
        grid:SetPoint("RIGHT", g.plot, "BOTTOMRIGHT", 0, 0)
        g.ylabels[i] = g:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        g.ylabels[i]:SetJustifyH("RIGHT")
        g.ylabels[i]:SetPoint("RIGHT", g.plot, "BOTTOMLEFT", -4, 0)
        g.ylabels[i].grid = grid
    end

    g.xlabels = {}
    for i = 1, XLABELS do
        g.xlabels[i] = g:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    end

    g.legend = {}
    g.legendSep = g:CreateTexture(nil, "BACKGROUND", nil, 1)
    SetColor(g.legendSep, 1, 1, 1, 0.1)
    g.legendSep:SetWidth(1)
    g.legendSep:SetPoint("TOPRIGHT", g, "TOPRIGHT", -(LEGEND_WIDTH + RIGHT), -4)
    g.legendSep:SetPoint("BOTTOMRIGHT", g, "BOTTOMRIGHT", -(LEGEND_WIDTH + RIGHT), 4)
    g.legendHint = g:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    g.legendHint:SetWidth(LEGEND_WIDTH)
    g.legendHint:SetJustifyH("LEFT")
    g.legendHint:SetJustifyV("TOP")
    g.markerLegend = g:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    g.markerLegend:SetPoint("TOPLEFT", g, "TOPLEFT", LEFT, -4)
    g.markerLegend:SetJustifyH("LEFT")
    g.axisTitle1 = g:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    g.axisTitle1:SetPoint("BOTTOMRIGHT", g.plot, "TOPLEFT", -4, 2)
    g.axisTitle2 = g:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    g.axisTitle2:SetPoint("BOTTOMLEFT", g.plot, "TOPRIGHT", 4, 2)
    g.empty = g:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    g.empty:SetPoint("CENTER", g.plot, "CENTER", 0, 0)
    g.empty:SetText(BlizzTrackerProfiler:Trans("LID_COLLECTING"))
    g.cursor = g.plot:CreateTexture(nil, "OVERLAY", nil, 2)
    SetColor(g.cursor, 1, 1, 1, 0.5)
    g.cursor:SetWidth(1)
    g.cursor:Hide()
    g:SetScript(
        "OnSizeChanged",
        function(sel)
            local prevW, prevH = sel.layoutWidth, sel.layoutHeight
            sel:LayoutAxes()
            if sel.legendSeries and sel.layoutHeight ~= prevH then sel:SetLegend(sel.legendSeries, sel.legendHintText) end
            if (sel.layoutWidth ~= prevW or sel.layoutHeight ~= prevH) and sel.onResize then sel.onResize() end
        end
    )

    g.plot:EnableMouse(true)
    g.plot:SetScript(
        "OnEnter",
        function()
            g.hovering = true
            g.lastCursor = nil
            g.plot:SetScript("OnUpdate", function() g:UpdateHover(false) end)
        end
    )

    g.plot:SetScript(
        "OnLeave",
        function()
            g.hovering = false
            g.plot:SetScript("OnUpdate", nil)
            g.cursor:Hide()
            GameTooltip:Hide()
        end
    )

    g:LayoutAxes()

    return g
end
