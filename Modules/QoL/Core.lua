-- VuloForeverUI / Modules / QoL / Core
--
-- The small conveniences, in one module with four tabs:
--
--   general  the answers you would otherwise click: quests, rez, summon,
--            releasing in a battleground, the one-option NPC, and who is
--            allowed to invite you or open a trade
--   vendor   selling the greys, repairing, and a warning before the gear is gone
--   loot     looting a corpse in one click, opening what can be opened,
--            typing DELETE for you
--   display  frame rate, latency, map coordinates, a combat line, a crosshair
--
-- WHY THIS MODULE IS SPLIT THE WAY IT IS
--
-- Every part here talks to a different piece of the client:
--
--   * everything the vendor and the container code does is plain item data,
--     which stays readable, but it is RATE LIMITED by the server: the sweeps
--     re-count and retry rather than assuming one call did the job
--
-- Nothing in this module needs the combat log, and nothing decides on a secret.
local _, ns = ...

local QoL = {}
ns.QoL = QoL

-- Parts register themselves here at load; Core turns them on and off in one
-- place, so adding a fifth feature never means editing OnEnable.
QoL.parts = {}
QoL.partOrder = {}

function QoL.RegisterPart(key, part)
    QoL.parts[key] = part
    QoL.partOrder[#QoL.partOrder + 1] = key
    return part
end

local mod = ns:RegisterModule("qol", {
    name        = "Quality of Life",
    group       = "General",
    description = "The small conveniences: the vendor visit, looting and opening, and a few readouts of your own.",
    -- Strict two columns on every tab. Without it a switch that ends up alone
    -- on its row is stretched across the page, and next to its paired
    -- neighbours that reads as a different kind of setting rather than as the
    -- last one of a group (user report, 22.09.2026).
    optionsGrid = true,
    defaults = {
        enabled = false,

        -- Shared by every readout below, so they look like one addon.
        font        = "Expressway",
        fontOutline = "OUTLINE",

        -- ------------------------------------------------------------ vendor
        sellJunk        = true,
        junkClick       = true,
        junkModifier    = "ALT",
        junkDiscard     = false,
        repairAll       = true,
        repairGuild     = true,
        repairCoinIcons = true,
        repairReport    = true,

        durability = {
            enabled   = true,
            -- The same watcher's second output: a word on the combat line,
            -- with an earlier threshold than the warning itself.
            line          = false,
            lineText      = "Repair",
            lineThreshold = 15,
            lineColor     = { r = 1, g = 0.6, b = 0.25 },
            threshold = 30,
            fontSize  = 26,
            color     = { r = 1, g = 0.27, b = 0.27 },
            x = 0, y = 220, scale = 1,
        },

        -- ----------------------------------------------------------- character
        -- All off. Every one of them takes a decision out of your hands, and a
        -- module that ships making decisions for you is a module you have to
        -- discover before you can stop it.
        character = {
            acceptQuests    = false,
            turnInQuests    = false,
            acceptResurrect = false,
            acceptSummon    = false,
            releasePvP      = false,
        },

        -- --------------------------------------------------------------- world
        world = {
            gossipSingle = false,
            blockInvites = false,
            blockTrades  = false,
            blockDuels   = false,
            blockFriendRequests = false,
            blockSharedQuests   = false,
            inviteWhisper     = false,
            inviteKeyword     = "inv",
            inviteFriendsOnly = true,
            zoneLevels = false,
            trainAll   = false,
        },

        -- ------------------------------------------------------- battlegrounds
        pvp = {
            readyTimer = true,      -- countdown on the "battleground is ready" window
        },

        -- -------------------------------------------------------- screenshots
        screenshots = {
            level       = true,     -- on a level-up ...
            levelStep   = 10,       -- ... every n-th level (1, 5 or 10)
            boss        = true,     -- a boss killed
            achievement = true,     -- an achievement earned
            bgWin       = true,     -- a battleground won, with the score list
        },

        -- ------------------------------------------------------------- errors
        errors = {
            mode = "show",          -- red error lines: "show", "cooldown" or "all"
        },

        -- --------------------------------------------------------- daily word
        dailyWord = {
            enabled = true,         -- the button on the flight bar and /vfword
        },

        -- -------------------------------------------------------- professions
        professions = {
            gatherIcon = true,      -- interact icon over ore and herbs (Mining / Herbalism)
            range      = 40,        -- yards the client looks for them
            sparkle    = true,      -- the nearest herb or ore sparkles (NodeSparkle.lua)
            sparkleColor = { r = 1, g = 0.76, b = 0.26 },
            giveWay    = true,      -- another addon that marks objects does it instead of us (SoftTarget.lua)
            gatherTracking = true,  -- Find Herbs / Find Minerals always on (Tracking.lua)
            keepTracking = true,    -- any other tracking spell you switched on comes back
        },

        -- ------------------------------------------------------------ fishing
        fishing = {
            enabled     = true,     -- the key (bound in the client's key bindings)
            lure        = true,     -- apply a lure when the pole has none
            doubleClick = false,    -- double right-click casts
            indicator   = true,     -- the client's interact icon over the bobber
            autoLoot    = true,     -- the client's auto loot while the line is out
            sound       = false,    -- music/ambience off, effects loud while the line is out
            swapBack    = true,     -- the weapons the key took off come back on mounting
            capNotice   = true,     -- one chat line when a skill rank is full
            quickRecast = true,     -- Ctrl + key while the line is out casts again
            gear        = true,     -- bound fishing gear from the bags goes on with the key
            escapeAlert = true,     -- a sound when the fish got away
            recastReminder = false, -- one sound when nothing was cast again
            recastDelay = 10,       -- seconds before that sound
            alertSound  = "readycheck",
            recap       = true,     -- the catch for a few seconds on screen
        },

        -- --------------------------------------------------------- stack split
        stackSplit = {
            maxButton = false,
            skin      = false,
            merchantBuy = true,     -- shift-click at a merchant: more than one stack; Max = one stack, Shift+Max = what fits and pays
            typeAmount  = true,     -- click the number to type the amount
        },

        -- --------------------------------------------------------- flight time
        -- The learned times themselves are NOT here: they are world facts and
        -- live account-wide (ns.db.global.qolFlightTimes), not per profile.
        flight = {
            showBar = true,
            chat    = false,
            mapTooltip = true,      -- the route's time in the flight map tooltip
            -- the stops of the ride under the bar, and the land-early button
            showRoute = true, routeRows = 3,
            landButton = true,
            width   = 240,
            height  = 18,
            texture = "Matte",
            -- the texts: "" / 0 follow the module font and the bar height
            font = "", fontSize = 0,
            labelPos = "left",  labelX = 0, labelY = 0,
            timePos  = "right", timeX  = 0, timeY  = 0,
            borderSize = 1, borderColor = { r = 0, g = 0, b = 0, a = 0.8 },
            x = 0, y = -180, scale = 1,
        },

        -- ------------------------------------------------------------ windows
        -- The game's own windows, movable by their title bar (Windows.lua).
        -- The places themselves are written into windows.pos as they are made.
        windows = {
            move = true,
        },

        -- --------------------------------------------------------------- gold
        -- The day's numbers live per character (VuloForeverUICharDB.qolGold),
        -- the trade scans account-wide (ns.db.global.qolTradeScans).
        gold = {
            session    = true,
            tradeCheck = true,
            mailCheck  = true,
            inspectAuto = false,   -- scan whenever the inspect window opens
        },

        -- --------------------------------------------------------------- mail
        -- The remembered names are NOT here: like the flight times they are
        -- account-wide (ns.db.global.qolMailNames).
        mail = {
            recipients = false,
        },

        -- -------------------------------------------------------------- loot
        quickLoot      = true,
        quickLootDelay = 0.05,
        autoOpen       = false,
        autoFillDelete = true,
        -- the loot window in the look of the other windows (LootLook.lua)
        lootClassic    = false,

        -- ---------------------------------------------------------- loot roll
        -- The group loot rolls as one list instead of the client's windows
        -- (LootRoll.lua). Off: it takes the client's popups out.
        lootRoll = {
            enabled    = false,
            grow       = "DOWN",        -- DOWN | UP from the anchor
            rounded    = true,          -- rounded rows, header and icons
            width      = 500,
            iconSize   = 36,
            fontSize   = 13,
            spacing    = 4,
            linger     = 3,             -- seconds a finished roll stays
            showNames  = true,          -- who chose what, as a strip under each row
            gameCounts = true,          -- counts and names on the game's own roll windows (LootRollGame.lua)
            gameBop    = true,          -- "BoP"/"BoE" on the icon of the game's own roll windows
            barTexture = "Matte",
            x = -420, y = 150, scale = 1,
        },

        -- ----------------------------------------------------------- display
        fps = {
            enabled   = false,
            interval  = 1,
            fontSize  = 12,
            showWorld = true,
            showLocal = true,
            showLabel = true,
            color     = { r = 1, g = 1, b = 1 },
            x = -360, y = 260, scale = 1,
        },

        combatAlert = {
            enabled    = false,
            mode       = "both",             -- enter | leave | both
            enterText  = "+Combat",
            leaveText  = "-Combat",
            enterColor = { r = 1, g = 0.35, b = 0.35 },
            leaveColor = { r = 0.45, g = 1, b = 0.55 },
            fontSize   = 22,
            x = 0, y = 170, scale = 1,
        },

        -- Messages on the combat line. Only what COMBAT_TEXT_UPDATE can source:
        -- an interrupt, a reflect, an avoided hit. A banish or a buff handed to
        -- somebody else would need the combat log, which this client does not
        -- hand out at all.
        combatEvents = {
            interrupted      = false,
            reflected        = false,
            avoided          = false,
            partyDeath       = false,
            interruptedColor = { r = 1,    g = 0.82, b = 0.25 },
            reflectedColor   = { r = 0.60, g = 0.80, b = 1    },
            avoidedColor     = { r = 0.75, g = 0.75, b = 0.80 },
            partyDeathColor  = { r = 1,    g = 0.35, b = 0.35 },
        },

        crosshair = {
            enabled     = false,
            visibility  = "always",          -- always | combat | instances
            length      = 40,
            thickness   = 2,
            gap         = 0,
            color       = { r = 1, g = 1, b = 1, a = 0.75 },
            borderSize  = 1,
            borderColor = { r = 0, g = 0, b = 0, a = 1 },
            xOffset = 0, yOffset = 0,
        },

        mapCoords     = false,

        -- --------------------------------------------------------- trinkets
        -- The window's look. The queues name items one character carries and
        -- live per character (Trinkets.lua, VuloForeverUICharDB).
        trinkets = {
            enabled  = false,
            vertical = false,
            tooltips = true,
            grid     = true,      -- the pick grid on hover (TrinketFlyout.lua)
            style    = "modern",  -- "standard": the action button look and size; "modern": our own
            round    = true,      -- Modern: rounded with a quality ring, else square
            gridColumns = 4,
            freeMove = false,     -- moved without Edit Mode while on
            x = 0, y = -120, scale = 1,
        },
        mapCoordsSize = 12,

        -- ----------------------------------------------------------- macros
        -- Which macros the factory keeps in the character's macro list
        -- (Macros.lua). All off: a macro takes one of the character's slots.
        macros = {
            food = false, drink = false, stone = false, heal = false, mana = false,
            soul = false, spell = false, fire = false, gem = false,
        },
    },
})
QoL.mod = mod

function QoL.db() return mod.db end

-- The font every readout in this module uses. One place, so a font that is not
-- installed falls back once rather than five times.
function QoL.Font()
    return ns.MediaFont(QoL.db().font)
end

function QoL.Outline()
    local o = QoL.db().fontOutline
    return (o == "NONE") and "" or o
end

-- Register or unregister one handler to match a feature's switch. Every part
-- here is toggled on its own, so registration follows the setting rather than
-- the module: a feature that is off costs no event at all.
function QoL.SyncEvent(on, event, handler)
    if on then
        ns:RegisterEvent(event, handler)
    else
        ns:UnregisterEvent(event, handler)
    end
end

mod.tabs = {
    { id = "general", label = "General" },
    { id = "vendor",  label = "Vendor" },
    { id = "loot",    label = "Loot" },
    { id = "display", label = "Display" },
    { id = "trinkets", label = "Trinkets" },
    { id = "macros",  label = "Macros" },
    { id = "gold",    label = "Gold" },
    { id = "fishing", label = "Fishing" },
    { id = "professions", label = "Professions" },
}

-- Re-runs every part. Options call this after a write: a part decides for
-- itself whether it has anything to do, which keeps the options free of
-- knowledge about what a setting switches on.
function QoL.Apply()
    if not mod.active then return end
    for _, key in ipairs(QoL.partOrder) do
        local part = QoL.parts[key]
        if part and part.Apply then
            local ok, err = pcall(part.Apply)
            if not ok then ns:Debug("qol %s apply: %s", key, tostring(err)) end
        end
    end
end

function mod:OnEnable()
    QoL.Apply()
end

function mod:OnDisable()
    for _, key in ipairs(QoL.partOrder) do
        local part = QoL.parts[key]
        if part and part.Disable then pcall(part.Disable) end
    end
end
