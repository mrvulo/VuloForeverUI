-- VuloForeverUI / Modules / Bags / Gold
--
-- What the money line in the bag header knows: what this character carries,
-- what every other character on the account carries, and what has come in and
-- gone out since the session started.
--
-- The store is ACCOUNT-WIDE (ns.db.global), not part of the profile: money is
-- a fact about a character, not a setting, and switching profile must not make
-- a character's gold disappear from the list.
local _, ns = ...
local L = ns.L
local Bags = ns.Bags

local Gold = {}
Bags.Gold = Gold

local startMoney       -- what the session started with
local lastMoney        -- what the last PLAYER_MONEY reported

local function global()
    local g = ns.db and ns.db.global
    if not g then return nil end
    local t = g.bagsGold
    if type(t) ~= "table" then t = {}; g.bagsGold = t end
    return t
end

-- The whole name is the key: names are unique across realms, first names are
-- not even unique on one account. The realm is only a field of the entry.
local function me()
    return ns.PlayerFullName()
end

-- The list and this character's name in it.
function Gold.Store()
    return global(), me()
end

-- How a character is written in the tooltips: "First Surname - Realm", the name
-- in the colour of its class, a gold mark before the one logged in. An entry
-- from an older build has the realm in its key and no class. The realm
-- is the exact one, only without the "CAMWOW" they all start with:
-- "EU5 Realm 6 PvP".
function Gold.Label(name, entry, own)
    entry = type(entry) == "table" and entry or nil
    local realm = entry and entry.realm
    if type(realm) ~= "string" then
        local first, old = name:match("^(.-) %- (.+)$")
        if first then name, realm = first, old end
    end
    name = ns.ClassColored(name, entry and entry.class)
    if type(realm) == "string" and realm ~= "" then
        name = name .. "|cff999999 - " .. (realm:match("^CAMWOW (.+)$") or realm) .. "|r"
    end
    return own and ("|cffffd100»|r " .. name) or name
end

-- The account's characters that are not in the list yet, by name. Their gold is
-- unknown until they log in once, and the list says so instead of leaving them
-- out. Without a surname a name is not a whole one and names nobody.
local MAX_MISSING = 8

local function addMissing(lines, t, key)
    local missing = {}
    for name in pairs(ns.AccountCharacters()) do
        if not t[name] and name ~= key and name:find(" ", 1, true) then
            missing[#missing + 1] = name
        end
    end
    if #missing == 0 then return end
    table.sort(missing)
    lines[#lines + 1] = " "
    lines[#lines + 1] = { L["Not logged in yet, gold unknown:"], 0.6, 0.6, 0.6 }
    for i = 1, math.min(#missing, MAX_MISSING) do
        lines[#lines + 1] = { missing[i], 0.6, 0.6, 0.6 }
    end
    if #missing > MAX_MISSING then
        lines[#lines + 1] = { L["... and %d more"]:format(#missing - MAX_MISSING), 0.6, 0.6, 0.6 }
    end
end

-- Older builds wrote "First - Realm", one entry for every character with that
-- first name. It goes when one of them gets an entry of its own.
local function dropOld(t, key)
    local first = key:match("^(%S+)%s")
    if not first then return end
    local prefix = first .. " - "
    for name in pairs(t) do
        if name == first or (type(name) == "string" and name:sub(1, #prefix) == prefix) then
            t[name] = nil
        end
    end
end

-- An old "First - Realm" entry names a character that does not exist. Where the
-- account has exactly one character of that first name, the entry is theirs and
-- moves to the whole name; where it has several, nobody can say whose it was,
-- and it goes (they are named as not logged in yet). A first name the client
-- does not list stays until that character logs in.
function Gold.AdoptOld()
    local t = global()
    if not t then return end
    local old
    for name in pairs(t) do
        local first, realm = name:match("^(%S+) %- (.+)$")
        if first then
            old = old or {}
            old[name] = { first = first, realm = realm }
        end
    end
    if not old then return end
    for name, info in pairs(old) do
        local full, count = nil, 0
        for known in pairs(ns.AccountCharacters()) do
            if known:match("^(%S+)%s") == info.first then full, count = known, count + 1 end
        end
        if count > 0 then
            local entry = t[name]
            t[name] = nil
            if count == 1 and t[full] == nil and type(entry) == "table" then
                entry.realm = info.realm
                t[full] = entry
            end
        end
    end
end

-- This character's own entry, made when it is not there yet. The currencies
-- live in it too (Currency.lua).
function Gold.Entry()
    local t, key = global(), me()
    if not (t and key) then return nil end
    local entry = t[key]
    if type(entry) ~= "table" then
        dropOld(t, key)
        entry = {}
        t[key] = entry
    end
    local realm = ns.RealmName()
    if realm ~= "" then entry.realm = realm end
    local _, class = UnitClass("player")
    if type(class) == "string" and ns.CanRead(class) then entry.class = class end
    return entry
end

-- Money as the client writes it, with the coin icons.
function Gold.Text(amount)
    local fn = C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString
    if type(fn) == "function" then
        local ok, text = pcall(fn, amount or 0)
        if ok and type(text) == "string" then return text end
    end
    return tostring(math.floor((amount or 0) / 10000)) .. "g"
end

-- A signed amount, green up and red down. Used for the session line only,
-- where the direction is the whole point.
local function delta(amount)
    if amount == 0 then return nil end
    local colour = amount > 0 and "|cff55ff55+" or "|cffff5555-"
    return colour .. Gold.Text(math.abs(amount)) .. "|r"
end

-- ---------------------------------------------------------------- record --

-- Called when the module is enabled, on entering the world and on every coin
-- that moves. Enabling happens at ADDON_LOADED, where the purse still answers
-- 0: writing that down listed a character that logged in and moved no money
-- with nothing, and made the whole purse this session's gain.
function Gold.Record()
    if not ns.isInitialised then return end
    local money = GetMoney()
    if type(money) ~= "number" or not ns.CanRead(money) then return end
    if not startMoney then startMoney = money end
    lastMoney = money

    local entry = Gold.Entry()
    if not entry then return end
    entry.money = money
    entry.at = time()
end

function Gold.SessionChange()
    if not (startMoney and lastMoney) then return 0 end
    return lastMoney - startMoney
end

-- ---------------------------------------------------------------- tooltip --

-- Every character on the account, richest first, with the total underneath.
-- This is the whole reason the store is account-wide: "where is my gold" is a
-- question about the account, and it is asked from whichever character happens
-- to be logged in.
function Gold.Lines()
    Gold.AdoptOld()
    local lines, total = {}, 0
    -- The day's session from Quality of Life -> Gold, when it is on. It
    -- survives a reload and replaces the plain "this session" line below.
    local day = ns.QoL and ns.QoL.Gold and ns.QoL.Gold.SessionLines(Gold.Text)
    if day then
        for _, line in ipairs(day) do lines[#lines + 1] = line end
        lines[#lines + 1] = " "
    end
    local t, key = global(), me()
    local chars = 0
    if t then
        local list = {}
        for name, entry in pairs(t) do
            if type(entry) == "table" and type(entry.money) == "number" then
                list[#list + 1] = { name = name, label = Gold.Label(name, entry, name == key), money = entry.money }
                total = total + entry.money
            end
        end
        table.sort(list, function(a, b)
            if a.money ~= b.money then return a.money > b.money end
            return a.name < b.name
        end)
        chars = #list
        for _, row in ipairs(list) do
            lines[#lines + 1] = { row.label, right = Gold.Text(row.money) }
        end
    end
    if chars > 1 then
        lines[#lines + 1] = { L["Total"], right = Gold.Text(total) }
    end
    local change = (not day) and delta(Gold.SessionChange())
    if change then
        lines[#lines + 1] = { L["This session"], right = change }
    end
    if t then addMissing(lines, t, key) end
    return lines
end

-- Clears the list down to the character logged in. The others come back on
-- their own the next time they log in, so a realm that is gone stays gone.
function Gold.ForgetOthers()
    local t, key = global(), me()
    if not t then return end
    for name in pairs(t) do
        if name ~= key then t[name] = nil end
    end
end

ns.OnLocaleReady(function()
StaticPopupDialogs["VFUI_GOLD_FORGET"] = {
    text = L["Clear the character list? Only this character stays; the others come back when they next log in."],
    button1 = L["Reset"],
    button2 = CANCEL,
    OnAccept = function() Gold.ForgetOthers() end,
    timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
}
end)
