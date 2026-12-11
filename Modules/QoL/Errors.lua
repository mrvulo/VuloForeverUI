-- VuloForeverUI / Modules / QoL / Errors
--
-- The red error lines in the middle of the screen ("Ability is not ready
-- yet", "Not enough rage", "Out of range").
--
-- The client already has the switch for it: UIErrorsFrame keeps a list of
-- message types it neither shows nor sounds, and SetMessageTypeEnabled is its
-- own way to change that list. The retail list holds exactly the cooldown and
-- power lines; Forever empties it, which is why they show. "Only cooldown and
-- power" puts those types back on the list -- nothing of the event is read
-- here, the client decides per type itself.
--
-- "All" takes UI_ERROR_MESSAGE away from the frame: no red line, no error
-- voice. Yellow info lines (quest progress) and system messages stay.
-- UnregisterEvent runs no script of the frame, so it spreads no taint.
local _, ns = ...

local QoL = ns.QoL
local Errors = QoL.RegisterPart("errors", {})
QoL.Errors = Errors

-- LE_GAME_ERR_<name>; a name the client does not know is skipped.
local QUIET_TYPES = {
    "ABILITY_COOLDOWN", "SPELL_COOLDOWN", "ITEM_COOLDOWN",
    "OUT_OF_MANA", "OUT_OF_RAGE", "OUT_OF_ENERGY", "OUT_OF_FOCUS",
    "OUT_OF_COMBO_POINTS", "OUT_OF_RUNIC_POWER", "OUT_OF_RUNES",
    "OUT_OF_HEALTH", "OUT_OF_POWER_DISPLAY",
    "OUT_OF_RANGE", "SPELL_OUT_OF_RANGE",
}

local quietSet, allOff = false, false

local function setQuiet(on)
    if on == quietSet then return end
    local frame = _G.UIErrorsFrame
    if not (frame and frame.SetMessageTypeEnabled) then return end
    for _, name in ipairs(QUIET_TYPES) do
        local id = _G["LE_GAME_ERR_" .. name]
        if id then frame:SetMessageTypeEnabled(id, not on) end
    end
    quietSet = on
end

local function setAllOff(on)
    if on == allOff then return end
    local frame = _G.UIErrorsFrame
    if not frame then return end
    if on then
        frame:UnregisterEvent("UI_ERROR_MESSAGE")
    else
        frame:RegisterEvent("UI_ERROR_MESSAGE")
    end
    allOff = on
end

function Errors.Apply()
    local mode = QoL.mod.active and QoL.db().errors.mode or "show"
    setAllOff(mode == "all")
    setQuiet(mode == "cooldown")
end

function Errors.Disable()
    setAllOff(false)
    setQuiet(false)
end
