-- VuloForeverUI / Modules / Auras / HoverID
--
-- The SpellID of the buff under the pointer, on a small sign between the icon
-- and its tooltip.
--
-- WHY NOT A TOOLTIP LINE
--
-- Our rows are the engine's aura buttons, and their tooltip is the engine's
-- AuraButtonTooltip: declared forbidden and hidden from the global table
-- (Blizzard_AuraContainer/Mainline/Blizzard_AuraButtonTooltip.xml). No hook
-- reaches it, and the buttons themselves are forbidden objects too -- they
-- cannot be asked which aura they show. Tooltip IDs therefore never sees it.
--
-- HOW THE AURA IS FOUND
--
-- From the outside: the pointer gives the place in the row (Bars.lua
-- A.SlotAt, from the same numbers the layout was given), and the client's own
-- order gives the aura on that place -- the container sorts with
-- AuraContainerSortMethod.Default = AuraUtil.DefaultAuraCompare, copied below.
-- The sign carries the aura's icon next to the number, so should the two ever
-- disagree the player sees it at once instead of trusting a wrong ID.
--
-- That needs every field of the sort readable, which a fight takes away. In
-- combat the sign only says so; nothing is guessed.
--
-- ROOM FOR THE SIGN
--
-- Its height is built into the buttons (Style.lua: the tooltip anchor moves
-- down by it) while Tooltip IDs shows SpellIDs. That anchor is fixed when the
-- engine creates a button, so switching SpellIDs on or off rebuilds the rows.
local _, ns = ...
local L = ns.L
local A = ns.Auras

local HEIGHT = 20
local KINDS = { "buffs", "debuffs" }
local FILTER = { buffs = "HELPFUL", debuffs = "HARMFUL" }
local LABEL_COLOR = "|cff8cb8f2"      -- the label blue of the Tooltip IDs lines

local isSecret = ns.IsSecret

local function spellIDsOn()
    return ns.TooltipIDKindOn and ns.TooltipIDKindOn("spell") or false
end

-- Room the buttons leave between icon and tooltip; 0 = none.
function A.HoverIDOffset()
    return spellIDsOn() and HEIGHT or 0
end

-- Tooltip IDs changed its mind: rows built with the other answer are built
-- again. One frame later -- a module being switched off still reads as on
-- while its OnDisable runs.
function A.HoverIDChanged()
    C_Timer.After(0, function()
        if A.IsBuilt and A.IsBuilt() and A.QueueRebuild
            and (A.builtHoverOffset or 0) ~= A.HoverIDOffset() then
            A.QueueRebuild()
        end
    end)
end

-- --------------------------------------------------------------- order --

local function aurasLocked()
    if InCombatLockdown() then return true end
    local fighting = UnitAffectingCombat("player")
    if isSecret(fighting) or fighting then return true end
    return ns.AurasRestricted()
end

-- AuraUtil.DefaultAuraCompare (Blizzard_FrameXMLUtil/AuraUtil.lua), on
-- values read once up front. Flags are made true booleans so the order stays
-- total for table.sort.
local function compare(a, b)
    if a.mine ~= b.mine then return a.mine end
    if a.priority ~= b.priority then return a.priority end
    if a.canApply ~= b.canApply then return a.canApply end
    return a.id < b.id
end

-- The row's auras in the engine's order, or nil when any of them is not
-- readable.
local function auraOrder(kind)
    local list = {}
    for i = 1, 255 do
        local ok, a = pcall(C_UnitAuras.GetAuraDataByIndex, "player", i, FILTER[kind])
        if not ok then return nil end
        if not a then break end
        local id, spell, src = a.auraInstanceID, a.spellId, a.sourceUnit
        if isSecret(id) or isSecret(spell) or isSecret(src) or isSecret(a.icon)
            or isSecret(a.isPriorityAura) or isSecret(a.canApplyAura) then
            return nil
        end
        local mine = false
        if src ~= nil then
            local same = UnitIsUnit("player", src)
            if isSecret(same) then return nil end
            mine = same and true or false
        end
        list[#list + 1] = {
            id = id, spell = spell, icon = a.icon, mine = mine,
            priority = a.isPriorityAura and true or false,
            canApply = a.canApplyAura and true or false,
        }
    end
    table.sort(list, compare)
    return list
end

-- ---------------------------------------------------------------- sign --

local sign

local function makeSign()
    sign = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    sign:SetFrameStrata("TOOLTIP")
    sign:SetFrameLevel(200)
    sign:SetHeight(HEIGHT)
    sign:EnableMouse(false)
    ns.PixelBackdrop(sign, { fill = true })
    sign:SetBackdropColor(0.05, 0.05, 0.07, 0.92)
    sign:SetBackdropBorderColor(0.35, 0.35, 0.4, 1)
    sign.text = sign:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sign.text:SetPoint("LEFT", 6, 0)
    sign:Hide()
end

-- Text in, then the sign as wide as its text, its top-right corner on the
-- icon's bottom-left -- where the tooltip's top-right corner would be without
-- the room the buttons leave.
local function showSign(text, holder, left, bottom)
    if not sign then makeSign() end
    sign.text:SetText(text)
    sign:SetWidth(math.ceil(sign.text:GetStringWidth()) + 12)
    local k = holder:GetEffectiveScale() / UIParent:GetEffectiveScale()
    sign:ClearAllPoints()
    sign:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", left * k, bottom * k)
    sign:Show()
end

local function hideSign()
    if sign then sign:Hide() end
end

-- -------------------------------------------------------------- driver --

local driver = CreateFrame("Frame")
local lastKind, lastIndex, lastText, dirty
local elapsed = 0

-- The geometry says "over an icon"; the pointer may still be on something
-- else on top of it (a window, a mover) or turning the camera. The sign
-- follows only where the engine's own tooltip would come up: the pointer on
-- the world, on our rows, or on a frame we may not look at (the engine's
-- buttons are forbidden).
local function ours(f, holder)
    if f:IsForbidden() then return true end
    for _ = 1, 10 do
        if f == holder then return true end
        f = f:GetParent()
        if not f then return false end
    end
    return false
end

local function pointerFree(holder)
    if IsMouseButtonDown("LeftButton") or IsMouseButtonDown("RightButton") then return false end
    local foci = GetMouseFoci and GetMouseFoci()
    local f = foci and foci[1]
    if not f or f == WorldFrame then return true end
    -- anything that will not answer is the engine's: its button
    local ok, mine = pcall(ours, f, holder)
    return not ok or mine
end

local function textFor(kind, index)
    if aurasLocked() then
        return LABEL_COLOR .. "SpellID|r  |cffaaaaaa" .. L["hidden in combat"] .. "|r"
    end
    local list = auraOrder(kind)
    local aura = list and list[index]
    if not (aura and type(aura.spell) == "number") then return nil end
    return ("|T%s:14:14:0:0:64:64:5:59:5:59|t  %sSpellID|r  %d"):format(
        tostring(aura.icon), LABEL_COLOR, aura.spell)
end

local function tick()
    if not (ns.TooltipIDAllowed and ns.TooltipIDAllowed("spell"))
        or (A.builtHoverOffset or 0) <= 0 then
        lastKind = nil
        hideSign()
        return
    end
    local cx, cy = GetCursorPosition()
    for _, kind in ipairs(KINDS) do
        local holder = A.BarHolder and A.BarHolder(kind)
        if holder and holder:IsVisible() then
            local s = holder:GetEffectiveScale()
            local index, left, _, bottom = A.SlotAt(kind, cx / s, cy / s)
            if index then
                if not pointerFree(holder) then break end
                -- worked out once per place: a place without an answer is
                -- not asked again every tick
                if kind ~= lastKind or index ~= lastIndex or dirty then
                    lastKind, lastIndex, dirty = kind, index, false
                    lastText = textFor(kind, index)
                end
                if lastText then
                    if not (sign and sign:IsShown()) or sign.text:GetText() ~= lastText then
                        showSign(lastText, holder, left, bottom)
                    end
                else
                    hideSign()
                end
                return
            end
        end
    end
    lastKind = nil
    hideSign()
end

driver:SetScript("OnUpdate", function(_, dt)
    elapsed = elapsed + dt
    if elapsed < 0.05 then return end
    elapsed = 0
    if (A.builtHoverOffset or 0) <= 0 then
        if sign and sign:IsShown() then hideSign() end
        return
    end
    tick()
end)

-- A buff that comes or goes moves the others; a fight starting or ending
-- changes what may be read.
driver:RegisterUnitEvent("UNIT_AURA", "player")
driver:RegisterEvent("PLAYER_REGEN_DISABLED")
driver:RegisterEvent("PLAYER_REGEN_ENABLED")
driver:SetScript("OnEvent", function() dirty = true end)
