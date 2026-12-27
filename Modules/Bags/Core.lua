-- VuloForeverUI / Modules / Bags / Core
--
-- One window for all the bags, one for the bank, both sorted into categories.
--
-- THE TWO RULES A BAG ADDON LIVES OR DIES BY
--
-- An item slot is a SECURE button: clicking it uses, equips or moves an item,
-- and the client only allows that from a button it considers untainted. Two
-- things make a button tainted, and both are silent until the moment somebody
-- clicks in a dungeon:
--
--   1. A secure item button created IN COMBAT is tainted for good. Using the
--      item then fails with a blocked action rather than an error. So slots
--      are only ever created out of combat, the pool is grown ahead of time,
--      and a window that needs more slots than it has while a fight is on
--      simply shows what it has until the fight ends.
--   2. A custom field written on such a button taints the secure chain that
--      reads it. Everything we remember about a slot lives in the pool's own
--      wrapper table, never on the button itself.
--
-- Nothing else about bags is restricted on this client: item data is not
-- secret, so this module reads counts, qualities and item levels freely.
local _, ns = ...
local L = ns.L

local Bags = {}
ns.Bags = Bags

Bags.SLOT_SIZE = 37

local mod = ns:RegisterModule("bags", {
    name        = "Bags",
    group       = "General",
    description = "One window for every bag, sorted into categories, with a search box -- and the same for the bank.",
    defaults = {
        enabled  = false,
        replaceBlizzard = true,
        -- modern: our flat window; standard: the same window in the client's
        -- own bag frame and slot art (Window.lua, THE TWO LOOKS)
        style = "modern",

        columns  = 12,
        slotSize = 37,
        spacing  = 4,
        scale    = 1,

        bgColor     = { r = 0.05, g = 0.05, b = 0.06, a = 0.97 },
        borderColor = { r = 1, g = 1, b = 1, a = 0.12 },
        borderSize  = 1,

        categories   = true,
        hideEmptyCategories = true,
        search       = true,
        showMoney    = true,
        showHonor    = true,
        showFreeSlots = true,

        qualityBorder = true,
        markBagFamily = true,
        roundSlots    = true,
        roundWindows  = false,      -- both windows and their search field (Window.lua)
        showCount     = true,
        countSize     = 11,
        showItemLevel = true,
        itemLevelSize = 11,
        itemLevelColor = { r = 0.95, g = 0.85, b = 0.4 },
        dimJunk       = true,
        markJunk      = true,
        markQuestStarter = true,   -- the client's yellow "!" on items that start a quest

        -- display
        iconZoom          = 0,
        autoSize          = false,
        mergeDuplicates   = false,
        categoryTitleSize = 11,
        defaultView       = "all",
        -- An empty list means every category: a player who has never opened
        -- the list has not switched anything off.
        enabledCategories = {},
        currencies        = {},
        backpackCurrencies = true,  -- what the client's currency window marks "show on backpack"

        -- gear
        splitEquipmentSets = false,
        groupArmoryBySlot  = false,
        showSetNames   = false,
        setNameSize    = 10,
        setNameLetters = 3,
        setNameColor   = { r = 0.6, g = 0.8, b = 1 },
        showBindTags   = false,
        bindTagSize    = 10,
        bindTagColor   = { r = 0.4, g = 1, b = 0.4 },
        warboundColor  = { r = 1, g = 0.7, b = 0.3 },

        -- extras
        showSortButton = true,
        sortMethod     = "type",    -- type | quality | name | itemlevel (Sort.lua)
        sortFromBottom = false,
        -- [bag family] = { [itemID] = true }: items the server refused for a
        -- profession bag although the client's item family said they fit.
        sortRefused    = {},
        showPinned     = true,
        showRecent     = true,
        showBagBar     = false,
        showKeyring    = true,      -- the keyring as a section of the bag window (Keyring.lua)
        keyringOpen    = true,
        specialSection = true,      -- profession bags as blocks of their own (Special.lua)
        specialOpen    = true,
        bankShowBagBar = false,
        recentColor    = { r = 0.3, g = 0.8, b = 1 },
        recentMinutes  = 5,
        -- fade what is of no use at the merchant, mailbox, trade, auction house
        contextFade    = true,
        showUpgrades   = true,
        upgradeSpec    = {},        -- [class] = "auto" (by talents) | "off" | "tree:role" (SpecGear.lua)
        -- which corner of the icon each mark sits in (Slots.lua)
        cornerLevel    = "TOPLEFT",
        cornerPin      = "TOPRIGHT",
        cornerUpgrade  = "TOPRIGHT",
        cornerBind     = "BOTTOMLEFT",
        cornerSet      = "BOTTOMRIGHT",
        cornerJunk     = "BOTTOMRIGHT",
        -- { { name = "Potions", query = "#trank" }, ... }: shelves made from a
        -- search, asked before the fixed ones, in this order
        customCategories = {},
        pinnedTips     = true,
        goldTracking   = true,
        moveWithoutShift = false,
        stackSplitter  = false,
        hideBagWarnings = false,
        fullHelper     = true,      -- bags full while looting: suggest a stack to destroy (FullHelper.lua)
        pinned         = {},

        -- the bank, which groups and filters on its own switches
        bank = true,
        bankGroupByCategory = true,
        bankSidebar = false,
        bankHideTabsInSidebar = false,
        bankHideEmptyWhenGrouped = false,
        bagSidebar = false,

    },
})
Bags.mod = mod

function Bags.db() return mod.db end

-- Rule 2 in practice: a slot's own state lives in the wrapper table the slot
-- pool hands out (Slots.lua), never on the button. There is no side table here
-- because nothing needs one -- an apparatus nobody calls is worse than none.

-- ---------------------------------------------------------------- bags --

-- The bank's containers: numbered character TABS, nine on 1.60.1.
function Bags.BankBags()
    local out = {}
    local idx = Enum.BagIndex
    for i = 1, Constants.InventoryConstants.NumCharacterBankSlots do
        local id = idx["CharacterBankTab_" .. i]
        if id then out[#out + 1] = id end
    end

    local usable = {}
    for _, id in ipairs(out) do
        local slots = C_Container.GetContainerNumSlots(id)
        if type(slots) == "number" and slots > 0 then usable[#usable + 1] = id end
    end
    return usable
end

-- How many slots are free across a set of bags, and how many there are. Both
-- come back twice: in ordinary bags, which take anything, and in
-- profession bags, which only take their own kind -- an herb bag with room
-- left is no room for a sword.
function Bags.CountSlots(bagIDs)
    local free, total, specialFree, specialTotal = 0, 0, 0, 0
    for _, id in ipairs(bagIDs) do
        local slots = C_Container.GetContainerNumSlots(id) or 0
        local f, family = C_Container.GetContainerNumFreeSlots(id)
        f = tonumber(f) or 0
        -- The reagent bag's slot takes nothing but reagents, whether or not
        -- the client reports a family for it (Forever reports none).
        local reagent = Enum.BagIndex and id == Enum.BagIndex.ReagentBag
        if reagent or (type(family) == "number" and family > 0) then
            specialFree, specialTotal = specialFree + f, specialTotal + slots
        else
            free, total = free + f, total + slots
        end
    end
    return free, total, specialFree, specialTotal
end

-- ---------------------------------------------------------------- refresh --

local pending

function Bags.Refresh()
    if pending then return end
    pending = true
    ns.NextFrame(function()
        pending = false
        if not mod.active then return end
        -- A sort changes the bags a few hundred times in a few seconds: stacks
        -- merge, the free count and every shelf's row count move with them,
        -- and a window laid out anew each time grows and shrinks under the
        -- player's eyes. While it runs the slots stay where they are and only
        -- show what is in them now; Sort.Finish asks for the one real layout.
        if Bags.Sort and Bags.Sort.Running() then
            if Bags.Window then Bags.Window.Repaint() end
            if Bags.Bank then Bags.Bank.Repaint() end
            return
        end
        Bags.lastRefreshAt = GetTime()
        if Bags.Window then Bags.Window.Refresh() end
        if Bags.Bank then Bags.Bank.Refresh() end
    end)
end

local repainting

function Bags.Repaint()
    if repainting then return end
    repainting = true
    ns.NextFrame(function()
        repainting = false
        if not mod.active then return end
        Bags.lastRepaintAt = GetTime()
        if Bags.Window then Bags.Window.Repaint() end
        if Bags.Bank then Bags.Bank.Repaint() end
    end)
end

-- Single slots and cooldowns, collected over a frame like the rest.
local slotQueue, slotsPending = {}, false
local cooldownsPending = false

function Bags.RepaintSlot(bag, slot)
    local t = slotQueue[bag]
    if not t then t = {}; slotQueue[bag] = t end
    t[slot] = true
    if slotsPending then return end
    slotsPending = true
    ns.NextFrame(function()
        slotsPending = false
        if not mod.active then for _, q in pairs(slotQueue) do wipe(q) end; return end
        local whole = false
        for b, q in pairs(slotQueue) do
            for sl in pairs(q) do
                local okW = not Bags.Window or Bags.Window.RepaintSlot(b, sl)
                local okB = not Bags.Bank or Bags.Bank.RepaintSlot(b, sl)
                if not (okW and okB) then whole = true end
            end
            wipe(q)
        end
        if whole then Bags.Repaint() end
    end)
end

function Bags.RepaintCooldowns()
    if cooldownsPending then return end
    cooldownsPending = true
    ns.NextFrame(function()
        cooldownsPending = false
        if not mod.active then return end
        if Bags.Window then Bags.Window.RepaintCooldowns() end
        if Bags.Bank then Bags.Bank.RepaintCooldowns() end
    end)
end

-- On the record (/vfdiag) when the client takes the mouse off a slot that
-- the mouse is still over -- the tooltip blinking out -- together with how
-- long ago our last layout and repaint ran. A few per session are enough.
local leaveNotes = 0
function Bags.NoteSpuriousLeave(button)
    if leaveNotes >= 8 or not (ns.Diag and ns.Diag.Note) then return end
    leaveNotes = leaveNotes + 1
    local now = GetTime()
    ns.Diag.Note("bags", string.format(
        "hover lost over a slot: shown=%s, last layout %.2fs ago, last repaint %.2fs ago",
        tostring(button:IsVisible()),
        now - (Bags.lastRefreshAt or -999), now - (Bags.lastRepaintAt or -999)))
end

-- ---------------------------------------------------------------- lifecycle --

function mod:OnEnable()
    -- A saved view that no longer exists (a renamed view, a category that was
    -- dropped) would open the window on an empty filter; it goes back to all.
    local db = Bags.db()
    local known = false
    for _, v in ipairs(Bags.Categories.ViewValues()) do
        if v.value == db.defaultView then known = true; break end
    end
    if not known then db.defaultView = "all" end

    -- What changed the SHAPE of the bags gets a full layout.
    self:RegisterEvent("BAG_UPDATE_DELAYED", function()
        -- The snapshot first: "what is new" is the difference between this
        -- pass and the last one, so it has to be taken before the draw that
        -- wants to mark it.
        Bags.Marks.Scan()
        Bags.Refresh()
        Bags.Tutorials.Update()
    end)
    self:RegisterEvent("PLAYERBANKSLOTS_CHANGED", function() Bags.Refresh() end)
    -- A tab bought, renamed or refiltered: the sidebar draws its name and its
    -- icon from the client, so it has to be asked again.
    self:RegisterEvent("BANK_TAB_SETTINGS_UPDATED", function() Bags.Refresh() end)
    self:RegisterEvent("BANK_TABS_CHANGED", function() Bags.Refresh() end)
    -- a bag put into or taken out of a bank tab
    self:RegisterEvent("BAG_CONTAINER_UPDATE", function() Bags.Refresh() end)
    self:RegisterEvent("PLAYER_MONEY", function()
        Bags.Gold.Record()
        Bags.Refresh()
    end)
    -- A currency gained or spent, or ticked "show on backpack" in the
    -- client's currency window: the header lists them.
    self:RegisterEvent("CURRENCY_DISPLAY_UPDATE", function(_, id)
        Bags.Currency.Record(type(id) == "number" and ns.CanRead(id) and id or nil)
        Bags.Refresh()
    end)
    if not Bags.backpackHooked and C_CurrencyInfo and C_CurrencyInfo.SetCurrencyBackpack then
        Bags.backpackHooked = true
        hooksecurefunc(C_CurrencyInfo, "SetCurrencyBackpack", function()
            if mod.active then Bags.Refresh() end
        end)
    end
    -- An item the client had not loaded yet answered with nothing, so its tags
    -- were left undecided rather than decided wrongly. This is the answer.
    self:RegisterEvent("GET_ITEM_INFO_RECEIVED", function(_, itemID)
        Bags.Items.Forget(itemID)
        Bags.Repaint()
    end)
    -- What only changed an ITEM gets a repaint. These two fire constantly --
    -- every cooldown that starts, twice for every item picked up.
    -- Both go to the one thing they change: a lock to its slot, a cooldown
    -- to the swirls. A whole repaint per potion read every slot's item info
    -- again -- ~50 KB of garbage each time (/vfuiprof, 2026-10-10).
    self:RegisterEvent("ITEM_LOCK_CHANGED", function(_, bag, slot)
        if type(bag) == "number" and type(slot) == "number" then Bags.RepaintSlot(bag, slot) end
    end)
    -- What is worn decides the upgrade arrows.
    self:RegisterEvent("PLAYER_EQUIPMENT_CHANGED", function()
        Bags.Items.ForgetWorn()
        Bags.Repaint()
    end)
    local function specChanged()
        Bags.Spec.Forget()
        Bags.Repaint()
    end
    self:RegisterEvent("TRAIT_CONFIG_UPDATED", specChanged)
    self:RegisterEvent("PLAYER_TALENT_UPDATE", specChanged)
    self:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED", specChanged)
    self:RegisterEvent("PLAYER_LEVEL_UP", function()
        Bags.Items.ForgetWorn()
        Bags.Repaint()
    end)
    Bags.Context.Register(self)
    Bags.FullHelper.Apply()
    self:RegisterEvent("BAG_UPDATE_COOLDOWN", function() Bags.RepaintCooldowns() end)
    -- A quest taken from an item: its "!" goes, though no bag changed.
    self:RegisterEvent("QUEST_ACCEPTED", function() Bags.Repaint() end)

    self:RegisterEvent("BANKFRAME_OPENED", function()
        -- learn what lies in the bank before the first item comes out of it;
        -- once more a moment later, should its content arrive after the event
        Bags.Marks.Scan()
        C_Timer.After(0.3, function() if mod.active then Bags.Marks.Scan() end end)
        if Bags.Bank and Bags.Bank.Serves() then Bags.Bank.Open() end
    end)
    self:RegisterEvent("BANKFRAME_CLOSED", function()
        Bags.Marks.Scan()
        if Bags.Bank then Bags.Bank.VisitEnded() end
        if Bags.BankView then Bags.BankView.Release() end
    end)

    -- The pool is grown while it is safe to grow it. A fight that starts with
    -- a full bag would otherwise be a fight where the newest slots can never
    -- be created, and rule 1 says a slot made in combat is worse than none.
    self:RegisterEvent("PLAYER_REGEN_ENABLED", function()
        Bags.Slots.Warm()
        -- The retry the combat path promises: hiding the client's bags is
        -- refused while a fight is on and says nothing about it, so a window
        -- opened mid-fight sits on top of theirs until here.
        if Bags.db().replaceBlizzard and Bags.Window.IsShown() then Bags.HideBlizzard() end
        Bags.ParkBlizzard()
        Bags.Refresh()
    end)
    self:RegisterEvent("PLAYER_ENTERING_WORLD", function()
        C_Timer.After(3, function()
            if not mod.active then return end
            -- not at once: the amounts may arrive after the loading screen
            Bags.Currency.Record()
            if Bags.db().replaceBlizzard then Bags.Window.Prepare() end
        end)
        Bags.Marks.Quiet(5)
        Bags.Slots.Warm()
        Bags.HookBlizzard()
        if Bags.Bank then Bags.Bank.Hook() end
        Bags.Gold.Record()
        Bags.Tutorials.Hook()
        Bags.Tutorials.Update()
    end)

    if IsLoggedIn() then
        Bags.Slots.Warm()
        Bags.HookBlizzard()
        if Bags.Bank then Bags.Bank.Hook() end
    end
    Bags.Marks.Scan()
    Bags.Gold.Record()
    Bags.Currency.Record()

    -- The windows' boxes in our edit mode. Built now, hidden, so they exist
    -- before the edit mode takes its snapshot (Window.AttachMover).
    if Bags.Window then Bags.Window.EnsureMover() end
    if Bags.Bank then Bags.Bank.EnsureMover() end
    if Bags.BankView then Bags.BankView.EnsureMover() end

    ns:RegisterSlash({ key = "BAGS", commands = { "/vfbags" },
        desc = "Open the bag window.",
    })
end

ns.Slash.BAGS = function()
    if Bags.Window then Bags.Window.Toggle() end
end

function mod:OnDisable()
    -- a frame later, once the module counts as off: the muted tip comes back
    ns.NextFrame(Bags.Tutorials.Update)
    ns.NextFrame(Bags.FullHelper.Apply)
    if Bags.Window then Bags.Window.Close() end
    if Bags.Bank then Bags.Bank.Close() end
    if Bags.BankView then Bags.BankView.Release() end
    -- What we took from the client is given back; the retired bank frame
    -- only through a reload, which this asks for (Bank.lua).
    if Bags.Bank then Bags.Bank.RestoreBlizzard() end
    Bags.UnparkBlizzard()
end

-- ---------------------------------------------------------------- takeover --

-- Taking the place of the client's own bags.
--
-- Hooks only. Replacing ToggleAllBags and friends outright would mean writing
-- a global, which this codebase does not do -- and a hook is enough: the
-- client opens its window, we hide it and show ours in its place.
-- The flag is set at the END, and only if a hook really went on. Set at the
-- top, a single early call -- before the client had built these frames -- used
-- to mark the whole takeover as done and leave the session with no takeover at
-- all, silently.
-- Every bag frame the client owns: one per container, and the combined
-- backpack that is the one a player actually sees.
local function blizzardFrames()
    local out = {}
    for i = 1, (NUM_CONTAINER_FRAMES or 13) do
        local frame = _G["ContainerFrame" .. i]
        if frame then out[#out + 1] = frame end
    end
    if _G.ContainerFrameCombinedBags then out[#out + 1] = _G.ContainerFrameCombinedBags end
    return out
end

function Bags.HookBlizzard()
    if Bags.hooked then Bags.ParkBlizzard(); return end

    -- THE TOGGLE IS OURS, and it has to be.
    --
    -- The client's own toggles decide from whether ITS windows are shown --
    -- and we hide those behind its back, so they take the "open" branch every
    -- time. Worse, one click is several calls: a bag button calls ToggleBag,
    -- which calls ToggleBackpack_Combined, which calls OpenBackpack. Answered
    -- call by call, the Open inside the toggle reopened what the toggle meant
    -- to close, and a bag button could open the bags but never close them.
    --
    -- So every call in one frame is only NOTED, together with whether our
    -- window was up when the first one arrived, and the next frame decides
    -- once: any toggle flips that remembered state; otherwise a close wins
    -- over nothing, and an open over a close (a vendor opening the bags).
    --
    -- A window that opened the bags (merchant, mail) closes them again, and only
    -- if IT opened them: bags that were up before it came stay up. The client
    -- keeps the same account, but of its own frames, which are never shown here.
    local wasShown, wantToggle, wantOpen, wantClose, queued, openedBy
    local function resolve()
        queued = false
        local toggle, open, close = wantToggle, wantOpen, wantClose
        wantToggle, wantOpen, wantClose = nil, nil, nil
        if not (mod.active and Bags.db().replaceBlizzard) then return end
        -- Re-asserted on every toggle: the client can hand its frames back to
        -- UIParent (its full-screen frame handling), and then they flash again.
        Bags.ParkBlizzard()
        -- The client's frames go in every branch, the closing one included:
        -- its own toggle saw its frames hidden and OPENED them, so the second
        -- click on a bag button left its combined backpack standing where
        -- ours had just closed.
        Bags.HideBlizzard()
        if toggle then
            openedBy = nil               -- the player's own from here on
            if wasShown then Bags.Window.Close() else Bags.Window.Open() end
        elseif open then
            Bags.Window.Open()
        elseif close then
            Bags.Window.Close()
        end
        Bags.CheckTaint("bag toggle")
    end
    local function request(kind)
        if not (mod.active and Bags.db().replaceBlizzard) then return end
        if not queued then
            queued = true
            wasShown = Bags.Window.IsShown()
            ns.NextFrame(resolve)
        end
        if kind == "toggle" then wantToggle = true
        elseif kind == "open" then wantOpen = true
        else wantClose = true end
    end

    local installed = 0
    local function hookAll(names, kind)
        for _, name in ipairs(names) do
            if type(_G[name]) == "function" then
                hooksecurefunc(name, function() request(kind) end)
                installed = installed + 1
            end
        end
    end
    hookAll({ "ToggleAllBags", "ToggleBackpack" }, "toggle")
    -- ToggleBag is what the bag buttons on the action bar call. The keyring
    -- goes through it as well; it is not one of our bags but a section of
    -- the bag window with a switch of its own (Keyring.lua).
    if type(_G.ToggleBag) == "function" then
        hooksecurefunc("ToggleBag", function(id)
            if id ~= nil and id == Bags.Keyring.Container() then
                ns.NextFrame(Bags.Keyring.FromClient)
                return
            end
            request("toggle")
        end)
        installed = installed + 1
    end
    -- The plain Open functions are not a toggle and must not be read as one:
    -- a loot window or a vendor asks for the bags to be OPEN.
    hookAll({ "OpenBackpack" }, "open")
    hookAll({ "CloseBackpack" }, "close")
    if type(_G.OpenAllBags) == "function" then
        hooksecurefunc("OpenAllBags", function(frame)
            request("open")
            if not (queued and frame) then return end
            -- With separate bags the client opens them one by one through its
            -- toggles; a window asking for the bags never means "close".
            wantToggle = nil
            if not wasShown then openedBy = frame end
        end)
        installed = installed + 1
    end
    if type(_G.CloseAllBags) == "function" then
        hooksecurefunc("CloseAllBags", function(frame)
            if frame and frame ~= openedBy then
                -- nor what the CloseBackpack inside this very call asked for
                wantClose = nil
                return
            end
            openedBy = nil
            request("close")
        end)
        installed = installed + 1
    end

    -- A container frame that shows itself anyway -- a bag opened from the
    -- keyring, a loot window pushing one open -- is closed again on the next
    -- frame rather than inside the client's own show pass. Parked (below), a
    -- frame never becomes visible and this never fires; it is the fallback
    -- for the moment before the park, a login in the middle of a fight.
    for _, frame in ipairs(blizzardFrames()) do
        frame:HookScript("OnShow", function(self)
            if not (mod.active and Bags.db().replaceBlizzard) then return end
            Bags.StashBlizzard(self)
        end)
        -- Closed by the client itself, securely: from here on it may be
        -- hidden and parked again without running any of its scripts.
        frame:HookScript("OnHide", function(self)
            if Bags.FinishUnpark(self) then return end
            if Bags.UnstashBlizzard(self) then
            ns.NextFrame(function()
                Bags.ParkBlizzard()
                Bags.CheckTaint("park after the client closed a bag")
            end)
        end
        end)
        installed = installed + 1
    end
    -- The client re-anchors every shown bag after any bag opens or closes; a
    -- stashed one would land back on screen, invisible but still in the way.
    if type(_G.UpdateContainerFrameAnchors) == "function" then
        hooksecurefunc("UpdateContainerFrameAnchors", function()
            Bags.TraceAnchors()
            Bags.RestashBlizzard()
        end)
    end

    Bags.hooked = installed > 0
    Bags.ParkBlizzard()
end

-- WHY A VISIBLE CLIENT BAG IS NEVER HIDDEN BY US
--
-- Hide() on a VISIBLE bag runs the client's own OnHide in OUR execution, and
-- that OnHide rewrites ContainerFrameSettingsManager.bagsShown. That field is
-- then tainted, and under our park nothing of the client's ever rewrites it
-- securely again. The next secure pass that reads it -- the bank's OnShow
-- opening all bags, right before it buys the free first bank tab -- runs
-- tainted, and the purchase is forbidden. SetParent onto the hidden park does
-- the same, through the same OnHide.
--
-- So only a bag that is NOT visible (parked, or closed) is hidden or parked.
-- A visible one is STASHED: no alpha, off the screen. That runs no script of
-- the client's at all, and the client closes it itself on its next toggle,
-- after which it is parked like the rest.
local stashed = {}
local waitingUnpark = {}   -- frame -> parent, open under the park when the takeover ended

-- The measurement behind the rule above, on the record (/vfdiag, saved
-- variables): whether the client's list of shown bags is still its own after
-- a pass of ours. Once per session is enough to know.
local taintNoted, cleanNoted = false, false

-- What the client READS right before it rebuilds that list (client source:
-- UpdateContainerFrameAnchors asks the two right-hand bars whether they are
-- initialised and in their default position, and both answers come out of
-- fields on the bar). A tainted field there taints every rebuild after it,
-- whatever the bag code does -- so the note says whether one is.
local function barState()
    local out = {}
    for _, name in ipairs({ "MultiBarLeft", "MultiBarRight" }) do
        local bar = _G[name]
        if type(bar) == "table" then
            out[#out + 1] = name .. ((bar.IsVisible and bar:IsVisible()) and " visible" or " hidden")
            for _, key in ipairs({ "systemInfo", "IsInitialized", "IsInDefaultPosition" }) do
                local secure, by = issecurevariable(bar, key)
                if not secure then out[#out + 1] = name .. "." .. key .. " by " .. tostring(by) end
            end
            local info = bar.systemInfo
            if type(info) == "table" then
                local secure, by = issecurevariable(info, "isInDefaultPosition")
                if not secure then
                    out[#out + 1] = name .. ".systemInfo.isInDefaultPosition by " .. tostring(by)
                end
            end
        end
    end
    return table.concat(out, ", ")
end

-- WHO asked for the rebuild that came out tainted. The client refills its
-- list inside UpdateContainerFrameAnchors, and this runs right behind every
-- one of those: the first pass that leaves the list tainted is noted with the
-- call stack that led to it. A file of ours in that stack is the caller; a
-- stack of the client's own files means the run was tainted by something it
-- read on the way (measured 2026-11-20: not the right-hand bars' fields).
local traced, anchorPasses, loadedAt = false, 0, GetTime()

local function listTainted()
    local manager = _G.ContainerFrameSettingsManager
    if type(manager) ~= "table" then return nil end      -- nothing to ask
    local secure, by = issecurevariable(manager, "bagsShown")
    return not secure, by
end

-- Measured 2026-11-20: the tainted pass came from a plain click on a bag
-- button, with nothing but the client's own files in the stack. So the click
-- READS something of ours on its way. This lists it: every tainted global the
-- chain names, and every tainted field on the frames it touches.
local SCAN_GLOBALS = {
    "ToggleBag", "ToggleBag_Individual", "ToggleBag_Combined", "ToggleAllBags", "ToggleBackpack",
    "OpenBag", "CloseBag", "OpenAllBags", "CloseAllBags", "OpenBackpack", "CloseBackpack",
    "ContainerFrame_GenerateFrame", "UpdateContainerFrameAnchors", "ContainerFrame_AllowedToOpenBags",
    "ContainerFrameUtil_GetShownFrameForID", "ContainerFrame_GetOpenFrame",
    "ContainerFrame_GetContainerNumSlots", "ContainerFrameUtil_EnumerateContainerFrames",
    "ContainerFrameSettingsManager", "KeybindFrames_InQuickKeybindMode", "IsModifiedClick",
    "CanAutoSetGamePadCursorControl", "EditModeUtil", "InputUtil", "BankFrame", "UIParent",
    "CONTAINER_OFFSET_X", "CONTAINER_OFFSET_Y", "CONTAINER_SCALE", "KEYRING_CONTAINER",
    "NUM_CONTAINER_FRAMES", "NUM_BAG_FRAMES", "ContainerFrameContainer", "ContainerFrameCombinedBags",
    "MainMenuBarBackpackButton", "KeyRingButton", "BagsBar", "MultiBarLeft", "MultiBarRight",
}
local SCAN_TABLES = {
    "ContainerFrameSettingsManager", "ContainerFrameCombinedBags", "ContainerFrameContainer",
    "MainMenuBarBackpackButton", "CharacterBag0Slot", "CharacterBag1Slot", "CharacterBag2Slot",
    "CharacterBag3Slot", "CharacterReagentBag0Slot", "KeyRingButton", "BagsBar",
    "MicroButtonAndBagsBar", "MultiBarLeft", "MultiBarRight", "MainActionBar", "BankFrame",
    "EditModeManagerFrame", "EditModeUtil", "InputUtil",
}

local function scanTaint()
    local out, more = {}, 0
    local function add(text)
        if #out < 45 then out[#out + 1] = text else more = more + 1 end
    end
    for _, name in ipairs(SCAN_GLOBALS) do
        local secure, by = issecurevariable(name)
        if not secure then add("_G." .. name .. "<" .. tostring(by) .. ">") end
    end
    local function fields(label, tbl)
        if type(tbl) ~= "table" then return end
        for key in pairs(tbl) do
            local secure, by = issecurevariable(tbl, key)
            if not secure then add(label .. "." .. tostring(key) .. "<" .. tostring(by) .. ">") end
        end
    end
    for _, name in ipairs(SCAN_TABLES) do fields(name, _G[name]) end
    for i = 1, 16 do
        local frame = _G["ContainerFrame" .. i]
        if type(frame) == "table" then
            fields("ContainerFrame" .. i, frame)
            if type(frame.Items) == "table" then
                for n, button in ipairs(frame.Items) do
                    if n > 4 then break end   -- a sample; they are all made alike
                    fields("ContainerFrame" .. i .. ".Items[" .. n .. "]", button)
                end
            end
        end
    end
    if #out == 0 then return "nothing tainted among the names and frames the click reads" end
    return table.concat(out, ", ") .. (more > 0 and (" (+" .. more .. " more)") or "")
end

function Bags.TraceAnchors()
    if traced or type(issecurevariable) ~= "function" then return end
    anchorPasses = anchorPasses + 1
    local tainted, by = listTainted()
    if not tainted then return end
    traced = true
    local stack = (type(debugstack) == "function" and debugstack(2, 10, 6)) or "?"
    stack = stack:gsub("Interface/AddOns/", ""):gsub("%s+", " ")
    ns.Diag.Note("taint", ("bag list tainted by %s at anchor pass %d, %d s after load: %s")
        :format(tostring(by), anchorPasses, GetTime() - loadedAt, stack:sub(1, 1400)))
    ns.Diag.Note("taint", "tainted on the click's way: " .. scanTaint())
end

function Bags.CheckTaint(where)
    if taintNoted or type(issecurevariable) ~= "function" then return end
    local tainted, by = listTainted()
    if tainted == nil then return end
    if not tainted then
        -- Said once as well: without it a session with no note could be a
        -- clean one or one in which no bag was ever opened.
        if not cleanNoted then
            cleanNoted = true
            ns.Diag.Note("taint", "bag list clean after " .. tostring(where))
        end
        return
    end
    taintNoted = true
    ns.Diag.Note("taint", "ContainerFrameSettingsManager.bagsShown tainted by "
        .. tostring(by) .. " after " .. tostring(where))
    ns.Diag.Note("taint", "bars read before the bag list: " .. barState())
end

local function moveAway(frame)
    if not stashed[frame] then return end
    frame:ClearAllPoints()
    frame:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", -4000, -4000)
end

function Bags.StashBlizzard(frame)
    if not frame:IsVisible() then return end
    stashed[frame] = true
    frame:SetAlpha(0)
    -- A bag frame is protected in a fight and refuses to move.
    if InCombatLockdown() then
        ns:RunOutOfCombatOnce("bags.stash", Bags.RestashBlizzard)
    else
        moveAway(frame)
    end
end

function Bags.RestashBlizzard()
    if InCombatLockdown() then return end
    for frame in pairs(stashed) do
        if frame:IsVisible() then moveAway(frame) end
    end
end

-- True when the frame had been stashed. Its position is left off screen: the
-- client anchors a bag anew every time it opens one.
function Bags.UnstashBlizzard(frame)
    if not stashed[frame] or frame:IsVisible() then return false end
    stashed[frame] = nil
    frame:SetAlpha(1)
    return true
end

-- A bag left open under the park when the takeover ended, closed by the
-- client now: back under its own parent, a frame later and only if it is
-- still closed and the takeover still off.
function Bags.FinishUnpark(frame)
    local parent = waitingUnpark[frame]
    if not parent then return false end
    ns.NextFrame(function()
        if waitingUnpark[frame] ~= parent then return end
        if frame:IsShown() or InCombatLockdown() then return end
        if mod.active and Bags.db().replaceBlizzard then waitingUnpark[frame] = nil; return end
        waitingUnpark[frame] = nil
        frame:SetParent(parent)
    end)
    return true
end

function Bags.HideBlizzard()
    -- Only a VISIBLE bag is ours to deal with, and only by stashing it. A bag
    -- the client keeps open under the park is left open: Hide() on it runs
    -- its OnHide in our execution even there (measured: the taint note
    -- "bagsShown tainted ... after bag toggle" came back every session while
    -- this hid the parked bags), and that is the very write to keep out.
    for _, frame in ipairs(blizzardFrames()) do
        if frame:IsVisible() then Bags.StashBlizzard(frame) end
    end
end

-- The client's bag frames, PARKED under a frame of ours that is never shown.
--
-- Hiding them after they open was always a frame late: the client drew its
-- combined backpack once, and then it went -- a flash on every open. Under a
-- hidden parent the client may open them as often as it likes and none of it
-- reaches the screen. SetParent is a method call, it writes no field on the
-- frame, and it is refused in a fight, so a park asked for then waits for
-- PLAYER_REGEN_ENABLED.
local park = CreateFrame("Frame")
park:Hide()
local parkedFrom = {}   -- frame -> the parent it had before

-- An unpark asked for in a fight (the takeover switched off, the module
-- disabled) waits for the fight to end on a frame of its own: the module's
-- event registry is already gone when the module is being switched off, and a
-- lost unpark left the client's bags invisible until a reload.
local unparkRetry = CreateFrame("Frame")
unparkRetry:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    Bags.UnparkBlizzard()
end)

function Bags.ParkBlizzard()
    if not (mod.active and Bags.db().replaceBlizzard) then return end
    if InCombatLockdown() then return end
    unparkRetry:UnregisterEvent("PLAYER_REGEN_ENABLED")   -- a pending unpark is void
    -- still waiting under the park from the last unpark: parked again
    for frame, parent in pairs(waitingUnpark) do
        if frame:GetParent() == park then parkedFrom[frame] = parent end
        waitingUnpark[frame] = nil
    end
    for _, frame in ipairs(blizzardFrames()) do
        local parent = frame:GetParent()
        if parent ~= park then
            if frame:IsVisible() then
                -- See above: a visible bag is stashed, and parked once the
                -- client has closed it.
                Bags.StashBlizzard(frame)
            else
                parkedFrom[frame] = parent or UIParent
                frame:SetParent(park)
            end
        end
    end
end

function Bags.UnparkBlizzard()
    if InCombatLockdown() then
        unparkRetry:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    unparkRetry:UnregisterEvent("PLAYER_REGEN_ENABLED")
    for frame, parent in pairs(parkedFrom) do
        if frame:GetParent() == park then
            if frame:IsShown() then
                -- Open to the client: back under its parent it would show,
                -- and hiding it ourselves is the tainted write (see
                -- HideBlizzard). It waits under the park until the client
                -- closes it, and goes back then (the OnHide hook).
                waitingUnpark[frame] = parent
            else
                frame:SetParent(parent)
            end
        end
    end
    wipe(parkedFrom)
    -- A stashed bag gets its alpha back; it stays open off screen until the
    -- client's next toggle closes it and anchors it anew.
    for frame in pairs(stashed) do
        stashed[frame] = nil
        frame:SetAlpha(1)
    end
end

-- The label of a category or a window, built lazily: a locale key read while
-- the file loads is read in whatever language the client started in.
function Bags.Title(which)
    local titles = {
        bags = L["Bags"],
        bank = L["Bank"],
    }
    return titles[which] or which
end
