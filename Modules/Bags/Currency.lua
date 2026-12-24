-- VuloForeverUI / Modules / Bags / Currency
--
-- What the currencies in the bag header know: how much of each one every
-- character on the account carries, honor among them.
--
-- The client only answers for the character logged in, so each character
-- writes down its own amounts as they change, next to its gold (Gold.lua) --
-- one entry per character, cleared by the same button.
local _, ns = ...
local L = ns.L
local Bags = ns.Bags

local Currency = {}
Bags.Currency = Currency

local consts = Constants and Constants.CurrencyConsts
Currency.HONOR = consts and consts.HONOR_CURRENCY_ID or 1792

function Currency.Info(id)
    local fn = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo
    if not (fn and id) then return nil end
    local ok, info = pcall(fn, id)
    if ok and type(info) == "table" then return info end
    return nil
end

-- Honor has no icon in the client's currency table; the client keeps one per
-- faction among its constants instead.
function Currency.Icon(id, iconID)
    if type(iconID) == "number" and iconID ~= 0 then return iconID end
    if id ~= Currency.HONOR then return nil end
    if UnitFactionGroup("player") == "Alliance" then
        return consts and consts.PVP_CURRENCY_HONOR_ALLIANCE_INV_ICON or 463450
    end
    return consts and consts.PVP_CURRENCY_HONOR_HORDE_INV_ICON or 463451
end

local function amount(info)
    local n = info and info.quantity
    if type(n) == "number" and ns.CanRead(n) then return n end
    return nil
end

-- ---------------------------------------------------------------- record --

-- A zero is not kept: the list shows who HAS some, and the saved file does
-- not grow a row for everything a character has ever spent.
local function write(store, id)
    local n = amount(Currency.Info(id))
    if n then store[id] = n > 0 and n or nil end
end

-- One currency, or without an id everything this character can have: what the
-- client's currency window lists (a folded header hides its rows, so also
-- what is already on record), what the header shows, and honor.
function Currency.Record(id)
    if not ns.isInitialised then return end
    local entry = Bags.Gold.Entry()
    if not entry then return end
    if type(entry.currencies) ~= "table" then entry.currencies = {} end
    local store = entry.currencies
    if id then return write(store, id) end

    local ids = { [Currency.HONOR] = true }
    for known in pairs(store) do ids[known] = true end
    for picked in pairs(Bags.db().currencies or {}) do
        local num = tonumber(picked)
        if num then ids[num] = true end
    end
    local api = C_CurrencyInfo
    for i = 1, (api and api.GetCurrencyListSize and api.GetCurrencyListSize() or 0) do
        local ok, row = pcall(api.GetCurrencyListInfo, i)
        if ok and type(row) == "table" and not row.isHeader and row.currencyID then
            ids[row.currencyID] = true
        end
    end
    for one in pairs(ids) do write(store, one) end
end

-- Honor stands in the header once anybody on the account has some: a
-- character without any still answers "who has how much".
function Currency.HonorWanted()
    local own = amount(Currency.Info(Currency.HONOR))
    if not own then return false end
    if own > 0 then return true end
    local all, me = Bags.Gold.Store()
    for name, entry in pairs(all or {}) do
        if name ~= me and type(entry) == "table" and type(entry.currencies) == "table"
            and entry.currencies[Currency.HONOR] then return true end
    end
    return false
end

-- ---------------------------------------------------------------- tooltip --

local function number(n)
    return BreakUpLargeNumbers and BreakUpLargeNumbers(n) or tostring(n)
end

-- Every character that has some, most first, this one always among them and
-- read live; the total underneath. Returns the currency's name as the title.
function Currency.Tooltip(id)
    local info = Currency.Info(id)
    if not info then return nil end
    Bags.Gold.AdoptOld()
    local all, me = Bags.Gold.Store()
    local own = amount(info) or 0
    local name = me or UnitName("player")
    local list, total = { { name = name, label = Bags.Gold.Label(name, me and all and all[me], true), amount = own } }, own
    -- one purse for the whole account: every character would say the same
    if not info.isAccountWide then
        for other, entry in pairs(all or {}) do
            local n = other ~= me and type(entry) == "table"
                and type(entry.currencies) == "table" and entry.currencies[id]
            if type(n) == "number" and n > 0 then
                list[#list + 1] = { name = other, label = Bags.Gold.Label(other, entry), amount = n }
                total = total + n
            end
        end
    end
    table.sort(list, function(a, b)
        if a.amount ~= b.amount then return a.amount > b.amount end
        return a.name < b.name
    end)
    local lines = {}
    for _, row in ipairs(list) do
        lines[#lines + 1] = { row.label, right = number(row.amount) }
    end
    if #list > 1 then lines[#lines + 1] = { L["Total"], right = number(total) } end
    return info.name, lines
end
