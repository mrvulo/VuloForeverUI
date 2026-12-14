-- VuloForeverUI / Modules / UnitFrames / DispelGlow
--
-- On an enemy target the buff row stays what it is -- every buff, where the
-- client draws them, under the debuffs -- and the buffs THIS character can
-- take off glow. Friendly targets and everything else are left alone.
--
-- Blizzard's buff icons cannot be lit from here: they live in the client's
-- locked aura container, and whether a buff is dispellable is secret in
-- combat. So on an enemy target the buff ROW is replaced, in place:
--   * Blizzard's container keeps its debuffs; its buff group is capped at
--     0 (SetMaxBuffs, the container's public setter). Its filter string is no
--     help: the target container's ShouldIncludeAuraInGroup ignores the
--     filter match and takes every helpful aura (TargetFrameAuraContainer.lua
--     :257 / :358). TargetFrame:ConfigureAuraContainer puts the cap back on
--     every target, faction and target-of-target change (TargetFrame.lua
--     :511), so a post-hook lowers it again. On a friendly target the cap is
--     handed back and Blizzard draws its own row.
--   * Our engine container, pinned under Blizzard's (where the client puts an
--     enemy's buffs: after the debuffs), shows the same buffs in three groups
--     that flow as one row: those THIS character can take off, lit, then the
--     two halves of everything else, plain. NP.AuraStyle.DispelFilter says
--     how the engine tells them apart; we never look at an aura.
--   * The pinning needs a holder born with DisableUntrustedLayoutScripts-
--     Template. Blizzard's container is sized by secrets and refuses to be
--     the anchor of any frame without that opt-in (ForbiddenAspectTemplates
--     .xml); a plain holder fell back to a fixed spot, across the debuffs.
--   * A character takes off one kind only, magic or enrage, so the light's
--     colour is a property of the group and nothing has to be read for it.
--
-- Only for a character who can take a buff off an enemy right now: the spell
-- is known and what it needs is there -- a living pet, a shield, a ranged
-- weapon (NP.AuraStyle.DispelReady). Everyone else keeps Blizzard's row.
-- Not in the Modern style: its own target frame shows no auras at all.
local _, ns = ...
ns.UF = ns.UF or {}
local UF = ns.UF

local DG = {}
UF.DispelGlow = DG

local D = _G.TargetFrameAuraContainerDefaults or {}
local SIZE    = D.SmallAuraSize or 17
local GAP     = D.FlowLayoutElementSpacing or 3
local LINE    = D.FlowLayoutLineSize or 122
local MAX_GLOW = 16
local MAX_REST = 32
-- The light is the client's own "this spell just lit up" art from the action
-- bar: a frame with a halo that runs around the icon. The numbers are the
-- client's (ActionButtonSpellAlerts.xml / .lua): thirty frames in six rows of
-- five, one second a lap, 1.4 times the button. Its gold is taken out and the
-- colour of the dispel type put in; that alone comes out dull, so the same
-- art lies on top a second time, added.
local GLOW_ATLAS = "UI-HUD-ActionBar-Proc-Loop-Flipbook"
local GLOW_SCALE = 1.4
-- Should a build not carry the atlas: the older ring of the same art.
local GLOW_FILE  = "Interface\\SpellActivationOverlay\\IconAlert"
local GLOW_LAYERS = { { blend = "BLEND", alpha = 1 }, { blend = "ADD", alpha = 0.8 } }
local COLOR_KEY = { magic = "dispelGlowMagic", enrage = "dispelGlowEnrage" }

local holder
local glowC               -- our engine container
local glowKind            -- the dispel kind its groups were made for
local lights = {}         -- every light texture -> its strength, for a colour change
local litButtons = {}     -- the engine's lit buttons, for a size change
local refused              -- the client refused our container
local blizzOff             -- Blizzard's buff group is capped at 0
local mod
local unitOf = {}          -- container -> token it was last given
local cornerOf             -- the corner our container hangs on

local function F(key, fallback)
    local t = AuraUtil and AuraUtil.AuraFilters
    return t and t[key] or fallback
end

local function filter(...)
    if AuraUtil and AuraUtil.CreateFilterString then return AuraUtil.CreateFilterString(...) end
    return table.concat({ ... }, "|")
end

local function blizzContainer()
    local tf = _G.TargetFrame
    local c = tf and tf.TargetFrameContent and tf.TargetFrameContent.TargetFrameContentContextual
    return c and c.Auras
end

local function styleNP() return ns.NP and ns.NP.AuraStyle end

local function canDispel()
    local S = styleNP()
    if not S then return false end
    S.RefreshDispel()
    return S.DispelReady()
end

-- The strength goes in with the colour: a colour without it would set it to 1.
local function tint(tex, alpha)
    local c = mod.db[COLOR_KEY[glowKind]]
    tex:SetVertexColor(c.r, c.g, c.b, alpha)
end

-- The lit buffs are larger than the rest of the row (the player's slider).
local function litSize() return mod.db.dispelGlowSize or 24 end

-- One group's place in the row. The light reaches a fifth of the icon past
-- every edge, so lit icons stand further apart than plain ones.
local function layoutFor(index, lit)
    local size = lit and litSize() or SIZE
    local gap = lit and math.max(GAP, math.ceil(size * 0.25)) or GAP
    return { layoutIndex = index, elementWidth = size, elementHeight = size,
             elementSpacing = gap, lineSpacing = gap,
             groupSpacing = GAP, groupLineSpacing = gap }
end

-- One texture of the light with its own animation.
local function newLight(layer, button, look)
    local glow = layer:CreateTexture(nil, "OVERLAY")
    glow:SetPoint("CENTER", button, "CENTER", 0, 0)
    glow:SetSize(litSize() * GLOW_SCALE, litSize() * GLOW_SCALE)
    local ag = glow:CreateAnimationGroup()
    if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(GLOW_ATLAS) then
        glow:SetAtlas(GLOW_ATLAS)
        ag:SetLooping("REPEAT")
        local flip = ag:CreateAnimation("FlipBook")
        flip:SetFlipBookRows(6)
        flip:SetFlipBookColumns(5)
        flip:SetFlipBookFrames(30)
        flip:SetFlipBookFrameWidth(0)
        flip:SetFlipBookFrameHeight(0)
        flip:SetDuration(1)
    else
        glow:SetTexture(GLOW_FILE)
        glow:SetTexCoord(0.00781250, 0.50781250, 0.27734375, 0.52734375)
        ag:SetLooping("BOUNCE")
        local a = ag:CreateAnimation("Alpha")
        a:SetFromAlpha(1)
        a:SetToAlpha(0.45)
        a:SetDuration(0.6)
        a:SetSmoothing("IN_OUT")
    end
    glow:SetBlendMode(look.blend)
    glow:SetDesaturated(true)
    tint(glow, look.alpha)
    lights[glow] = look.alpha
    ag:Play()
end

-- The engine hands each button over once, here; afterwards it is theirs.
-- `lit`: the button belongs to the group of buffs the player can take off.
local function initButton(button, lit)
    local size = lit and litSize() or SIZE
    button:SetSize(size, size)

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints(button)

    local cd = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
    cd:SetAllPoints(button)
    cd:SetReverse(true)
    cd:SetHideCountdownNumbers(true)

    local top = CreateFrame("Frame", nil, button)
    top:SetAllPoints(button)
    top:SetFrameLevel(cd:GetFrameLevel() + 1)

    local stacks = top:CreateFontString(nil, "OVERLAY")
    stacks:SetFont(ns.ModuleFontPath and ns.ModuleFontPath("unitframes") or STANDARD_TEXT_FONT, 10, "OUTLINE")
    stacks:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 2, -1)

    pcall(button.SetIcon, button, icon)
    pcall(button.SetDurationCooldown, button, cd)
    pcall(button.SetApplicationCount, button, stacks, {})

    -- Mouse motion stays for the client's own aura tooltip; a click would
    -- only swallow the one meant for the frame.
    pcall(button.SetMouseClickEnabled, button, false)
    if not lit then return end
    litButtons[#litButtons + 1] = button

    -- The light. Every aura in the lit group is one to take off, so these are
    -- plain textures of ours, animated on a frame of ours; nothing is asked.
    local layer = CreateFrame("Frame", nil, button)
    layer:SetAllPoints(button)
    layer:SetFrameLevel(top:GetFrameLevel() + 1)
    for _, look in ipairs(GLOW_LAYERS) do newLight(layer, button, look) end
end

local function newContainer()
    local ok, c = pcall(CreateFrame, "AuraContainer", nil, holder, "CustomAuraContainerTemplate")
    if not (ok and c) then return nil end
    -- Three groups, one row: the buffs to take off first, lit, then the rest --
    -- what is dispellable but not by this character, and what is not at all.
    local function group(key, index, max, lit, token, candidates)
        return pcall(c.AddAuraGroup, c, key, filter(F("Helpful", "HELPFUL"), token), {
            maxFrameCount   = max,
            candidateFilters = candidates,
            initializeFrame = function(button) initButton(button, lit) end,
            layout = layoutFor(index, lit),
        })
    end
    local S = styleNP()
    local token, mine = S.DispelFilter(glowKind)
    local _, others = S.DispelFilter(glowKind, true)
    local neg = (AuraUtil and AuraUtil.AuraFilterNegationPrefix) or "!"
    if not group("purge", 1, MAX_GLOW, true, token, mine) then return nil end
    if not group("others", 2, MAX_REST, false, token, others) then return nil end
    if not group("rest", 3, MAX_REST, false, neg .. token) then return nil end
    if c.SetFlowLayoutPadding then pcall(c.SetFlowLayoutPadding, c, 0, 0, 0, 0) end
    unitOf[c] = "none"
    return c
end

local function build()
    if glowC or refused then return glowC end
    -- A fight is no time to build engine buttons, and a refusal there would
    -- count for the whole session: Blizzard's row stays until it is over.
    if InCombatLockdown() then
        ns:RunOutOfCombatOnce("uf_dispelglow", function() if mod then DG.Refresh() end end)
        return nil
    end
    glowKind = styleNP().DispelKind()
    holder = CreateFrame("Frame", nil, UIParent, "DisableUntrustedLayoutScriptsTemplate")
    holder:SetSize(1, 1)
    glowC = newContainer()
    if not glowC then refused = true end
    return glowC
end

-- Which way the row grows, and how wide it may get. Edit Mode's "buffs on top"
-- turns Blizzard's container round, so ours turns with it. Beside a shown
-- target of target Blizzard narrows its first two lines; how many of those the
-- debuffs use up is secret, so ours is narrow on every line then.
local function arrange(tf, up)
    local c, corner = glowC, up and "BOTTOMLEFT" or "TOPLEFT"
    local dir = AnchorUtil and AnchorUtil.FlowDirection
    if dir and c.SetFlowLayoutGrowthDirection then
        pcall(c.SetFlowLayoutGrowthDirection, c, dir.Right, up and dir.Up or dir.Down)
    end
    if c.SetFlowLayoutAnchorPoint then pcall(c.SetFlowLayoutAnchorPoint, c, corner) end
    local tot = not up and tf.IsTargetOfTargetShown and tf:IsTargetOfTargetShown()
    if c.SetFlowLayoutMaximumLineSize then
        pcall(c.SetFlowLayoutMaximumLineSize, c, tot and tf.TOT_AURA_ROW_WIDTH or LINE)
    end
    if cornerOf ~= corner then
        cornerOf = corner
        c:ClearAllPoints()
        c:SetPoint(corner, holder, corner, 0, 0)
    end
end

-- Against the far edge of Blizzard's container: it holds the debuffs and
-- grows away from the frame line by line, so our row moves with it as
-- Blizzard's own buff row did. Our holder sits under UIParent and copies the
-- frame's scale by hand. The distance leaves room for the light, which
-- reaches a fifth of a lit icon past its edge.
local function place()
    local bc, tf = blizzContainer(), _G.TargetFrame
    if not (holder and glowC and bc and tf) then return end
    local up = tf.buffsOnTop == true
    arrange(tf, up)
    holder:SetScale(tf:GetEffectiveScale() / UIParent:GetEffectiveScale())
    holder:ClearAllPoints()
    local gap = math.max(GAP, math.ceil(litSize() * 0.2))
    local from, to = "TOPLEFT", "BOTTOMLEFT"
    if up then from, to = to, from else gap = -gap end
    if not pcall(holder.SetPoint, holder, from, bc, to, 0, gap) then
        holder:SetPoint(from, tf, to, 25, 0)
    end
    holder:Show()
end

local function setUnit(c, token)
    if not c then return end
    if unitOf[c] ~= token then
        if pcall(c.SetUnit, c, token) then unitOf[c] = token end
    elseif token ~= "none" then
        -- same token, new unit behind it: SetUnit would be a no-op
        pcall(c.UpdateAllAuras, c)
    end
end

local function hostileTarget()
    if not UnitExists("target") then return false end
    local ok, v = pcall(UnitCanAttack, "player", "target")
    return ok and ns.CanRead(v) and v == true
end

-- Blizzard's buff group off (cap 0) or back to what the frame asks for.
local function blizzCap()
    local tf = _G.TargetFrame
    local n = tf and tf.maxBuffs or D.MaxBuffs
    return type(n) == "number" and n or 32
end

local function setBlizzard(off)
    local bc = blizzContainer()
    if not (bc and bc.SetMaxBuffs) then return false end
    if pcall(bc.SetMaxBuffs, bc, off and 0 or blizzCap()) then
        blizzOff = off
        return true
    end
    return false
end

local function wanted()
    return mod and mod.active and mod.db.dispelGlow ~= false
        and mod.db.style ~= "modern" and canDispel()
end

function DG.Refresh()
    if refused or not wanted() then
        setUnit(glowC, "none")
        if holder then holder:Hide() end
        if blizzOff then setBlizzard(false) end
        return
    end
    if not build() then return end
    -- Ours only on an enemy, and only once Blizzard's buffs are gone there:
    -- never two rows. Everything else is Blizzard's row, untouched.
    if not (hostileTarget() and setBlizzard(true)) then
        setUnit(glowC, "none")
        holder:Hide()
        if blizzOff then setBlizzard(false) end
        return
    end
    place()
    setUnit(glowC, "target")
end

-- A colour picked in the options. The buttons are the engine's and may refuse
-- us while auras are secret, so a fight is waited out.
function DG.Recolor()
    ns:RunOutOfCombatOnce("uf_dispelglow_color", function()
        for tex, alpha in pairs(lights) do pcall(tint, tex, alpha) end
    end)
end

-- A size picked in the options; same rule.
function DG.Resize()
    ns:RunOutOfCombatOnce("uf_dispelglow_size", function()
        if not glowC then return end
        local size = litSize()
        for _, button in ipairs(litButtons) do pcall(button.SetSize, button, size, size) end
        for tex in pairs(lights) do pcall(tex.SetSize, tex, size * GLOW_SCALE, size * GLOW_SCALE) end
        pcall(glowC.SetAuraGroupLayout, glowC, "purge", layoutFor(1, true))
        if blizzOff then place() end
    end)
end

local hooked
function DG.Enable(m)
    mod = m
    if not hooked then
        hooked = true
        for _, ev in ipairs({ "PLAYER_TARGET_CHANGED", "SPELLS_CHANGED",
                              "PLAYER_ENTERING_WORLD", "UNIT_FACTION", "UNIT_FLAGS",
                              "UNIT_PET", "PLAYER_EQUIPMENT_CHANGED" }) do
            ns:RegisterEvent(ev, function(_, unit)
                -- faction and flags: a duel or PvP flag can turn the same
                -- target hostile without a target change; a pet's flags change
                -- when it dies
                if ev == "UNIT_FACTION" and unit ~= "target" then return end
                if ev == "UNIT_FLAGS" and unit ~= "target" and unit ~= "pet" then return end
                if ev == "UNIT_PET" and unit ~= "player" then return end
                if mod then DG.Refresh() end
            end)
        end
        -- Blizzard puts its buff cap back on every reconfigure; the target of
        -- target coming or going and "buffs on top" arrive here too.
        local tf = _G.TargetFrame
        if tf and tf.ConfigureAuraContainer then
            hooksecurefunc(tf, "ConfigureAuraContainer", function()
                if blizzOff and mod then
                    setBlizzard(true)
                    place()
                end
            end)
        end
        -- Edit Mode may move or rescale the target frame.
        ns:RegisterEvent("EDIT_MODE_LAYOUTS_UPDATED", function()
            if mod then ns.NextFrame(DG.Refresh) end
        end)
    end
    DG.Refresh()
end
