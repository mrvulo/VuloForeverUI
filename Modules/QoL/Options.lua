-- VuloForeverUI / Modules / QoL / Options
--
-- One tab per part, the general tab in front of them. Every setter writes
-- and then calls QoL.Apply(), which lets each part decide for itself what
-- changed -- the options never know which switch turns which event on.
local _, ns = ...
local L = ns.L

local QoL = ns.QoL
local mod = QoL.mod

local function apply()
    QoL.Apply()
end

-- sub is the name of a table inside the module db, or nil for the db itself.
local function tbl(sub)
    local db = QoL.db()
    return sub and db[sub] or db
end

-- One row set per sub-table, made on first use.
local rowSets = {}
local function rowsFor(sub)
    local set = rowSets[sub or false]
    if not set then
        set = ns.OptionRows(function() return tbl(sub) end, apply, { dropdownWidth = 200 })
        rowSets[sub or false] = set
    end
    return set
end

local function toggle(sub, ...)   return rowsFor(sub).toggle(...) end
local function slider(sub, ...)   return rowsFor(sub).slider(...) end
local function dropdown(sub, ...) return rowsFor(sub).dropdown(...) end
local function color(sub, ...)    return rowsFor(sub).color(...) end

-- Where the flight bar's two texts can sit (Flight.lua, TEXT_POS).
local function flightTextPositions()
    return {
        { value = "left",       text = L["Left"] },
        { value = "center",     text = L["Centre"] },
        { value = "right",      text = L["Right"] },
        { value = "aboveLeft",  text = L["Above left"] },
        { value = "aboveRight", text = L["Above right"] },
        { value = "none",       text = L["None"] },
    }
end

local function editbox(sub, key, label, width)
    return { type = "editbox", label = label, width = width or 240, editWidth = 140,
        get = function() return tbl(sub)[key] end,
        set = function(_, v) tbl(sub)[key] = v; apply() end }
end

-- ------------------------------------------------------------ general --

-- The trusted names, each with a way out, and a field to add one.
local function trustedRows()
    local rows = {}
    for _, name in ipairs(QoL.Mail.Trusted()) do
        rows[#rows + 1] = { type = "button", label = L["Remove %s"]:format(name), width = 240,
            onClick = function() QoL.Mail.RemoveTrusted(name); ns.UI:BuildOptionsPage("qol", "general") end }
    end
    rows[#rows + 1] = { type = "editbox", label = L["Add a trusted character"], width = 240, editWidth = 140,
        tooltip = L["They then sit in the recipient list on every character of this account."],
        get = function() return "" end,
        set = function(_, v)
            if QoL.Mail.AddTrusted(v) then
                C_Timer.After(0, function() ns.UI:BuildOptionsPage("qol", "general") end)
            end
        end }
    return rows
end

local function generalPage()
    local page = {
        { type = "header", text = L["Character"] },
        toggle("character", "acceptQuests", L["Accept quests automatically"],
            L["Hold shift while talking to a quest giver to read the quest as usual."]),
        toggle("character", "turnInQuests", L["Hand quests in automatically"],
            L["A quest that lets you pick between rewards stops and waits for you -- that choice is never made for you."]),
        toggle("character", "acceptResurrect", L["Accept a resurrection automatically"],
            L["Never during a fight: a resurrection taken mid-fight puts you straight back on the floor."]),
        toggle("character", "acceptSummon", L["Accept a summon automatically"],
            L["Never during a fight, and never on an offer that has already run out."]),
        toggle("character", "releasePvP", L["Release automatically in battlegrounds and arenas"],
            L["Only there. In the world, releasing stays your decision -- somebody may be on the way to you."]),
        { type = "desc", text = L["|cffaaaaaaThe client can refuse an action taken without a click, and it does so silently. If one of these does nothing, the window you would have clicked simply stays open.|r"] },

        { type = "header", text = L["World"] },
        -- The same switch the Loot tab carries, not a second one: one value,
        -- shown where both layouts look for it. The delay that goes with it
        -- stays on the Loot tab, where there is room to explain it.
        toggle(nil, "quickLoot", L["Loot everything in one click"],
            L["The one-click looting. Its timing sits on the Loot tab."]),
        toggle("world", "gossipSingle", L["Pick a single NPC dialogue option"],
            L["Only when there is exactly one option and no quest on the frame -- a quest would otherwise be clicked past. Hold shift to talk normally."]),
        toggle("world", "trainAll", L["A Train all button at the trainer"],
            L["Learns everything the trainer offers that you can afford, one after the other. A profession itself is left to you, and so is the pet trainer."]),
        toggle("world", "zoneLevels", L["Show zone levels on the world map"],
            L["The level range of the zone the map shows, in its top left corner, coloured like a quest of that level. On a continent, the zone under the cursor."]),

        { type = "header", text = L["Windows"] },
        toggle("windows", "move", L["Move the game's windows"],
            L["Drag a window of the game by its title bar -- character, spellbook, map, merchant, mail and the others -- and it opens in that place from then on. During a fight a protected window can be neither moved nor put back; it shows in its own place until the fight is over."]),
        { type = "button", label = L["Reset window positions"], width = 240,
          tooltip = L["Forgets every place you gave a window of the game."],
          onClick = function() QoL.Windows.Reset() end },

        { type = "header", text = L["Screenshots"] },
        toggle("screenshots", "level", L["On a level-up"],
            L["A screenshot of the game, the same as the Print key, a second after the level-up. It lands in the game's Screenshots folder."]),
        dropdown("screenshots", "levelStep", L["Which levels"], {
            { value = 1,  text = L["Every level"] },
            { value = 5,  text = L["Every 5 levels"] },
            { value = 10, text = L["Every 10 levels"] },
        }, { disabled = function() return not QoL.db().screenshots.level end }),
        toggle("screenshots", "boss", L["On a boss kill"],
            L["A screenshot a moment after a dungeon or raid boss dies."]),
        toggle("screenshots", "achievement", L["On an achievement"],
            L["A screenshot with the achievement toast on it. Reaching a level that is also an achievement gives one picture, not two."]),
        toggle("screenshots", "bgWin", L["On a battleground win"],
            L["A screenshot of the game's score list with damage, healing and kills, a moment after your side wins a battleground."]),

        { type = "header", text = L["Error messages"] },
        dropdown("errors", "mode", L["Red error messages"], {
            { value = "show",     text = L["Show all"] },
            { value = "cooldown", text = L["Hide cooldown and power"] },
            { value = "all",      text = L["Hide all"] },
        }, L["The red lines in the middle of the screen, and the voice that goes with them. \"Hide cooldown and power\" drops \"Ability is not ready yet\", \"Not enough rage\" and \"Out of range\". \"Hide all\" drops every red line; yellow quest progress stays."]),

        { type = "header", text = L["Group"] },
        toggle("world", "inviteWhisper", L["Invite on a whispered keyword"],
            L["Whoever whispers you exactly the keyword gets a group invite -- as long as you are alone, the leader, or an assistant in a raid. Battle.net whispers work too."]),
        toggle("world", "inviteFriendsOnly", L["Only friends, guild and Battle.net friends"],
            L["The same rule the blocks below use. Off, anybody who knows the keyword is invited."]),
        editbox("world", "inviteKeyword", L["Keyword"]),

        { type = "header", text = L["Battlegrounds"] },
        toggle("pvp", "readyTimer", L["Countdown on the ready window"],
            L["When your battleground is ready, the game's window shows under its buttons how long you have left to enter."]),

        { type = "header", text = L["Protection"] },
        toggle("world", "blockInvites", L["Block group invites from strangers"],
            L["A stranger is nobody on your friend list, in your guild, or playing one of your Battle.net friends' characters. Each block says who it was."]),
        toggle("world", "blockTrades", L["Block trades from strangers"],
            L["The same rule. The trade window closes again straight away."]),
        toggle("world", "blockSharedQuests", L["Block quests shared by strangers"],
            L["The same rule. The quest is declined before it is shown, and before the automatic accept could take it."]),
        toggle("world", "blockDuels", L["Decline duels"],
            L["Every duel, from anybody. Each one declined says who it was."]),
        toggle("world", "blockFriendRequests", L["Decline Battle.net friend requests"],
            L["Every request, the ones already waiting included. Switch it off for as long as you want to accept one."]),

        { type = "header", text = L["Mail"] },
        toggle("mail", "recipients", L["A recipient list in the send tab"],
            L["An arrow beside the name field: your own characters on this realm, the characters you trust, and the last dozen names you sent mail to. Those are remembered when the mail actually goes out, not while you type."]),
        "TRUSTED",

        { type = "header", text = L["Flight time"] },
        toggle("flight", "showBar", L["Show a flight time bar"],
            L["The client never says how long a ride takes, so the first flight of a route is measured and every one after it counts down."]),
        toggle("flight", "chat", L["Say the flight time in chat"]),
        toggle("flight", "mapTooltip", L["Flight time in the flight map tooltip"],
            L["Hovering a destination on the flight map shows how long the ride takes: the real time once you have flown the route, until then the time worked out from the flight paths."]),
        toggle("flight", "showRoute", L["Show the route under the bar"],
            L["Every stop of the ride with the time until it. The list moves on by one each time a stop goes by."]),
        slider("flight", "routeRows", L["Stops shown"], 1, 8, 1),
        toggle("dailyWord", "enabled", L["Daily word game on the flight bar"],
            L["A button beside the flight bar opens a word game: guess the word of the day in six tries. Landing closes it; /vfword opens it any time."]),
        toggle("flight", "landButton", L["A button to land early"],
            L["Beside the bar. The ride ends at the next stop; a ride ended that way is not remembered as the route's time."]),
        slider("flight", "width", L["Bar width"], 120, 480, 5),
        slider("flight", "height", L["Bar height"], 8, 40, 1),
        dropdown("flight", "texture", L["Bar texture"], ns.MediaStatusbarValues(), { width = 220 }),
        ns.BorderRows(rowsFor("flight"), { size = "borderSize", color = "borderColor" }),
        dropdown("flight", "font", L["Font"], (function()
            local v = { { value = "", text = L["Module font"] } }
            for _, e in ipairs(ns.MediaFontValues()) do v[#v + 1] = e end
            return v
        end)(), { width = 220 }),
        slider("flight", "fontSize", L["Size"], 0, 24, 1, L["0 follows the bar height."]),
        dropdown("flight", "labelPos", L["Label position"], flightTextPositions()),
        slider("flight", "labelX", L["X Offset"], -100, 100, 1),
        slider("flight", "labelY", L["Y Offset"], -50, 50, 1),
        dropdown("flight", "timePos", L["Time position"], flightTextPositions()),
        slider("flight", "timeX", L["X Offset"], -100, 100, 1),
        slider("flight", "timeY", L["Y Offset"], -50, 50, 1),
        { type = "group", layout = "row", gap = 8, items = {
            { type = "button", label = L["Show it once"], width = 150,
              onClick = function() QoL.Flight.Preview() end },
            { type = "button", label = L["Forget the learned times"], width = 190,
              onClick = function()
                  QoL.Flight.Forget()
                  ns.UI:BuildOptionsPage("qol", "general")
              end },
        } },
        { type = "desc", text = string.format(
            L["|cffaaaaaa%d routes learned. Placing the bar is Edit Mode's job: /vedit.|r"],
            QoL.Flight.LearnedCount()) },
    }
    -- the trusted rows go where the marker sits, under the mail switch
    for i, item in ipairs(page) do
        if item == "TRUSTED" then
            table.remove(page, i)
            for j, row in ipairs(trustedRows()) do table.insert(page, i + j - 1, row) end
            break
        end
    end
    return page
end

-- ------------------------------------------------------------- vendor --

local function vendorPage()
    return {
        { type = "header", text = L["At the merchant"] },
        toggle(nil, "sellJunk", L["Sell grey items"],
            L["The client drops sell requests past its own rate limit, so the greys are counted again after every pass and the sweep runs until the count stops falling."]),
        toggle(nil, "junkClick", L["Mark junk with a modified right click"],
            L["A right click with the key below on an item in your bags marks every item of that kind as junk, or unmarks it. Marked items are sold with the greys and carry the junk mark in the bags."]),
        dropdown(nil, "junkModifier", L["Key for marking junk"], {
            { value = "ALT",  text = L["Alt"] },
            { value = "CTRL", text = L["Ctrl"] },
        }, L["Ctrl also opens the dressing room on gear, so Alt is the default."]),
        toggle(nil, "junkDiscard", L["Destroy junk when the bags are full"],
            L["When the game says your bags are full, the cheapest grey or marked stack is destroyed to make room. Never in combat. The chat says what went."]),
        { type = "button", label = L["Clear the junk list"], width = 200,
          tooltip = L["Unmarks every item you marked as junk. Greys stay junk."],
          onClick = function()
              local n = QoL.Junk.Count()
              QoL.Junk.Clear()
              ns:Print(L["%d marked item(s) are no longer junk."], n)
          end },
        toggle(nil, "repairAll", L["Repair everything"]),
        toggle(nil, "repairGuild", L["Use the guild bank when it may"],
            L["The server pays what the allowance covers and charges you the rest; it never refuses the repair for want of guild funds."]),
        toggle(nil, "repairReport", L["Say what it cost"]),
        toggle(nil, "repairCoinIcons", L["Coin icons instead of letters"]),


        { type = "header", text = L["Splitting a stack"] },
        toggle("stackSplit", "maxButton", L["A button for the whole stack"],
            L["Sits in the client's own split window, which is the one every bag opens -- ours, the client's, the bank."]),
        toggle("stackSplit", "typeAmount", L["Type the amount"],
            L["Click the number and type how many you want. Enter confirms."]),
        toggle("stackSplit", "skin", L["Give that window our look"]),
        toggle("stackSplit", "merchantBuy", L["Buy more than one stack at a merchant"],
            L["Shift-click an item at a merchant: the window goes past one stack. Max fills in one full stack, Shift-click on Max as many as you can pay for, the merchant has and your bags can hold. Items paid with other items keep the game's limit."]),
    }
end

-- --------------------------------------------------------------- loot --

local function lootPage()
    return {
        { type = "header", text = L["Looting"] },
        toggle(nil, "quickLoot", L["Loot everything in one click"],
            L["Hold shift while looting to open the window as usual."]),
        slider(nil, "quickLootDelay", L["Between two slots"], 0.02, 0.2, 0.01,
            L["The server answers each slot on its own; a burst past its limit loses the last ones."]),

        { type = "header", text = L["Loot window"] },
        toggle(nil, "lootClassic", L["Frame like the other windows"],
            L["The game's window frame with a round portrait and a name plate behind every item, like the character window. Off: the game's flat list."]),

        { type = "header", text = L["Containers"] },
        toggle(nil, "autoOpen", L["Open what can be opened"],
            L["One container at a time, never while a merchant, the mail or the bank is open, and never while you are casting -- opening something cancels a cast without saying so."]),
        { type = "desc", text = L["|cffaaaaaaA container that changes nothing after being opened -- full bags, a unique you already own -- is left alone until the next login.|r"] },

        { type = "header", text = L["Deleting"] },
        toggle(nil, "autoFillDelete", L["Type the delete word for you"],
            L["Only the box is filled in. The button is still yours to press."]),

        { type = "header", text = L["Loot roll list"] },
        toggle("lootRoll", "gameCounts", L["Counts on the game's roll windows"],
            L["When the roll list is off: under each button of the game's roll window, how many chose it; over the button, who did, with the roll once it is known."]),
        toggle("lootRoll", "gameBop", L["Binding on the game's roll windows"],
            L["When the roll list is off: in the corner of the item icon, \"BoP\" in red when it binds on pickup, \"BoE\" in green when it binds when equipped."]),
        toggle("lootRoll", "enabled", L["Show the loot roll list"],
            L["Group loot rolls appear as rows in one movable list instead of the game's roll windows. Switched off, the game's windows come back after a reload; until then the list keeps working."]),
        dropdown("lootRoll", "grow", L["Grow direction"], {
            { value = "DOWN", text = L["Down"] },
            { value = "UP",   text = L["Up"] },
        }),
        toggle("lootRoll", "rounded", L["Rounded"]),
        toggle("lootRoll", "showNames", L["Names under the roll"],
            L["A strip under each roll names who chose need, greed or pass, in class colour, with the roll number once it is known. Players still deciding are only in the tooltip."]),
        slider("lootRoll", "width", L["Width"], 300, 800, 10),
        slider("lootRoll", "iconSize", L["Height"], 24, 64, 1,
            L["The height of one row; the icon and the buttons grow with it."]),
        slider("lootRoll", "fontSize", L["Text size"], 8, 24, 1),
        slider("lootRoll", "spacing", L["Spacing"], 0, 20, 1),
        dropdown("lootRoll", "barTexture", L["Bar texture"], ns.MediaStatusbarValues(), { width = 220 }),
        slider("lootRoll", "linger", L["Show the result"], 0, 10, 1,
            L["Seconds a finished roll stays in the list. At 0 it goes at once; its winner is in the loot history."]),
        { type = "button", label = L["Show loot history"], width = 200,
          tooltip = L["The rolls of this session with their winner."],
          onClick = function() QoL.LootRoll.ToggleHistory() end },
        { type = "button", label = L["Show test rolls"], width = 200,
          tooltip = L["Fills the list with examples for 20 seconds, or until clicked again."],
          onClick = function() QoL.LootRoll.ToggleTest() end },
        { type = "desc", text = L["|cffaaaaaaCounts, players and the winner come from the game's loot history; when it does not know a roll they stay empty. Drag the list by its header to move it, or place it in Edit Mode: /vedit.|r"] },
    }
end

-- ------------------------------------------------------------ display --

local function displayPage()
    return {
        { type = "header", text = L["Frame rate and latency"] },
        toggle("fps", "enabled", L["Show the frame rate"]),
        toggle("fps", "showWorld", L["World latency"]),
        toggle("fps", "showLocal", L["Home latency"]),
        toggle("fps", "showLabel", L["Name which is which"]),
        slider("fps", "interval", L["Refresh every"], 0.5, 5, 0.5),
        slider("fps", "fontSize", L["Text size"], 8, 24, 1),
        color("fps", "color", L["Text color"]),

        { type = "header", text = L["Combat line"] },
        toggle("combatAlert", "enabled", L["Say when a fight starts and ends"]),
        dropdown("combatAlert", "mode", L["Show it"], {
            { value = "both",  text = L["On both"] },
            { value = "enter", text = L["Only when a fight starts"] },
            { value = "leave", text = L["Only when a fight ends"] },
        }),
        editbox("combatAlert", "enterText", L["Words when it starts"]),
        editbox("combatAlert", "leaveText", L["Words when it ends"]),
        color("combatAlert", "enterColor", L["Colour when it starts"]),
        color("combatAlert", "leaveColor", L["Colour when it ends"]),
        slider("combatAlert", "fontSize", L["Text size"], 10, 48, 1),
        { type = "button", label = L["Show it once"], onClick = function()
            QoL.Display.ShowAlert("enter")
        end },

        toggle("combatEvents", "interrupted", L["Say when a cast is interrupted"]),
        color("combatEvents", "interruptedColor", L["Colour for that"]),
        toggle("combatEvents", "reflected", L["Say when something is reflected"]),
        color("combatEvents", "reflectedColor", L["Colour for that"]),
        toggle("combatEvents", "avoided", L["Say when a hit is dodged, parried or missed"]),
        color("combatEvents", "avoidedColor", L["Colour for that"]),
        toggle("combatEvents", "partyDeath", L["Say when someone in the group dies"]),
        color("combatEvents", "partyDeathColor", L["Colour for that"]),
        toggle("durability", "line", L["Say when the gear is wearing out"],
            L["A word on this line when the gear crosses the threshold below -- once, and again only after a repair. The warning further down is the same fact said louder, with a threshold of its own."]),
        color("durability", "lineColor", L["Colour for that"]),
        editbox("durability", "lineText", L["Word to say"]),
        slider("durability", "lineThreshold", L["Say it below"], 5, 95, 5),
        { type = "desc", text = L["|cffaaaaaaThese ride on the client's own combat text feed, which reports what kind of thing happened but never a number. A banish, a dispel or a buff handed to someone else lives only in the combat log, and this client hands out no combat log at all.|r"] },

        { type = "header", text = L["Crosshair"] },
        toggle("crosshair", "enabled", L["Draw a crosshair"]),
        dropdown("crosshair", "visibility", L["Show it"], {
            { value = "always",    text = L["Always"] },
            { value = "combat",    text = L["Only in combat"] },
            { value = "instances", text = L["Only in instances"] },
        }),
        slider("crosshair", "length", L["Arm length"], 6, 200, 2),
        slider("crosshair", "thickness", L["Arm thickness"], 1, 8, 1),
        color("crosshair", "color", L["Crosshair color"]),
        ns.BorderRows(rowsFor("crosshair"), { size = "borderSize", color = "borderColor" }),
        slider("crosshair", "xOffset", L["Sideways"], -400, 400, 1),
        slider("crosshair", "yOffset", L["Up and down"], -400, 400, 1),

        { type = "header", text = L["Map coordinates"] },
        toggle(nil, "mapCoords", L["Show coordinates on the world map"]),
        slider(nil, "mapCoordsSize", L["Text size"], 8, 20, 1),

        { type = "header", text = L["Durability warning"] },
        toggle("durability", "enabled", L["Warn before the gear is gone"]),
        slider("durability", "threshold", L["Warn below"], 5, 95, 5),
        slider("durability", "fontSize", L["Text size"], 10, 48, 1),
        color("durability", "color", L["Text color"]),
        { type = "button", label = L["Show it once"], onClick = function()
            QoL.Vendor.PreviewDurability()
        end },
        { type = "desc", text = L["|cffaaaaaaThe warning stays hidden during a fight: there is nothing you could do about it there.|r"] },
        { type = "desc", text = L["|cffaaaaaaMiddle-click the warning to put it away for five minutes, or until the next reload.|r"] },

        { type = "header", text = L["Shared by all of them"] },
        dropdown(nil, "font", L["Font"], ns.MediaFontValues(), { width = 220 }),
        dropdown(nil, "fontOutline", L["Outline"], ns.OutlineValues()),
    }
end

-- ---------------------------------------------------------------- trinkets --

-- The entry picked in a slot's order list, per slot, for the move buttons.
-- Page state, not a setting: it only lives while the page is open.
local picked = { top = 1, bottom = 1 }

-- On the next frame: a dropdown writes its own label AFTER its setter
-- returns, and a page rebuilt inside the setter has already handed that
-- dropdown to another row -- which then showed the wrong trinket's name.
local function rebuild()
    C_Timer.After(0, function()
        local UI = ns.UI
        if UI.currentModule == "qol" and UI.BuildOptionsPage then
            UI:BuildOptionsPage(UI.currentModule, UI.currentTab)
        end
    end)
end

local function queueRows(key, title)
    local T = QoL.Trinkets
    local q = T.Queue(key)
    local list = q.list
    if picked[key] > #list then picked[key] = #list end

    local order = {}
    for i, id in ipairs(list) do
        order[#order + 1] = { value = i, text = ("%d. %s"):format(i, T.ItemName(id)), draggable = true }
    end

    local adds = {}
    local listed = {}
    for _, id in ipairs(list) do listed[id] = true end
    for _, id in ipairs(T.Owned()) do
        if not listed[id] then adds[#adds + 1] = { value = id, text = T.ItemName(id) } end
    end
    if #adds == 0 then adds[1] = { value = 0, text = L["No trinket left to add."], separator = true } end

    local function move(delta)
        local i = picked[key]
        local j = i + delta
        if j < 1 or j > #list then return end
        list[i], list[j] = list[j], list[i]
        picked[key] = j
        T.QueueChanged()
        rebuild()
    end

    return {
        { type = "header", text = title },
        { type = "toggle", label = L["Auto-queue for this slot"],
          tooltip = L["Puts the next ready trinket of the list on once the one in the slot is spent. Out of combat only."],
          get = function() return T.Queue(key).enabled end,
          set = function(_, v) T.Queue(key).enabled = v and true or false; T.QueueChanged() end },
        { type = "dropdown", label = L["Order"], width = 240, values = order,
          get = function() return picked[key] end,
          set = function(_, v) picked[key] = v end,
          reorder = function(from, to)
              local id = table.remove(list, from)
              table.insert(list, to, id)
              picked[key] = to
              T.QueueChanged()
              rebuild()
          end },
        { type = "dropdown", label = L["Add a trinket"], width = 240, values = adds,
          get = function() return nil end,
          set = function(_, id)
              if not id or id == 0 then return end
              -- above the stop marker, so it takes part at once
              local at = #list
              for i, v in ipairs(list) do if v == 0 then at = i; break end end
              table.insert(list, at, id)
              picked[key] = at
              T.QueueChanged()
              rebuild()
          end },
        { type = "group", layout = "row", gap = 8, items = {
            { type = "button", label = L["Move up"], width = 120, onClick = function() move(-1) end },
            { type = "button", label = L["Move down"], width = 120, onClick = function() move(1) end },
            { type = "button", label = L["Remove"], width = 120, onClick = function()
                local i = picked[key]
                if list[i] == nil or list[i] == 0 then return end   -- the marker stays
                table.remove(list, i)
                T.QueueChanged()
                rebuild()
            end },
        } },
    }
end

local function trinketsPage()
    local items = {
        { type = "header", text = L["Trinkets"] },
        { type = "desc", text = L["|cffaaaaaaTwo trinket slots on screen with their cooldowns. Left click uses the trinket; hovering a slot opens a grid of the trinkets in your bags at that slot (left click: into that slot, right click: into the other one); alt-click on a slot switches its auto-queue. In combat a pick is noted and goes on after the fight.|r"] },
        toggle("trinkets", "enabled", L["Show the trinket window"]),
        { type = "toggle", label = L["Unlock to move"],
          tooltip = L["Drag the window where you want it, then switch this off to lock it again. Not in combat."],
          get = function() return QoL.db().trinkets.freeMove end,
          set = function(_, v) QoL.Trinkets.SetUnlocked(v) end },
        toggle("trinkets", "vertical", L["Stack the slots vertically"]),
        toggle("trinkets", "tooltips", L["Show tooltips"]),
        dropdown("trinkets", "style", L["Style"], {
            { value = "standard", text = L["Standard"] },
            { value = "modern",   text = L["Modern"] },
        }, L["Standard: the game's action button frame, as big as your action buttons. Modern: our own frame with a ring in the item's quality colour."]),
        toggle("trinkets", "round", L["Rounded slots"], { tooltip = L["Modern only: rounded corners instead of square ones."],
            disabled = function() return QoL.db().trinkets.style == "standard" end }),
        toggle("trinkets", "grid", L["Pick grid when hovering a slot"]),
        slider("trinkets", "gridColumns", L["Columns of the pick grid"], 1, 8, 1),
        slider("trinkets", "scale", L["Size"], 0.5, 2, 0.05),
    }
    -- the riding trinket: per character, like the lists
    local T = QoL.Trinkets
    local rides = { { value = 0, text = L["No riding trinket"] } }
    local saved, listed = T.Ride().item, false
    for _, id in ipairs(T.Owned()) do
        rides[#rides + 1] = { value = id, text = T.ItemName(id) }
        if id == saved then listed = true end
    end
    -- one that is in the bank right now stays the choice
    if saved and not listed then rides[#rides + 1] = { value = saved, text = T.ItemName(saved) } end
    items[#items + 1] = { type = "header", text = L["Riding trinket"] }
    items[#items + 1] = { type = "desc", text = L["|cffaaaaaaOne trinket that goes on when you mount; when you dismount, the trinket that was in the slot comes back. In combat the game allows no swap: it then happens after the fight.|r"] }
    items[#items + 1] = { type = "dropdown", label = L["Put on when mounted"], width = 240, values = rides,
        get = function() return T.Ride().item or 0 end,
        set = function(_, v) T.Ride().item = (v and v ~= 0) and v or nil; T.RideChanged() end }
    items[#items + 1] = { type = "dropdown", label = L["Into this slot"], width = 240, values = {
            { value = "top",    text = L["Upper slot"] },
            { value = "bottom", text = L["Lower slot"] },
        },
        get = function() return T.Ride().slot end,
        set = function(_, v) T.Ride().slot = v; T.RideChanged() end }
    items[#items + 1] = { type = "toggle", label = L["Not in dungeons and raids"],
        tooltip = L["In a dungeon or raid the riding trinket stays off: the mount there only lasts until the next pull, and the trinket coming back would start its 30 seconds cooldown every time."],
        get = function() return T.Ride().noInstance ~= false end,
        set = function(_, v) T.Ride().noInstance = v and true or false; T.RideChanged() end }
    -- with dual spec the lists on show are the active talent set's
    if (GetNumSpecGroups() or 1) > 1 then
        items[#items + 1] = { type = "desc", text = L["|cffaaaaaaThese lists belong to talent set %d; the other set keeps its own. Switching talents switches the lists.|r"]:format(QoL.Trinkets.SpecSet()) }
    end
    for _, spec in ipairs({ { "top", L["Auto-queue: upper slot"] }, { "bottom", L["Auto-queue: lower slot"] } }) do
        for _, row in ipairs(queueRows(spec[1], spec[2])) do items[#items + 1] = row end
    end
    return items
end

-- ------------------------------------------------------------------ gold --

local function goldPage()
    return {
        { type = "header", text = L["Today's gold"] },
        toggle("gold", "session", L["Track the gold of the day"],
            L["Earned, spent, what is left and the balance, under the money line of the bags. Survives a reload and a relog and starts over on the first login of a new day."]),
        { type = "button", label = L["Start a new session now"], width = 240,
          onClick = function() QoL.Gold.Reset() end },

        { type = "header", text = L["Gold check"] },
        toggle("gold", "tradeCheck", L["Check a trade partner's gold"],
            L["Beside the trade window: the most gold they ever owned against everything they ever earned themselves. What has no recorded source came by trade or mail."]),
        toggle("gold", "mailCheck", L["Check the sender of a gold mail"],
            L["Beside an open mail with gold: a live check when the sender is your target, focus, mouseover or in your group, otherwise your last scan of them. In the inbox a mark shows the result, or an orange ? when you have never scanned the sender."]),
        toggle("gold", "inspectAuto", L["Check gold whenever you inspect someone"],
            L["Opens the gold check beside the inspect window and scans the player. Without it, the Gold check button under the inspect window does it on demand."]),
        { type = "button", label = L["Open the gold check"], width = 240,
          onClick = function() QoL.TradeCheck.ShowWindow() end },
        { type = "desc", text = L["|cffaaaaaaThe numbers are the character statistics of the achievement window, read the way its compare view reads them. They need the player in reach, and a guild bank or a generous friend look the same as bought gold -- it is a hint, not proof.|r"] },
    }
end

-- ---------------------------------------------------------------- fishing --

local function fishingPage()
    local F = QoL.Fishing
    local key = F and F.KeyText()
    local skill = F and F.SkillText()
    local keyButtons = {
        { type = "button", label = L["Set key"], width = 180, onClick = function() F.CaptureKey() end },
    }
    if key then
        keyButtons[2] = { type = "button", label = L["Remove key"], width = 180, onClick = function() F.ClearKey() end }
    end
    return {
        { type = "header", text = L["Fishing key"] },
        { type = "desc", text = L["|cffaaaaaaOne key, a step per press: equips your pole, applies a lure, casts, and reels in while the bobber is out. Set the key in the game's key bindings under AddOns > VuloForeverUI: Fishing.|r"] },
        { type = "desc", text = key and L["Current key: %s"]:format(key) or L["|cffff6666No key set yet.|r"] },
        { type = "group", layout = "row", items = keyButtons },
        toggle("fishing", "enabled", L["Fishing key"]),
        toggle("fishing", "lure", L["Apply a lure"],
            L["When the pole has no lure, the next press puts the best one on that your fishing skill allows."]),
        toggle("fishing", "doubleClick", L["Cast with a double right-click"],
            L["Out of combat, with the pole in hand: a quick double right-click anywhere in the world casts."]),
        toggle("fishing", "indicator", L["Mark the bobber"],
            L["While the line is out, the game's interact icon sits over the bobber. Your own settings come back afterwards."]),
        toggle("fishing", "quickRecast", L["Quick recast with Ctrl"],
            L["While the line is out, Ctrl + fishing key casts again at once, without touching pole or lure -- to land the bobber in a school of fish."]),
        toggle("fishing", "gear", L["Put on fishing gear"],
            L["Bound items in your bags that add to Fishing (a hat, boots, gloves with the fishing enchant) go on with the fishing key where they beat what you wear. The pole with the most fishing bonus is taken."]),
        { type = "header", text = L["Skilling"] },
        { type = "desc", text = skill or L["|cffff6666This character has not learned Fishing.|r"] },
        toggle("fishing", "autoLoot", L["Loot automatically while fishing"],
            L["Turns the game's auto loot on while the line is out, so the catch goes straight into your bags. Your own setting comes back afterwards."]),
        toggle("fishing", "sound", L["Hear the bobber better"],
            L["While the line is out: effects at full volume, without the muffling over distance; music, ambience, voices and other noises off, also with the game in the background. Your own settings come back afterwards."]),
        toggle("fishing", "swapBack", L["Weapons and gear back when you mount"],
            L["What the fishing key took off -- weapons and gear -- goes back on as soon as you mount. Anything you changed yourself since stays."]),
        toggle("fishing", "capNotice", L["Tell me when a skill rank is full"],
            L["When the skill sits at the top of its rank (75, 150 or 225) it stops rising: one line in chat says the next rank waits at the fishing trainer."]),
        toggle("fishing", "escapeAlert", L["Sound when a fish gets away"],
            L["Plays the alert sound when the fish got away or nothing was on the hook yet."]),
        toggle("fishing", "recastReminder", L["Remind me to cast again"],
            L["When the line is in and you stand still with the pole without casting again, the alert sound plays once."]),
        slider("fishing", "recastDelay", L["Remind after (seconds)"], 5, 60, 1),
        { type = "dropdown", label = L["Alert sound"], width = 220, values = F and F.AlertValues() or {},
          get = function() return tbl("fishing").alertSound end,
          set = function(_, v) tbl("fishing").alertSound = v; if F then F.PlayAlert() end end },
        { type = "header", text = L["Session"] },
        { type = "desc", text = (F and F.SessionText()) or L["|cffaaaaaaNo cast yet this session.|r"] },
        toggle("fishing", "recap", L["Show the catch"],
            L["After reeling in, the catch shows for a few seconds above the middle of the screen, with the session's catches below."]),
        { type = "group", layout = "row", items = {
            { type = "button", label = L["Reset session"], width = 180, onClick = function() if F then F.ResetSession() end end },
        } },
    }
end

local function professionsPage()
    local P = QoL.Professions
    local knows = P and P.KnowsGathering()
    local other = QoL.SoftTarget.OwnerTitle()
    return {
        { type = "header", text = L["Ore and herbs"] },
        { type = "desc", text = L["|cffaaaaaaWith Mining or Herbalism, the game's interact icon stands over the ore or herb in front of you, from further away. The sparkle marks the nearest one only: the game picks just one object at a time. Your own settings come back when you turn it off.|r"] },
        { type = "desc", text = other and L["%s marks objects already: VuloForeverUI stands back and leaves it to that addon."]:format(other)
            or knows and L["Mining or Herbalism known: active."]
            or L["|cffff6666This character knows neither Mining nor Herbalism.|r"] },
        toggle("professions", "gatherIcon", L["Mark ore and herbs"],
            L["Also marks other things you can use, such as mailboxes or chests, when they are the nearest in front of you."]),
        slider("professions", "range", L["Range (yards)"], 10, 45, 1, {
            tooltip = L["How far ahead the game looks for something to mark."],
            disabled = function() return not QoL.db().professions.gatherIcon end,
        }),
        toggle("professions", "sparkle", L["Sparkle on ore and herbs"], {
            tooltip = L["The nearest herb or ore vein in front of you sparkles, for a gathering profession this character has. Off while a controller is connected."],
            disabled = function() return not QoL.db().professions.gatherIcon end,
        }),
        color("professions", "sparkleColor", L["Sparkle color"], {
            disabled = function()
                local d = QoL.db().professions
                return not (d.gatherIcon and d.sparkle)
            end,
        }),
        toggle("professions", "giveWay", L["Leave it to other addons"],
            L["When another addon that marks objects in front of you is on, it does the marking, the fishing bobber included, and VuloForeverUI leaves the game's settings for it alone. Recognised by itself."]),
        { type = "header", text = L["Minimap tracking"] },
        toggle("professions", "gatherTracking", L["Ore and herb tracking always on"], {
            tooltip = L["Find Herbs or Find Minerals is checked at every login and reload, after dying and whenever it goes off, and switched on again by itself, at the latest with your next key press. Out of combat only. With both professions, the one you used last. If you switch it off in the tracking menu, it stays off until the next login or reload."],
            after = function() if QoL.Tracking then QoL.Tracking.Restart() end end,
        }),
        toggle("professions", "keepTracking", L["Keep tracking on"],
            L["Any other tracking spell you switch on, such as Track Beasts or Find Treasure, comes back by itself after dying, after logging in or whenever it went off. Out of combat only. Switching it off in the menu is remembered too."]),
    }
end

-- ---------------------------------------------------------------- macros --

-- One pair per macro this character can use: the switch, and beside it the
-- button that puts the macro on the cursor.
local function macrosPage()
    local M = QoL.Macros
    local page = {
        { type = "header", text = L["Macro factory"] },
        { type = "desc", text = L["|cffaaaaaaMacros this addon writes into your character's macro list and keeps up to date: each one uses the best item of its kind that is in your bags and that your level allows. Tick a macro, take it onto the cursor and drop it on an action bar; from then on the button changes by itself. Macros are rewritten out of combat only. Unticking deletes the macro.|r"] },
    }
    for _, def in ipairs(M.DEFS) do
        if M.Fits(def) then
            page[#page + 1] = { type = "toggle", label = L[def.label],
                tooltip = L[def.tip] .. "\n" .. L["Name in the macro list: %s"]:format(def.name),
                get = function() return QoL.db().macros[def.key] end,
                set = function(_, v) M.Set(def.key, v); apply() end }
            page[#page + 1] = { type = "button", label = L["%s: onto the cursor"]:format(L[def.label]), width = 240,
                tooltip = L["Puts the macro on your cursor: click a slot on an action bar to place it. Out of combat only."],
                onClick = function() M.Pickup(def.key) end }
        end
    end
    return page
end

function mod:GetOptions(tabId)
    if tabId == "macros" then return macrosPage() end
    if tabId == "professions" then return professionsPage() end
    if tabId == "fishing" then return fishingPage() end
    if tabId == "gold"    then return goldPage() end
    if tabId == "vendor"  then return vendorPage() end
    if tabId == "loot"    then return lootPage() end
    if tabId == "display" then return displayPage() end
    if tabId == "trinkets" then return trinketsPage() end
    return generalPage()
end
