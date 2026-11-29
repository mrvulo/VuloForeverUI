-- VuloForeverUI / Modules / QoL / LootRollGame
--
-- The game's own roll windows (GroupLootFrame1..4), left as they are, with
-- three additions: under every button how many chose it, over the button
-- the players who did, in class colour, with their roll once it is known
-- (F-100), and "BoP" or "BoE" on the icon when the item binds (F-101).
-- For players who keep the game's windows instead of the roll list (F-81).
--
-- NOTHING OF THE CLIENT'S IS CHANGED
--
-- Post-hooks only (HookScript on OnShow and on the buttons' OnEnter), a
-- font string of our own on each button, kept in a weak side table -- no key
-- of ours on a client frame, no Hide, no SetPoint on anything of theirs.
--
-- WHERE THE NUMBERS COME FROM
--
-- The roll API says nothing about the others; the loot history does, per
-- drop. A window is matched to its drop once, by item link, and only while
-- the match is unique: exactly one open window with that item and exactly
-- one open drop with it. Two of the same item stay without numbers -- a
-- wrong name under a button is worse than none.
local _, ns = ...

local L = ns.L
local QoL = ns.QoL
local Game = QoL.RegisterPart("lootRollGame", {})
QoL.LootRollGame = Game

local NUM_FRAMES = 4
-- button -> the EncounterLootDropRollStates it counts
local BUTTON_STATES = {
    NeedButton     = { [0] = true, [1] = true },
    TransmogButton = { [2] = true },
    GreedButton    = { [3] = true },
    PassButton     = { [5] = true },
}

local isSecret = ns.IsSecret
local counts = setmetatable({}, { __mode = "k" })   -- button -> font string
local bops   = setmetatable({}, { __mode = "k" })   -- roll window -> font string
local waitingInfo = false                           -- GET_ITEM_INFO_RECEIVED on
local onItemInfo
local hooked = setmetatable({}, { __mode = "k" })   -- frame -> true
local matched = {}                                  -- rollID -> { e, k }

local function gameWindows()
    return QoL.mod.active
        and not (QoL.LootRoll and QoL.LootRoll.IsActive and QoL.LootRoll.IsActive())
end

local function on()
    return gameWindows() and QoL.db().lootRoll.gameCounts ~= false
end

local function bopOn()
    return gameWindows() and QoL.db().lootRoll.gameBop ~= false
end

local function readable(v) return v ~= nil and not isSecret(v) end

local function frames()
    local list = {}
    for i = 1, NUM_FRAMES do
        local f = _G["GroupLootFrame" .. i]
        if f then list[#list + 1] = f end
    end
    return list
end

local function rollOf(f)
    local id = f.rollID
    if not f:IsShown() or not readable(id) then return nil end
    return id
end

local function linkOf(id)
    local link = GetLootRollItemLink and GetLootRollItemLink(id)
    if type(link) == "string" and readable(link) then return link end
    return nil
end

local function finished(info)
    return (readable(info.allPassed) and info.allPassed) or type(info.winner) == "table"
end

-- The history entry of a roll window, nil when there is none we can trust.
local function infoFor(f)
    local id = rollOf(f)
    if not id then return nil end
    local H = C_LootHistory
    if not H then return nil end
    local m = matched[id]
    if m then
        local ok, info = pcall(H.GetSortedInfoForDrop, m[1], m[2])
        return ok and type(info) == "table" and info or nil
    end
    local link = linkOf(id)
    if not link then return nil end
    -- unique among the open windows ...
    for _, o in ipairs(frames()) do
        local oid = rollOf(o)
        if o ~= f and oid and linkOf(oid) == link then return nil end
    end
    -- ... and among the open drops
    local ok, encounters = pcall(H.GetAllEncounterInfos)
    if not ok or type(encounters) ~= "table" then return nil end
    local found, foundE
    for _, enc in ipairs(encounters) do
        local e = type(enc) == "table" and ns.Num(enc.encounterID)
        if e then
            local ok2, drops = pcall(H.GetSortedDropsForEncounter, e)
            if ok2 and type(drops) == "table" then
                for _, info in ipairs(drops) do
                    if type(info) == "table" and readable(info.itemHyperlink)
                        and info.itemHyperlink == link and not finished(info) then
                        if found then return nil end
                        found, foundE = info, e
                    end
                end
            end
        end
    end
    if not found then return nil end
    local k = ns.Num(found.lootListKey)
    if k then matched[id] = { foundE, k } end
    return found
end

local function playersFor(info, states)
    local list = {}
    if not (info and type(info.rollInfos) == "table") then return list end
    for _, p in ipairs(info.rollInfos) do
        local s = ns.Num(p.state)
        if s and states[s] then list[#list + 1] = p end
    end
    return list
end

-- ------------------------------------------------------------ painting --

local function countText(button)
    local fs = counts[button]
    if not fs then
        fs = button:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
        fs:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 4, -2)
        counts[button] = fs
    end
    return fs
end

local function paint(f)
    local box = f.LootButtonContainer
    if not box then return end
    local info = on() and infoFor(f) or nil
    for key, states in pairs(BUTTON_STATES) do
        local b = box[key]
        if b then
            local n = info and #playersFor(info, states) or 0
            local fs = (n > 0 or counts[b]) and countText(b)
            if fs then fs:SetText(n > 0 and tostring(n) or "") end
        end
    end
end

-- "BoP" or "BoE" in the top left corner of the icon; the client's stack
-- count sits bottom right, so the two never meet. BoP comes with the roll;
-- BoE needs the item's bind type, which may not be cached yet -- then the
-- label is painted again when the client says the item arrived.
local BIND_EQUIP = 2

-- "BoP", "BoE", false (neither), or nil (not known yet)
local function bindOf(id)
    local bindOnPickUp = select(5, GetLootRollItemInfo(id))
    if readable(bindOnPickUp) and bindOnPickUp == true then return "BoP" end
    local link = linkOf(id)
    if not link then return false end
    local bindType = select(14, C_Item.GetItemInfo(link))
    if type(bindType) ~= "number" then return nil end
    return (ns.CanRead(bindType) and bindType == BIND_EQUIP) and "BoE" or false
end

local COLORS = { BoP = { 1, 0.35, 0.3 }, BoE = { 0.3, 1, 0.3 } }

-- true when the bind type was not known yet
local function paintBop(f)
    local icon = f.IconFrame
    if not icon then return false end
    local bind = false
    local id = bopOn() and rollOf(f)
    if id then bind = bindOf(id) end
    local fs = bops[f]
    if not fs then
        if not bind then return bind == nil end
        fs = icon:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
        fs:SetPoint("TOPLEFT", icon, "TOPLEFT", 3, -3)
        bops[f] = fs
    end
    if bind then
        fs:SetTextColor(COLORS[bind][1], COLORS[bind][2], COLORS[bind][3])
        fs:SetText(L[bind])
    else
        fs:SetText("")
    end
    return bind == nil
end

local function paintAll()
    for _, f in ipairs(frames()) do
        if f:IsShown() then paint(f) end
    end
end

local function paintBopAll()
    local missing = false
    for _, f in ipairs(frames()) do
        if f:IsShown() and paintBop(f) then missing = true end
    end
    if missing ~= waitingInfo then
        waitingInfo = missing
        QoL.SyncEvent(missing, "GET_ITEM_INFO_RECEIVED", onItemInfo)
    end
end

function onItemInfo()
    paintBopAll()
end

-- Over a button: after the client's own tooltip, who chose it.
local function buttonEnter(button)
    if not on() or GameTooltip:GetOwner() ~= button then return end
    local f = button:GetParent() and button:GetParent():GetParent()
    if not f then return end
    local states
    for key, st in pairs(BUTTON_STATES) do
        if f.LootButtonContainer and f.LootButtonContainer[key] == button then states = st end
    end
    if not states then return end
    local players = playersFor(infoFor(f), states)
    if #players == 0 then return end
    for _, p in ipairs(players) do
        local r, g, b = 0.8, 0.8, 0.8
        local c = readable(p.playerClass) and ns.ClassColor(p.playerClass)
        if c then r, g, b = c.r, c.g, c.b end
        local roll = ns.Num(p.roll)
        GameTooltip:AddDoubleLine(QoL.LootRoll.Name(p.playerName), roll and tostring(roll) or "",
            r, g, b, 1, 1, 1)
    end
    GameTooltip:Show()
end

local function hookFrame(f)
    if hooked[f] then return end
    hooked[f] = true
    f:HookScript("OnShow", function(self)
        -- the client fills the window in its own OnShow; ours runs after
        if on() then paint(self) end
        paintBopAll()
    end)
    local box = f.LootButtonContainer
    for key in pairs(BUTTON_STATES) do
        local b = box and box[key]
        if b then b:HookScript("OnEnter", buttonEnter) end
    end
end

-- -------------------------------------------------------------- events --

local function onHistory()
    paintAll()
end

local function onCancel(_, id)
    if readable(id) then matched[id] = nil end
end

function Game.Apply()
    local want = on()
    if want or bopOn() then
        for _, f in ipairs(frames()) do hookFrame(f) end
    end
    QoL.SyncEvent(want, "LOOT_HISTORY_UPDATE_DROP", onHistory)
    QoL.SyncEvent(want, "LOOT_HISTORY_UPDATE_ENCOUNTER", onHistory)
    QoL.SyncEvent(want, "CANCEL_LOOT_ROLL", onCancel)
    paintAll()
    paintBopAll()
end

function Game.Disable()
    QoL.SyncEvent(false, "LOOT_HISTORY_UPDATE_DROP", onHistory)
    QoL.SyncEvent(false, "LOOT_HISTORY_UPDATE_ENCOUNTER", onHistory)
    QoL.SyncEvent(false, "CANCEL_LOOT_ROLL", onCancel)
    for _, fs in pairs(counts) do fs:SetText("") end
    for _, fs in pairs(bops) do fs:SetText("") end
    if waitingInfo then
        waitingInfo = false
        QoL.SyncEvent(false, "GET_ITEM_INFO_RECEIVED", onItemInfo)
    end
end
