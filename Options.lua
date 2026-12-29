local addonName, ns = ...

-- A button on the game's Settings page that closes the Settings window and
-- then does `after`. It presses the Settings window's own Close button as a
-- secure click, so the close is the player's own, as if they had pressed it.
-- Closing it from addon code (HideUIPanel) can leave the controller stuck.
local function CloseSettingsThen(button, after)
    button:RegisterForClicks("AnyUp", "AnyDown")
    local function Arm()
        if InCombatLockdown and InCombatLockdown() then return end
        local close = SettingsPanel and SettingsPanel.CloseButton
        button:SetAttribute("type", close and "click" or nil)
        button:SetAttribute("clickbutton", close)
    end
    Arm()
    button:HookScript("OnShow", Arm)
    local last = -1
    button:SetScript("PostClick", function(...)
        local now = GetTime and GetTime() or 0
        if now - last < 0.3 then return end
        last = now
        after(...)
    end)
end

-- A small options window, drawn from plain colours so it needs no texture
-- files. Everything here can also be set with /rangeshade.

local ACCENT_R, ACCENT_G, ACCENT_B = 0.85, 0.63, 0.40

local window
local controls = {}

local function Fill(frame, r, g, b, a)
    local texture = frame:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints()
    texture:SetColorTexture(r, g, b, a)
    return texture
end

local function Outline(frame, alpha)
    local function Edge(point1, point2, isVertical)
        local edge = frame:CreateTexture(nil, "BORDER")
        edge:SetColorTexture(ACCENT_R, ACCENT_G, ACCENT_B, alpha)
        edge:SetPoint(point1)
        edge:SetPoint(point2)
        if isVertical then edge:SetWidth(1) else edge:SetHeight(1) end
    end
    Edge("TOPLEFT", "TOPRIGHT", false)
    Edge("BOTTOMLEFT", "BOTTOMRIGHT", false)
    Edge("TOPLEFT", "BOTTOMLEFT", true)
    Edge("TOPRIGHT", "BOTTOMRIGHT", true)
end

-- A row that reads its text and tick from the saved settings each time it
-- is refreshed, and changes them when clicked.
local function CreateRow(parent, y, isCheckbox, getText, isTicked, onClick)
    local row = CreateFrame("Button", nil, parent)
    row:SetSize(300, 24)
    row:SetPoint("TOPLEFT", 14, y)
    local hover = row:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.07)

    local label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    local tick
    if isCheckbox then
        local box = CreateFrame("Frame", nil, row)
        box:SetSize(14, 14)
        box:SetPoint("LEFT", 2, 0)
        Fill(box, 0, 0, 0, 0.5)
        Outline(box, 0.7)
        tick = box:CreateTexture(nil, "ARTWORK")
        tick:SetPoint("TOPLEFT", 3, -3)
        tick:SetPoint("BOTTOMRIGHT", -3, 3)
        tick:SetColorTexture(ACCENT_R, ACCENT_G, ACCENT_B, 1)
        label:SetPoint("LEFT", box, "RIGHT", 8, 0)
    else
        Fill(row, 1, 1, 1, 0.06)
        Outline(row, 0.35)
        label:SetPoint("CENTER")
    end

    row.label, row.isCheckbox = label, isCheckbox
    function row.Refresh()
        label:SetText(getText())
        if tick then
            tick:SetShown(isTicked() and true or false)
        end
    end
    row:SetScript("OnClick", function()
        onClick()
        ns.Check()
        ns.RefreshOptions()
    end)
    controls[#controls + 1] = row
    return row
end

local function CreateWindow()
    window = CreateFrame("Frame", addonName .. "Options", UIParent)
    window:SetSize(328, 346)
    -- Where you last put it, or the middle.
    local saved = ns.db.optionsPoint
    if type(saved) == "table" and saved[1] then
        window:SetPoint(saved[1], UIParent, saved[2], saved[3], saved[4])
    else
        window:SetPoint("CENTER")
    end
    window:SetFrameStrata("HIGH")
    window:SetToplevel(true)
    window:EnableMouse(true)
    window:SetMovable(true)
    window:SetClampedToScreen(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relativePoint, x, y = self:GetPoint()
        ns.db.optionsPoint = { point, relativePoint, x, y }
    end)
    window:Hide()
    Fill(window, 0.05, 0.05, 0.06, 1)
    Outline(window, 0.55)
    -- Lets Escape close the window.
    tinsert(UISpecialFrames, addonName .. "Options")

    ns.CloseWithPadB(_G[addonName .. "Options"], addonName .. "Options")
    local title = window:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("RangeShade")
    window.title = title

    local close = CreateFrame("Button", nil, window)
    close:SetSize(30, 30)
    close:SetPoint("TOPRIGHT", -2, -2)
    local closeHover = close:CreateTexture(nil, "HIGHLIGHT")
    closeHover:SetAllPoints()
    closeHover:SetColorTexture(0.9, 0.2, 0.2, 0.45)
    local closeLabel = close:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    closeLabel:SetPoint("CENTER")
    closeLabel:SetText("x")
    close:SetScript("OnClick", function() window:Hide() end)
    window.how = ns.HowToButton(window, "How to use", 92, 24)
    window.how:SetPoint("RIGHT", close, "LEFT", -4, 0)
    window.how:SetScript("OnClick", function() ns.ShowHowTo(window) end)

    CreateRow(window, -46, true,
        function() return "Shade out-of-range buttons red" end,
        function() return ns.db.enabled end,
        function() ns.db.enabled = not ns.db.enabled end)
    CreateRow(window, -74, true,
        function() return "Melee abilities too, out of fights (clears at about 10 yards)" end,
        function() return ns.db.melee end,
        function() ns.db.melee = not ns.db.melee end)
    -- Cycles through the strengths.
    CreateRow(window, -110, false,
        function() return "Shading: " .. ns.Strength().label end,
        nil,
        function()
            for index, strength in ipairs(ns.STRENGTHS) do
                if strength.key == ns.Strength().key then
                    ns.db.strength = ns.STRENGTHS[index % #ns.STRENGTHS + 1].key
                    return
                end
            end
        end)
    CreateRow(window, -258, true,
        function() return "A small mark on them too, not just the color" end,
        function() return ns.db.mark end,
        function() ns.db.mark = not ns.db.mark end)
    CreateRow(window, -286, true,
        function() return "Red border around them too (small screens)" end,
        function() return ns.db.border end,
        function()
            ns.db.border = not ns.db.border
            if not ns.db.border then for _, border in pairs(ns.borders or {}) do border:Hide() end end
        end)
    CreateRow(window, -230, true,
        function() return "Show the minimap button" end,
        function() return ns.db.minimapButton end,
        function()
            ns.db.minimapButton = not ns.db.minimapButton
            ns.UpdateMinimapButton()
        end)
    CreateRow(window, -202, true,
        function() return "Keep glowing until the ability is used" end,
        function() return ns.db.glow end,
        function()
            ns.db.glow = not ns.db.glow
            if not ns.db.glow and ns.StopAllGlows then ns.StopAllGlows() end
        end)
    -- Cycles: in fights, always, off.
    CreateRow(window, -142, false,
        function() return "Flash when ready: " .. ns.FlashMode().label end,
        nil,
        function()
            for index, mode in ipairs(ns.FLASH_MODES) do
                if mode.key == ns.FlashMode().key then
                    ns.db.flash = ns.FLASH_MODES[index % #ns.FLASH_MODES + 1].key
                    return
                end
            end
        end)
    -- The flash on every button now, to see what it looks like (as
    -- /rangeshade flash test does).
    CreateRow(window, -172, false,
        function() return "Show me the flash" end,
        nil,
        function() ns.ShowFlash() end)
end

-- As wide as the longest line needs (a bigger text size, or a handheld's
-- scaling, makes the text wider than the window was made for).
local ROW_WIDTH, WINDOW_WIDTH = 300, 328
function ns.FitOptions()
    if not window then return end
    local widest = ROW_WIDTH
    for _, control in ipairs(controls) do
        local width = tonumber((control.label:GetStringWidth())) or 0
        -- A tick box and its gap come before a checkbox's text; a button's text is centred.
        local needed = control.isCheckbox and (2 + 14 + 8 + width + 10) or (width + 24)
        if needed > widest then widest = math.ceil(needed) end
    end
    for _, control in ipairs(controls) do control:SetWidth(widest) end
    -- Wide enough for the title beside How to use as well.
    local titleWidth = tonumber((window.title:GetStringWidth())) or 0
    window:SetWidth(math.ceil(math.max(WINDOW_WIDTH, widest + 28, titleWidth + (tonumber((window.how:GetWidth())) or 92) + 66)))
    return widest
end

function ns.RefreshOptions()
    for _, control in ipairs(controls) do
        control.Refresh()
    end
    ns.FitOptions()
end

function ns.OptionsShown()
    return window ~= nil and window:IsShown() and true or false
end

-- The steps "How to use" shows (HowTo.lua): they follow the settings, and
-- whether a controller is used.
ns.HOWTO = {
    title = "How to use RangeShade",
    back = "To see this again: RangeShade's minimap button opens its options. How to use is at the top.",
    steps = function()
        local steps, db, pad = {}, ns.db, ns.PadHints.PadUI()
        local function Step(icon, head, text)
            steps[#steps + 1] = { icon = "Interface\\Icons\\" .. icon, head = head, text = text }
        end
        Step("Ability_Hunter_SniperShot", "A button turns red", db.enabled
            and "Your target is too far away for it. Move closer and it clears."
                .. (db.mark and " A small circle with a slash marks it too." or "")
            or "That's switched off now. Tick Shade out-of-range buttons red in RangeShade's options.")
        if db.enabled and db.melee then
            Step("INV_Sword_04", "Melee abilities",
                "They only turn red outside fights, and clear at about 10 yards. In a fight the game doesn't tell addons that distance.")
        end
        if db.flash ~= "off" then
            Step("Spell_Nature_Lightning", "A button flashes",
                "Its ability is ready again." .. (db.glow and " It keeps a soft glow until you use it." or "")
                .. (db.flash == "combat" and " This happens in fights only." or ""))
        end
        Step("INV_Misc_Gear_01", "Make it yours",
            "RangeShade's options have a softer red, a border, and when to flash. Press Show me the flash to see it now.")
        return steps
    end,
}

function ns.ToggleOptions()
    if not window then CreateWindow() end
    if window:IsShown() then
        window:Hide()
    elseif not ns.HowToFirst(window) then
        ns.RefreshOptions()
        window:Show()
        -- Again once the text has been drawn and measured.
        if C_Timer and C_Timer.After then C_Timer.After(0, function() ns.Try("FitOptions", ns.FitOptions) end) end
    end
end

-- Listed in the game's own Options > AddOns, with a button that opens this
-- window: that's where many players look first.
local function RegisterSettings()
    if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
    local panel = CreateFrame("Frame")
    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("RangeShade")
    local text = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    text:SetWidth(520)
    text:SetJustifyH("LEFT")
    text:SetText("Shades action buttons red when your target is out of range, and flashes them when an ability is ready again.")
    local open = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate,SecureActionButtonTemplate")
    open:SetSize(220, 26)
    -- A secure button can't be anchored to a line of text (the game refuses
    -- and the page is never listed): to the page, just below the text.
    open:SetPoint("TOPLEFT", text:GetParent(), "TOPLEFT", 16, -58 - math.max(15, text.GetStringHeight and tonumber((text:GetStringHeight())) or 30))
    open:SetText("Open RangeShade's options")
    CloseSettingsThen(open, function()
        ns.ToggleOptions()
    end)
    local category = Settings.RegisterCanvasLayoutCategory(panel, "RangeShade")
    Settings.RegisterAddOnCategory(category)
end
ns.Try("RegisterSettings", RegisterSettings)
