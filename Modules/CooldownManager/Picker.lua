-- VuloForeverUI / Modules / CooldownManager / Picker
--
-- The menu behind the plus button next to the live preview: everything that
-- can go on a bar, in one list.
--
-- Three groups, in the order somebody reaches for them: the things that need
-- typing (a spell id, an item id), the things that are a PLACE rather than a
-- thing (an equipment slot, the two trinkets), and then the spells this
-- character actually has, with their artwork beside the name.
--
-- The lists are built when the menu opens, never cached (only the potion
-- families are fixed, Potions.lua): a trinket is swapped, a potion is drunk, a
-- spell is learned, and a menu that remembered yesterday's answer would offer
-- rows that no longer exist.
local _, ns = ...
local L  = ns.L
local CM = ns.CM

local Picker = {}
CM.Picker = Picker

-- The bar the menu is adding to, and the kind the id popup is asking about.
-- Both are set on the way into a popup and read on the way out, because a
-- StaticPopup carries no context of its own.
local target, pendingKind

local function addAndRedraw(id, kind)
    if type(id) ~= "number" or not target then return end
    CM.AddSpell(target, id, kind)
    if CM.RebuildOptions then CM.RebuildOptions("spells") end
    CM.RefreshPreview()
end

-- A popup that asks for one line of text, under the client's own popup shape.
-- `initial()` fills the box, `accept(text)` gets what was typed.
function CM.DefineInput(name, text, maxLetters, initial, accept)
    StaticPopupDialogs[name] = {
        text = text,
        button1 = _G.OKAY or _G.ACCEPT or L["Save"], button2 = _G.CANCEL,
        hasEditBox = true, maxLetters = maxLetters,
        OnShow = function(self)
            local box = ns.PopupEditBox(self)
            if box then box:SetText(initial and initial() or ""); box:SetFocus() end
        end,
        OnAccept = function(self)
            local box = ns.PopupEditBox(self)
            if box then accept(box:GetText()) end
        end,
        EditBoxOnEnterPressed = function(self)
            accept(self:GetText())
            self:GetParent():Hide()
        end,
        EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
        timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
    }
end

ns.OnLocaleReady(function()
    CM.DefineInput("VFUI_CM_ADD_ID", L["Enter an id:"], 12, nil,
        function(text) addAndRedraw(tonumber(text), pendingKind) end)
end)

local function askForID(kind)
    pendingKind = kind
    StaticPopup_Show("VFUI_CM_ADD_ID")
end

-- ---------------------------------------------------------------- groups --

-- Every equipment slot, named by the client. The two trinkets are ALSO offered
-- one level up, because they are what this is used for nine times out of ten.
local function slotEntries()
    local out = {}
    for _, slot in ipairs(CM.SLOTS) do
        local id = slot.id
        local worn = GetInventoryItemID("player", id)
        out[#out + 1] = {
            text = CM.SlotName(id),
            icon = type(worn) == "number" and C_Item.GetItemIconByID
                and C_Item.GetItemIconByID(worn) or nil,
            func = function() addAndRedraw(id, "slot") end,
        }
    end
    return out
end

-- The racials, from the spellbook's FIRST skill line -- which is where the
-- client itself files them. Asked of the spellbook rather than kept as a table
-- of ids per race: a table would be a list to maintain, and it would be wrong
-- on the first race this client has and we forgot.
local function racialEntries()
    local out = {}
    CM.WalkSpellbook(function(item, _, _, line)
        if line ~= 1 or not item.spellID or item.isPassive then return end
        out[#out + 1] = {
            text = item.name or ("#" .. tostring(item.spellID)),
            icon = item.iconID or C_Spell.GetSpellTexture(item.spellID),
            func = function() addAndRedraw(item.spellID, "spell") end,
        }
    end)
    return out
end

-- One potion as a menu row; one that sits on a bar already says which.
local function itemEntry(id)
    local name = C_Item.GetItemNameByID(id) or ("#" .. id)
    local on = CM.SpellBarName(id, "item")
    return {
        text = on and ("%s  |cff777777(%s)|r"):format(name, on) or name,
        icon = C_Item.GetItemIconByID(id),
        func = function() addAndRedraw(id, "item") end,
    }
end

-- What the player carries: every potion, also those the families leave out.
local POTION_SUBCLASS = { [1] = true, [8] = true }   -- Potion, Other (healthstones)

local function carriedPotions()
    local out, seen = {}, {}
    for _, bag in ipairs(ns.CarriedBags()) do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            local id = info and info.itemID
            if type(id) == "number" and not seen[id] then
                local _, _, _, _, _, classID, subClassID = C_Item.GetItemInfoInstant(id)
                if classID == (Enum.ItemClass and Enum.ItemClass.Consumable or 0)
                   and POTION_SUBCLASS[subClassID] then
                    seen[id] = true
                    out[#out + 1] = itemEntry(id)
                end
            end
        end
    end
    table.sort(out, function(a, b) return a.text < b.text end)
    return out
end

local function emptyNote(list, text)
    if #list > 0 then return list end
    return { { text = text, disabled = true } }
end

-- ---------------------------------------------------------------- menu --

-- The two stones as one row each, whichever rank you carry; then the bags, and
-- every potion there is, by family (Potions.lua).
local function potionMenu()
    local list = {
        { text = L["Healthstone (best in your bags)"], icon = C_Item.GetItemIconByID(CM.PRESETS[1].items[1]),
          func = function() addAndRedraw(1, "preset") end },
        { text = L["Soulstone (best in your bags)"], icon = C_Item.GetItemIconByID(CM.PRESETS[2].items[1]),
          func = function() addAndRedraw(2, "preset") end },
        { separator = true },
        { text = L["In your bags"], submenu = function()
            return emptyNote(carriedPotions(), L["Nothing to add"]) end },
        { separator = true },
    }
    for _, family in ipairs(CM.POTIONS) do
        list[#list + 1] = {
            text = L[family.label],
            icon = C_Item.GetItemIconByID(family.items[1]),
            submenu = function()
                local rows = {}
                for i, id in ipairs(family.items) do rows[i] = itemEntry(id) end
                return rows
            end,
        }
    end
    return list
end

-- A Buffs bar: its own id, then the buffs the client's cooldown viewer
-- follows, then the way to add the missing ones there.
local function buffMenu()
    local entries = {
        { text = L["Custom spell id"], func = function() askForID("spell") end },
        { separator = true },
    }
    local base = #entries
    for _, b in ipairs(CM.TrackedBuffs()) do
        local on = CM.SpellBarName(b.spellID)
        entries[#entries + 1] = {
            text = on and ("%s  |cff777777(%s)|r"):format(b.name, on) or b.name,
            icon = b.icon,
            func = function() addAndRedraw(b.spellID, "spell") end,
        }
    end
    if #entries == base then
        entries[#entries + 1] = { text = L["The client follows no buffs yet"], disabled = true }
    end
    entries[#entries + 1] = { separator = true }
    entries[#entries + 1] = { text = L["Missing buffs? Add them in the game's cooldown manager"],
        func = function() CM.OpenClientCooldownViewer() end }
    return entries
end

function Picker.Menu(barKey)
    target = barKey
    local bar = CM.Bar(barKey)
    if bar and bar.seed == "TrackedBuff" then return buffMenu() end

    local entries = {
        { text = L["Custom spell id"], func = function() askForID("spell") end },
        { text = L["Custom item id"],  func = function() askForID("item") end },
        { text = L["Equipment slot"],  submenu = function()
            return emptyNote(slotEntries(), L["Nothing to add"]) end },
        { separator = true },
        { text = CM.SlotName(13), func = function() addAndRedraw(13, "slot") end },
        { text = CM.SlotName(14), func = function() addAndRedraw(14, "slot") end },
        { text = L["Racial ability"], submenu = function()
            return emptyNote(racialEntries(), L["Nothing to add"]) end },
        { text = L["Potions & healthstone"], submenu = potionMenu },
        { separator = true },
    }

    -- The spellbook's own candidates, the same list the "add a spell" box
    -- offers. A spell already on a bar says which one, so picking it here
    -- reads as moving it rather than as a duplicate.
    local base = #entries
    for _, cand in ipairs(CM.Candidates()) do
        local on = CM.SpellBarName(cand.spellID)
        entries[#entries + 1] = {
            text = on and ("%s  |cff777777(%s)|r"):format(cand.name, on) or cand.name,
            icon = C_Spell.GetSpellTexture(cand.spellID),
            func = function() addAndRedraw(cand.spellID, "spell") end,
        }
    end
    if #entries == base then
        entries[#entries + 1] = { text = L["The spellbook has nothing to add"], disabled = true }
    end
    return entries
end
