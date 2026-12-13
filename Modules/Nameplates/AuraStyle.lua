-- VuloForeverUI / Modules / Nameplates / AuraStyle
--
-- How one engine-made aura button looks, and the one question about auras we
-- are allowed to ask: can the player dispel at all.
--
-- The engine creates its own buttons and hands each one to us ONCE, in the
-- initialiser below. That callback is the only moment a button may be touched:
-- afterwards it belongs to the engine, and while auras are secret our writes
-- to it are refused. So everything -- regions, fonts, the formatter, mouse
-- behaviour -- happens here, and anything we need later is cached now.
--
-- Not one aura is read. The duration text is produced by a FORMATTER the client
-- runs against a time we never see.
local _, ns = ...
local NP = ns.NP

local Style = {}
NP.AuraStyle = Style

-- ---------------------------------------------------------------------------
-- Duration text. The client formats the remaining time itself; we only say in
-- which words. Seconds up to a minute, then "5m", then "2h", then "3d" --
-- Blizzard's own one-letter shape, which is what fits under a 24 px icon.
-- ---------------------------------------------------------------------------
-- Built once for the whole suite (ns.AuraDurationFormatter, Core/Utils): the
-- player's aura bars want the same wording under their icons.
function Style.Formatter()
    return ns.AuraDurationFormatter()
end

-- ---------------------------------------------------------------------------
-- Can the player take a buff off an enemy?
--
-- From the SPELLBOOK, which is plain data about us -- never from the aura,
-- whose dispel type we may not look at. The answer is a property of the player,
-- so it decides whether the dispel GROUP exists at all; the engine then matches
-- the auras to it in C.
-- ---------------------------------------------------------------------------
local MAGIC_SPELLS = {
    370, 8012,                          -- Purge
    527, 988,                           -- Dispel Magic
}
local MAGIC_PET_SPELLS = { 19505, 19731, 19734, 19736 }   -- Devour Magic
local SHIELD_SPELLS = { 23922, 23923, 23924, 23925 }      -- Shield Slam, a chance to dispel
-- Soothe Animal is not here: on this client it only shortens the distance a
-- beast notices you from (SpellEffect, build 71346), it takes nothing off.
local ENRAGE_SPELLS = { 19801, 1218134 }                  -- Tranquilizing Shot

local function knows(ids, bank)
    for _, id in ipairs(ids) do
        local ok, res
        if bank then ok, res = pcall(C_SpellBook.IsSpellKnownOrInSpellBook, id, bank)
        else ok, res = pcall(C_SpellBook.IsSpellKnownOrInSpellBook, id) end
        if ok and res == true then return true end
    end
    return false
end

-- The spell alone is not enough for two of them: Shield Slam needs a shield
-- in the off hand, Tranquilizing Shot a bow, gun or crossbow.
local RANGED_SLOT = 18
local function wears(slot, class, ...)
    local id = GetInventoryItemID("player", slot)
    if not id then return false end
    local _, _, _, _, _, classID, subID = C_Item.GetItemInfoInstant(id)
    if classID ~= class then return false end
    for i = 1, select("#", ...) do
        if subID == (select(i, ...)) then return true end
    end
    return false
end

local function petReady()
    local there, dead = UnitExists("pet"), UnitIsDeadOrGhost("pet")
    if ns.CanRead(there) and not there then return false end
    return not (ns.CanRead(dead) and dead)
end

-- kind: what this character takes off an enemy, "magic", "enrage" or nil --
-- no class has both. ready: it can do so right now, with what it wears.
local kind, ready

function Style.RefreshDispel()
    local pet = Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Pet
    if knows(MAGIC_SPELLS) then
        kind, ready = "magic", true
    elseif pet and knows(MAGIC_PET_SPELLS, pet) then
        kind, ready = "magic", petReady()
    elseif knows(SHIELD_SPELLS) then
        kind, ready = "magic", wears(INVSLOT_OFFHAND or 17, Enum.ItemClass.Armor, Enum.ItemArmorSubclass.Shield)
    elseif knows(ENRAGE_SPELLS) then
        local W = Enum.ItemWeaponSubclass
        kind, ready = "enrage", wears(RANGED_SLOT, Enum.ItemClass.Weapon, W.Bows, W.Guns, W.Crossbow)
    else
        kind, ready = nil, false
    end
end

function Style.DispelKind() return kind end
function Style.DispelReady() return kind ~= nil and ready end

-- Which buffs that covers, as the engine's own filters: a filter token and the
-- candidate filters beside it. `rest` turns the second half round -- the buffs
-- the token lets through and this character still cannot take off.
--   * RAID_PLAYER_DISPELLABLE alone is not the answer: it means "SOMEONE in
--     your raid can take it off" (AuraUtil.AuraFilters). The type narrows it
--     to what this character does.
--   * An enrage has no type name (empty or missing), so it is told apart by
--     not being one of the four that have one.
local NAMED = { Magic = true, Curse = true, Disease = true, Poison = true }
function Style.DispelFilter(which, rest)
    local f = AuraUtil and AuraUtil.AuraFilters or {}
    if which == "magic" then
        return f.Dispellable or "DISPELLABLE",
            { [rest and "excludeDispelTypes" or "includeDispelTypes"] = { Magic = true } }
    end
    return f.RaidPlayerDispellable or "RAID_PLAYER_DISPELLABLE",
        { [rest and "includeDispelTypes" or "excludeDispelTypes"] = NAMED }
end

-- ---------------------------------------------------------------------------
-- The initialiser
--
-- One per kind, built once and handed to AddAuraGroup. The engine calls it with
-- a freshly created button; by then the style must already be decided, so the
-- current settings are captured when the container is built and a style change
-- rebuilds the containers rather than reaching into live buttons.
-- ---------------------------------------------------------------------------
local function styleOf(kind)
    local db = NP.db()
    local a = db.auras[kind]
    local t = db.auraText
    return a, t.duration, t.stacks, db
end

local ANCHORS = {
    topleft     = { "TOPLEFT",     1,  -1 },
    topright    = { "TOPRIGHT",   -1,  -1 },
    bottomleft  = { "BOTTOMLEFT",  1,   1 },
    bottomright = { "BOTTOMRIGHT", -1,  1 },
    centre      = { "CENTER",      0,   0 },
}

local function placeText(fs, cfg, button)
    local a = ANCHORS[cfg.position] or ANCHORS.topleft
    fs:ClearAllPoints()
    fs:SetPoint(a[1], button, a[1], a[2] + cfg.x, a[3] + cfg.y)
end

-- One physical pixel in the units a button will have ON A PLATE. The engine
-- builds the buttons while their container still hangs under UIParent, and
-- a plate's own scale is not to be measured either (NP.Pixel says why), so
-- this is the plate pixel at rest: the same number for every button, every
-- time.
local function platePixel()
    return NP.Pixel(nil, 1)
end
Style.PlatePixel = platePixel

-- One kind's border: its size (0 when switched off) and colour. The preview
-- asks the same function, so it draws what the plates will.
function Style.Border(a)
    if a.hideBorder then return 0, nil end
    local size = tonumber(a.borderSize) or 1
    local c = a.borderColor
    if type(c) ~= "table" then c = { r = 0, g = 0, b = 0 } end
    return math.max(0, size), c
end

-- Every engine call is wrapped: a refusal must cost us that one feature, not
-- the whole batch of buttons the engine is building.
local function register(button, method, ...)
    local f = button[method]
    if not f then return false end
    return (pcall(f, button, ...))
end

function Style.Initializer(kind, size)
    return function(button)
        local a, durCfg, stackCfg = styleOf(kind)
        local font = ns.ModuleFontPath("nameplates")

        -- The AuraButton intrinsic carries no size of its own, and the flow
        -- layout only ANCHORS its elements -- layout.elementWidth is used for
        -- the spacing arithmetic and never reaches the frame. Without this the
        -- button stays 0x0 and nothing is ever visible, while every call
        -- involved reports success.
        -- Whole physical pixels, or the 1 px border lands between two of
        -- them and is drawn blurred on one side.
        local px = platePixel()
        size = math.max(px, math.floor(size / px + 0.5) * px)
        button:SetSize(size, size)

        local icon = button:CreateTexture(nil, "ARTWORK")
        icon:SetAllPoints(button)
        local crop = a.crop and (a.cropPct / 100) or 0
        icon:SetTexCoord(crop, 1 - crop, crop, 1 - crop)

        local cd = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
        cd:SetAllPoints(button)
        cd:SetReverse(true)
        cd:SetHideCountdownNumbers(true)

        local bSize, bc = Style.Border(a)
        if bSize > 0 and bc then
            -- Inside the icon, over its outer pixels: the border is exactly
            -- as wide as the button, and neighbours one pixel apart do not
            -- draw their borders into each other.
            -- On a frame above the cooldown, so the swipe does not darken it.
            local holder = CreateFrame("Frame", nil, button)
            holder:SetAllPoints(button)
            holder:SetFrameLevel(cd:GetFrameLevel() + 1)
            local edges = ns.MakeEdges(holder, "OVERLAY")
            local th = bSize * px
            ns.LayoutEdgesAt(edges, button, th, bc.r, bc.g, bc.b, bc.a or 1, -th)
        end

        -- Fonts BEFORE the engine is told about the strings: an unstyled
        -- FontString has no font assigned and the engine errors on it.
        local stacks = button:CreateFontString(nil, "OVERLAY")
        stacks:SetFont(font, stackCfg.size, "OUTLINE")
        stacks:SetTextColor(stackCfg.color.r, stackCfg.color.g, stackCfg.color.b)
        placeText(stacks, stackCfg, button)

        local duration = button:CreateFontString(nil, "OVERLAY")
        duration:SetFont(font, durCfg.size, "OUTLINE")
        duration:SetTextColor(durCfg.color.r, durCfg.color.g, durCfg.color.b)
        placeText(duration, durCfg, button)

        register(button, "SetIcon", icon)
        register(button, "SetDurationCooldown", cd)
        if stackCfg.position ~= "none" then
            register(button, "SetApplicationCount", stacks, {})
        end

        if durCfg.position ~= "none" then
            local f = Style.Formatter()
            if not (f and register(button, "SetDurationText", duration, { textFormatter = f })) then
                -- no formatter on this client: better no text than a wrong one
                register(button, "SetDurationText", duration, {})
            end
        end

        -- Engine buttons take mouse clicks and swallow the one meant for the
        -- plate behind them. Both calls are refused on a restricted button, and
        -- this callback is the one moment when it is not restricted yet.
        pcall(button.SetMouseClickEnabled, button, false)
        pcall(button.EnableMouse, button, false)
    end
end
