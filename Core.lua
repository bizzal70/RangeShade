local addonName, ns = ...

-- Tints an action button's icon red while the action on it cannot reach the
-- current target. The game on its own only turns the small keybind text
-- red, which is easy to miss.
--
-- The buttons are checked a few times a second rather than through the
-- game's own range events: the check is cheap, and it does not depend on
-- which events this client sends or lets an addon read.

-- The standard action bars, twelve buttons each.
local BARS = {
    "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton",
    "MultiBarRightButton", "MultiBarLeftButton",
    "MultiBar5Button", "MultiBar6Button", "MultiBar7Button",
}
ns.BARS = BARS
local BUTTONS_PER_BAR = 12
local CHECK_SECONDS = 0.1

-- How strongly the icon is tinted.
ns.STRENGTHS = {
    { key = "strong", label = "Strong", color = { 0.90, 0.15, 0.15 } },
    { key = "soft", label = "Soft", color = { 1.00, 0.50, 0.50 } },
}

local defaults = {
    enabled = true,
    strength = "strong",
    -- Whether melee abilities are shaded too, using the rougher check
    -- described further down.
    melee = true,
    -- Flash a button when its ability comes off cooldown (Flash.lua):
    -- "combat" (in fights only), "always" or "off".
    flash = "combat",
    -- After the flash, keep a soft glow until the ability is used (Flash.lua).
    glow = true,
    -- A small mark on shaded buttons, for anyone who can't tell by the red.
    mark = true,
    -- A red border around shaded buttons too (Core.lua).
    border = false,
    -- The minimap button (MinimapButton.lua), and where on the rim it sits.
    minimapButton = true,
    minimapAngle = 2.6,
}

-- The game's own icon colours, put back when a button is back in range.
local USABLE = { 1.0, 1.0, 1.0 }
local NO_MANA = { 0.5, 0.5, 1.0 }
local UNUSABLE = { 0.4, 0.4, 0.4 }

-- Newer clients keep these under C_ActionBar; older ones as plain functions.
local actionBar = C_ActionBar or {}
local HasRange = actionBar.HasRangeRequirements or ActionHasRange
local InRange = actionBar.IsActionInRange or IsActionInRange
local IsUsable = actionBar.IsUsableAction or IsUsableAction

local buttons = {}   -- every action button found, with its icon
local shaded = {}    -- button -> true while it is tinted red

function ns.Print(msg)
    print("|cffd9a066RangeShade|r: " .. tostring(msg))
end

-- A value the client may withhold in combat cannot be compared or tested.
local function Usable(value)
    return value ~= nil and not (issecretvalue and issecretvalue(value))
end

-- The action slot a button holds, or nil.
local function SlotOf(button)
    local slot = rawget(button, "action")
    if slot == nil and button.GetAttribute then
        local ok, value = pcall(button.GetAttribute, button, "action")
        if ok then slot = value end
    end
    return Usable(slot) and type(slot) == "number" and slot or nil
end
ns.SlotOf = SlotOf

function ns.Strength()
    for _, strength in ipairs(ns.STRENGTHS) do
        if strength.key == ns.db.strength then return strength end
    end
    return ns.STRENGTHS[1]
end

---------------------------------------------------------------------------
-- Melee abilities
--
-- On this client the game does not measure melee abilities against the
-- target: it reports them as in range at any distance, so its own answer
-- never shades them. For those, the distance to the target is checked
-- separately. The only short distance the game will measure for an addon
-- is "close enough to duel", about ten yards, so a melee button clears a
-- little before the character is actually in reach.
---------------------------------------------------------------------------

-- An ability that reaches this far or less is a melee one.
local MELEE_REACH_YARDS = 5
-- CheckInteractDistance's index for the duelling distance, about 10 yards.
local DUEL_DISTANCE = 3

local meleeRefused = false   -- the melee check broke (an API difference): off for the session
-- The game refused the distance check in a fight: melee shading pauses
-- until the fight ends, and isn't tried in later fights.
local refusedThisFight = false
local refusedInFights = false
local reachCache = {}        -- spell id -> its reach in yards, or false
local meleeCache = {}        -- action slot -> { id, melee }: the spell on it and whether it's a melee attack

local function InFight()
    return InCombatLockdown and InCombatLockdown() or false
end

-- Whether the melee check may be tried now. Never in a fight: the game
-- refuses addons the distance check there, and each refusal shows
-- "Interface action failed because of an AddOn" (or offers to switch
-- RangeShade off).
local function MeleeAllowed()
    if meleeRefused or refusedThisFight then return false end
    if InFight() then return false end
    return true
end

-- How far a spell reaches, or nil if the client will not say.
local function SpellReach(spellID)
    local reach = reachCache[spellID]
    if reach == nil then
        reach = false
        local info = C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(spellID)
        if Usable(info) and Usable(info.maxRange) then
            reach = info.maxRange
        end
        reachCache[spellID] = reach
    end
    return reach or nil
end

-- Whether the action in a slot is an attack that has to be made from
-- melee reach.
local function IsMelee(slot)
    -- The second argument is required by the game: whether actions usable
    -- on neutral targets count as harmful too.
    local harmful = actionBar.IsHarmfulAction and actionBar.IsHarmfulAction(slot, true)
    if not Usable(harmful) or not harmful then return false end
    local actionType, id = GetActionInfo(slot)
    if not Usable(actionType) or actionType ~= "spell" or not Usable(id) then return false end
    local reach = SpellReach(id)
    return reach ~= nil and reach <= MELEE_REACH_YARDS
end

-- Whether there is something to attack and it is too far away to hit.
local function TargetBeyondMelee()
    if not MeleeAllowed() then return false end
    local exists = UnitExists("target")
    if not Usable(exists) or not exists then return false end
    local hostile = UnitCanAttack("player", "target")
    if not Usable(hostile) or not hostile then return false end
    local near = CheckInteractDistance("target", DUEL_DISTANCE)
    return Usable(near) and near == false
end

-- Whether the melee action in a slot can't reach the target (false for
-- anything else). A named function, not one made afresh for every button
-- ten times a second.
local function MeleeOutOfReach(slot)
    -- Remembered per slot and the spell on it, so a changed button is
    -- worked out again even if the game's event was missed.
    local _, id = GetActionInfo(slot)
    local known = meleeCache[slot]
    local melee
    if known and known.id == id then
        melee = known.melee
    else
        melee = IsMelee(slot)
        meleeCache[slot] = { id = id, melee = melee }
    end
    if not melee then return false end
    -- Asked once per pass over the buttons, not once per button.
    if ns.beyondThisPass == nil then ns.beyondThisPass = TargetBeyondMelee() end
    return ns.beyondThisPass
end

-- Whether a slot's spell isn't aimed at the target at all: a totem, a buff
-- or a racial used on yourself. The Forever client gives those a range too,
-- and reports them out of range of a far enemy (a shaman's Stoneskin Totem,
-- Stoneform and Find Treasure were red in every pull, 31 Dec 2026), or, for
-- the melee check, "harmful" with a reach of 0. A spell with no reach of its
-- own starts from you, whatever is targeted. One that can't be cast on
-- enemies counts too, while an enemy is targeted.
local harmfulCache = {}      -- spell id -> whether it can be cast on enemies, or "unknown"
local function OnYourself(slot)
    local actionType, id, subType = GetActionInfo(slot)
    if not Usable(actionType) or not Usable(id) or type(id) ~= "number" then return false end
    if actionType ~= "spell" and not (actionType == "macro" and Usable(subType) and subType == "spell") then return false end
    if SpellReach(id) == 0 then return true end
    local harmful = harmfulCache[id]
    if harmful == nil then
        harmful = "unknown"
        if C_Spell and C_Spell.IsSpellHarmful then
            local ok, value = pcall(C_Spell.IsSpellHarmful, id)
            if ok and Usable(value) then harmful = value end
        end
        harmfulCache[id] = harmful
    end
    if harmful ~= false then return false end
    local enemy = UnitCanAttack("player", "target")
    return Usable(enemy) and enemy or false
end

-- Whether the action in a slot cannot reach the target.
local function OutOfRange(slot)
    if not Usable(slot) or slot == 0 then return false end
    local hasRange = HasRange(slot)
    if Usable(hasRange) and hasRange then
        local inRange = InRange(slot)
        -- nil means there is nothing to measure against (no target).
        if Usable(inRange) and (inRange == false or inRange == 0) then
            return not OnYourself(slot)
        end
    end
    if not ns.db.melee or not MeleeAllowed() then return false end
    -- The melee check leans on parts of the game's API that could not be
    -- tried before release. If one of them objects, melee shading switches
    -- itself off with a single message; ordinary range shading, above,
    -- never depends on it.
    local ok, result = pcall(MeleeOutOfReach, slot)
    if ok and result and OnYourself(slot) then return false end
    if not ok then
        meleeRefused = true
        ns.Print("Melee shading ran into a problem and has switched itself off: " .. tostring(result))
        return false
    end
    return result
end

-- "/rangeshade debug": what the game says about each button's action, to
-- work out why a button is or is not shaded.
local function PrintDebug(buttons)
    local function Show(value)
        if value == nil then return "nil" end
        if not Usable(value) then return "(withheld)" end
        return tostring(value)
    end
    -- Calls something that might object, and reports the objection as text.
    local function Try(fn, ...)
        if not fn then return nil end
        local ok, result = pcall(fn, ...)
        if ok then return result end
        return "error: " .. tostring(result)
    end
    ns.Print(("Target beyond melee: %s. Melee check refused by the game: %s."):format(
        tostring(TargetBeyondMelee()), tostring(meleeRefused)))
    local shown = 0
    for _, entry in ipairs(buttons) do
        local button = entry.button
        local slot = SlotOf(button)
        if slot and slot ~= 0 and button:IsVisible() then
            local actionType, id = GetActionInfo(slot)
            if Usable(actionType) then
                shown = shown + 1
                local name, reach = "?", nil
                if actionType == "spell" and Usable(id) then
                    local info = C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(id)
                    name = Usable(info) and Usable(info.name) and info.name or "?"
                    reach = SpellReach(id)
                end
                ns.Print(("%s: %s %s \"%s\" reach=%s hasRange=%s inRange=%s harmful=%s melee=%s shaded=%s"):format(
                    button:GetName() or "?", actionType, Show(id), name, Show(reach),
                    Show(HasRange(slot)), Show(InRange(slot)),
                    Show(Try(actionBar.IsHarmfulAction, slot, true)),
                    Show(Try(IsMelee, slot)), tostring(OutOfRange(slot))))
            end
        end
    end
    if shown == 0 then
        ns.Print("No action buttons with anything on them were found.")
    end
end

local function Tint(icon, color)
    icon:SetVertexColor(color[1], color[2], color[3])
end

-- Puts back the colour the game would have given the icon.
local function Restore(icon, slot)
    local color = USABLE
    if Usable(slot) and slot ~= 0 then
        local usable, noMana = IsUsable(slot)
        if Usable(usable) and not usable then
            color = (Usable(noMana) and noMana) and NO_MANA or UNUSABLE
        end
    end
    Tint(icon, color)
end

-- 3. An optional red border around a shaded button, easier to see on a
-- small screen. Made when the button is found, before any fight.
local borders = {}
local function MakeBorder(button)
    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    if border.SetBlendMode then border:SetBlendMode("ADD") end
    border:SetVertexColor(1, 0.1, 0.1)
    local width = button.GetWidth and button:GetWidth() or 36
    border:SetSize(width * 1.8, width * 1.8)
    border:SetPoint("CENTER", button, "CENTER")
    border:Hide()
    borders[button] = border
    return border
end
ns.borders = borders

-- 4. A small mark on a shaded button, a white circle with a slash, so it
-- doesn't take telling red from green. Top left: the count and a macro's name
-- are at the bottom, the key or the game's range dot at the top right. (Not
-- an X: that is a button on a controller.)
local marks = {}
local function MakeMark(button)
    local mark = button:CreateTexture(nil, "OVERLAY", nil, 7)
    mark:SetTexture("Interface\\AddOns\\RangeShade\\art\\far")
    mark:Hide()
    marks[button] = mark
    return mark
end
ns.marks = marks

-- Fitted to the button each time it appears: buttons can be resized. A
-- little in from the corner, for the controller's round ones.
local function ShowMark(button)
    local mark = marks[button]
    if not mark then return end
    if not ns.db.mark then mark:Hide(); return end
    if mark:IsShown() then return end
    local width = button.GetWidth and button:GetWidth()
    if not Usable(width) or type(width) ~= "number" or width <= 0 then width = 36 end
    mark:SetSize(width * 0.38, width * 0.38)
    mark:ClearAllPoints()
    mark:SetPoint("TOPLEFT", button, "TOPLEFT", width * 0.1, -width * 0.1)
    mark:Show()
end

local function Check()
    local enabled = ns.db.enabled
    -- Ten times a second, so the quiet case costs next to nothing: with
    -- nothing tinted, and shading off or no target to measure against,
    -- there is nothing to do.
    if next(shaded) == nil then
        if not enabled then return end
        local exists = UnitExists("target")
        if Usable(exists) and not exists then return end
    end
    local red = ns.Strength().color
    ns.beyondThisPass = nil
    for _, entry in ipairs(buttons) do
        local button = entry.button
        if entry.icon then
            local slot = SlotOf(button)
            if enabled and button:IsVisible() and OutOfRange(slot) then
                shaded[button] = true
                Tint(entry.icon, red)
                local border = borders[button]
                if border then border:SetShown(ns.db.border and true or false) end
                ShowMark(button)
            elseif shaded[button] then
                shaded[button] = nil
                Restore(entry.icon, slot)
                if borders[button] then borders[button]:Hide() end
                if marks[button] then marks[button]:Hide() end
            end
        end
    end
end

ns.Check = Check
function ns.IsShaded(button) return shaded[button] == true end

local seen = {}   -- button -> true once added
ns.buttons = buttons

local function AddButton(button, icon)
    if seen[button] then return end
    seen[button] = true
    buttons[#buttons + 1] = { button = button, icon = icon }
    if icon and button.UpdateUsable then
        -- The game recolours an icon whenever the action's usability
        -- changes. Tint it again straight away so it does not flash.
        pcall(hooksecurefunc, button, "UpdateUsable", function(self)
            if shaded[self] then
                Tint(icon, ns.Strength().color)
            end
        end)
    end
    if ns.WatchCooldown then ns.Try("WatchCooldown", ns.WatchCooldown, button) end
    if icon then
        ns.Try("MakeBorder", MakeBorder, button)
        ns.Try("MakeMark", MakeMark, button)
    end
end

-- Finds action buttons: the standard bars by name, and any other button
-- that holds an action (the controller layout's round buttons, and other
-- bar addons' buttons). Safe to run again: each button is added once.
local function FindButtons()
    for _, bar in ipairs(BARS) do
        for index = 1, BUTTONS_PER_BAR do
            local button = _G[bar .. index]
            local icon = button and (button.icon or _G[bar .. index .. "Icon"])
            if button and icon then AddButton(button, icon) end
        end
    end
    if EnumerateFrames then
        local frame = EnumerateFrames()
        while frame do
            if not seen[frame] then
                local ok, isButton = pcall(function()
                    return (frame:IsObjectType("CheckButton") or frame:IsObjectType("Button")) and SlotOf(frame) ~= nil
                end)
                if ok and isButton then
                    local name = frame.GetName and frame:GetName()
                    AddButton(frame, frame.icon or frame.Icon or (name and _G[name .. "Icon"]) or nil)
                end
            end
            frame = EnumerateFrames(frame)
        end
    end
end
ns.FindButtons = FindButtons

-- Flashes every button on screen now, to see what the flash looks like:
-- /rangeshade flash test and the "Show me the flash" row.
function ns.ShowFlash()
    local count = ns.FlashTest and ns.FlashTest() or 0
    if count == 0 then
        ns.Print("No action buttons are on screen to flash.")
    else
        ns.Print(("Flashed %d button%s that are on screen."):format(count, count == 1 and "" or "s"))
    end
    return count
end

SLASH_RANGESHADE1 = "/rangeshade"
SLASH_RANGESHADE2 = "/rshade"
SlashCmdList.RANGESHADE = function(msg)
    local command = (msg or ""):lower():match("^%s*(%S*)")
    if command == "" or command == "options" then
        ns.ToggleOptions()
        return
    elseif command == "how" or command == "howto" then
        ns.ShowHowTo(ns.OptionsShown() and RangeShadeOptions or nil)
        return
    elseif command == "on" then
        ns.db.enabled = true
    elseif command == "off" then
        ns.db.enabled = false
    elseif command == "toggle" then
        ns.db.enabled = not ns.db.enabled
    elseif command == "strong" or command == "soft" then
        ns.db.strength = command
    elseif command == "melee" then
        ns.db.melee = not ns.db.melee
        ns.Print("Melee abilities are " .. (ns.db.melee and "shaded too." or "left alone."))
    elseif command == "border" then
        ns.db.border = not ns.db.border
        if not ns.db.border then for _, border in pairs(borders) do border:Hide() end end
        ns.Print("Red border around out-of-range buttons " .. (ns.db.border and "on." or "off."))
        ns.RefreshOptions()
        return
    elseif command == "mark" then
        ns.db.mark = not ns.db.mark
        Check()
        ns.Print("Mark on out-of-range buttons " .. (ns.db.mark and "on." or "off."))
        ns.RefreshOptions()
        return
    elseif command == "button" then
        ns.db.minimapButton = not ns.db.minimapButton
        ns.UpdateMinimapButton()
        ns.Print("Minimap button " .. (ns.db.minimapButton and "shown." or "hidden. /rangeshade opens the options."))
        ns.RefreshOptions()
        return
    elseif command == "glow" then
        ns.db.glow = not ns.db.glow
        if not ns.db.glow and ns.StopAllGlows then ns.StopAllGlows() end
        ns.Print("After the flash, a ready ability " .. (ns.db.glow and "keeps glowing until you use it." or "doesn't keep glowing."))
        ns.RefreshOptions()
        return
    elseif command == "find" then
        FindButtons()
        local standard, other, swirls, names = 0, 0, 0, {}
        local isStandard = {}
        for _, bar in ipairs(BARS) do
            for index = 1, BUTTONS_PER_BAR do
                local button = _G[bar .. index]
                if button then isStandard[button] = true end
            end
        end
        for _, entry in ipairs(buttons) do
            if isStandard[entry.button] then standard = standard + 1 else
                other = other + 1
                if #names < 8 then names[#names + 1] = (entry.button.GetName and entry.button:GetName()) or "(no name)" end
            end
            if ns.CooldownOf and ns.CooldownOf(entry.button) then swirls = swirls + 1 end
        end
        ns.Print(("Watching %d standard and %d other action buttons (%d with a cooldown swirl).%s"):format(standard, other, swirls,
            #names > 0 and (" Others: " .. table.concat(names, ", ")) or ""))
        return
    elseif command == "flash" then
        if (msg or ""):lower():find("test", 1, true) then
            ns.ShowFlash()
            return
        end
        for index, mode in ipairs(ns.FLASH_MODES) do
            if mode.key == ns.FlashMode().key then
                ns.db.flash = ns.FLASH_MODES[index % #ns.FLASH_MODES + 1].key
                break
            end
        end
        ns.Print("Flash when an ability is ready: " .. ns.FlashMode().label:lower() .. ".")
        ns.RefreshOptions()
        return
    elseif command == "debug" then
        PrintDebug(buttons)
        ns.Print(("Flash: %s; %d button%s watched; cooldowns seen starting %d, finishing %d; flashes %d.")
            :format(ns.FlashMode().label:lower(), #buttons, #buttons == 1 and "" or "s",
                ns.cooldownStarts or 0, ns.cooldownsDone or 0, ns.flashes or 0))
        return
    else
        ns.Print("/rangeshade - open the options")
        ns.Print("/rangeshade on, off or toggle - shade out-of-range buttons, or leave them alone")
        ns.Print("/rangeshade strong or soft - how red the shading is")
        ns.Print("/rangeshade melee - whether melee abilities are shaded too (out of fights only: in a fight the game can't tell melee range)")
        ns.Print("/rangeshade flash - flash buttons when they come off cooldown: in fights, always, or off")
        ns.Print("/rangeshade flash test - flash every button now, to see what it looks like")
        ns.Print("/rangeshade glow - keep a ready ability glowing until you use it, on or off")
        ns.Print("/rangeshade button - show or hide the minimap button")
        ns.Print("/rangeshade mark - a small mark on out-of-range buttons too, on or off")
        ns.Print("/rangeshade border - a red border around out-of-range buttons too, on or off")
        ns.Print("/rangeshade find - look for action buttons again, and say how many were found")
        ns.Print("/rangeshade debug - list what the game reports for each button, to diagnose shading")
        return
    end
    Check()
    ns.Print(ns.db.enabled and ("Out-of-range buttons are shaded red (%s)."):format(ns.Strength().label:lower())
        or "Out-of-range buttons are left as the game shows them.")
    ns.RefreshOptions()
end

-- Entry in the minimap's addon list.
function RangeShade_OnAddonCompartmentClick()
    ns.ToggleOptions()
end

local findPending = false   -- a look for buttons is already on its way
-- Controller on and off are each looked through once a session (the round
-- buttons are kept): every switch cost ~50 ms on a handheld (LagCheck,
-- Legion Go, 2026-12-14).
local padLooked = {}
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self, event, loaded, blockedFunction)
    if event == "ADDON_LOADED" then
        if loaded ~= addonName then return end
        if RangeShadeDB == nil then RangeShadeDB = { howToDue = true } end    -- "How to use", once (HowTo.lua)
        for key, value in pairs(defaults) do
            if RangeShadeDB[key] == nil then
                RangeShadeDB[key] = value
            end
        end
        ns.db = RangeShadeDB
        self:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_LOGIN" then
        FindButtons()
        C_Timer.NewTicker(CHECK_SECONDS, Check)
        -- Some layouts (the controller's) build their buttons a little later.
        C_Timer.After(2, function() ns.Try("FindButtons", FindButtons) end)
        C_Timer.After(10, function() ns.Try("FindButtons", FindButtons) end)
    elseif event == "GAME_PAD_ACTIVE_CHANGED" then
        -- Picking up (or putting down) the controller can bring in its own
        -- round buttons: look for them again, once, a moment later, however
        -- often the game says it switched.
        local state = loaded and true or false
        if padLooked[state] then return end
        padLooked[state] = true   -- a look already on its way covers it too
        if not findPending and C_Timer and C_Timer.After then
            findPending = true
            C_Timer.After(2, function()
                findPending = false
                ns.Try("FindButtons", FindButtons)
            end)
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        -- A fight over: melee shading may be tried again.
        refusedThisFight = false
    elseif event == "ACTIONBAR_SLOT_CHANGED" or event == "ACTIONBAR_PAGE_CHANGED" or event == "UPDATE_BONUS_ACTIONBAR" then
        -- What's on the buttons changed: work out again which are melee.
        meleeCache = {}
    elseif event == "PLAYER_ENTERING_WORLD" then
        if ns.db and not ns.db.welcomed then
            ns.db.welcomed = true
            ns.Print("On: out-of-range buttons turn red with a small mark, and buttons flash when an ability is ready again in a fight. /rangeshade or the minimap button for options.")
        end
    elseif loaded == addonName and Usable(blockedFunction) and blockedFunction:find("CheckInteractDistance", 1, true) then
        -- The game refused the melee distance check. In a fight that only
        -- pauses melee shading until the fight ends (and later fights skip
        -- it); everything else carries on.
        if InFight() then
            refusedThisFight = true
            if not refusedInFights then
                refusedInFights = true
                ns.Print("The game doesn't let addons measure melee distance in a fight, so melee buttons are shaded only out of fights. Ranged ones are shaded as usual.")
            end
        elseif not meleeRefused then
            meleeRefused = true
            ns.Print("The game does not let addons measure melee distance here, so melee abilities are not shaded.")
        end
    end
end)
for _, event in ipairs({ "ADDON_ACTION_FORBIDDEN", "ADDON_ACTION_BLOCKED", "PLAYER_REGEN_ENABLED", "ACTIONBAR_SLOT_CHANGED",
        "ACTIONBAR_PAGE_CHANGED", "UPDATE_BONUS_ACTIONBAR", "PLAYER_ENTERING_WORLD", "GAME_PAD_ACTIVE_CHANGED" }) do
    pcall(frame.RegisterEvent, frame, event)
end

-- Key bindings (Key Bindings > AddOns > RangeShade).
BINDING_HEADER_RANGESHADE = "RangeShade"
BINDING_NAME_RANGESHADE_OPTIONS = "Open RangeShade's options"
BINDING_NAME_RANGESHADE_TOGGLE = "Shading on or off"
function RangeShade_ToggleOptions() ns.ToggleOptions() end
function RangeShade_Toggle() SlashCmdList.RANGESHADE("toggle") end
