-- VuloForeverUI / Modules / QoL / Screenshots
--
-- The game's own screenshot (Screenshot(), the same as the Print key, into
-- the client's Screenshots folder) at the moments worth keeping: a level-up
-- on every n-th level, a boss killed, an achievement earned, a battleground
-- won with the game's score list on screen.
--
-- A moment later, not at once: the level-up glow, the falling boss and the
-- achievement toast are what the picture is for. Two triggers close together
-- (reaching level 10 is a level-up AND an achievement) give one picture.
--
-- Nothing is decided on a secret: BOSS_KILL is the kill itself, its payload
-- is not read; the level is only used when it is a readable number, the
-- winner of a match only when both team indexes are readable numbers.
local _, ns = ...

local QoL = ns.QoL
local Shots = QoL.RegisterPart("screenshots", {})
QoL.Screenshots = Shots

local GAP = 3           -- seconds in which a second trigger adds no picture
local SCORE_WAIT = 2    -- seconds for the game's score list to open and fill
local SCORE_TRIES = 4   -- further one-second looks before shooting without it

local isSecret = ns.IsSecret

local function db() return QoL.db().screenshots end

local lastShot = 0

local function shoot(delay)
    local now = GetTime()
    if now - lastShot < GAP then return end
    lastShot = now
    C_Timer.After(delay, function()
        if QoL.mod.active then Screenshot() end
    end)
end

local function onLevelUp(_, level)
    if type(level) ~= "number" or isSecret(level) then return end
    local step = tonumber(db().levelStep) or 10
    if step < 1 then step = 1 end
    if level % step == 0 then shoot(1) end
end

local function onBossKill()
    shoot(1.5)
end

local function onAchievement(_, _, alreadyEarned)
    -- an account achievement this character only catches up on is no moment
    if not isSecret(alreadyEarned) and alreadyEarned == true then return end
    shoot(1)
end

-- The game opens its score list (PVPMatchResults) on the same event and
-- fills its rows on the next frames; the picture waits until the list is
-- up, and after a few more seconds without it is taken anyway.
local function shootScoreboard(tries)
    if not QoL.mod.active then return end
    local board = _G.PVPMatchResults
    if (board and board:IsShown()) or tries <= 0 then
        Screenshot()
        return
    end
    C_Timer.After(1, function() shootScoreboard(tries - 1) end)
end

local function onMatchComplete()
    local _, instanceType = IsInInstance()
    if instanceType ~= "pvp" then return end
    local winner, mine = C_PvP.GetActiveMatchWinner(), GetBattlefieldArenaFaction()
    if type(winner) ~= "number" or type(mine) ~= "number"
        or isSecret(winner) or isSecret(mine) or winner ~= mine then return end
    -- the win picture outranks an achievement toast in the next seconds
    lastShot = GetTime() + SCORE_WAIT
    C_Timer.After(SCORE_WAIT, function() shootScoreboard(SCORE_TRIES) end)
end

function Shots.Apply()
    local d, on = db(), QoL.mod.active
    QoL.SyncEvent(on and d.level, "PLAYER_LEVEL_UP", onLevelUp)
    QoL.SyncEvent(on and d.boss, "BOSS_KILL", onBossKill)
    QoL.SyncEvent(on and d.achievement, "ACHIEVEMENT_EARNED", onAchievement)
    QoL.SyncEvent(on and d.bgWin, "PVP_MATCH_COMPLETE", onMatchComplete)
end

function Shots.Disable()
    QoL.SyncEvent(false, "PLAYER_LEVEL_UP", onLevelUp)
    QoL.SyncEvent(false, "BOSS_KILL", onBossKill)
    QoL.SyncEvent(false, "ACHIEVEMENT_EARNED", onAchievement)
    QoL.SyncEvent(false, "PVP_MATCH_COMPLETE", onMatchComplete)
end
