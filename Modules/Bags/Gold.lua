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

local function me()
    local name = UnitName("player")
    if type(name) ~= "string" then return nil end
    return name .. " - " .. ns.RealmName()
end

-- The list and this character's name in it.
function Gold.Store()
    return global(), me()
end

-- This character's own entry, made when it is not there yet. The currencies
-- live in it too (Currency.lua).
function Gold.Entry()
    local t, key = global(), me()
    if not (t and key) then return nil end
    local entry = t[key]
    if type(entry) ~= "table" then entry = {}; t[key] = entry end
    return entry
end

-- Money as the client writes it, with the coin icons. GetMoneyString does not
-- exist on this client (checked against the 1.60.1 API list); the currency
-- namespace carries the same job.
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
                list[#list + 1] = { name = name, money = entry.money }
                total = total + entry.money
            end
        end
        table.sort(list, function(a, b) return a.money > b.money end)
        chars = #list
        for _, row in ipairs(list) do
            local label = row.name
            if label == key then label = "|cffffd100" .. label .. "|r" end
            lines[#lines + 1] = { label, right = Gold.Text(row.money) }
        end
    end
    if chars > 1 then
        lines[#lines + 1] = { L["Total"], right = Gold.Text(total) }
    end
    local change = (not day) and delta(Gold.SessionChange())
    if change then
        lines[#lines + 1] = { L["This session"], right = change }
    end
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
