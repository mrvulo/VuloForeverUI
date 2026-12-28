-- VuloForeverUI / Modules / Reminder / Options
local _, ns = ...
local L = ns.L
local R = ns.Reminder
local mod = R.mod

local function choices(list)
    local v = {}
    for _, id in ipairs(R.KnownList(list)) do
        v[#v + 1] = { value = id, text = R.SpellName(id) }
    end
    return v
end

-- Deferred: rebuilding inside a setter hands the widget's own write-back to
-- whatever pooled widget the rebuild gave out.
local function rebuild()
    ns.NextFrame(function() ns.UI:BuildOptionsPage("reminders") end)
end

local function toggle(label, get, set, tooltip)
    return { type = "toggle", label = label, tooltip = tooltip,
        get = get, set = function(_, v) set(v); R.Queue() end }
end

local function flag(key, label, tooltip)
    return toggle(label, function() return mod.db[key] end, function(v) mod.db[key] = v end, tooltip)
end

local rows = ns.OptionRows(function() return mod.db end, function() R.Relayout(); R.Queue() end)

local function slider(key, label, min, max, tooltip)
    return rows.slider(key, label, min, max, 1, tooltip)
end

local function castPicker(cfg, list)
    return { type = "dropdown", label = L["Spell to cast"], width = 220,
        values = choices(list),
        get = function() return R.CastFor(cfg, list) end,
        set = function(_, v) cfg.pick = v; R.Queue() end }
end

-- A spell ID the client knows: a whole positive number in range.
local function validID(v)
    local id = tonumber(v)
    if not id or id ~= math.floor(id) or id <= 0 or id >= 2147483647 then return nil end
    return R.SpellName(id) and id
end

function mod:GetOptions()
    local db = mod.db
    local o = {
        { type = "desc", text = L["|cffaaaaaaFor buffs and consumables outside of combat: what is missing or about to run out before the next pull. Buffs and procs during a fight belong on the Cooldown Manager's Buffs bar.|r"] },
        { type = "group", layout = "row", gap = 10, align = "center", items = {
            { type = "button", label = L["Open the Buffs bar"], width = 200,
              tooltip = L["Opens the Cooldown Manager on its Buffs bar: auras that matter in combat and in your rotation."],
              onClick = function() if ns.CM and ns.CM.ShowBuffsBar then ns.CM.ShowBuffsBar() end end },
        } },
        { type = "group", layout = "row", gap = 10, align = "center", items = {
            { type = "button", label = L["Open Edit Mode"], width = 200, primary = true,
              onClick = function() ns:SetEditMode(true) end },
            { type = "button", label = L["Show possible buffs"], width = 200,
              tooltip = L["Shows every buff you could have: your spells, buffs from other classes, and the best flask, elixir, food, scroll, potion and weapon item for your role and level."],
              onClick = function() R.ToggleCatalog() end },
        } },
        slider("size", L["Icon size"], 24, 64),
        slider("spacing", L["Spacing"], 0, 20),
        flag("showLabels", L["Show names under the icons"]),
        { type = "dropdown", label = L["Style"], values = {
            { value = "standard", text = L["Standard"] },
            { value = "modern",   text = L["Modern"] },
          }, tooltip = L["Standard: the game's action button frame. Modern: our own edge in the state's colour (red missing, gold running out)."],
          get = function() return db.style or "modern" end,
          set = function(_, v) db.style = v; R.Relayout(); R.Queue() end },
        flag("round", L["Rounded icons"], L["Modern only: rounded corners instead of square ones."]),
        slider("warnMinutes", L["Warn before it runs out (minutes)"], 0, 10, L["0 = only when it is missing."]),
        flag("showActive", L["Show active ones with a check"],
            L["What is on you stays in the row, grey with a green check, and takes no click until it runs out soon."]),
        slider("lowStock", L["Low stock from"], 0, 10,
            L["The count on an item turns red at or below this. 0 = never."]),

        { type = "header", text = L["Show in"] },
        toggle(L["Open world"], function() return db.where.world end, function(v) db.where.world = v end),
        toggle(L["Dungeons"],   function() return db.where.party end, function(v) db.where.party = v end),
        toggle(L["Raids"],      function() return db.where.raid end,  function(v) db.where.raid = v end),
        toggle(L["Battlegrounds"], function() return db.where.pvp end, function(v) db.where.pvp = v end),
        flag("hideResting", L["Hide in rest areas"]),

        { type = "header", text = L["Buffs"] },
        flag("buffs", L["Remind about missing buffs"]),
    }

    for _, e in ipairs(R.classBuffs) do
        local cfg = R.EntryCfg(e)
        local label = e.label and L[e.label] or R.SpellName(e.cast[1])
        if label and #R.KnownList(e.cast) > 0 then
            o[#o + 1] = toggle(label, function() return cfg.on end, function(v) cfg.on = v end,
                e.tip and L[e.tip] or nil)
            if #e.cast > 1 then o[#o + 1] = castPicker(cfg, e.cast) end
        end
    end

    o[#o + 1] = { type = "header", text = L["Weapon enchants"] }
    o[#o + 1] = flag("weapons", L["Remind about missing weapon enchants"],
        L["A click puts the poison, oil or stone you used last on that weapon again."])
    for _, s in ipairs(R.SLOTS) do
        local cfg = R.SlotCfg(s)
        o[#o + 1] = toggle(L[s.label], function() return cfg.on end, function(v) cfg.on = v end)
        if R.class == "SHAMAN" and #R.KnownList(R.IMBUES) > 0 then
            o[#o + 1] = castPicker(cfg, R.IMBUES)
        end
    end

    o[#o + 1] = { type = "header", text = L["Consumables"] }
    local roles = {}
    for _, r in ipairs(R.ROLES) do roles[#roles + 1] = { value = r.value, text = L[r.text] } end
    o[#o + 1] = { type = "dropdown", label = L["Role"], width = 220, values = roles,
        tooltip = L["Decides which flasks, elixirs, food and potions count for you. Until you pick one it follows your talents, Shadowform for example means spell damage. The same choice is in Possible buffs."],
        get = function() return R.Role() end,
        set = function(_, v) R.SetRole(v) end }
    o[#o + 1] = flag("consumables", L["Remind about flasks, elixirs and food"],
        L["Shows an icon when a flask, elixir or Well Fed food that suits your role is in your bags but not on you. A click uses it. The role is the one picked in Possible buffs."])
    o[#o + 1] = flag("consumablesInstances", L["Only in dungeons and raids"])
    o[#o + 1] = slider("foodMinutes",
        L["%s: show below (minutes)"]:format(R.SpellName(R.FOOD_BUFFS[1]) or L["Food"]), 0, 30,
        L["The food reminder also comes up once the food buff has less than this many minutes left, with a countdown on the icon. 0 = the general warning time above."])

    -- one toggle per elixir kind (F-102); nil = on
    o[#o + 1] = { type = "header", text = L["Elixirs"] }
    o[#o + 1] = { type = "desc", text = L["|cffaaaaaaYour role decides which of these apply. Switch off a kind you do not want to be reminded of.|r"] }
    o[#o + 1] = flag("elixirsAbsent", L["Also show elixirs that are not in your bags"],
        L["Every elixir for your role that is not on you shows, even when you carry none: grey, at the end of the row, with nothing to click."])
    db.elixirKinds = db.elixirKinds or {}
    for _, k in ipairs(R.ELIXIR_KINDS) do
        local names = {}
        for _, r in ipairs(R.ROLES) do
            for _, c in ipairs(R.SUPPLIES) do
                if c.elixir == k.value and c.roles and c.roles[r.value] then
                    names[#names + 1] = L[r.text]
                    break
                end
            end
        end
        o[#o + 1] = toggle(L[k.text],
            function() return R.KindOn(k.value) end,
            function(v) db.elixirKinds[k.value] = v end,
            L["For: %s"]:format(table.concat(names, ", ")))
    end

    o[#o + 1] = { type = "header", text = L["More consumables"] }
    for _, k in ipairs(R.MORE_KINDS) do
        o[#o + 1] = toggle(L[k.text],
            function() return R.KindOn(k.value) end,
            function(v) db.elixirKinds[k.value] = v end,
            k.tip and L[k.tip] or nil)
    end

    o[#o + 1] = { type = "header", text = L["Tracked spells"] }
    o[#o + 1] = flag("camp", R.SpellName(R.CAMP) or L["Campfire buff"],
        L["Shows whenever the campfire buff is missing."])
    o[#o + 1] = slider("campMinutes",
        L["%s: show below (minutes)"]:format(R.SpellName(R.CAMP) or L["Campfire buff"]), 0, 30,
        L["The reminder also comes up once the buff has less than this many minutes left, with a countdown on the icon. 0 = only when it is missing."])
    for i, id in ipairs(db.customIDs) do
        o[#o + 1] = { type = "button", label = L["Remove %s"]:format(R.SpellName(id) or tostring(id)), width = 240,
            onClick = function() table.remove(db.customIDs, i); R.Queue(); rebuild() end }
    end
    o[#o + 1] = { type = "editbox", label = L["Add a spell by its id"], width = 240,
        tooltip = L["Reminds you whenever this buff is not on you."],
        get = function() return "" end,
        set = function(_, v)
            local id = validID(v)
            if not id then return end
            for _, have in ipairs(db.customIDs) do if have == id then return end end
            db.customIDs[#db.customIDs + 1] = id
            R.Queue()
            rebuild()
        end }
    return o
end

-- The reminder row, pinned above the page (Preview.lua).
function mod.BuildPageHeader(host)
    return R.BuildPreviewHeader(host)
end
