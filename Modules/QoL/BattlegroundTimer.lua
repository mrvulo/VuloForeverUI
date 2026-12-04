-- VuloForeverUI / Modules / QoL / BattlegroundTimer
--
-- F-105: on the game's "Your battleground is ready" window, how long is
-- left to enter, counting down under its two buttons.
--
-- Nothing of the client's window is changed. The text sits on a frame of
-- our own, parented to UIParent and anchored to the window, and follows it
-- through HookScript on its OnShow / OnHide. Which queue the window shows
-- is its `activeIndex` (PVPHelper.lua PVPReadyDialog_Display), read only.
-- GetBattlefieldPortExpiration answers in seconds on this client (Cata
-- PVPFrame.lua shows it as is); a value above 1000 is taken as milliseconds,
-- the unit older clients used.
local _, ns = ...
local L = ns.L

local QoL = ns.QoL
local Timer = QoL.RegisterPart("bgTimer", {})
QoL.BattlegroundTimer = Timer

local TICK = 0.2

local ABOVE = {
    BACKGROUND = "LOW", LOW = "MEDIUM", MEDIUM = "HIGH", HIGH = "DIALOG",
    DIALOG = "FULLSCREEN", FULLSCREEN = "FULLSCREEN_DIALOG",
    FULLSCREEN_DIALOG = "TOOLTIP",
}

local holder, text, hooked
local wait = 0

local function db() return QoL.db().pvp end

local function on()
    return QoL.mod.active and db().readyTimer ~= false
end

-- Seconds left to enter, nil when there is nothing to count.
local function secondsLeft()
    local dialog = _G.PVPReadyDialog
    local index = dialog and dialog.activeIndex
    if type(index) ~= "number" then return nil end
    local left = ns.Num(GetBattlefieldPortExpiration(index))
    if not left or left <= 0 then return nil end
    if left > 1000 then left = left / 1000 end
    return left
end

local function paint()
    local left = secondsLeft()
    if not left then
        text:SetText("")
        return
    end
    local s = math.ceil(left)
    text:SetFormattedText(L["Time left to enter: %s"], ("%d:%02d"):format(math.floor(s / 60), s % 60))
    if s <= 10 then
        text:SetTextColor(1, 0.25, 0.2)
    elseif s <= 30 then
        text:SetTextColor(1, 0.6, 0.1)
    else
        text:SetTextColor(1, 0.82, 0)
    end
end

local function onUpdate(_, elapsed)
    wait = wait + elapsed
    if wait < TICK then return end
    wait = 0
    paint()
end

local function build(dialog)
    holder = CreateFrame("Frame", nil, UIParent)
    holder:SetFrameStrata("DIALOG")
    holder:SetSize(240, 16)
    holder:Hide()
    text = holder:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    text:SetAllPoints(holder)
    text:SetJustifyH("CENTER")
    holder:SetScript("OnUpdate", onUpdate)
end

local function showOn(dialog)
    if not on() then return end
    holder:ClearAllPoints()
    -- between the buttons (bottom edge 25 up) and the window's lower border
    holder:SetPoint("BOTTOM", dialog, "BOTTOM", 0, 11)
    -- one strata above the window: it is toplevel, so the client raises it
    -- (and its translucent border) over any level we set in its own strata
    holder:SetFrameStrata(ABOVE[dialog:GetFrameStrata()] or "FULLSCREEN_DIALOG")
    wait = 0
    paint()
    holder:Show()
end

local function hook()
    local dialog = _G.PVPReadyDialog
    if hooked or not dialog then return end
    hooked = true
    build(dialog)
    dialog:HookScript("OnShow", function(self) showOn(self) end)
    dialog:HookScript("OnHide", function() holder:Hide() end)
end

function Timer.Apply()
    if on() then hook() end
    if not holder then return end
    local dialog = _G.PVPReadyDialog
    if on() and dialog and dialog:IsShown() then
        showOn(dialog)
    else
        holder:Hide()
    end
end

function Timer.Disable()
    if holder then holder:Hide() end
end
