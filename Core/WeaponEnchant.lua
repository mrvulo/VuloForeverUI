-- VuloForeverUI / Core / WeaponEnchant
--
-- The temporary enchant on a weapon slot -- an oil, a poison, a sharpening
-- stone, a shaman's imbue -- read in one place for the buff row and the
-- reminders.
--
-- The client can know THAT a weapon is enchanted before it knows for how long:
-- after a reload, or after dying and coming back, the entry is there with no
-- time left in it. So the end is remembered per slot whenever the client names
-- one, and answers while it does not. The note counts only for the same weapon
-- with the same enchant. It is kept with the character to survive a reload; a
-- real login drops it, because nobody has measured whether the enchant runs on
-- while the character is logged out.
local _, ns = ...

-- Enum.WeaponSlot value -> inventory slot
local INV = { [0] = 16, [1] = 17, [2] = 18 }

local function notes()
    local c = _G.VuloForeverUICharDB
    if type(c) ~= "table" then return nil end
    if type(c.weaponEnchantEnds) ~= "table" then c.weaponEnchantEnds = {} end
    return c.weaponEnchantEnds
end

-- Which weapon is worn there, nil while the client has not loaded it.
local function wornGuid(inv)
    local ok, guid = pcall(function()
        local loc = ItemLocation:CreateFromEquipmentSlot(inv)
        return C_Item.DoesItemExist(loc) and C_Item.GetItemGUID(loc) or nil
    end)
    if not ok or not ns.CanRead(guid) or type(guid) ~= "string" or guid == "" then return nil end
    return guid
end

-- Seconds left: the client's own number, else what the note says.
local function secondsLeft(slot, e)
    local id = ns.Num(e.enchantID, nil)
    local ms = ns.Num(e.timeLeft, 0)
    local all = notes()
    local guid = id and all and wornGuid(INV[slot])
    local note = guid and all[slot]
    if type(note) ~= "table" or note.guid ~= guid or note.id ~= id then note = nil end
    if ms > 0 then
        local ends = GetServerTime() + ms / 1000
        if note then
            note.ends = ends
        elseif guid then
            all[slot] = { guid = guid, id = id, ends = ends }
        end
        return ms / 1000
    end
    local left = note and type(note.ends) == "number" and note.ends - GetServerTime()
    return left and left > 0 and left or nil
end

-- slot: an Enum.WeaponSlot value. Returns whether a temporary enchant is on,
-- the seconds left (nil when nobody knows) and its charges. want: only the
-- enchant with this ID counts, whatever else is on the weapon.
function ns.WeaponEnchant(slot, want)
    if slot == nil then return false end
    local ok, list = pcall(C_Item.GetWeaponEnchantInfo, slot)
    if not ok or type(list) ~= "table" then return false end
    -- a slot can list an imbue next to an oil: one with a time goes first
    local on, charges = false, 0
    for _, e in pairs(list) do
        if ns.CanRead(e.hasEnchant) and e.hasEnchant
            and ns.CanRead(e.enchantType) and e.enchantType ~= Enum.ItemEnchantType.Permanent
            and (not want or ns.Num(e.enchantID, nil) == want) then
            local secs = secondsLeft(slot, e)
            if secs then return true, secs, ns.Num(e.charges, 0) end
            if not on then on, charges = true, ns.Num(e.charges, 0) end
        end
    end
    return on, nil, charges
end

ns:RegisterEvent("PLAYER_ENTERING_WORLD", function(_, isInitialLogin)
    local c = _G.VuloForeverUICharDB
    if isInitialLogin and type(c) == "table" then c.weaponEnchantEnds = nil end
end)
