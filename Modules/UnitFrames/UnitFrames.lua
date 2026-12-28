-- VuloForeverUI / Modules / UnitFrames / UnitFrames
--
-- Unit frames in three styles. Standard keeps Blizzard's frames and lays
-- extras on them (UnitFramesExtras). Classic keeps Blizzard's frames too and
-- reskins them -- player, target, focus, target-of-target, the target cast bar
-- and the pet frame -- with overlay bars of our own on the original frame art
-- (UnitFramesClassic*). Only Modern is our own frame (UnitFramesEngine +
-- UnitFramesSkins) and silences Blizzard's player and target frames.
local _, ns = ...
local L = ns.L
local UF = ns.UF

-- Every Modern number, per unit. The values here are the frame as it shipped,
-- so an untouched profile looks exactly as before; Skins.lua reads the same
-- fallbacks, which keeps the two honest against each other.
local function modernDefaults(unit)
    return {
        width            = 220,
        healthHeight     = 30,
        showPower        = true,
        powerHeight      = 12,
        texture          = "",                  -- empty: follow the global texture
        healthClassColor = true,
        healthColor      = { r = 0.15, g = 0.65, b = 0.25 },
        healthBgColor    = { r = 0, g = 0, b = 0 },
        healthBgOpacity  = 60,
        healthOpacity    = 100,
        powerTypeColor   = true,
        powerColor       = { r = 0.20, g = 0.40, b = 0.90 },
        powerBgColor     = { r = 0, g = 0, b = 0 },
        powerBgOpacity   = 60,
        powerOpacity     = 100,
        showPortrait     = true,
        -- The portrait faces outwards, the way the Classic pair does.
        portraitSide     = (unit == "target") and "right" or "left",
        portraitSize     = 0,
        leftText         = "name",  leftSize   = 12, leftX   = 0, leftY   = 0, leftClassColor   = true,
        centerText       = "none",  centerSize = 12, centerX = 0, centerY = 0, centerClassColor = false,
        rightText        = "perhp", rightSize  = 11, rightX  = 0, rightY  = 0, rightClassColor  = false,
        powerText        = "curpp", powerTextSize = 11, powerTextX = 0, powerTextY = 0,
        showLevel        = true,
        levelSize        = 11,
        showTag          = false,
        showClassIcon    = false,
        showThreat       = true,
    }
end

-- The smaller units start from the same table with their own size and less on
-- them: target of target, focus target and pet are a name on a short bar;
-- focus and the boss column are a compact frame with power and percent.
local SMALL = {
    focus        = { width = 160, healthHeight = 26, powerHeight = 6, portraitSide = "right",
                     leftSize = 11, rightSize = 10, levelSize = 10 },
    targettarget = { width = 101, healthHeight = 25, showPower = false, showPortrait = false,
                     rightText = "none", showLevel = false, showThreat = false },
    focustarget  = { width = 101, healthHeight = 25, showPower = false, showPortrait = false,
                     rightText = "none", showLevel = false, showThreat = false },
    pet          = { width = 101, healthHeight = 25, powerHeight = 6, showPortrait = false,
                     rightText = "none", powerText = "none", showLevel = false, showThreat = false,
                     leftClassColor = false },
    boss         = { width = 160, healthHeight = 26, powerHeight = 6, showPortrait = false,
                     leftSize = 11, rightSize = 10, showLevel = false, showTag = false,
                     bossSpacing = 30, bossGrowth = "down" },
    -- the battleground flag carriers (F-104): a name to click, class colour
    arena        = { width = 160, healthHeight = 24, powerHeight = 6, showPortrait = false,
                     leftSize = 11, rightSize = 10, showLevel = false, showTag = false,
                     showThreat = false, showClassIcon = true,
                     arenaSpacing = 10, arenaGrowth = "down",
                     look = "game", carrierPct = false },
    -- what the group is targeting (F-144): the enemy in red with its percent,
    -- under it the group member in class colour
    partytarget  = { width = 150, healthHeight = 22, showPower = false, powerHeight = 6,
                     showPortrait = false, leftSize = 11, rightSize = 10, leftClassColor = false,
                     healthClassColor = false, healthColor = { r = 0.72, g = 0.16, b = 0.14 },
                     showLevel = false, showTag = false, showThreat = false,
                     showOwner = true, ownerSize = 10, showMarker = true, showTargetMark = true,
                     onlyEnemies = true,
                     partytargetSpacing = 6, partytargetGrowth = "down" },
}

local function unitDefaults(unit)
    local d = modernDefaults(unit)
    for k, v in pairs(SMALL[unit] or {}) do d[k] = v end
    return d
end

local mod = ns:RegisterModule("unitframes", {
    name        = "Unit Frames",
    group       = "Unit Frames",
    description = "Player and target frames: Blizzard's own with extras, the Classic look, or a flat Modern look.",
    defaults = {
        enabled     = true,
        style       = "standard",
        classColor  = true,
        -- Both off by default on Blizzard's frames: the retail frame shows
        -- threat itself, and the class icon is a matter of taste.
        threat      = false,
        classIcon   = false,
        playerElite = true,
        classicClassColor = false,     -- Classic: Blizzard's green unless asked
        classicStatusText = true,      -- Classic: Blizzard's bar text, always on, percent + value
        classicClassIcon  = true,      -- Classic: ringed class badge on the target portrait
        dispelGlow        = true,      -- on an enemy target the buffs you can dispel glow (DispelGlow.lua)
        dispelGlowSize    = 20,        -- ... larger than the 17 of the other buffs
        dispelGlowMagic   = { r = 0.20, g = 0.60, b = 1.00 },    -- ... in the colour of their type
        dispelGlowEnrage  = { r = 1.00, g = 0.30, b = 0.10 },
        player       = { enabled = true, x = -260, y = -180, scale = 1, modern = unitDefaults("player") },
        target       = { enabled = true, x =  260, y = -180, scale = 1, modern = unitDefaults("target") },
        focus        = { enabled = false, x = -480, y =  -60, scale = 1, modern = unitDefaults("focus") },
        targettarget = { enabled = false, x =  320, y = -235, scale = 1, modern = unitDefaults("targettarget") },
        focustarget  = { enabled = false, x = -370, y = -60, scale = 1, modern = unitDefaults("focustarget") },
        pet          = { enabled = false, x = -320, y = -235, scale = 1, modern = unitDefaults("pet") },
        boss         = { enabled = false, x =  620, y =  120, scale = 1, modern = unitDefaults("boss") },
        arena        = { enabled = true,  x =  560, y =  160, scale = 1, modern = unitDefaults("arena") },
        partytarget  = { enabled = false, x =  400, y =  160, scale = 1, modern = unitDefaults("partytarget") },
        groupCasts   = UF.GroupCasts.DEFAULTS,      -- cast bars at the party frames (GroupCasts.lua)
        blizzPos    = {},       -- where our edit mode put Blizzard's frames, per frame key
    },
})

-- Which unit the Modern options page is showing. A view state, not a setting:
-- it does not belong in a profile and is not worth saving.
local optUnit = "player"

local function needsReloadFrom(oldStyle)
    return oldStyle == "classic" or oldStyle == "modern"
end

-- Going back to Standard needs a reload: Blizzard's frames were silenced and
-- their events cannot be re-registered from here. Said before the switch,
-- not after it.
ns.OnLocaleReady(function()
StaticPopupDialogs["VFUI_UNITFRAMES_RELOAD"] = {
    text = L["Blizzard's frames come back after a reload. Reload the UI now?"],
    button1 = L["Reload now"],
    button2 = L["Later"],
    OnAccept = function() ReloadUI() end,
    timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
}
end)

local pendingApply = false

local function applyStyle(oldStyle)
    if not mod.active then return end   -- switched off while this waited for the fight to end
    if ns:InCombat() then
        if not pendingApply then
            pendingApply = true
            ns:RegisterEventOnce("PLAYER_REGEN_ENABLED", function()
                pendingApply = false
                applyStyle(oldStyle)
            end)
        end
        return
    end
    local style = mod.db.style
    if style == "modern" then
        if UF.Extras  then UF.Extras.Disable() end
        if UF.Classic then UF.Classic.Disable() end
        UF.ActivateOwnFrames(mod)
    elseif style == "classic" then
        UF.DeactivateOwnFrames()
        if UF.Extras  then UF.Extras.Enable(mod) end
        if UF.Classic then UF.Classic.Enable(mod) end
    else
        UF.DeactivateOwnFrames()
        if UF.Classic then UF.Classic.Disable() end
        if UF.Extras  then UF.Extras.Enable(mod) end
    end
    UF.ActivateAlways(mod)              -- flag carriers and group targets are ours in every style
    if UF.ApplyBlizzMovers then UF.ApplyBlizzMovers(mod) end
    if UF.DispelGlow then UF.DispelGlow.Enable(mod) end
    if oldStyle and oldStyle ~= style and needsReloadFrom(oldStyle) then
        StaticPopup_Show("VFUI_UNITFRAMES_RELOAD")
    end
end

mod.ApplyStyle = applyStyle

function mod:OnEnable()
    -- PLAYER_ENTERING_WORLD: Blizzard's frames exist and have laid out by then,
    -- and it also covers a /reload.
    -- The group's cast bars are not protected and do not wait for a fight to end.
    self:RegisterEvent("PLAYER_ENTERING_WORLD", function()
        applyStyle()
        UF.GroupCasts.Enable(mod)
    end)
    if IsLoggedIn and IsLoggedIn() then
        applyStyle()
        UF.GroupCasts.Enable(mod)
    end
end

function mod:OnDisable()
    local oldStyle = mod.db.style
    if ns:InCombat() then
        -- UnregisterUnitWatch and Hide on a secure button are refused in combat
        ns:RegisterEventOnce("PLAYER_REGEN_ENABLED", function()
            if not mod.active then UF.DeactivateOwnFrames(true) end
        end)
    else
        UF.DeactivateOwnFrames(true)
    end
    if UF.Extras then UF.Extras.Disable() end
    if UF.Classic then UF.Classic.Disable() end
    if UF.ApplyBlizzMovers then UF.ApplyBlizzMovers(mod) end
    if UF.DispelGlow then UF.DispelGlow.Refresh() end
    UF.GroupCasts.Disable()
    if needsReloadFrom(oldStyle) then
        StaticPopup_Show("VFUI_UNITFRAMES_RELOAD")
    end
end

-- ------------------------------------------------------- Modern options --
--
-- Every row below writes one key of mod.db[unit].modern and asks the engine to
-- rebuild that unit's skin. Nothing here knows what a frame looks like.

local function cfgOf(unit) return mod.db[unit].modern end

local function rebuildPage()
    if ns.UI and ns.UI.BuildOptionsPage then ns.UI:BuildOptionsPage("unitframes") end
end

local function numRow(unit, key, label, min, max, step, tooltip)
    return { type = "slider", label = label, tooltip = tooltip,
        min = min, max = max, step = step,
        get = function() return cfgOf(unit)[key] end,
        set = function(_, v) cfgOf(unit)[key] = v; ns.UF.RefreshModern(mod, unit) end }
end

-- `rebuild` is for a switch that other rows depend on: the page has to come
-- back with the rows it now owns.
local function flagRow(unit, key, label, tooltip, rebuild)
    return { type = "toggle", label = label, tooltip = tooltip,
        get = function() return cfgOf(unit)[key] end,
        set = function(_, v)
            cfgOf(unit)[key] = v
            ns.UF.RefreshModern(mod, unit)
            if rebuild then rebuildPage() end
        end }
end

local function colorRow(unit, key, label)
    return { type = "color", label = label,
        get = function() return cfgOf(unit)[key] end,
        set = function(r, g, b)
            local c = cfgOf(unit)[key]
            c.r, c.g, c.b = r, g, b
            ns.UF.RefreshModern(mod, unit)
        end }
end

local function choiceRow(unit, key, label, values, rebuild)
    return { type = "dropdown", label = label, values = values, width = 220,
        get = function() return cfgOf(unit)[key] end,
        set = function(_, v)
            cfgOf(unit)[key] = v
            ns.UF.RefreshModern(mod, unit)
            if rebuild then rebuildPage() end
        end }
end

-- One text slot: what it says, behind the gear how big it is, where it sits
-- and whether it wears the class colour.
local function textSlotRow(unit, label, values, keys)
    local row = choiceRow(unit, keys.content, label, values)
    row.subKey = "uf/" .. keys.content
    row.subOptions = {
        numRow(unit, keys.size, L["Text size"], 6, 24, 1),
        numRow(unit, keys.x, L["Horizontal offset"], -100, 100, 1),
        numRow(unit, keys.y, L["Vertical offset"], -50, 50, 1),
    }
    if keys.classColor then
        row.subOptions[#row.subOptions + 1] =
            flagRow(unit, keys.classColor, L["Class color on this text"])
    end
    return row
end

local function modernOptions(unit)
    local healthTexts = {
        { value = "none",   text = L["Nothing"] },
        { value = "name",   text = L["Name"] },
        { value = "curhp",  text = L["Health value"] },
        { value = "perhp",  text = L["Health percent"] },
        { value = "hpboth", text = L["Health value and percent"] },
    }
    local powerTexts = {
        { value = "none",   text = L["Nothing"] },
        { value = "curpp",  text = L["Power value"] },
        { value = "ppboth", text = L["Power value and maximum"] },
    }
    local sides = {
        { value = "left",  text = L["Left"] },
        { value = "right", text = L["Right"] },
    }
    local textures = { { value = "", text = L["Global texture"] } }
    for _, v in ipairs(ns.MediaStatusbarValues()) do textures[#textures + 1] = v end

    local cfg = cfgOf(unit)

    local frameRows = {
        numRow(unit, "width", L["Frame width"], 120, 400, 1),
        numRow(unit, "healthHeight", L["Health bar height"], 8, 80, 1),
        flagRow(unit, "showPower", L["Show the power bar"], nil, true),
    }
    if cfg.showPower then
        frameRows[#frameRows + 1] = numRow(unit, "powerHeight", L["Power bar height"], 2, 40, 1)
    end
    frameRows[#frameRows + 1] = flagRow(unit, "showPortrait", L["Show portrait"], nil, true)
    if cfg.showPortrait then
        frameRows[#frameRows + 1] = choiceRow(unit, "portraitSide", L["Portrait side"], sides)
        frameRows[#frameRows + 1] = numRow(unit, "portraitSize", L["Portrait size"], -30, 60, 1,
            L["Added to the frame's own height; 0 makes the portrait square with the frame."])
    end

    local colorRows = {
        choiceRow(unit, "texture", L["Bar texture"], textures),
        flagRow(unit, "healthClassColor", L["Class color on the health bar"], nil, true),
    }
    if not cfg.healthClassColor then
        colorRows[#colorRows + 1] = colorRow(unit, "healthColor", L["Health bar color"])
    end
    colorRows[#colorRows + 1] = colorRow(unit, "healthBgColor", L["Health bar background"])
    colorRows[#colorRows + 1] = numRow(unit, "healthBgOpacity", L["Health background opacity"], 0, 100, 1)
    colorRows[#colorRows + 1] = numRow(unit, "healthOpacity", L["Health bar opacity"], 10, 100, 1)
    if cfg.showPower then
        colorRows[#colorRows + 1] = flagRow(unit, "powerTypeColor", L["Color the power bar by power type"], nil, true)
        if not cfg.powerTypeColor then
            colorRows[#colorRows + 1] = colorRow(unit, "powerColor", L["Power bar color"])
        end
        colorRows[#colorRows + 1] = colorRow(unit, "powerBgColor", L["Power bar background"])
        colorRows[#colorRows + 1] = numRow(unit, "powerBgOpacity", L["Power background opacity"], 0, 100, 1)
        colorRows[#colorRows + 1] = numRow(unit, "powerOpacity", L["Power bar opacity"], 10, 100, 1)
    end

    local textRows = {
        textSlotRow(unit, L["Left text"], healthTexts,
            { content = "leftText", size = "leftSize", x = "leftX", y = "leftY", classColor = "leftClassColor" }),
        textSlotRow(unit, L["Center text"], healthTexts,
            { content = "centerText", size = "centerSize", x = "centerX", y = "centerY", classColor = "centerClassColor" }),
        textSlotRow(unit, L["Right text"], healthTexts,
            { content = "rightText", size = "rightSize", x = "rightX", y = "rightY", classColor = "rightClassColor" }),
    }
    if cfg.showPower then
        textRows[#textRows + 1] = textSlotRow(unit, L["Power bar text"], powerTexts,
            { content = "powerText", size = "powerTextSize", x = "powerTextX", y = "powerTextY" })
    end

    local extraRows = {
        flagRow(unit, "showLevel", L["Show level"], nil, true),
    }
    if cfg.showLevel then
        extraRows[#extraRows + 1] = numRow(unit, "levelSize", L["Level text size"], 6, 24, 1)
    end
    extraRows[#extraRows + 1] = flagRow(unit, "showTag", L["Show classification"],
        L["Elite, Rare or Boss, next to the level."])
    extraRows[#extraRows + 1] = flagRow(unit, "showClassIcon", L["Class icon beside the frame"])
    extraRows[#extraRows + 1] = flagRow(unit, "showThreat", L["Threat text above the frame"])
    if unit == "partytarget" then
        local owner = flagRow(unit, "showOwner", L["Show who targets it"],
            L["The name of the group member under the bar, in class color."])
        owner.subKey = "uf/showOwner"
        owner.subOptions = { numRow(unit, "ownerSize", L["Text size"], 6, 24, 1) }
        extraRows[#extraRows + 1] = owner
        extraRows[#extraRows + 1] = flagRow(unit, "showMarker", L["Raid marker beside the frame"])
        extraRows[#extraRows + 1] = flagRow(unit, "showTargetMark", L["Gold edge on your own target"])
    end

    -- Switching a unit off hands its place back to Blizzard's frame, which
    -- only a reload can bring back; switching it on builds ours at once.
    table.insert(frameRows, 1, { type = "toggle", label = L["Enable"],
        get = function() return mod.db[unit].enabled ~= false end,
        set = function(_, v)
            mod.db[unit].enabled = v
            if v then
                ns.UF.RefreshModern(mod, unit)
            elseif ns.UF.IsAlways(unit) then
                -- nothing of Blizzard's was taken apart for these: off at once
                ns:RunOutOfCombatOnce("uf-off-" .. unit, function()
                    if mod.db[unit].enabled == false then ns.UF.DeactivateAlways(unit) end
                end)
                if ns.UF.Preview then ns.UF.Preview.Refresh() end
            else
                if ns.UF.Preview then ns.UF.Preview.Refresh() end
                if ns.UF.Frames[ns.UF.UnitsOf(unit)[1]] then StaticPopup_Show("VFUI_UNITFRAMES_RELOAD") end
            end
        end })

    if unit == "partytarget" then
        table.insert(frameRows, 2, flagRow(unit, "onlyEnemies", L["Only enemies"],
            L["Friendly targets, such as the one a healer is healing, get no row."]))
    end
    if ns.UF.IsColumn(unit) then
        frameRows[#frameRows + 1] = choiceRow(unit, unit .. "Growth", L["Stack direction"], {
            { value = "down", text = L["Down"] },
            { value = "up",   text = L["Up"] },
        })
        frameRows[#frameRows + 1] = numRow(unit, unit .. "Spacing", L["Vertical spacing"], 0, 200, 1)
    end

    -- The flag carriers look like the client's frame unless Modern is picked;
    -- that look has no sizes or colours of its own to set.
    if unit == "arena" then
        local look = choiceRow(unit, "look", L["Look"], {
            { value = "game",   text = L["Like the game"] },
            { value = "modern", text = L["Modern"] },
        }, true)
        if cfg.look ~= "modern" then
            return { { type = "section", title = L["Frame"], items = {
                frameRows[1], look,
                flagRow(unit, "carrierPct", L["Health percent on the bar"]),
                frameRows[#frameRows - 1], frameRows[#frameRows],
            } } }
        end
        table.insert(frameRows, 2, look)
    end

    return {
        { type = "section", title = L["Frame"],  items = frameRows },
        { type = "section", title = L["Colors"], items = colorRows },
        { type = "section", title = L["Text"],   items = textRows },
        { type = "section", title = L["Extras"], items = extraRows },
    }
end

local function positionRows(unit)
    return {
        { type = "slider", label = L["Frame scale"],
            min = 0.5, max = 2, step = 0.05,
            get = function() return mod.db[unit].scale or 1 end,
            -- Through RefreshModern, not MoverSetScale: scaling a secure unit
            -- button is refused in combat, silently, and RefreshModern is the
            -- one place that waits for the fight to end. ApplyMover re-reads
            -- db.scale on the way, so the slider still lands.
            set = function(_, v)
                mod.db[unit].scale = v
                ns.UF.RefreshModern(mod, unit)
            end },
        { type = "button", label = L["Open Edit Mode"],
            onClick = function() ns:SetEditMode(true) end },
    }
end

local function groupTargetsText()
    return L["|cffaaaaaaWhat your group members are targeting, one row each: left-click targets that enemy, middle-click makes it your focus, in combat too. An enemy two of them attack has two rows. Moved with Edit Mode.|r"]
end

-- The columns that are ours in every style, for the pages of the styles that
-- keep Blizzard's frames. Each is a card near the top: its switch in plain
-- sight, its settings folded under it. They used to share one picker at the
-- page's end, and the player did not find the group targets (2026-12-27).
-- Modern has the two columns in its unit picker; the group's cast bars belong
-- to no unit frame and are a card there too (castsOnly).
local function groupCastsCard()
    local items = UF.GroupCasts.Options()
    table.insert(items, 1, { type = "desc",
        text = L["|cffaaaaaaA cast bar beside each party frame of the game, only while that member is casting. In a party only, not in a raid. Members far away may show no casts.|r"] })
    return { type = "card", key = "groupcasts", title = L["Group cast bars"],
        desc = L["What your group members are casting, beside the game's party frames."],
        icon = "Interface\\Icons\\Spell_Frost_IceStorm",
        values = { { value = "on", text = L["On"] }, { value = "off", text = L["Off"] } },
        get = function() return mod.db.groupCasts.enabled and "on" or "off" end,
        set = function(_, v) UF.GroupCasts.SetEnabled(v == "on") end,
        items = items }
end

local function alwaysCards(castsOnly)
    local title = { type = "header", text = L["Own frames in every style"] }
    if castsOnly then return { title, groupCastsCard() } end
    local cards
    local function card(unit, title, desc, icon, text)
        local rows = modernOptions(unit)
        local enable = table.remove(rows[1].items, 1)       -- the card's own switch
        -- both cards have the same rows: their gears must not open together
        for _, section in ipairs(rows) do
            for _, row in ipairs(section.items) do
                if row.subKey then row.subKey = row.subKey .. "/" .. unit end
            end
        end
        table.insert(rows, 1, { type = "desc", text = text })
        rows[#rows + 1] = { type = "section", title = L["Position"], items = positionRows(unit) }
        return { type = "card", key = unit, title = title, desc = desc, icon = icon,
            values = { { value = "on", text = L["On"] }, { value = "off", text = L["Off"] } },
            get = function() return enable.get() and "on" or "off" end,
            set = function(self, v) enable.set(self, v == "on") end,
            siblings = function() return cards end,     -- both heads stay in sight
            items = rows }
    end
    cards = {
        card("partytarget", L["Group targets"],
            L["The enemies your group members are targeting; a click targets them."],
            "Interface\\Icons\\Ability_Hunter_SniperShot", groupTargetsText()),
        card("arena", L["Flag carriers (battlegrounds)"],
            L["Who carries the flag; a click targets the carrier."],
            "Interface\\Icons\\INV_BannerPVP_02",
            L["|cffaaaaaaThe game's frames for the flag carriers in a battleground, replaced by our own: click one to target the carrier. Moved with Edit Mode.|r"]),
        groupCastsCard(),
    }
    cards[3].siblings = cards[1].siblings
    return { title, cards[1], cards[2], cards[3] }
end

-- The unit the page shows; the pinned header's dropdown switches it.
function mod.GetOptUnit() return optUnit end
function mod.SetOptUnit(v)
    optUnit = v
    rebuildPage()
end

function mod:GetOptions()
    local items = {
        { type = "header", text = L["Style"] },
        { type = "dropdown", label = L["Frame style"], width = 240,
          values = {
              { value = "standard", text = L["Standard (Blizzard's frames plus extras)"] },
              { value = "classic",  text = L["Classic (original frame art)"] },
              { value = "modern",   text = L["Modern (flat house style)"] },
          },
          get = function() return mod.db.style end,
          set = function(_, v)
              if v == mod.db.style then return end
              local old = mod.db.style
              mod.db.style = v
              applyStyle(old)
              if ns.UI and ns.UI.BuildOptionsPage then ns.UI:BuildOptionsPage("unitframes") end
          end },
        { type = "desc", text = L["|cffaaaaaaClassic reskins Blizzard's frames; Modern is our own frame, moved with /vedit. Leaving Classic or Modern asks for a reload.|r"] },
        { type = "spacer", height = 8 },
    }
    for _, row in ipairs(alwaysCards(mod.db.style == "modern")) do items[#items + 1] = row end
    items[#items + 1] = { type = "spacer", height = 8 }

    -- Blizzard's own percent box on target and focus. A game setting, not
    -- ours: both styles that keep Blizzard's frames show it (Classic moves it
    -- above the art), and the client draws it only while you have threat.
    local numericThreat = { type = "toggle", label = L["Threat in percent"],
        tooltip = L["The game's own percent box above the target and focus frames, coloured by threat. A game setting."],
        get = function() return C_CVar.GetCVar("threatShowNumeric") == "1" end,
        set = function(_, v) C_CVar.SetCVar("threatShowNumeric", v and "1" or "0") end }

    if mod.db.style == "standard" then
        items[#items + 1] = { type = "header", text = L["Extras on Blizzard's frames"] }
        items[#items + 1] = { type = "toggle", label = L["Class color on the health bar"],
            get = function() return mod.db.classColor end,
            set = function(_, v) mod.db.classColor = v; applyStyle() end }
        items[#items + 1] = { type = "toggle", label = L["Threat display on the target frame"],
            get = function() return mod.db.threat end,
            set = function(_, v) mod.db.threat = v; applyStyle() end }
        items[#items + 1] = numericThreat
        items[#items + 1] = { type = "toggle", label = L["Class icon on the portrait"],
            get = function() return mod.db.classIcon end,
            set = function(_, v) mod.db.classIcon = v; applyStyle() end }
    elseif mod.db.style == "classic" then
        items[#items + 1] = { type = "header", text = L["Classic"] }
        items[#items + 1] = { type = "toggle", label = L["Elite dragon on the player frame"],
            get = function() return mod.db.playerElite end,
            set = function(_, v) mod.db.playerElite = v; applyStyle() end }
        items[#items + 1] = { type = "toggle", label = L["Class color on the health bar"],
            get = function() return mod.db.classicClassColor end,
            set = function(_, v) mod.db.classicClassColor = v; applyStyle() end }
        items[#items + 1] = { type = "toggle", label = L["Class icon on the target portrait"],
            get = function() return mod.db.classicClassIcon end,
            set = function(_, v) mod.db.classicClassIcon = v; applyStyle() end }
        items[#items + 1] = numericThreat
        items[#items + 1] = { type = "toggle", label = L["Status text on the bars"],
            tooltip = L["Sets Blizzard's status text to percent and value, always shown. Change it back under Blizzard's options."],
            get = function() return mod.db.classicStatusText end,
            set = function(_, v) mod.db.classicStatusText = v; applyStyle() end }
        items[#items + 1] = { type = "desc", text = L["|cffaaaaaaClassic keeps Blizzard's frames underneath: target auras, the target cast bar and the pet frame stay, and Edit Mode moves them.|r"] }
    end

    items[#items + 1] = { type = "header", text = L["Target buffs"] }
    items[#items + 1] = { type = "toggle", label = L["Buffs you can dispel glow"],
        tooltip = L["On an enemy target, the buffs you can take off (Purge, Dispel Magic, Devour Magic, Tranquilizing Shot, Shield Slam) glow in the color of their type. All other buffs stay as they are, and friendly targets are not changed. Only for characters who know one of these spells, not in the Modern style."],
        get = function() return mod.db.dispelGlow ~= false end,
        set = function(_, v)
            mod.db.dispelGlow = v
            if UF.DispelGlow then UF.DispelGlow.Refresh() end
            if ns.UI.RefreshDisabledRows then ns.UI.RefreshDisabledRows() end
        end }
    local glowRows = ns.OptionRows(function() return mod.db end,
        function() if UF.DispelGlow then UF.DispelGlow.Recolor() end end)
    local glowOff = { disabled = function() return mod.db.dispelGlow == false end }
    items[#items + 1] = glowRows.slider("dispelGlowSize", L["Size"], 17, 40, 1, {
        disabled = glowOff.disabled,
        after = function() if UF.DispelGlow then UF.DispelGlow.Resize() end end })
    items[#items + 1] = glowRows.color("dispelGlowMagic", L["Magic"], glowOff)
    items[#items + 1] = glowRows.color("dispelGlowEnrage", L["Enrage"], glowOff)

    -- Modern has every unit in the picker of its preview header; the other
    -- styles have the two columns as cards at the top (alwaysCards).
    if mod.db.style == "modern" then
        items[#items + 1] = { type = "header", text = L["Modern"] }
        if optUnit == "partytarget" then
            items[#items + 1] = { type = "desc", text = groupTargetsText() }
        end
        for _, row in ipairs(modernOptions(optUnit)) do items[#items + 1] = row end
        items[#items + 1] = { type = "spacer", height = 8 }
        items[#items + 1] = { type = "header", text = L["Position"] }
        for _, row in ipairs(positionRows(optUnit)) do items[#items + 1] = row end
    end

    return items
end

-- The unit picker and the live preview, pinned above the page (Preview.lua).
function mod.BuildPageHeader(host)
    if mod.db.style ~= "modern" or not UF.Preview then return 0 end
    return UF.Preview.BuildHeader(host, mod)
end
