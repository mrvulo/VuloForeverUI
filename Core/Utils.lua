-- General helpers used by multiple modules.
local _, ns = ...

-- The format string is almost always a translated L[...]. A translation that
-- drops or reorders a %s would otherwise throw INSIDE the function the addon
-- uses to report errors -- including the event dispatcher's own reporter.
-- Falling back to the unformatted text keeps the message readable and visible.
local function safeFormat(msg, ...)
    if select("#", ...) == 0 then return msg end
    local ok, out = pcall(string.format, msg, ...)
    return ok and out or (tostring(msg) .. " |cffff5555[format?]|r")
end

function ns:Print(msg, ...)
    DEFAULT_CHAT_FRAME:AddMessage(ns.PREFIX .. ": " .. tostring(safeFormat(msg, ...)))
end

function ns:Debug(msg, ...)
    if not (ns.db and ns.db.global) or not ns.db.global.debug then return end
    DEFAULT_CHAT_FRAME:AddMessage("|cff888888[VFUI debug]|r " .. tostring(safeFormat(msg, ...)))
end

function ns:InCombat()
    return InCombatLockdown and InCombatLockdown()
end

-- "Do this once the current frame has finished." Thirteen byte-identical copies
-- of the same guarded call, because C_Timer is missing on the oldest clients we
-- still load on -- there the work simply happens inline, which is what those
-- copies did too.
-- While /vfuiprof measures, the deferred work is billed too, under the file
-- and line that asked for it -- a bag window laid out a frame later is still
-- the bags' cost. Off, this is the plain call.
function ns.NextFrame(fn)
    if ns.Prof and ns.Prof.IsActive() then
        local stack = (debugstack(2, 1, 0) or ""):gsub('["%]]', "")
        local where = stack:match("AddOns[/\\][^/\\]+[/\\]([^:]+:%d+)") or "next frame"
        local inner = fn
        fn = function()
            local k0, t0 = collectgarbage("count"), debugprofilestop()
            inner()
            local dt = debugprofilestop() - t0
            ns.Prof.Record(where, dt, collectgarbage("count") - k0)
        end
    end
    if C_Timer and C_Timer.After then C_Timer.After(0, fn) else fn() end
end

-- Newer clients expose a StaticPopup's box as .EditBox, older ones as .editBox,
-- and the oldest only under the global <popupName>EditBox. Thirteen copies of
-- this line had drifted apart: nine of them concatenated self:GetName() with no
-- guard, which errors outright on a nameless popup.
function ns.PopupEditBox(popup)
    if not popup then return nil end
    return popup.EditBox or popup.editBox
        or (popup.GetName and _G[(popup:GetName() or "") .. "EditBox"])
end

-- 1 physical pixel == (768 / physicalScreenHeight) coord units at scale 1.0, divided by the frame's effective scale.
function ns:Pixel(frame, n)
    local _, physH = GetPhysicalScreenSize()
    if not physH or physH <= 0 then physH = 1080 end
    -- The scale of a frame inside a restricted tree (a nameplate) can come back
    -- secret; ns.Num is defined later in the load order but only called here.
    local es = frame and frame.GetEffectiveScale and frame:GetEffectiveScale()
    -- A secret scale is a number to type(), so only ns.Num may decide here.
    if ns.Num then es = ns.Num(es, 1) elseif type(es) ~= "number" then es = 1 end
    if es <= 0 then es = 1 end
    return (n or 1) * (768 / physH) / es
end

-- ---------------------------------------------------------------- pixel borders --
--
-- Borders that stay whole physical pixels. ns:Pixel depends on the frame's
-- effective scale, which moves with the UI scale, a mover's scale and the
-- settings window's scale; every registered layout runs again on each of
-- those (ns.RefreshPixels). Weak keys: a frame that goes away is forgotten.
-- tag: one layout per kind and frame, so a backdrop and our own edges on the
-- same frame do not replace each other.
local pixelLayouts = setmetatable({}, { __mode = "k" })

function ns.PixelLayout(frame, fn, tag)
    local t = pixelLayouts[frame]
    if not t then t = {}; pixelLayouts[frame] = t end
    t[tag or "layout"] = fn
    fn(frame)
end

function ns.RefreshPixels()
    for f, t in pairs(pixelLayouts) do
        for _, fn in pairs(t) do fn(f) end
    end
end

local pixelEvents = CreateFrame("Frame")
pixelEvents:RegisterEvent("UI_SCALE_CHANGED")
pixelEvents:RegisterEvent("DISPLAY_SIZE_CHANGED")
pixelEvents:SetScript("OnEvent", function() ns.RefreshPixels() end)

-- A flat backdrop (WHITE8X8) with an edge of one physical pixel, in place of
-- `edgeSize = 1`, which is one UI unit and only a pixel at a pixel-perfect UI
-- scale. opts.fill adds the centre the colour setters tint, opts.inset keeps
-- that centre inside the edge, opts.outset = a frame the border is drawn one
-- pixel outside of. A new size re-applies the backdrop, which paints it
-- white, so the colours are carried over.
local FLAT = "Interface\\Buttons\\WHITE8X8"
function ns.PixelBackdrop(frame, opts)
    if not (frame and frame.SetBackdrop) then return end
    opts = opts or {}
    ns.PixelLayout(frame, function(f)
        local px = ns:Pixel(f, 1)
        if f._vfPx == px then return end
        local br, bg, bb, ba, cr, cg, cb, ca
        if f._vfPx then
            br, bg, bb, ba = f:GetBackdropBorderColor()
            if opts.fill then cr, cg, cb, ca = f:GetBackdropColor() end
        end
        f._vfPx = px
        if opts.outset then
            f:ClearAllPoints()
            f:SetPoint("TOPLEFT", opts.outset, "TOPLEFT", -px, px)
            f:SetPoint("BOTTOMRIGHT", opts.outset, "BOTTOMRIGHT", px, -px)
        end
        f:SetBackdrop({
            bgFile   = opts.fill and FLAT or nil,
            edgeFile = FLAT,
            edgeSize = px,
            insets   = opts.inset and { left = px, right = px, top = px, bottom = px } or nil,
        })
        if br then f:SetBackdropBorderColor(br, bg, bb, ba) end
        if cr then f:SetBackdropColor(cr, cg, cb, ca) end
    end, "backdrop")
end

function ns:PixelSnap(value, frame)
    local px = ns:Pixel(frame, 1)
    if px <= 0 then return value end
    return math.floor(value / px + 0.5) * px
end

-- Duration text on an engine-made aura button: the client formats the time
-- itself, we only say in which words. Two wordings:
--   short   "58m", "2h", plain seconds under a minute -- fits on an icon
--   spaced  "58 m", "63 m", "12 s", as the client writes under its own row: a
--           unit takes over at one and a half of it, so an hour stays "60 m"
-- Shared, because every aura display in the suite wants the same wording.
-- { from this many seconds, one unit, format }
local AURA_WORDS = {
    short  = { { 0, 1, "%d" },   { 60, 60, "%dm" },  { 3600, 3600, "%dh" },  { 86400, 86400, "%dd" } },
    spaced = { { 0, 1, "%d s" }, { 90, 60, "%d m" }, { 5400, 3600, "%d h" }, { 129600, 86400, "%d d" } },
}
local durationFormatters = {}

function ns.AuraDurationFormatter(wording)
    wording = AURA_WORDS[wording] and wording or "short"
    if durationFormatters[wording] ~= nil then return durationFormatters[wording] or nil end
    durationFormatters[wording] = false
    local util = C_StringUtil
    if not (util and util.CreateNumericRuleFormatter) then return nil end
    local ok, f = pcall(util.CreateNumericRuleFormatter)
    if not ok or not f then return nil end
    local Up = Enum.NumericRuleFormatRounding and Enum.NumericRuleFormatRounding.Up
    local points = {}
    for i, w in ipairs(AURA_WORDS[wording]) do
        points[i] = { threshold = w[1], format = w[3] }
        -- rounding sits on the COMPONENT: on the breakpoint it would only round
        -- `step`, which is not set, and 91 s would read "2m".
        if w[2] > 1 then points[i].components = { { div = w[2], rounding = Up } } end
    end
    if not pcall(f.SetBreakpoints, f, points) then return nil end
    durationFormatters[wording] = f
    return f
end

-- The same words for a time we can read ourselves (weapon enchants).
function ns.AuraDurationWords(seconds, wording)
    local words = AURA_WORDS[wording] or AURA_WORDS.short
    for i = #words, 1, -1 do
        local w = words[i]
        if seconds >= w[1] or i == 1 then return w[3], math.ceil(seconds / w[2]) end
    end
end

-- Four one-pixel edge textures, not a filled quad: outlines an icon or bar
-- without washing it out. Shared by nameplates, the power bar and the arena
-- aura ring, which each hand-rolled the same four textures before.
function ns.MakeEdges(parent, layer)
    local e = {}
    for _, side in ipairs({ "top", "bot", "lft", "rgt" }) do
        local t = parent:CreateTexture(nil, layer or "OVERLAY")
        t:SetColorTexture(0, 0, 0, 1)
        e[side] = t
    end
    return e
end

-- Border of n physical pixels around anchor, offset pad outward; n <= 0 hides it.
function ns.LayoutEdges(edges, anchor, n, r, g, b, a, pad)
    if not edges then return end
    if n <= 0 then for _, t in pairs(edges) do t:Hide() end; return end
    ns.LayoutEdgesAt(edges, anchor, ns:Pixel(anchor, n), r, g, b, a, ns:Pixel(anchor, pad or 0))
end

-- The same four edges at a thickness (and offset) already in the anchor's own
-- units. For a frame that is built in one scale and shown in another -- the
-- nameplate aura buttons are made under UIParent and then moved onto a plate
-- -- where ns:Pixel at build time would measure the wrong parent.
function ns.LayoutEdgesAt(edges, anchor, th, r, g, b, a, off)
    if not edges then return end
    if th <= 0 then for _, t in pairs(edges) do t:Hide() end; return end
    off = off or 0
    local top, bot, lft, rgt = edges.top, edges.bot, edges.lft, edges.rgt
    for _, t in pairs(edges) do t:SetColorTexture(r, g, b, a or 1); t:Show() end
    top:ClearAllPoints(); top:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", -th - off, off); top:SetPoint("BOTTOMRIGHT", anchor, "TOPRIGHT", th + off, off); top:SetHeight(th)
    bot:ClearAllPoints(); bot:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", -th - off, -off); bot:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", th + off, -off); bot:SetHeight(th)
    lft:ClearAllPoints(); lft:SetPoint("TOPRIGHT", anchor, "TOPLEFT", -off, off); lft:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMLEFT", -off, -off); lft:SetWidth(th)
    rgt:ClearAllPoints(); rgt:SetPoint("TOPLEFT", anchor, "TOPRIGHT", off, off); rgt:SetPoint("BOTTOMLEFT", anchor, "BOTTOMRIGHT", off, -off); rgt:SetWidth(th)
end

-- Snap a CENTER offset so the frame's leading EDGE lands on the physical pixel
-- grid. Going through the edge rather than the centre keeps odd-width frames on
-- their half pixel automatically — snapping the centre itself rounds that .5
-- away and the frame creeps a pixel on every save/reload cycle.
function ns:PixelSnapCenter(value, dim, frame)
    local px = ns:Pixel(frame, 1)
    if px <= 0 then return value end
    local half = (dim or 0) / 2
    return math.floor((value - half) / px + 0.5) * px + half
end

-- Class icons come out of Blizzard's character-creation atlas, so there is no
-- art to ship and no client restart to wait for. The coordinates are cut for
-- exactly that texture; any other class-icon sheet uses a different grid.
local CLASS_ICON_TEXTURE = "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes"
local CLASS_ICON_FALLBACK = {
    WARRIOR     = { 0,    0.25, 0,    0.25 },
    MAGE        = { 0.25, 0.49, 0,    0.25 },
    ROGUE       = { 0.49, 0.73, 0,    0.25 },
    DRUID       = { 0.73, 0.97, 0,    0.25 },
    HUNTER      = { 0,    0.25, 0.25, 0.5  },
    SHAMAN      = { 0.25, 0.49, 0.25, 0.5  },
    PRIEST      = { 0.49, 0.73, 0.25, 0.5  },
    WARLOCK     = { 0.73, 0.97, 0.25, 0.5  },
    PALADIN     = { 0,    0.25, 0.5,  0.75 },
}

-- Returns texture, {left, right, top, bottom} — or nil for an unknown class.
function ns:GetClassIcon(classToken)
    if not classToken then return nil end
    local token = classToken:upper()
    local coords = (_G.CLASS_ICON_TCOORDS and _G.CLASS_ICON_TCOORDS[token])
        or CLASS_ICON_FALLBACK[token]
    if not coords then return nil end
    return CLASS_ICON_TEXTURE, coords
end

-- Our own class sheets under Media/ClassSheets. A DIFFERENT grid from Blizzard's
-- atlas above: 8x8 cells, so the coordinates are not interchangeable.
-- These sheets ship with the addon and carry their licence next to them:
-- two are game-icons.net glyphs under CC BY 3.0, one is the author's own work.
-- Nothing here needs a licence we do not have, which is the whole point --
-- art that did was kept out of the repo entirely rather than gitignored, so
-- there is no longer a folder anyone could accidentally reference.
ns.CLASS_SHEET_PATH   = "Interface\\AddOns\\VuloForeverUI\\Media\\ClassSheets\\"
ns.CLASS_SHEET_COORDS = {
    WARRIOR     = { 0,     0.125, 0,     0.125 },
    MAGE        = { 0.125, 0.25,  0,     0.125 },
    ROGUE       = { 0.25,  0.375, 0,     0.125 },
    DRUID       = { 0.375, 0.5,   0,     0.125 },
    EVOKER      = { 0.5,   0.625, 0,     0.125 },
    HUNTER      = { 0,     0.125, 0.125, 0.25  },
    SHAMAN      = { 0.125, 0.25,  0.125, 0.25  },
    PRIEST      = { 0.25,  0.375, 0.125, 0.25  },
    WARLOCK     = { 0.375, 0.5,   0.125, 0.25  },
    PALADIN     = { 0,     0.125, 0.25,  0.375 },
    MONK        = { 0.25,  0.375, 0.25,  0.375 },
    DEMONHUNTER = { 0.375, 0.5,   0.25,  0.375 },
}

-- The nicer class art used by the friends list. Falls back to Blizzard's atlas
-- when the sheet is not on disk, so a stripped install still shows an icon
-- rather than a blank square.
function ns:GetVuloClassIcon(classToken, sheet)
    if not classToken then return ns:GetClassIcon(classToken) end
    local token  = classToken:upper()
    local coords = ns.CLASS_SHEET_COORDS[token]
    if not coords then return ns:GetClassIcon(classToken) end

    local path = ns.CLASS_SHEET_PATH .. (sheet or "vuloepic") .. ".tga"
    if _G.GetFileIDFromPath and not _G.GetFileIDFromPath(path) then
        return ns:GetClassIcon(classToken)
    end
    return path, coords
end

-- The bags a player carries. Asked of the client rather than assumed: this
-- build may or may not have a reagent bag, and a bag id that does not exist
-- answers with no slots, which is the same as not being there.
-- One ItemLocation for a bag slot, reused by every caller: creating one
-- copies the whole mixin into a new table, and the bags asked for one per
-- slot on every bag update and every repaint. Valid only until the next call
-- -- read what you need from it and let it go; never keep it.
local sharedLoc
function ns.BagSlotLocation(bag, slot)
    if sharedLoc then sharedLoc:SetBagAndSlot(bag, slot)
    else sharedLoc = ItemLocation:CreateFromBagAndSlot(bag, slot) end
    return sharedLoc
end

-- Lower case for comparing what a player types with a name. string.lower leaves
-- UTF-8 capitals alone; the ones a German, French, Spanish or Portuguese name
-- starts a word with are folded by hand. All of them start with byte 195.
local FOLD = {
    ["Ä"] = "ä", ["Ö"] = "ö", ["Ü"] = "ü", ["É"] = "é", ["È"] = "è", ["Ê"] = "ê",
    ["À"] = "à", ["Á"] = "á", ["Â"] = "â", ["Ç"] = "ç", ["Í"] = "í", ["Ó"] = "ó",
    ["Ú"] = "ú", ["Ñ"] = "ñ", ["Ô"] = "ô", ["Õ"] = "õ", ["Ã"] = "ã",
    ["Ë"] = "ë", ["Î"] = "î", ["Ï"] = "ï", ["Û"] = "û", ["Ù"] = "ù", ["Ì"] = "ì", ["Ò"] = "ò",
}
function ns.FoldCase(s)
    s = s:lower()
    if s:find("\195", 1, true) then s = s:gsub("\195[\128-\191]", FOLD) end
    return s
end

function ns.CarriedBags()
    local out = {}
    local idx = Enum.BagIndex
    local ids = { (idx and idx.Backpack) or 0 }
    for i = 1, (NUM_BAG_SLOTS or 4) do ids[#ids + 1] = i end
    if idx and idx.ReagentBag then ids[#ids + 1] = idx.ReagentBag end

    for _, id in ipairs(ids) do
        local slots = C_Container.GetContainerNumSlots(id)
        if type(slots) == "number" and slots > 0 then out[#out + 1] = id end
    end
    return out
end

-- The player's own values of client CVars we write, kept to be handed back.
-- A profile is the wrong place for them: it belongs to a class, the CVar to the
-- account or to the character, and the next character took OUR values for the
-- player's. So each value is kept where the client keeps the CVar itself: the
-- account's table, or the character's for those the client stores per character.
--
-- local kept = ns.HeldCVars("fishing", db)     db = the profile table that held
--     them before (savedCVars); what it still has is taken over
-- kept:Get(name)  kept:Set(name, value|nil)  kept:All() -> a copy  kept:Clear()
local function perCharacter(name)
    local ok, _, _, _, character = pcall(C_CVar.GetCVarInfo, name)
    return ok and character == true
end

local Held = {}
Held.__index = Held

function Held:Store(character)
    local root = character and VuloForeverUICharDB or ns.db.global
    if type(root.heldCVars) ~= "table" then root.heldCVars = {} end
    if type(root.heldCVars[self.key]) ~= "table" then root.heldCVars[self.key] = {} end
    return root.heldCVars[self.key]
end
function Held:Get(name) return self:Store(perCharacter(name))[name] end
function Held:Set(name, value) self:Store(perCharacter(name))[name] = value end
function Held:All()
    local out = {}
    for _, character in ipairs({ false, true }) do
        for k, v in pairs(self:Store(character)) do out[k] = v end
    end
    return out
end
function Held:Clear()
    wipe(self:Store(false))
    wipe(self:Store(true))
end

-- The per-character values stay behind in the profile, for the other characters
-- that share it; each takes them over once.
function Held:TakeOver(old)
    local saved = old and old.savedCVars
    if type(saved) ~= "table" then return end
    local c = VuloForeverUICharDB
    if type(c.heldTaken) ~= "table" then c.heldTaken = {} end
    for name, value in pairs(saved) do
        local character = perCharacter(name)
        if not (character and c.heldTaken[self.key]) and self:Get(name) == nil then self:Set(name, value) end
        if not character then saved[name] = nil end
    end
    c.heldTaken[self.key] = true
    if not next(saved) then old.savedCVars = nil end
end

local heldObjects = {}
function ns.HeldCVars(key, old)
    local o = heldObjects[key]
    if not o then
        o = setmetatable({ key = key }, Held)
        heldObjects[key] = o
    end
    o:TakeOver(old)
    return o
end

-- A part switched off on this character never runs, so what it left changed on
-- another one is handed back here, at login. isOn() = the part looks after its
-- values itself.
local cvarOwners = {}
function ns.OwnsCVars(key, isOn, restore) cvarOwners[key] = { isOn = isOn, restore = restore } end
function ns.RestoreOrphanCVars()
    for key, o in pairs(cvarOwners) do
        if not o.isOn() and next(ns.HeldCVars(key):All()) then
            ns:RunOutOfCombatOnce("orphan-cvars-" .. key, o.restore)
        end
    end
end

-- What an action slot casts: kind, id. A macro answers with what it shows now
-- -- the client then hands out the SPELL's id in place of the macro's number
-- (third return "spell"), so GetMacroSpell(id) asked about the wrong macro.
function ns.ActionContent(slot)
    local ok, kind, id, sub = pcall(GetActionInfo, slot)
    if not ok then return nil end
    if kind ~= "macro" then return kind, id end
    if sub == "spell" or sub == "item" then return sub, id end
    local okm, sid = pcall(GetMacroSpell, id)
    return "spell", okm and sid or nil
end

-- The keys of a set as one sorted, comma-joined string: two sets with the same
-- members give the same string.
function ns.SetKey(set)
    local keys = {}
    for k in pairs(set) do keys[#keys + 1] = k end
    table.sort(keys)
    return table.concat(keys, ",")
end

function ns:DeepCopy(t)
    if type(t) ~= "table" then return t end
    local copy = {}
    for k, v in pairs(t) do
        copy[k] = ns:DeepCopy(v)
    end
    return copy
end

function ns:ApplyDefaults(target, defaults)
    if type(target) ~= "table" then target = {} end
    for k, v in pairs(defaults) do
        if type(v) == "table" then
            -- never clobber a saved scalar with a fresh table (drops the user's value)
            if target[k] == nil or type(target[k]) == "table" then
                target[k] = ns:ApplyDefaults(target[k], v)
            end
        elseif target[k] == nil then
            target[k] = v
        end
    end
    return target
end


-- This character's whole name, "First Surname". UnitName answers in two values,
-- and the first alone is no key: several characters of one account share it.
-- nil while the client still answers with its placeholder.
function ns.PlayerFullName()
    local name, surname = UnitName("player")
    if not ns.CanRead(name) or type(name) ~= "string" or name == ""
        or name == _G.UNKNOWNOBJECT then return nil end
    if not ns.CanRead(surname) or type(surname) ~= "string" or surname == "" then return name end
    local c = Constants and Constants.CharacterNameSeparatorConsts
    return name .. (c and c.CHARACTERNAME_SURNAME_SEPARATOR or " ") .. surname
end

-- The client knows every character of the account, logged in with the suite or
-- not: the mail field's own autocomplete offers them. Its answers are prefix
-- matches, so it is asked once per first letter. Returns full name -> whether
-- it is on this realm. Asked once per session; an empty answer is asked again.
local LETTERS = {
    "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m",
    "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z",
    "ä", "ö", "ü", "å", "æ", "ø", "é", "è", "á", "à", "í", "ó", "ú", "ñ", "ç",
}
local accountCharacters

function ns.AccountCharacters()
    if accountCharacters then return accountCharacters end
    local found = {}
    local ac = _G.C_AutoComplete
    local flag = Enum.AutoCompleteEntryFlag and Enum.AutoCompleteEntryFlag.AccountCharacter
    local prio = Enum.AutoCompletePriority
    if not (ac and ac.GetAutoCompleteResults and flag and prio) then return found end
    for _, letter in ipairs(LETTERS) do
        local ok, results = pcall(ac.GetAutoCompleteResults, letter, 50, 1, true, flag, 0)
        if ok and type(results) == "table" then
            for _, res in ipairs(results) do
                local name, same = res.name, res.priority == prio.AccountCharacterSameRealm
                if (same or res.priority == prio.AccountCharacter)
                    and type(name) == "string" and name ~= "" and name ~= _G.UNKNOWNOBJECT then
                    -- "First Surname-Realm" loses the realm, "First-Surname" the hyphen
                    if name:find(" ", 1, true) then
                        name = name:match("^[^-]+")
                    else
                        name = name:gsub("-", " ", 1)
                    end
                    found[name] = found[name] or same
                end
            end
        end
    end
    if next(found) then accountCharacters = found end
    return found
end

-- The names of realms the client gives no name for, by the realm number in the
-- player's GUID (2026-12-23).
local REALM_NAMES = {
    [6939] = "CAMWOW EU4 Realm 5 PvE",
    [6948] = "CAMWOW EU5 Realm 6 PvP",
}

local function realmID()
    local guid = UnitGUID("player")
    if not ns.CanRead(guid) or type(guid) ~= "string" then return nil end
    return tonumber(guid:match("^Player%-(%d+)%-"))
end

-- The realm this character is on. The Forever client answers GetRealmName()
-- with "" for whole sessions, so a real name is kept account-wide -- PER REALM
-- NUMBER: one name for all of them put a character of the PvP realm on the PvE
-- one. "" when nothing is known; never the name of another realm.
function ns.RealmName()
    local g = ns.db and ns.db.global
    local id = realmID()
    local known = g and type(g.realms) == "table" and g.realms or nil
    local r = GetRealmName()
    if ns.CanRead(r) and type(r) == "string" and r ~= "" then
        if g and id then
            if not known then known = {}; g.realms = known end
            known[id] = r
        end
        return r
    end
    if not id then return "" end
    return known and known[id] or REALM_NAMES[id] or ""
end
