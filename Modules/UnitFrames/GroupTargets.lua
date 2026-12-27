-- VuloForeverUI / Modules / UnitFrames / GroupTargets
--
-- What the group is targeting: a column of up to four frames, one per group
-- member, each a secure button on party1target .. party4target (F-144).
--
-- The client refuses every way of selecting an enemy through its nameplate,
-- but it hands out units of its own, the way boss frames work: the frame keeps
-- its unit for good, and who stands behind the unit changes. So a row can be
-- clicked in a fight, and nothing protected has to be touched there.
--
-- The column is built, moved and skinned by the engine like the boss frames.
-- This file holds what is special about it:
--   * which targets get a row at all (Watch): enemies only, unless asked
--   * whose target it is, the raid marker, and the edge on your own target
--
-- In a dungeon nearly everything about these units is secret: the name, the
-- marker, and whether two of them are the same enemy. All of it is shown and
-- none of it is asked about, so one enemy with two attackers has two rows.
local _, ns = ...
local UF = ns.UF

local Group = {}
UF.Group = Group

Group.COUNT = 4

-- The settings key, and the group member behind each unit.
Group.OWNER = {}
for i = 1, Group.COUNT do Group.OWNER["party" .. i .. "target"] = "party" .. i end

function Group.Unit(i) return "party" .. i .. "target" end

-- ------------------------------------------------------------ who is shown --

-- "Only enemies" is a macro condition the client evaluates itself, so it works
-- in a fight. The plain unit watch behind it shows every target there is.
local ONLY_ENEMIES = "[@%s,harm,nodead] show; hide"

-- The client may not answer that condition for these units (it does not for
-- nameplates). It is asked the same question from here: an enemy that is there
-- and alive, and still "hide", means no answer. The rows then follow the plain
-- watch, friendly targets included, rather than never showing. Remembered with
-- the client's build, so only the first fight ever can go without rows, and a
-- new build is asked again.
local MISSES = 3                -- looks, 0.2 s apart

local function build() return (select(2, GetBuildInfo())) end
local function refused() return ns.db.global.groupTargetsPlain == build() end

function Group.Unwatch(f)
    UnregisterUnitWatch(f)
    UnregisterStateDriver(f, "visibility")
end

-- Out of combat only, like every caller.
function Group.Watch(f)
    Group.Unwatch(f)
    f.vfMisses = 0
    if f.vfOnlyEnemies and not refused() then
        RegisterStateDriver(f, "visibility", ONLY_ENEMIES:format(f.unit))
    else
        RegisterUnitWatch(f)
    end
end

-- The setting onto the frame, and the frame onto the watch that goes with it.
-- The one place that writes the flag: written without watching again, the
-- switch would show one thing and the rows do another.
function Group.SetFilter(f, cfg)
    if not f.isGroupTarget then return end
    local want = cfg.onlyEnemies ~= false
    if f.vfOnlyEnemies == want then return end
    f.vfOnlyEnemies = want
    if f.vfActive and not f.vfEditing then Group.Watch(f) end
end

local function plain(v, want) return ns.CanRead(v) and v == want end

local function rewatchAll()
    for unit in pairs(Group.OWNER) do
        local f = UF.Frames[unit]
        if f and f.vfActive and not f.vfEditing then Group.Watch(f) end
    end
end

-- Asked on every poll, whether the row is on screen or not.
function Group.Check(f)
    if not f.vfOnlyEnemies or f.vfEditing or not f.vfActive or refused() then return end
    local unit = f.unit
    if f:IsShown() or not UnitExists(unit) or not plain(UnitCanAttack("player", unit), true)
        or not plain(UnitIsDeadOrGhost(unit), false)
        or not plain(SecureCmdOptionParse(ONLY_ENEMIES:format(unit)), "hide") then
        f.vfMisses = 0
        return
    end
    f.vfMisses = (f.vfMisses or 0) + 1
    if f.vfMisses < MISSES then return end
    ns.db.global.groupTargetsPlain = build()
    ns.Diag.Note("grouptargets", "the enemies-only condition is not answered for " .. unit
        .. ", showing every target instead")
    ns:RunOutOfCombatOnce("uf-grouptargets-watch", rewatchAll)
end

-- ----------------------------------------------------------------- regions --

-- The edge that says "this is your target too". A frame, not a texture: its
-- alpha takes the comparison as it comes, secret or not.
function Group.Build(f)
    local mark = CreateFrame("Frame", nil, f)
    mark:SetAllPoints(f)
    mark:SetFrameLevel(f:GetFrameLevel() + 4)
    mark:SetAlpha(0)
    f.TargetMark = mark
    local edges = ns.MakeEdges(mark, "OVERLAY")
    ns.PixelLayout(mark, function(m)
        ns.LayoutEdges(edges, m, 2, 1, 0.82, 0, 1, 0)
    end)
    -- a middle click makes the enemy your focus
    f:SetAttribute("*type3", "focus")
end

-- ---------------------------------------------------------------- painting --

function Group.PaintTargetMark(f)
    local mark = f.TargetMark
    if not (f.skin and f.skin.targetMark) or f.vfEditing then
        mark:SetAlpha(0)
        return
    end
    local same = UnitIsUnit(f.unit, "target")
    -- no answer at all is its own case: the client may refuse the comparison
    if ns.Exists(same) then ns.AlphaFromBool(mark, same) else mark:SetAlpha(0) end
end

local function paintOwner(f)
    if not (f.skin and f.skin.owner) then return end
    local owner = Group.OWNER[f.unit]
    local name = UnitName(owner)
    f.Owner:SetText(name)
    local r, g, b = UF.ClassColor(owner)
    if r then f.Owner:SetTextColor(r, g, b) else f.Owner:SetTextColor(0.8, 0.8, 0.8) end
end

local function paintMarker(f)
    local icon = f.RaidIcon
    local index = f.skin and f.skin.marker and GetRaidTargetIndex(f.unit)
    -- once a marker is set the index is secret: only whether there is one is
    -- asked, and the widget takes the number
    if f.skin and f.skin.marker and ns.Exists(index) then
        SetRaidTargetIconTexture(icon, index)
        icon:Show()
    else
        icon:Hide()
    end
end

function Group.Paint(f)
    paintOwner(f)
    paintMarker(f)
    Group.PaintTargetMark(f)
end

-- Everything a row shows, each part on its own. In PvP the client restricts
-- what an addon may ask about these units, and its documentation does not say
-- how it refuses. One refused part must not take the rest of the row down, nor
-- raise the same error five times a second: it is reported once, and tried
-- again each time, because it may work for the next enemy.
local reported = {}

-- Health that may not be asked for: a full grey bar without a number. Left
-- alone, the bar would go on showing the enemy before this one.
local HEALTH = { curhp = true, perhp = true, hpboth = true }
local function unknownHealth(f)
    f.Health:SetMinMaxValues(0, 1)
    f.Health:SetValue(1)
    f.Health:SetStatusBarColor(0.5, 0.5, 0.5)
    for _, key in ipairs(UF.TEXT_SLOTS) do
        if f.content and HEALTH[f.content[key]] then f[key]:SetText("") end
    end
end

function Group.PaintAll(f, painters)
    for i = 1, #painters do
        local p = painters[i]
        local ok, err = pcall(p[2], f)
        if not ok and p[1] == "health" then unknownHealth(f) end
        if not ok and not reported[p[1]] then
            reported[p[1]] = true
            local _, kind = IsInInstance()
            ns.Diag.Note("grouptargets", ("%s of %s not painted (%s): %s")
                :format(p[1], f.unit, tostring(kind), tostring(err)))
        end
    end
end

-- Edit mode without a target to show.
function Group.StandIn(f)
    f.Owner:SetText(f.skin and f.skin.owner and ns.L["Group member"] or "")
    f.Owner:SetTextColor(0.8, 0.8, 0.8)
    f.RaidIcon:Hide()
    f.TargetMark:SetAlpha(0)
end
