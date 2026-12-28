-- VuloForeverUI / Modules / UnitFrames / GroupCasts
--
-- Cast bars beside the game's party frames (F-152): what each group member is
-- casting, next to that member's frame. Party only, never in a raid.
--
-- One bar per unit (player, party1..party4), all of them our own unprotected
-- frames under UIParent. The game's party frames are only looked at -- which
-- member stands where -- and anchored to. Nothing is written on them, nothing
-- is parented to them (their container lays out its children), so this works
-- in a fight and leaves their secure code alone.
--
-- In the raid-style look the game sorts the members, so frame 2 is not party2.
-- The frame is therefore looked up by its unit when a cast starts and again
-- while it runs.
--
-- Name, icon and times of a member's cast are secret in combat: they go
-- straight into the widgets, and the client runs the fill and the time text.
-- The one field that is never secret is castBarID; it tells whether the bar on
-- screen still belongs to a running cast.
local _, ns = ...
local L = ns.L
local UF = ns.UF

local Casts = {}
UF.GroupCasts = Casts

local WHITE = "Interface\\Buttons\\WHITE8X8"
local DEFAULT_BAR = "Interface\\TargetingFrame\\UI-StatusBar"
local QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"
local ELAPSED   = Enum.StatusBarTimerDirection and Enum.StatusBarTimerDirection.ElapsedTime or 0
local REMAINING = Enum.StatusBarTimerDirection and Enum.StatusBarTimerDirection.RemainingTime or 1
local IMMEDIATE = Enum.StatusBarInterpolation and Enum.StatusBarInterpolation.Immediate or 0

local UNITS = { "player", "party1", "party2", "party3", "party4" }
local ICON_GAP = 3
local EXAMPLE_TIME = 15         -- seconds the example bars stay

local EVENTS = {
    "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED",
    "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_CHANNEL_STOP",
}

Casts.DEFAULTS = {
    enabled = false,
    showSelf = false,
    side = "right", x = 6, y = 0,
    width = 120, height = 16,
    texture = "",
    castColor = { r = 1.00, g = 0.70, b = 0.00 },
    channelColor = { r = 0.25, g = 0.75, b = 0.25 },
    classColor = false,
    bgColor = { r = 0.05, g = 0.05, b = 0.05, a = 0.75 },
    borderSize = 1, borderColor = { r = 0, g = 0, b = 0, a = 1 },
    showIcon = true, showName = true, showTime = true,
    textSize = 10,
}

local owner             -- the module, from the first Refresh on
local bars = {}
local armed = false     -- events registered: switched on and in a party
local watcher           -- ticker while a cast is on screen
local example           -- token of the running example, nil without one

-- Not through `owner`: the options page is there while the module is off.
local function db() return ns.modules.unitframes.db.groupCasts end

local noted = {}
local function note(text)
    if noted[text] then return end
    noted[text] = true
    ns.Diag.Note("groupcasts", text)
end

-- ------------------------------------------------------------ the host --

local function shows(frame, field, unit)
    if not frame then return false end
    local mine, visible = frame[field], frame:IsVisible()
    return ns.CanRead(mine) and mine == unit and ns.CanRead(visible) and visible
end

-- The game's frame that shows this unit right now, in either party look.
local function hostOf(unit)
    local compact = _G.CompactPartyFrame
    for _, frame in ipairs(compact and compact.memberUnitFrames or {}) do
        if shows(frame, "unit", unit) then return frame end
    end
    local party = _G.PartyFrame
    for i = 1, party and 4 or 0 do
        local frame = party["MemberFrame" .. i]
        if shows(frame, "unitToken", unit) then return frame end
    end
end

local ANCHOR = {
    right = { "LEFT",       "RIGHT",       1,  0 },
    left  = { "RIGHT",      "LEFT",       -1,  0 },
    below = { "TOPLEFT",    "BOTTOMLEFT",  0, -1 },
    above = { "BOTTOMLEFT", "TOPLEFT",     0,  1 },
}

-- `x` is the distance to the frame on every side, `y` shifts along it. The
-- border is drawn outward, so it is added to the distance.
local function anchor(bar, host)
    local cfg = db()
    local a = ANCHOR[cfg.side] or ANCHOR.right
    local away = cfg.x + ns:Pixel(bar, cfg.borderSize)
    local x = a[3] ~= 0 and a[3] * away or cfg.y
    local y = a[4] ~= 0 and a[4] * away or cfg.y
    bar:ClearAllPoints()
    -- a frame may refuse to be an anchor, with or without an error
    local ok = pcall(bar.SetPoint, bar, a[1], host, a[2], x, y)
    if not ok or bar:GetNumPoints() == 0 then
        bar.host = nil
        note("the party frame refused to be an anchor")
        return false
    end
    bar.host = host
    return true
end

-- ------------------------------------------------------------ the bar --

local function build(unit)
    local bar = CreateFrame("Frame", nil, UIParent)
    bar:SetFrameStrata("LOW")
    bar:Hide()
    bar.unit = unit

    bar.iconFrame = CreateFrame("Frame", nil, bar)
    bar.icon = bar.iconFrame:CreateTexture(nil, "ARTWORK")
    bar.icon:SetAllPoints(bar.iconFrame)
    bar.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    bar.iconEdges = ns.MakeEdges(bar.iconFrame, "OVERLAY")

    local fill = CreateFrame("StatusBar", nil, bar)
    fill:SetStatusBarTexture(WHITE)
    bar.fill = fill
    bar.bg = fill:CreateTexture(nil, "BACKGROUND")
    bar.bg:SetAllPoints(fill)
    bar.edges = ns.MakeEdges(fill, "OVERLAY")
    bar.name = fill:CreateFontString(nil, "OVERLAY")
    bar.time = fill:CreateFontString(nil, "OVERLAY")
    bar.name:SetJustifyH("LEFT")
    bar.time:SetJustifyH("RIGHT")
    -- a text without a font throws on its first SetText, and a bar can be
    -- stopped before it was ever styled
    for _, fs in ipairs({ bar.name, bar.time }) do
        fs:SetFont(ns.ModuleFontPath("unitframes"), 10, "OUTLINE")
    end

    bar:SetScript("OnEvent", Casts.OnEvent)
    bars[unit] = bar
    return bar
end

local function style(bar)
    local cfg = db()
    local size, icon, fill = cfg.height, bar.iconFrame, bar.fill
    -- both borders are drawn outward, into the gap
    local iconSpace = cfg.showIcon and (size + ICON_GAP + 2 * ns:Pixel(bar, cfg.borderSize)) or 0
    bar:SetSize(cfg.width + iconSpace, size)

    -- the icon stands next to the party frame, so on the left it is on the right
    local iconRight = cfg.side == "left"
    icon:SetShown(cfg.showIcon)
    icon:SetSize(size, size)
    icon:ClearAllPoints()
    icon:SetPoint(iconRight and "RIGHT" or "LEFT")
    fill:ClearAllPoints()
    fill:SetPoint("TOPLEFT", iconRight and 0 or iconSpace, 0)
    fill:SetPoint("BOTTOMRIGHT", iconRight and -iconSpace or 0, 0)

    local texture = cfg.texture
    if texture == "" then texture = ns.db.global.statusbar end
    fill:SetStatusBarTexture(ns.MediaStatusbar(texture, DEFAULT_BAR))
    local bg = cfg.bgColor
    bar.bg:SetColorTexture(bg.r, bg.g, bg.b, bg.a or 1)

    ns.PixelLayout(bar, function()
        local c = db()
        local b = c.borderColor
        ns.LayoutEdges(bar.edges, fill, c.borderSize, b.r, b.g, b.b, b.a or 1)
        ns.LayoutEdges(bar.iconEdges, icon, c.borderSize, b.r, b.g, b.b, b.a or 1)
    end, "groupcast")

    local font = ns.ModuleFontPath("unitframes")
    for _, fs in ipairs({ bar.name, bar.time }) do
        fs:SetFont(font, cfg.textSize, "OUTLINE")
        fs:SetWordWrap(false)
        fs:ClearAllPoints()
    end
    -- the time is secret, so its width is: a fixed column is kept for it
    local timeSpace = cfg.showTime and (cfg.textSize * 2.6 + 4) or 4
    bar.name:SetShown(cfg.showName and cfg.width - timeSpace >= 2 * cfg.textSize)
    bar.time:SetShown(cfg.showTime)
    bar.time:SetPoint("RIGHT", fill, "RIGHT", -3, 0)
    bar.name:SetPoint("LEFT", fill, "LEFT", 4, 0)
    bar.name:SetPoint("RIGHT", fill, "RIGHT", -timeSpace, 0)
end

-- exampleClass: for a stand-in, whose unit is nobody.
local function color(bar, exampleClass)
    local cfg = db()
    local c = bar.isChannel and cfg.channelColor or cfg.castColor
    local r, g, b = c.r, c.g, c.b
    if cfg.classColor and C_ClassColor then
        local _, class = UnitClass(bar.unit)
        if not ns.Exists(class) then class = exampleClass end
        if ns.Exists(class) then
            local ok, cc = pcall(C_ClassColor.GetClassColor, class)
            if ok and ns.Exists(cc) then r, g, b = cc:GetRGB() end
        end
    end
    bar.fill:SetStatusBarColor(r, g, b)
end

-- ------------------------------------------------------- start and stop --

local start

local function stop(bar)
    bar.casting, bar.example, bar.castBarID = nil, nil, nil
    ns:DurationText(bar, bar.time, nil)
    bar:Hide()
end

-- Whether the cast on this bar is still running, and whether anything is. A
-- cast that has just ended can still be answered next to the channel after it,
-- so both are asked.
local function running(bar)
    local cast = select(10, UnitCastingInfo(bar.unit))
    local channel = select(11, UnitChannelInfo(bar.unit))
    cast, channel = ns.Num(cast, nil), ns.Num(channel, nil)
    local mine = bar.castBarID
    return cast == mine or channel == mine, (cast or channel) ~= nil
end

-- A member who walks out of sight takes the stop event with them, and the game
-- may sort its frames in the middle of a cast. Both are looked after here.
local function watch()
    local any = false
    for _, bar in pairs(bars) do
        if bar.casting then
            local host = hostOf(bar.unit)
            local mine, busy = true, true
            if bar.castBarID then mine, busy = running(bar) end
            if not host or not busy then
                stop(bar)
            elseif not mine then
                start(bar)
            elseif host ~= bar.host and not anchor(bar, host) then
                stop(bar)
            end
            any = any or bar.casting
        end
    end
    if not any and watcher then
        ns:CancelTicker(watcher)
        watcher = nil
    end
end

-- isChannel: true/false from the event, nil to find out. Found out, a cast
-- counts only with its id: in a fight one that has just ended can still be
-- answered, and without an id nothing would ever take its bar down.
function start(bar, isChannel)
    local unit = bar.unit
    local asked = isChannel == nil
    local name, _, texture, barID
    if isChannel ~= true then
        name, _, texture, _, _, _, _, _, _, barID = UnitCastingInfo(unit)
        if ns.Exists(name) then isChannel = false end
    end
    if not ns.Exists(name) and isChannel ~= false then
        name, _, texture, _, _, _, _, _, _, _, barID = UnitChannelInfo(unit)
        if ns.Exists(name) then isChannel = true end
    end
    local live = ns.Exists(name) and (not asked or ns.Num(barID, nil) ~= nil)
    local host = live and hostOf(unit)
    if not host or not anchor(bar, host) then
        if not bar.example then stop(bar) end
        return
    end

    bar.example = nil
    bar.casting, bar.isChannel = true, isChannel
    bar.castBarID = ns.Num(barID, nil)
    local dur
    if isChannel then dur = UnitChannelDuration(unit) else dur = UnitCastingDuration(unit) end
    if ns.Exists(dur) then
        bar.fill:SetTimerDuration(dur, IMMEDIATE, isChannel and REMAINING or ELAPSED)
    else
        note("no duration for a member's cast")
        bar.fill:SetMinMaxValues(0, 1)
        bar.fill:SetValue(1)
    end
    if db().showTime then ns:DurationText(bar, bar.time, dur) end
    bar.name:SetText(name)
    bar.icon:SetTexture(texture)
    color(bar)
    bar:Show()
    if not watcher then watcher = ns:AddTicker(0.5, watch, nil, "unitframes") end
end

-- A key pressed during a cast is refused with a FAILED of its own, with another
-- id or with none: `sure` asks for the same id. A cast that really ends also
-- sends STOP or INTERRUPTED, where a missing id does no harm.
local paintExample

local function ends(bar, barID, sure)
    if not bar.casting then return end
    barID = ns.Num(barID, nil)
    local known = bar.castBarID and barID
    if (known and bar.castBarID ~= barID) or (sure and not known) then return end
    stop(bar)
    if example then paintExample() end
end

-- The payload is not read beyond castBarID: the unit is the bar's own.
function Casts.OnEvent(bar, event, _, _, _, p4, p5)
    if event == "UNIT_SPELLCAST_START" then
        start(bar, false)
    elseif event == "UNIT_SPELLCAST_CHANNEL_START" then
        start(bar, true)
    elseif event == "UNIT_SPELLCAST_DELAYED" or event == "UNIT_SPELLCAST_CHANNEL_UPDATE" then
        if bar.casting then start(bar, bar.isChannel) end
    elseif event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
        ends(bar, p5)           -- p4 is who interrupted it
    else
        ends(bar, p4, event == "UNIT_SPELLCAST_FAILED")
    end
end

-- ---------------------------------------------------------- the example --
--
-- Bars to look at while setting them up: at the party frames when there are
-- any, else at stand-ins on the left of the screen.

local standIns = {}
local EXAMPLE_SPELLS = { 116, 331, 2061, 686, 10 }
local EXAMPLE_CLASSES = { "MAGE", "SHAMAN", "PRIEST", "WARLOCK", "MAGE" }

local function standIn(i)
    local f = standIns[i]
    if not f then
        f = CreateFrame("Frame", nil, UIParent)
        f:SetFrameStrata("LOW")
        f:SetSize(100, 40)
        f:SetPoint("LEFT", UIParent, "LEFT", 220, 130 - i * 44)
        local bg = f:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(f)
        bg:SetColorTexture(0.12, 0.12, 0.12, 0.85)
        f.text = f:CreateFontString(nil, "OVERLAY")
        f.text:SetPoint("CENTER")
        standIns[i] = f
    end
    f.text:SetFont(ns.ModuleFontPath("unitframes"), 10, "OUTLINE")
    f.text:SetText(L["Group member"])
    f:Show()
    return f
end

function paintExample()
    local hosts, any = {}, false
    for i, unit in ipairs(UNITS) do
        if unit ~= "player" or db().showSelf then
            hosts[i] = hostOf(unit)
            any = any or hosts[i] ~= nil
        end
    end
    for _, f in pairs(standIns) do f:Hide() end
    for i, unit in ipairs(UNITS) do
        local bar = bars[unit] or build(unit)
        local wanted = unit ~= "player" or db().showSelf
        local host = hosts[i] or (wanted and not any and standIn(i)) or nil
        if not bar.casting then
            style(bar)
            if host and anchor(bar, host) then
                local spell = EXAMPLE_SPELLS[i]
                bar.example, bar.isChannel = true, i == 5
                bar.fill:SetMinMaxValues(0, 1)
                bar.fill:SetValue(0.25 + i * 0.12)
                bar.name:SetText(C_Spell.GetSpellName(spell) or L["Spell"])
                bar.icon:SetTexture(C_Spell.GetSpellTexture(spell) or QUESTION)
                ns:DurationText(bar, bar.time, nil)
                bar.time:SetText("1.5")
                color(bar, EXAMPLE_CLASSES[i])
                bar:Show()
            else
                stop(bar)
            end
        end
    end
end

local function endExample()
    example = nil
    for _, f in pairs(standIns) do f:Hide() end
    for _, bar in pairs(bars) do
        if bar.example then stop(bar) end
    end
end

function Casts.ToggleExample()
    if example then endExample(); return end
    if not (owner and owner.active) then return end
    local token = {}
    example = token
    paintExample()
    C_Timer.After(EXAMPLE_TIME, function()
        if example == token then endExample() end
    end)
end

-- ------------------------------------------------------------ on and off --

local function disarm()
    armed = false
    for _, bar in pairs(bars) do
        bar:UnregisterAllEvents()
        if bar.casting then stop(bar) end
    end
end

-- Everything that decides whether there are bars: the switch, the group, the
-- module. Nothing here is protected, so a fight does not matter.
function Casts.Refresh()
    if not owner then return end
    local cfg = db()
    if not owner.active then
        disarm()
        endExample()
        return
    end
    if cfg.enabled and IsInGroup() and not IsInRaid() then
        armed = true
        for _, unit in ipairs(UNITS) do
            local bar = bars[unit] or build(unit)
            bar:UnregisterAllEvents()
            if unit ~= "player" or cfg.showSelf then
                for _, event in ipairs(EVENTS) do bar:RegisterUnitEvent(event, unit) end
                style(bar)
                -- party2 may be somebody else now, or in the middle of a cast
                start(bar)
            else
                stop(bar)
            end
        end
    elseif armed then
        disarm()
    end
    -- also while switched off: the example is there to try the settings
    if example then paintExample() end
end

function Casts.SetEnabled(on)
    db().enabled = on
    if not on then endExample() end
    Casts.Refresh()
end

-- The game fills its own frames on the same event, before or after us.
local queued = false
local function later()
    if queued then return end
    queued = true
    C_Timer.After(0, function()
        queued = false
        Casts.Refresh()
    end)
end

-- The settings lose their defaults at logout, and events still come after it.
local logoutHeld = false

function Casts.Enable(mod)
    owner = mod
    if not logoutHeld then
        logoutHeld = true
        ns.OnLogout(disarm)
    end
    mod:RegisterEvent("GROUP_ROSTER_UPDATE", later)
    Casts.Refresh()
end

function Casts.Disable()
    if not owner then return end
    disarm()
    endExample()
end

-- ------------------------------------------------------------ settings --

function Casts.Options()
    local rows = ns.OptionRows(db, Casts.Refresh)
    local textures = { { value = "", text = L["Global texture"] } }
    for _, v in ipairs(ns.MediaStatusbarValues()) do textures[#textures + 1] = v end
    local function classColored() return db().classColor end

    -- the other cards on the page have rows of the same name
    local function own(key, extra)
        extra = extra or {}
        extra.subKey = "groupcasts/" .. key
        return extra
    end

    return {
        ns.OptionSection(L["Position"], {
            rows.dropdown("side", L["Side"], {
                { value = "right", text = L["Right"] },
                { value = "left",  text = L["Left"] },
                { value = "below", text = L["Below"] },
                { value = "above", text = L["Above"] },
            }, own("side", { tooltip = L["Above and below are meant for party frames that stand side by side."] })),
            rows.slider("x", L["Distance to the frame"], 0, 100, 1, own("x")),
            rows.slider("y", L["Shift along the frame"], -60, 60, 1, own("y")),
            rows.toggle("showSelf", L["Show your own casts too"], own("showSelf",
                { tooltip = L["Only in the raid-style party frames, where you have a frame yourself."] })),
        }),
        ns.OptionSection(L["Bar"], {
            rows.slider("width", L["Width"], 40, 300, 1, own("width")),
            rows.slider("height", L["Height"], 8, 40, 1, own("height")),
            rows.dropdown("texture", L["Bar texture"], textures, own("texture", { width = 220 })),
            rows.toggle("showIcon", L["Show the spell icon"], own("showIcon")),
            rows.toggle("showName", L["Show the spell name"], own("showName")),
            rows.toggle("showTime", L["Show the remaining time"], own("showTime")),
            rows.slider("textSize", L["Text size"], 6, 24, 1, own("textSize")),
        }),
        ns.OptionSection(L["Colors"], {
            rows.toggle("classColor", L["Class color of the caster"], own("classColor")),
            rows.color("castColor", L["Cast color"], own("castColor", { disabled = classColored })),
            rows.color("channelColor", L["Channel color"], own("channelColor", { disabled = classColored })),
            rows.color("bgColor", L["Background color"], own("bgColor", { hasAlpha = true })),
            ns.BorderRows(rows, { size = "borderSize", color = "borderColor" }, { subKeyPrefix = "groupcasts/" }),
        }),
        { type = "button", label = L["Show or hide example bars"], onClick = Casts.ToggleExample },
    }
end
