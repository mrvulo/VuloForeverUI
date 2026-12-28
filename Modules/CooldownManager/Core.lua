-- VuloForeverUI / Modules / CooldownManager / Core
--
-- Icon bars for your own cooldowns: a row per purpose, the spells you picked,
-- the swipe and the countdown on each icon.
--
-- WHY THIS IS OUR OWN DISPLAY AND NOT A RESKIN OF THE CLIENT'S
--
-- The client's cooldown viewer does carry data here -- measured 2026-09-20,
-- warrior: Essential 3, Utility 2, TrackedBuff 6, the other six categories
-- empty. What it does NOT carry is enough of it to hang a whole module on,
-- and taking over its frames would tie every icon to a layout we do not own.
-- So the viewer is used for what it is good at, seeding a new bar with the
-- spells the client itself considers essential, and the bars below own their
-- look and their state. The spellbook fills the picker with the rest.
--
-- HOW A COOLDOWN IS SHOWN WITHOUT EVER READING IT
--
-- In combat every cooldown number is a secret value. Not one of them is read
-- here. The client hands out a DURATION OBJECT per spell, and every part of
-- the icon is driven from that object by the engine:
--
--   swipe        Cooldown:SetCooldownFromDurationObject(d) -- clears itself
--                when the duration is zero, so "is it ready" is never asked
--   countdown    a DurationTextBinding bound to our own font string; the
--                engine writes the text, including the tenths near the end
--   desaturate   SetDesaturation with ns.FoldValue over d:IsZero(), which
--                picks a number from a secret boolean without reading it
--   ready glow   ns.AlphaFromBool on the same boolean
--   charges      SetFormattedText("%d", secret) -- formatting is allowed
--
-- The one thing we decide ourselves is WHICH spell sits WHERE, and that is
-- plain data from the spellbook.
local _, ns = ...
local L = ns.L

local CM = {}
ns.CM = CM

CM.MAX_BARS   = 8
CM.MAX_ICONS  = 24      -- pooled icons per bar
CM.WHITE      = "Interface\\Buttons\\WHITE8X8"

-- The icon shapes: the mask file, and the ring art the "breathing border" glow
-- wears around that shape.
--
-- The files leave an empty margin round the shape, so a mask laid edge to edge
-- over an icon shrinks it. `margin` is that margin as a share of the SHAPE's
-- width (10 of 128 pixels empty on each side leave 108: 10 / 108), and
-- CM.FitShape stretches the file by it until the shape itself is as wide as it
-- should be. Measured on the files. The hexagon is wider than high and fills
-- the slot from side to side only.
CM.SHAPES = {
    square  = {},
    rounded = { key = "rounded", margin = 10 / 108, ringMargin = 10 / 108,
                mask = "Interface\\AddOns\\VuloForeverUI\\Media\\Masks\\csquare_mask.tga",
                ring = "Interface\\AddOns\\VuloForeverUI\\Media\\Buttons\\csquare_border.tga" },
    circle  = { key = "circle", margin = 12.5 / 103, ringMargin = 10 / 108,
                mask = "Interface\\AddOns\\VuloForeverUI\\Media\\Masks\\circle_mask.tga",
                ring = "Interface\\AddOns\\VuloForeverUI\\Media\\Buttons\\circle_border.tga" },
    hexagon = { key = "hexagon", margin = 1 / 126, ringMargin = 1 / 126,
                mask = "Interface\\AddOns\\VuloForeverUI\\Media\\Buttons\\hexagon_mask.tga",
                ring = "Interface\\AddOns\\VuloForeverUI\\Media\\Buttons\\hexagon_border.tga" },
}

-- Lays a shape file over `host` (a square, `size` wide) so that the shape comes
-- out `grow` outside the host's edges.
function CM.FitShape(region, host, size, margin, grow)
    local e = (size + 2 * grow) * margin + grow
    region:ClearAllPoints()
    region:SetPoint("TOPLEFT", host, "TOPLEFT", -e, e)
    region:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", e, -e)
end

-- THE BORDER OF A SHAPED ICON
--
-- Not a ring drawn over the icon: ring art has ONE thickness, scales with the
-- icon and never sits quite on its edge. Instead the shape, larger than the icon
-- by the border's width, is filled with the border's colour, and the icon lies on
-- top of it in the same shape. What is left showing is the border: as wide as the
-- setting says, outside the icon like the straight one, in any shape, with no gap
-- and nothing sticking out. (So there is no "offset" for it: further out the fill
-- would only show as a wider border.)
--
-- parts: { iconMask, swipe, fill, fillMask }; the icon itself covers `host`.
function CM.LayoutShape(parts, host, size, shape, edge)
    CM.FitShape(parts.iconMask, host, size, shape.margin, 0)
    -- the swipe's texture IS the mask file, so it is stretched like the mask
    CM.FitShape(parts.swipe, host, size, shape.margin, 0)
    parts.fill:ClearAllPoints()
    parts.fill:SetPoint("TOPLEFT", host, "TOPLEFT", -edge, edge)
    parts.fill:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", edge, -edge)
    CM.FitShape(parts.fillMask, host, size, shape.margin, edge)
end

-- A masked texture must not be snapped to the pixel grid on its own: its edge
-- and the mask's would part.
function CM.NoSnap(t)
    if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false) end
    if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
end

-- One bar's settings. A new bar is this table copied, so every key a bar can
-- have is listed here once.
CM.BAR_DEFAULTS = {
    name        = "Cooldowns",
    enabled     = true,
    iconSize    = 42,
    spacing     = 2,
    rows        = 1,
    grow        = "CENTER",      -- CENTER | RIGHT | LEFT
    vertical    = false,
    iconZoom    = 0.08,
    iconShape   = "square",
    borderSize  = 1,
    borderTexture = "",          -- a shared-media border; "" is the flat edges
    borderInset = 0,             -- how far the border sits outside the icon
    borderColor = { r = 0, g = 0, b = 0, a = 1 },
    borderClassColor = false,
    bgColor     = { r = 0.08, g = 0.08, b = 0.08, a = 0.6 },
    desaturateOnCooldown = true,
    showSwipe   = true,
    swipeAlpha  = 0.7,
    swipeStyle  = "dark",        -- dark | light | edge (only the turning edge)
    ignoreGCD   = false,         -- the swipe shows the spell's own cooldown only
    cdHide      = false,         -- no icon while the spell's own cooldown runs
    -- A watched buff row while the buff is NOT on you: show | dim | hide. The
    -- slot stays; which buff is up is secret in a fight, so the client's aura
    -- button is what appears over an empty slot (BuffPhase.lua). For the whole
    -- bar also "close": no slots, the client lines up what is on (BuffFlow.lua).
    inactive    = "show",
    textOnly    = false,         -- numbers only: no art, no border, no swipe
    hideZeroCharges = false,     -- the charge number goes while none is left
    barBg       = false,         -- a plate behind the whole bar
    barBgColor  = { r = 0, g = 0, b = 0, a = 0.5 },
    -- Bar glows (BuffGlow.lua): a row lights up while one of its chosen buffs
    -- is on you, here and on every action button holding the spell.
    buffGlowType = "proc",
    buffGlowColor = { r = 1, g = 0.86, b = 0.32 },
    buffGlowButtons = true,
    showCountdown = true,
    countdownSize = 12,
    countdownColor = { r = 1, g = 1, b = 1 },
    showCharges = true,
    chargeSize  = 11,
    -- Keybind, item count and aura stacks: three texts that live in three
    -- corners of the icon and are all plain data about us, never about a fight.
    showKeybind = false,
    keybindSize = 10,
    keybindColor = { r = 1, g = 1, b = 1 },
    showCount   = true,
    countSize   = 11,
    countColor  = { r = 1, g = 1, b = 1 },
    readyGlow   = false,
    readyGlowAnyForm = false,    -- ready glow also in a stance/form it cannot be cast in
    glowType    = "pixel",       -- none | pixel | shine | proc
    glowColor   = { r = 1, g = 0.86, b = 0.32 },
    procGlow    = false,         -- the client says the spell lit up
    chargeGlow  = false,         -- every charge of the spell is there
    castableOnly = false,        -- icon shows only while the spell can be cast
    -- While the watched buff is on you the icon shows the buff, in combat
    -- too (BuffPhase.lua). On by default for a bar of the Buffs kind.
    activePhase = false,
    rangeColor  = true,          -- red while the target is out of range
    powerColor  = true,          -- blue while the power for it is missing
    hideMissing = false,         -- item rows you carry none of take no place
    stackGlow   = 0,             -- glow from this many stacks on; 0 is off
    -- Overflow. Everything past maxIcons is handed to another bar, which is
    -- how a long list stays one readable row instead of a wall.
    maxIcons    = 0,             -- 0 is "no limit"
    overflowInto = "",           -- the bar key that takes the rest
    -- Size rules. maxWidth shrinks the icons until the row fits, but never
    -- below minIconSize; past that the row simply grows again.
    maxWidth    = 0,             -- 0 is "no limit"
    minIconSize = 20,
    splitRows   = false,         -- a gap between the two halves of a double row
    splitGap    = 10,
    anchorTo    = "screen",      -- screen | player | target | focus | cursor
    visibility  = "always",      -- always | combat | noncombat | hidden
    conds       = false,         -- extra conditions, ALL of them must hold
    opacity     = 1,
    oocFade     = false,
    oocAlpha    = 0.4,
    spells      = false,         -- per spec, see CM.Spells()
    -- Position and scale in the shape the house mover expects, so /vedit
    -- moves a bar like every other frame in the suite.
    x           = 0,
    y           = -180,
    scale       = 1,
}

local mod = ns:RegisterModule("cooldownmanager", {
    name        = "Cooldown Manager",
    group       = "HUD",
    description = "Icon bars for your own spell cooldowns, with the swipe and the countdown drawn by the client so they keep running in combat.",
    defaults = {
        -- Off out of the box. The suite already draws a lot at first login,
        -- and a set of cooldown rows is a choice, not a default -- the
        -- settings page shows a live preview of what turning it on gives you
        -- without turning it on.
        enabled = false,
        bars = {},              -- filled at first use, see CM.EnsureBars()
        barOrder = {},          -- bar keys in display order
        nextBarId = 1,
    },
})
CM.mod = mod

function CM.db() return mod.db end

-- ---------------------------------------------------------------- spec --

-- The spell list is per specialisation: a Forever character switching talents
-- wants a different row. The key is the spec index, or "0" while the client
-- cannot answer, which keeps it a valid table key either way.
function CM.SpecKey()
    local idx = C_SpecializationInfo.GetSpecialization()
    if type(idx) ~= "number" then return "0" end
    return tostring(idx)
end

-- ---------------------------------------------------------------- entries --
--
-- A row on a bar is a TABLE, not a bare id: { id = 1234, kind = "spell" } plus
-- whatever that one row overrides. Every setting a bar has can be answered
-- per row, and a key that is nil means "whatever the bar says" -- which is why
-- an entry carries no defaults of its own. CM.Val is the only reader.
--
-- Old profiles hold plain numbers; CM.Normalize turns them into entries the
-- first time a list is touched, so nothing else in the module has to know.
function CM.Normalize(list)
    for i = 1, #list do
        if type(list[i]) == "number" then
            list[i] = { id = list[i], kind = "spell" }
        elseif type(list[i]) == "table" and list[i].kind == nil then
            list[i].kind = "spell"
        end
    end
    return list
end

-- One spell, any rank. Every rank of a spell carries the same name, and the
-- spellbook keeps only the top one: a row saved at rank 1 and the book's new
-- rank 2 are the same row, and an id comparison alone drew it twice.
function CM.SameSpell(a, b)
    if a == b then return true end
    if type(a) ~= "number" or type(b) ~= "number" then return false end
    local na, nb = C_Spell.GetSpellName(a), C_Spell.GetSpellName(b)
    return type(na) == "string" and na ~= "" and na == nb
end

-- Does this row stand for that id? The kind is part of the match (trinket
-- slot 13 is not spell 13); spells also match across their ranks.
function CM.RowIs(e, id, kind)
    if type(e) ~= "table" then return false end
    if kind ~= nil and e.kind ~= kind then return false end
    if e.id == id then return true end
    return e.kind == "spell" and CM.SameSpell(e.id, id)
end

-- The one setting reader. An entry wins over the bar; nil falls through.
function CM.Val(bar, entry, key)
    if entry then
        local v = entry[key]
        if v ~= nil then return v end
    end
    return bar[key]
end

-- The spell list of one bar for the current spec. Created on demand so a
-- fresh profile carries no empty tables for specs nobody plays.
function CM.Spells(bar, specKey)
    specKey = specKey or CM.SpecKey()
    if type(bar.spells) ~= "table" then bar.spells = {} end
    local list = bar.spells[specKey]
    if type(list) ~= "table" then
        list = CM.SeedFor(bar.seed)
        bar.spells[specKey] = list
    end
    return CM.Normalize(list)
end

-- Every spec this character has a list for, plus the one it is in right now.
-- The names come from the client when it answers and are numbered when it
-- does not, which on this build it often does not.
function CM.SpecValues(bar)
    local out, seen = {}, {}
    local current = CM.SpecKey()
    local function add(key)
        if seen[key] then return end
        seen[key] = true
        local name
        local idx = tonumber(key)
        if idx and idx > 0 then
            local ok, _, n = pcall(C_SpecializationInfo.GetSpecializationInfo, idx)
            if ok and type(n) == "string" and n ~= "" then name = n end
        end
        out[#out + 1] = { value = key, text = name or (L["Specialisation"] .. " " .. key) }
    end
    add(current)
    if type(bar.spells) == "table" then
        for key in pairs(bar.spells) do add(key) end
    end
    return out, current
end

-- Take another spec's list over into this one. A copy, not a share: editing
-- the row afterwards must not reach back into the spec it came from.
function CM.CopySpec(bar, fromKey)
    local from = bar.spells and bar.spells[fromKey]
    if type(from) ~= "table" or fromKey == CM.SpecKey() then return false end
    CM.Normalize(from)
    bar.spells[CM.SpecKey()] = CopyTable(from)
    return true
end

-- What the client puts in one of its own categories, as plain spell ids.
-- Two members of the enum, HiddenActive and HiddenPassive, are rejected by
-- the getter with "bad argument #1" (seen in the client), so every call is
-- pcalled rather than trusted.
function CM.SeedFor(categoryName)
    local out = {}
    local CV = _G.C_CooldownViewer
    local cat = categoryName and Enum.CooldownViewerCategory and Enum.CooldownViewerCategory[categoryName]
    if not (CV and CV.GetCooldownViewerCategorySet and cat) then return out end
    local ok, ids = pcall(CV.GetCooldownViewerCategorySet, cat, false)
    if not ok or type(ids) ~= "table" then return out end
    for _, id in ipairs(ids) do
        local info = CV.GetCooldownViewerCooldownInfo(id)
        local sid = info and (info.overrideSpellID or info.spellID)
        if type(sid) == "number" and C_Spell.GetSpellName(sid) then
            out[#out + 1] = { id = sid, kind = "spell" }
        end
    end
    return out
end

-- ---------------------------------------------------------------- bars --

-- The three bars a new profile starts with. They differ only in name and
-- icon size; everything else a user changes per bar afterwards.
-- The client's own cooldown viewer does carry data on this build (checked
-- 2026-09-20: Essential 3, Utility 2, TrackedBuff 6 on a warrior), so a new
-- bar starts with what the client itself considers that category -- nobody
-- should have to fill three empty rows by hand before seeing anything.
local STARTERS = {
    { key = "cooldowns", name = "Cooldowns", iconSize = 42, seed = "Essential" },
    { key = "utility",   name = "Utility",   iconSize = 36, seed = "Utility" },
    { key = "buffs",     name = "Buffs",     iconSize = 32, seed = "TrackedBuff" },
}

function CM.EnsureBars()
    local db = CM.db()
    if type(db.bars) ~= "table" then db.bars = {} end
    if type(db.barOrder) ~= "table" then db.barOrder = {} end
    if #db.barOrder > 0 then return end
    for _, s in ipairs(STARTERS) do
        local bar = CopyTable(CM.BAR_DEFAULTS)
        bar.name, bar.iconSize, bar.seed = s.name, s.iconSize, s.seed
        if s.seed == "TrackedBuff" then bar.activePhase = true end
        db.bars[s.key] = bar
        db.barOrder[#db.barOrder + 1] = s.key
    end
end

-- Every bar goes through here, so this is where a table that predates a
-- setting gets the missing key. The defaults are applied ONCE per bar at
-- creation; an imported profile never saw that pass.
-- Raised whenever BAR_DEFAULTS grows a key. A bar filled by an OLDER version
-- of this file is filled again: without that, a saved bar from before a new
-- setting existed reaches the paint pass with the key missing, and the first
-- thing that reads bar.countColor.r takes the whole bar down.
CM.DEFAULTS_VERSION = 5

function CM.Bar(key)
    local db = CM.db()
    local bar = db.bars and db.bars[key]
    if bar and bar._filled ~= CM.DEFAULTS_VERSION then
        -- 4: a Buffs bar from before shows its buffs (the reason it exists)
        if (tonumber(bar._filled) or 0) < 4 and bar.seed == "TrackedBuff" and bar.activePhase == nil then
            bar.activePhase = true
        end
        ns:ApplyDefaults(bar, CM.BAR_DEFAULTS)
        bar._filled = CM.DEFAULTS_VERSION
    end
    return bar
end

-- A new bar, optionally of a KIND.
--
-- The kind is the client's own cooldown-viewer category, and it is stored
-- rather than resolved here: CM.Spells fills a bar from its seed the first
-- time a spec asks for it, so a bar added for a spec you are not in fills
-- correctly when you get there instead of being filled once, now, wrongly.
function CM.AddBar(name, seed)
    local db = CM.db()
    if #db.barOrder >= CM.MAX_BARS then return nil end
    db.nextBarId = (tonumber(db.nextBarId) or 1) + 1
    local key = "bar" .. db.nextBarId
    local bar = CopyTable(CM.BAR_DEFAULTS)
    bar.seed = seed
    if seed == "TrackedBuff" then bar.activePhase = true end
    bar.name = name or (L["Bar"] .. " " .. tostring(db.nextBarId))
    db.bars[key] = bar
    db.barOrder[#db.barOrder + 1] = key
    CM.BuildBar(key)
    return key
end

function CM.RemoveBar(key)
    local db = CM.db()
    for i, k in ipairs(db.barOrder) do
        if k == key then table.remove(db.barOrder, i); break end
    end
    -- What the bar took over from others goes on to where it sent its own, or
    -- stays at home: a limit with nowhere to send the rest would hide rows
    -- nobody took off a bar.
    local heir = db.bars[key] and db.bars[key].overflowInto or ""
    for _, k in ipairs(db.barOrder) do
        local other = db.bars[k]
        if other and other.overflowInto == key then
            if heir ~= "" and heir ~= k and db.bars[heir] then
                other.overflowInto = heir
            else
                other.overflowInto, other.maxIcons = "", 0
            end
        end
    end
    db.bars[key] = nil
    CM.DropFrame(key)
    -- its glows on the action buttons and its overflow on other bars go too
    CM.RestyleAll()
end

-- The frame of a bar that is gone: out of the edit mode, and what its icons
-- hold of the client's is handed back. A frame cannot be destroyed, so it
-- stays behind, hidden.
function CM.DropFrame(key)
    local frame = CM.frames and CM.frames[key]
    if not frame then return end
    CM.frames[key] = nil
    frame:SetScript("OnUpdate", nil)
    frame:Hide()
    for _, icon in ipairs(frame.icons or {}) do CM.ReleaseIcon(icon) end
    CM.BuffFlow.Release(frame)
    if frame.mover then ns:RemoveMover(frame.mover) end
end

-- ---------------------------------------------------------------- spells --

-- Every entry of the spellbook, the player's and the pet's, in book order:
-- fn(item, slot, bank, line). `line` is the skill line's number, nil for a pet.
function CM.WalkSpellbook(fn)
    local banks = Enum.SpellBookSpellBank
    local lines = C_SpellBook.GetNumSpellBookSkillLines and C_SpellBook.GetNumSpellBookSkillLines() or 0
    for i = 1, lines do
        local line = C_SpellBook.GetSpellBookSkillLineInfo(i)
        if line then
            for slot = line.itemIndexOffset + 1, line.itemIndexOffset + line.numSpellBookItems do
                local item = C_SpellBook.GetSpellBookItemInfo(slot, banks.Player)
                if item then fn(item, slot, banks.Player, i) end
            end
        end
    end
    local n = C_SpellBook.HasPetSpells and C_SpellBook.HasPetSpells()
    for slot = 1, (type(n) == "number" and n or 0) do
        local item = C_SpellBook.GetSpellBookItemInfo(slot, banks.Pet)
        if item then fn(item, slot, banks.Pet) end
    end
end

-- Everything the player can put on a bar, read from the spellbook: active
-- spells only, no passives, both the player's book and the pet's.
--
-- The client's cooldown viewer would be the nicer source, but its categories
-- are empty here, so it is asked first and the book fills in the rest.
function CM.CollectCandidates()
    local out, seen = {}, {}

    -- Keyed by name: two ranks of one spell are one candidate. A later rank
    -- from the book replaces an earlier one, the book lists them in order.
    local function add(spellID, source)
        if type(spellID) ~= "number" then return end
        local name = C_Spell.GetSpellName(spellID)
        if type(name) ~= "string" or name == "" then return end
        local had = seen[name]
        if had then
            if source == "book" and had.source == "book" then
                had.spellID = spellID
                had.icon = C_Spell.GetSpellTexture(spellID)
            end
            return
        end
        out[#out + 1] = {
            spellID = spellID,
            name = name,
            icon = C_Spell.GetSpellTexture(spellID),
            source = source,
        }
        seen[name] = out[#out]
    end

    -- 1. The client's own catalogue, when it carries anything.
    local CV = _G.C_CooldownViewer
    if CV and CV.GetCooldownViewerCategorySet and Enum.CooldownViewerCategory then
        for _, category in pairs(Enum.CooldownViewerCategory) do
            local ok, ids = pcall(CV.GetCooldownViewerCategorySet, category, false)
            if ok and type(ids) == "table" then
                for _, id in ipairs(ids) do
                    local info = CV.GetCooldownViewerCooldownInfo(id)
                    -- An override replaces the base spell while it is active,
                    -- and a linked id is the form the player actually casts.
                    local sid = info and (info.overrideSpellID or info.spellID)
                    if sid then add(sid, "viewer") end
                end
            end
        end
    end

    -- 2. The spellbook. Passives have no cooldown worth a row.
    CM.WalkSpellbook(function(item, _, _, line)
        if item.spellID and not item.isPassive then add(item.spellID, line and "book" or "pet") end
    end)

    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end

-- Cached. The settings search calls GetOptions for every module and tab on
-- every keystroke, and a full walk of the spellbook per keystroke is not
-- something a picker list is worth. Dropped when the spellbook changes.
function CM.Candidates()
    if not CM.candidates then CM.candidates = CM.CollectCandidates() end
    return CM.candidates
end

-- The buffs the client's own cooldown viewer follows (its TrackedBuff and
-- TrackedBar categories), with their artwork: what the plus menu of a Buffs
-- bar and the bar glow list offer. Asked when a menu opens, never cached --
-- a buff added in the client's window should be there on the next click.
function CM.TrackedBuffs()
    local out, seen = {}, {}
    local CV = _G.C_CooldownViewer
    local cats = Enum.CooldownViewerCategory
    if not (CV and CV.GetCooldownViewerCategorySet and CV.GetCooldownViewerCooldownInfo and cats) then return out end
    for _, cat in ipairs({ cats.TrackedBuff, cats.TrackedBar }) do
        local ok, ids = pcall(CV.GetCooldownViewerCategorySet, cat, false)
        if cat ~= nil and ok and type(ids) == "table" then
            for _, cid in ipairs(ids) do
                local okInfo, info = pcall(CV.GetCooldownViewerCooldownInfo, cid)
                local sid = okInfo and type(info) == "table" and (info.overrideSpellID or info.spellID)
                if type(sid) == "number" and ns.CanRead(sid) then
                    local name = C_Spell.GetSpellName(sid)
                    if type(name) == "string" and name ~= "" and not seen[name] then
                        seen[name] = true
                        out[#out + 1] = { spellID = sid, name = name, icon = C_Spell.GetSpellTexture(sid) }
                    end
                end
            end
        end
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end

-- The client's own cooldown manager window, where a buff it does not follow
-- yet is added. Out of combat only: it is a UI panel.
function CM.OpenClientCooldownViewer()
    if ns:InCombat() then return end
    if not _G.CooldownViewerSettings and C_AddOns and C_AddOns.LoadAddOn then
        pcall(C_AddOns.LoadAddOn, "Blizzard_CooldownViewer")
    end
    local f = _G.CooldownViewerSettings
    if f and f.ShowUIPanel then
        f:ShowUIPanel()
    elseif f and f.TogglePanel then
        f:TogglePanel()
    end
end

-- Filler for the settings preview. A bar someone is still styling is often
-- empty or nearly so, and an empty row shows nothing of the size, spacing or
-- border being set. These ids are never saved; they exist for as long as the
-- page is open.
function CM.PreviewFill(list, want)
    local out = {}
    for i = 1, #list do out[i] = list[i] end
    if #out >= want then return out end
    for _, cand in ipairs(CM.Candidates()) do
        if #out >= want then break end
        local dup = false
        for _, e in ipairs(out) do
            if CM.RowIs(e, cand.spellID, "spell") then dup = true; break end
        end
        if not dup then out[#out + 1] = { id = cand.spellID, kind = "spell" } end
    end
    return out
end

-- Is this spell already on a bar? Used to grey it out in the picker.
function CM.SpellBarName(id, kind)
    local db = CM.db()
    for _, key in ipairs(db.barOrder or {}) do
        local bar = db.bars[key]
        if bar then
            for _, e in ipairs(CM.Spells(bar)) do
                if CM.RowIs(e, id, kind or "spell") then return bar.name end
            end
        end
    end
    return nil
end

-- ---------------------------------------------------------------- slots --
--
-- A third kind of row: an EQUIPMENT SLOT. The row is the slot, not the item in
-- it, so a trinket swapped between dungeons keeps its place on the bar instead
-- of leaving a hole and needing to be added again.
--
-- Everything downstream still only knows spells and items, so the slot is
-- resolved to whatever is worn in it at paint time -- one function, called
-- wherever an id is needed.
CM.SLOTS = {
    { id = 13, g = "TRINKET0SLOT_UNIQUE" },
    { id = 14, g = "TRINKET1SLOT_UNIQUE" },
    { id = 1,  g = "HEADSLOT" },
    { id = 2,  g = "NECKSLOT" },
    { id = 3,  g = "SHOULDERSLOT" },
    { id = 15, g = "BACKSLOT" },
    { id = 5,  g = "CHESTSLOT" },
    { id = 9,  g = "WRISTSLOT" },
    { id = 10, g = "HANDSSLOT" },
    { id = 6,  g = "WAISTSLOT" },
    { id = 7,  g = "LEGSSLOT" },
    { id = 8,  g = "FEETSLOT" },
    { id = 11, g = "FINGER0SLOT_UNIQUE" },
    { id = 16, g = "MAINHANDSLOT" },
    { id = 17, g = "SECONDARYHANDSLOT" },
}

-- The client's own name for a slot, so the menu reads in the player's
-- language without a locale entry of ours for every piece of armour.
function CM.SlotName(slotID)
    for _, slot in ipairs(CM.SLOTS) do
        if slot.id == slotID then
            local name = _G[slot.g]
            if type(name) == "string" and name ~= "" then return name end
            return slot.g
        end
    end
    return tostring(slotID)
end

-- What an entry POINTS AT right now: its own id for a spell or an item, and
-- for a slot whatever is worn there. An empty slot answers nil, and the icon
-- that draws it stays blank rather than drawing the last thing it saw.
-- Name -> the rank of that spell the spellbook holds. A row keeps the id it
-- was saved with (rank 1, or an id typed in by hand); what it DRAWS is the
-- rank the character has now. Passives are left out: a talent passive that
-- shares a name with a buff must not take the buff's place. Built on first
-- use, dropped on SPELLS_CHANGED.
local topRank

local function buildTopRank()
    local map = {}
    CM.WalkSpellbook(function(item, slot, bank)
        local sid = item.spellID
        if type(sid) ~= "number" or item.isPassive then return end
        local name = item.name
        if type(name) ~= "string" or name == "" then name = C_Spell.GetSpellName(sid) end
        if type(name) ~= "string" or name == "" then return end
        local low = false
        if C_SpellBook.IsSpellBookItemLowRank then
            local ok, v = pcall(C_SpellBook.IsSpellBookItemLowRank, slot, bank)
            low = ok and v == true
        end
        -- A low rank never pushes out a higher one already found.
        if map[name] == nil or not low then map[name] = sid end
    end)
    return map
end

function CM.CurrentRank(spellID)
    if type(spellID) ~= "number" then return spellID end
    if not topRank then topRank = buildTopRank() end
    local name = C_Spell.GetSpellName(spellID)
    local top = type(name) == "string" and topRank[name] or nil
    return top or spellID
end

function CM.InvalidateRanks() topRank = nil end

-- Item families on one row: the best one you carry, else the best of them
-- (for its icon). Forever's own item ids (wago.tools, product wowf), best
-- first; the second of each pair is the stone a talent improves.
CM.PRESETS = {
    [1] = { key = "healthstone", items = { 19013, 19012, 9421, 19011, 19010, 5510, 19009, 19008, 5509,
                                           19007, 19006, 5511, 19005, 19004, 5512 } },
    [2] = { key = "soulstone",   items = { 16896, 16895, 16893, 16892, 5232 } },
}

local function bestCarried(preset)
    for _, id in ipairs(preset.items) do
        local ok, n = pcall(C_Item.GetItemCount, id)
        if ok and ns.CanRead(n) and type(n) == "number" and n > 0 then return id end
    end
    return preset.items[1]
end

function CM.Resolve(entry)
    if type(entry) ~= "table" then return nil, "spell" end
    if entry.kind == "spell" then return CM.CurrentRank(entry.id), "spell" end
    if entry.kind == "preset" then
        local preset = CM.PRESETS[entry.id]
        return preset and bestCarried(preset) or nil, "item"
    end
    if entry.kind ~= "slot" then return entry.id, entry.kind end
    local itemID = GetInventoryItemID("player", entry.id)
    if type(itemID) == "number" then return itemID, "item" end
    return nil, "item"
end

function CM.AddSpell(barKey, spellID, kind)
    local bar = CM.Bar(barKey)
    if not bar or type(spellID) ~= "number" then return end
    kind = kind or "spell"
    local list = CM.Spells(bar)
    -- Already on this bar, at any rank: the row stays where it is and keeps
    -- its own settings; only the id follows the pick.
    for _, e in ipairs(list) do
        if CM.RowIs(e, spellID, kind) then
            e.id = spellID
            CM.RestyleAll()
            return
        end
    end
    -- A row lives on one bar only: adding it elsewhere moves it, which is
    -- what someone dragging it to another bar means -- settings and all.
    local row = CM.RemoveSpellEverywhere(spellID, kind) or {}
    row.id, row.kind = spellID, kind
    list[#list + 1] = row
    -- Restyle, not Refresh: the number of icons changed, and only Restyle
    -- creates them.
    CM.RestyleAll()
end

-- The KIND is part of the match. Without it, adding trinket slot 13 swept
-- away any other row that happened to carry the number 13. A spell matches
-- across its ranks, so adding the new rank moves the old row. Returns a
-- row taken out, so a move can carry its settings along.
function CM.RemoveSpellEverywhere(spellID, kind)
    local db = CM.db()
    local taken
    for _, key in ipairs(db.barOrder or {}) do
        local bar = db.bars[key]
        if bar then
            local list = CM.Spells(bar)
            for i = #list, 1, -1 do
                if CM.RowIs(list[i], spellID, kind) then
                    taken = table.remove(list, i)
                end
            end
        end
    end
    return taken
end

function CM.RemoveSpell(barKey, index)
    local bar = CM.Bar(barKey)
    if not bar then return end
    local list = CM.Spells(bar)
    table.remove(list, index)
    CM.RestyleAll()
end

function CM.MoveSpell(barKey, from, to)
    local bar = CM.Bar(barKey)
    if not bar then return end
    local list = CM.Spells(bar)
    if not list[from] or to < 1 or to > #list then return end
    local id = table.remove(list, from)
    table.insert(list, to, id)
    CM.RestyleAll()
end

-- ---------------------------------------------------------------- refresh --

function CM.RefreshAll()
    local db = CM.db()
    for _, key in ipairs(db.barOrder or {}) do CM.Refresh(key) end
end

-- SPELL_UPDATE_COOLDOWN fires several times for one cast, and a refresh walks
-- every icon on every bar. One pass per frame is enough: the swipe and the
-- countdown are driven by the engine afterwards, not by this.
local pending

function CM.RequestRefresh()
    if pending then return end
    pending = true
    ns.NextFrame(function()
        pending = false
        CM.RefreshAll()
    end)
end

function CM.RestyleAll()
    local db = CM.db()
    for _, key in ipairs(db.barOrder or {}) do CM.Restyle(key) end
    CM.BuffGlow.RebuildButtons()
end

function CM.UpdateVisibilityAll()
    local db = CM.db()
    for _, key in ipairs(db.barOrder or {}) do CM.UpdateVisibility(key) end
end

-- ---------------------------------------------------------------- lifecycle --

local function buildAll()
    CM.EnsureBars()
    local db = CM.db()
    for _, key in ipairs(db.barOrder) do CM.BuildBar(key) end
    CM.Bindings.Rebuild()
    CM.RefreshAll()
    CM.UpdateVisibilityAll()
end

function mod:OnEnable()
    self:RegisterEvent("PLAYER_ENTERING_WORLD", function()
        buildAll()
        -- Right after logging in the client still calls a spell usable that
        -- needs a totem (Fire Nova without a fire totem), and no
        -- SPELL_UPDATE_USABLE follows once it knows better: ask once more.
        C_Timer.After(2, CM.RequestRefresh)
    end)
    -- A new spell, a talent change or a spec change all change what the bars
    -- should show; the icons are rebuilt from the saved list either way.
    self:RegisterEvent("SPELLS_CHANGED", function()
        CM.candidates = nil
        CM.BuffPhase.Invalidate()
        CM.InvalidateRanks()
        -- A new rank is a new buff id: the buff phase containers are made
        -- with their ids, so only a restyle reaches them -- out of combat.
        if ns:InCombat() then CM.restyleAfterCombat = true else CM.RestyleAll() end
    end)
    self:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED", function()
        -- A different spec means a different list and a different icon count.
        CM.candidates = nil
        CM.InvalidateRanks()
        CM.Talents.Invalidate()
        CM.RestyleAll()
    end)
    -- A talent picked or dropped: rows with talent conditions come and go.
    local function talentsChanged()
        CM.Talents.Invalidate()
        CM.RestyleAll()
        CM.RefreshPreview()
    end
    self:RegisterEvent("TRAIT_CONFIG_UPDATED", talentsChanged)
    self:RegisterEvent("PLAYER_TALENT_UPDATE", talentsChanged)
    self:RegisterEvent("ACTIVE_COMBAT_CONFIG_CHANGED", talentsChanged)
    self:RegisterEvent("TRAIT_CONFIG_LIST_UPDATED", talentsChanged)
    self:RegisterEvent("PLAYER_REGEN_DISABLED", function() CM.UpdateVisibilityAll() end)
    self:RegisterEvent("PLAYER_REGEN_ENABLED", function()
        -- a proc that ended with a secret id stays in CM.procs; out of the
        -- fight the client's own overlay answer is the whole truth again
        wipe(CM.procs)
        CM.UpdateVisibilityAll()
        if CM.restyleAfterCombat then
            CM.restyleAfterCombat = nil
            CM.RestyleAll()
        end
        -- a stance or form page turned in the fight moved the spells
        CM.BuffGlow.RebuildButtons()
        CM.RequestRefresh()
    end)
    -- The cooldown of a spell we show has started or ended. The duration
    -- object is re-fetched here; the engine does the rest on its own.
    self:RegisterEvent("SPELL_UPDATE_COOLDOWN", function() CM.RequestRefresh() end)
    self:RegisterEvent("SPELL_UPDATE_CHARGES", function() CM.RequestRefresh() end)
    -- Power gained or spent, a target that makes a spell usable: "only while
    -- castable" asks the client again.
    self:RegisterEvent("SPELL_UPDATE_USABLE", function() CM.RequestRefresh() end)
    -- A totem that ends outside combat changes what is usable (Fire Nova
    -- needs a fire totem) without SPELL_UPDATE_USABLE.
    self:RegisterEvent("PLAYER_TOTEM_UPDATE", function() CM.RequestRefresh() end)
    -- An aura on us drives the active phase and the stack glow; a bag change
    -- drives the item count. Both are cheap refreshes, both coalesced.
    self:RegisterEvent("UNIT_AURA", function(_, unit)
        if unit == "player" then CM.RequestRefresh() end
    end)
    -- A bar that hides what you do not carry changes its icon COUNT with the
    -- bags, and only a restyle makes or drops icons.
    -- In a fight the icons stay where they are (a stone used up keeps its
    -- slot, on cooldown): moving them would hand every buff container behind
    -- it another row. The bar closes up when the fight ends.
    self:RegisterEvent("BAG_UPDATE_DELAYED", function()
        for _, key in ipairs(CM.db().barOrder or {}) do
            local bar = CM.Bar(key)
            if bar and bar.hideMissing then
                if ns:InCombat() then CM.restyleAfterCombat = true else CM.RestyleAll(); return end
            end
        end
        CM.RequestRefresh()
    end)
    -- The client watches the range of every spell we asked about and says
    -- when an answer changed; which one may be secret, so all are asked again.
    self:RegisterEvent("SPELL_RANGE_CHECK_UPDATE", function() CM.Range.UpdateAll() end)

    -- The key an icon shows comes from the action bars, so it is rebuilt when
    -- a binding or a slot changes -- and once at login, when both are known.
    -- Once per frame: a spec change or a setup load sends the slot event for
    -- every slot, and each rebuild reads all of them.
    local rebindQueued = false
    local function rebind()
        if rebindQueued then return end
        rebindQueued = true
        ns.NextFrame(function()
            rebindQueued = false
            if not mod.active then return end
            CM.Bindings.Rebuild()
            CM.BuffGlow.RebuildButtons()
            CM.RequestRefresh()
        end)
    end
    self:RegisterEvent("UPDATE_BINDINGS", rebind)
    self:RegisterEvent("ACTIONBAR_SLOT_CHANGED", rebind)
    self:RegisterEvent("ACTIONBAR_PAGE_CHANGED", rebind)
    -- A stance, form or stealth swap turns the main bar's page without a
    -- slot event; the bar glows sit on button objects and must follow.
    self:RegisterEvent("UPDATE_BONUS_ACTIONBAR", rebind)
    self:RegisterEvent("UPDATE_SHAPESHIFT_FORM", rebind)
    self:RegisterEvent("UPDATE_OVERRIDE_ACTIONBAR", rebind)
    self:RegisterEvent("UPDATE_VEHICLE_ACTIONBAR", rebind)

    -- The client's own "this spell lit up" pair. The spell id may be secret in
    -- a fight; CM.SetProc drops the ones it may not place.
    -- A next-swing ability queued or let go: the client says so with these,
    -- the same pair its action bars repaint their checked state on.
    self:RegisterEvent("CURRENT_SPELL_CAST_CHANGED", function() CM.UpdateQueued() end)
    self:RegisterEvent("ACTIONBAR_UPDATE_STATE", function() CM.UpdateQueued() end)

    self:RegisterEvent("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", function(_, spellID)
        CM.SetProc(spellID, true)
    end)
    self:RegisterEvent("SPELL_ACTIVATION_OVERLAY_GLOW_HIDE", function(_, spellID)
        CM.SetProc(spellID, false)
    end)

    -- Everything the extra visibility conditions ask about, plus the frames an
    -- attached bar hangs off -- a target frame only exists while you have one.
    local function reconsider()
        CM.UpdateVisibilityAll()
        CM.Range.UpdateAll()
        for key in pairs(CM.frames or {}) do CM.ApplyAnchor(key) end
    end
    self:RegisterEvent("PLAYER_TARGET_CHANGED", reconsider)
    self:RegisterEvent("PLAYER_FOCUS_CHANGED", reconsider)
    self:RegisterEvent("GROUP_ROSTER_UPDATE", reconsider)
    self:RegisterEvent("ZONE_CHANGED_NEW_AREA", reconsider)
    self:RegisterEvent("PLAYER_UPDATE_RESTING", reconsider)
    self:RegisterEvent("PLAYER_MOUNT_DISPLAY_CHANGED", reconsider)

    -- The cooldown setters are protected functions on this client. A blocked
    -- call raises nothing at all, so the only way to learn about it is to
    -- listen for the client's own complaint -- once, not once per icon.
    self:RegisterEvent("ADDON_ACTION_BLOCKED", function(_, addon, func)
        if addon ~= ns.NAME or CM.blockedReported then return end
        CM.blockedReported = true
        ns:Print(L["The client blocked %s. The cooldown swipes cannot run in combat on this build; please report the output of /vfsecrets cd."],
            tostring(func))
    end)

    if not CM.profileHooked then
        CM.profileHooked = true
        hooksecurefunc(ns, "LoadProfile", function() CM.OnProfileChanged() end)
        -- The one signal that says "the player moved this frame", as opposed
        -- to the many that say "it was re-applied". A bar hanging off the
        -- player frame turns that drop into an offset from its anchor.
        hooksecurefunc(ns, "OnMoverRepositioned", function(_, mover)
            local key = mover and mover.key and mover.key:match("^cooldownbar_(.+)$")
            if not key then return end
            CM.OnMoved(key)
            if CM.frames[key] and CM.Bar(key) then CM.BuffFlow.Place(CM.frames[key], CM.Bar(key)) end
        end)
    end

    if CM.HookPreview then CM.HookPreview() end
    if IsLoggedIn() then buildAll() end

    ns:RegisterSlash({ key = "COOLDOWNS", commands = { "/vfcd" },
        desc = "Open the cooldown bar settings.",
    })
end

ns.Slash.COOLDOWNS = function()
    local f = ns.UI:CreateMainFrame()
    f:Show()
    ns.UI:PopulateSidebar()
    ns.UI:ShowModulePage("cooldownmanager")
end

-- A profile switch repoints mod.db. Every mover was handed the OLD bar
-- table and would keep writing a drag into the profile the player just left,
-- and a bar that only the new profile has would never be built.
function CM.OnProfileChanged()
    if not mod.active then return end
    CM.EnsureBars()
    local db = CM.db()
    for key, frame in pairs(CM.frames) do
        local bar = CM.Bar(key)
        if bar then
            if frame.mover then frame.mover.opts.db = bar end
        else
            CM.DropFrame(key)
        end
    end
    for _, key in ipairs(db.barOrder) do CM.BuildBar(key) end
    CM.RestyleAll()
    CM.UpdateVisibilityAll()
end

function mod:OnDisable()
    for _, frame in pairs(CM.frames or {}) do frame:Hide() end
    CM.BuffGlow.ReleaseButtons()
end
