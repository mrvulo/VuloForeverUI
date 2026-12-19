-- VuloForeverUI / Modules / CooldownManager / Container
--
-- The client's aura containers, as every part of this module uses them: the
-- dot's time on the target (AntiClip), the buff phase (BuffPhase), the bar
-- glows (BuffGlow) and the bar that closes up (BuffFlow).
--
-- Which aura is up is secret in a fight and auras throw at addon code, so none
-- of them asks. A container finds the auras itself and makes a button for each;
-- we only say what the button looks like. A container is a frame for good and
-- fixes that look when it is made: a change means a fresh one, and the old one
-- is let go.
local _, ns = ...
local CM = ns.CM

local Container = {}
CM.Container = Container

function Container.New(parent)
    local ok, c = pcall(CreateFrame, "AuraContainer", nil, parent, "CustomAuraContainerTemplate")
    if not ok or not c then return nil end
    -- whatever lies underneath keeps its tooltip
    pcall(c.EnableMouse, c, false)
    return c
end

function Container.Release(c)
    if not c then return end
    pcall(c.SetUnit, c, "none")
    c:Hide()
end

-- One button over the whole of `host` while one of the buffs in `set` is on
-- `unit`. nil when the client makes none.
function Container.Cover(host, size, level, unit, filter, set, initialize)
    local c = Container.New(host)
    if not c then return nil end
    c:SetAllPoints(host)
    c:SetFrameLevel(level)
    -- The group goes in BEFORE the unit: a group added after the first parse
    -- renders nothing (Auras/Bars.lua).
    local grouped = pcall(c.AddAuraGroup, c, "cover", filter, {
        maxFrameCount = 1,
        candidateFilters = { includeSpellIDs = set },
        initializeFrame = initialize,
        layout = { elementWidth = size, elementHeight = size, elementSpacing = 0, lineSpacing = 0 },
    })
    if not grouped then c:Hide(); return nil end
    if c.SetFlowLayoutAnchorPoint then pcall(c.SetFlowLayoutAnchorPoint, c, "TOPLEFT") end
    pcall(c.SetUnit, c, unit)
    return c
end
