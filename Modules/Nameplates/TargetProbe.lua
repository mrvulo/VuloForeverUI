-- VuloForeverUI / Modules / Nameplates / TargetProbe
--
-- /vfsecrets click -- can a click on a frame of ours select ONE given enemy?
--
-- The obvious ways (a secure button on nameplateN, /target nameplateN) are
-- reported to do nothing on this client, and without an error. This panel
-- tries every other route the client source leaves open, one button each, so
-- the answer is measured instead of guessed:
--   * through a unit that may be targeted: focus, the pet's target
--   * through a raid marker, by every name a marker could have as a unit
--   * by hovering a unit button (mouseover), by a click handed to the plate
--   * by the plate's own click area, laid under a square at a fixed place
--   * through a command that picks a target on the side (/startattack)
--   * step by step: the same button again until the enemy is reached
--   * through the units the client hands out itself, the way boss frames work:
--     a group member's target, a boss, the soft target
--
-- "The enemy" is the target at the moment the command is typed. Every button
-- is an ordinary secure button the player presses; nothing here selects, marks
-- or attacks on its own. Results go to chat and into the diagnostics log.
--
-- It also writes down what a list of remembered enemies needs to know: whether
-- the enemy's GUID may be read, whether it is the same after the plate was
-- gone, and whether a cast shows on an enemy that is not the target.
local _, ns = ...
local NP = ns.NP

local Probe = {}
NP.TargetProbe = Probe

local ROW, WIDTH = 22, 360
local SIZES = { 400, 800, 1600, 3200 }

local panel, square, proxy, events
local buttons = {}
local victim, victimGUID            -- the plate token; the GUID only when readable
local noted = {}                    -- facts that are worth one line per run
local sizeIndex, oldSize, oldInsets, oldPoints, oldPlate = 0, nil, nil, nil, nil

-- ------------------------------------------------------------- reporting --

local function say(fmt, ...)
    local text = fmt:format(...)
    ns:Print("%s", text)
    ns.Diag.Note("clickprobe", (InCombatLockdown() and "[combat] " or "") .. text)
end

local function once(key, fmt, ...)
    if noted[key] then return end
    noted[key] = true
    say(fmt, ...)
end

local function state(v)
    if type(v) == "nil" then return "nil" end
    return ns.CanRead(v) and "readable" or "secret"
end

-- Is `token` the enemy? A plain yes only; "no answer" is its own case.
local function isVictim(token)
    if not victim or not UnitExists(token) then return false end
    local same = UnitIsUnit(victim, token)
    if not ns.CanRead(same) or type(same) == "nil" then return nil end
    return same == true
end

local function verdict(token)
    local is = isVictim(token)
    if is == nil then return "no answer" end
    return is and "YES" or "no"
end

local function plateOf(token)
    local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, token)
    return ok and plate or nil
end

-- ----------------------------------------------------------------- tests --
-- attrs(unit) returns the secure attributes. Macros drop the target first, so
-- a success cannot be the enemy that was selected anyway.
--   check   the unit that should be the enemy afterwards (default "target")
--   hover   the button only stands for the unit; the macro acts on mouseover
--   steps   keeps the target: pressed again and again, the presses are counted
--   fixed   a unit of the client's own; the question is only whether a click
--           selects it, not whether it is the enemy

local function macro(...)
    local text = table.concat({ "/cleartarget", ... }, "\n")
    return { type = "macro", macrotext = text }
end

local TESTS = {
    { "secure button: target nameplate",
      function(u) return { type = "target", unit = u } end },
    { "/target nameplate",
      function(u) return macro("/target " .. u) end },
    { "secure button: focus nameplate", check = "focus",
      function(u) return { type = "focus", unit = u } end },
    { "/focus nameplate, /target focus",
      function(u) return macro("/clearfocus", "/focus " .. u, "/target focus") end },
    { "/focus [@nameplate], /target focus",
      function(u) return macro("/clearfocus", "/focus [@" .. u .. "]", "/target focus") end },
    { "mark it with the skull", check = false,
      function(u) return { type = "raidtarget", action = "set", marker = 8, unit = u } end },
    { "target by marker (mark it first)",
      function()
          return macro("/target raidtarget8", "/target [@raidtarget8]",
              "/target [@mark8]", "/target [@marker8]", "/target [@skull]")
      end },
    { "pet attacks, /target pettarget (press twice)",
      function(u) return macro("/petattack [@" .. u .. "]", "/target pettarget") end },
    { "hover this, /target mouseover", hover = true,
      function(u)
          return { type = "macro", unit = u, macrotext = "/cleartarget\n/target mouseover" }
      end },
    { "/target nameplate's target's target",
      function(u) return macro("/target " .. u .. "targettarget") end },
    { "/targetexact name (any of that name)", name = "/cleartarget\n/targetexact " },
    { "/startattack [@nameplate]",
      function(u) return macro("/startattack [@" .. u .. "]") end },
    { "/startattack nameplate",
      function(u) return macro("/startattack " .. u) end },
    { "steps: /targetenemy until it is the one", steps = true,
      function() return { type = "macro", macrotext = "/targetenemy" } end },
    { "steps: /targetexact name again and again", steps = true, name = "/targetexact " },
    { "group member 1's target", fixed = "party1target",
      function() return macro("/target party1target") end },
    { "boss 1", fixed = "boss1",
      function() return macro("/target boss1") end },
    { "soft target (the enemy you face)", fixed = "softenemy",
      function() return macro("/target softenemy") end },
}

local function finish(b, _, down)
    local test = b.test
    if test.steps and not down then b.presses = (b.presses or 0) + 1 end
    -- The client acts on one edge of the click; the later look sees both.
    b.token = (b.token or 0) + 1
    local token = b.token
    C_Timer.After(0.4, function()
        if b.token ~= token then return end
        if not b.attrType then return say("%s: no test, the name is secret here", test[1]) end
        if test.fixed then
            local result = UnitExists(test.fixed) and (UnitExists("target") and "YES" or "no")
                or "there is none right now"
            b.result:SetText(result == "YES" and "|cff40ff40YES|r" or result)
            say("%s: %s", test[1], result)
            return
        end
        if not (victim and UnitExists(victim)) then
            say("%s: the enemy's plate is gone", test[1])
            return
        end
        if b.unitToken ~= victim then
            say("%s: the enemy has a new plate, type the command again", test[1])
            return
        end
        local result
        if test.check == false then
            result = "marker now " .. state(GetRaidTargetIndex(victim))
        elseif b.already and (b.attrType ~= "macro" or (test.steps and b.presses == 1)) then
            result = "not a test: it was that already, drop it first"
            b.presses = 0
        elseif test.steps then
            if verdict("target") == "YES" then
                result = ("YES after %d"):format(b.presses or 0)
                b.presses = 0
            else
                result = ("not yet (%d)"):format(b.presses or 0)
            end
        else
            result = verdict(test.check or "target")
        end
        b.result:SetText(result:find("^YES") and ("|cff40ff40%s|r"):format(result) or result)
        say("%s: %s", test[1], result)
    end)
end

local function setTest(b, unit, name)
    local test = b.test
    local attrs
    if test.name then
        attrs = name and { type = "macro", macrotext = test.name .. name } or nil
        b.result:SetText(name and "" or "name is secret")
    else
        attrs = test[2](unit)
        b.result:SetText("")
    end
    for _, key in ipairs({ "type", "unit", "macrotext", "action", "marker" }) do
        b:SetAttribute(key, attrs and attrs[key] or nil)
    end
    b.attrType, b.unitToken, b.presses = attrs and attrs.type, unit, 0
end

local function newButton(index, test)
    local b = CreateFrame("Button", nil, panel, "SecureActionButtonTemplate")
    b.test = test
    b:SetSize(WIDTH - 20, ROW - 2)
    b:SetPoint("TOPLEFT", 10, -34 - (index - 1) * ROW)
    b:RegisterForClicks("AnyUp", "AnyDown")
    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(1, 1, 1, 0.08)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.12)
    b.result = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    b.result:SetPoint("RIGHT", -6, 0)
    local label = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("LEFT", 6, 0)
    label:SetPoint("RIGHT", b.result, "LEFT", -6, 0)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(false)
    label:SetText(index .. "  " .. test[1])
    -- The state before the click, taken while the mouse arrives: a PreClick of
    -- ours is one more thing that could be blamed for a refusal.
    b:HookScript("OnEnter", function(self)
        self.already = isVictim(test.check or "target")
        if test.hover then
            say("hovering the unit button: mouseover is the enemy: %s", verdict("mouseover"))
        end
    end)
    b:HookScript("PostClick", finish)
    return b
end

-- ------------------------------------------------------------ click area --
-- A click on a plate's click area selects its unit, and an addon may lay that
-- area under another region -- as far as the plate itself reaches. Each step
-- makes the plates larger until one covers the square; how large a plate the
-- client still takes clicks on is the question.

-- Our own plates widen every click area to the whole plate (insets far below
-- zero, Nameplates.lua). With plates this large that would let any enemy's
-- plate take the click, so the insets are zero while the steps run.
local function setInsets(l, r, t, b)
    pcall(C_NamePlateManager.SetNamePlateHitTestInsets, Enum.NamePlateType.Enemy, l, r, t, b)
end

local function restoreArea()
    if square then square:Hide() end
    if oldPlate and oldPoints then
        if not pcall(oldPlate.SetHitTestPoints, oldPlate, oldPoints) then
            pcall(oldPlate.ClearAllHitTestPoints, oldPlate)
        end
    end
    if oldSize then pcall(C_NamePlate.SetNamePlateSize, oldSize[1], oldSize[2]) end
    if oldInsets then setInsets(oldInsets[1], oldInsets[2], oldInsets[3], oldInsets[4]) end
    if sizeIndex > 0 then NP.ApplyHitbox() end
    oldPlate, oldPoints, oldSize, oldInsets, sizeIndex = nil, nil, nil, nil, 0
end

local function buildSquare()
    square = CreateFrame("Frame", nil, UIParent)
    square:SetSize(240, 60)
    square:SetPoint("CENTER", 0, -160)
    square:SetFrameStrata("HIGH")
    square:EnableMouse(false)
    local bg = square:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.1, 0.5, 0.9, 0.45)
    square.text = square:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    square.text:SetPoint("CENTER")
    proxy = CreateFrame("Frame")
end

local function layArea()
    local plate = victim and plateOf(victim)
    if not plate or plate:IsForbidden() then return say("click area: no plate to use") end
    if not plate.SetAllHitTestPoints then return say("click area: this client has no such call") end
    if not plate:CanChangeHitTestPoints() then return say("click area: refused right now") end
    if not oldPlate then
        local ok, points = pcall(plate.GetHitTestPoints, plate)
        oldPlate, oldPoints = plate, ok and points or {}
    end
    proxy:SetParent(plate)
    proxy:ClearAllPoints()
    proxy:SetAllPoints(square)
    local ok, err = pcall(plate.SetAllHitTestPoints, plate, proxy)
    square.text:SetText(("drop your target, then click here\nplate size %d"):format(SIZES[sizeIndex]))
    square:Show()
    say("click area: plate size %d, %s", SIZES[sizeIndex],
        ok and "laid under the square" or ("refused: " .. tostring(err)))
end

local function nextSize()
    if InCombatLockdown() then return say("click area: only out of combat") end
    if not (victim and UnitExists(victim)) then return say("click area: the enemy's plate is gone") end
    if not square then buildSquare() end
    if sizeIndex >= #SIZES then
        restoreArea()
        return say("click area: done, plates are back to their size")
    end
    if not oldSize then
        local ok, w, h = pcall(C_NamePlate.GetNamePlateSize)
        if ok and ns.Num(w) and ns.Num(h) then oldSize = { w, h } end
    end
    if not oldInsets then
        local ok, l, r, t, b = pcall(C_NamePlateManager.GetNamePlateHitTestInsets, Enum.NamePlateType.Enemy)
        if ok and ns.Num(l) then oldInsets = { l, r, t, b } end
    end
    setInsets(0, 0, 0, 0)
    sizeIndex = sizeIndex + 1
    square.attempts = 0
    pcall(C_NamePlate.SetNamePlateSize, SIZES[sizeIndex], SIZES[sizeIndex])
    -- the client sets a plate's own area again when its size changes
    C_Timer.After(0.5, function()
        if panel:IsShown() and sizeIndex > 0 and not InCombatLockdown() then layArea() end
    end)
end

-- ----------------------------------------------------------------- facts --

local function facts(when)
    local token = victim
    if not (token and UnitExists(token)) then return end
    local cs = C_Secrets
    local hidden = cs and cs.ShouldUnitIdentityBeSecret and cs.ShouldUnitIdentityBeSecret(token)
    say("%s: instance %s, GUID %s, name %s, identity secret %s, offscreen plates %s", when,
        tostring((IsInInstance())), state(UnitGUID(token)), state(UnitName(token)),
        ns.CanRead(hidden) and tostring(hidden) or "?",
        tostring(C_CVar.GetCVar("nameplateShowOffscreen")))
end

local function onEvent(_, event, unit)
    if event == "PLAYER_REGEN_DISABLED" then
        C_Timer.After(1, function() if panel:IsShown() then facts("in the fight") end end)
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        if unit == victim then
            say("the enemy's plate went away (GUID kept: %s)", victimGUID and "yes" or "no")
            victim = nil
        end
    elseif event == "NAME_PLATE_UNIT_ADDED" then
        if victim or not victimGUID then return end
        local guid = UnitGUID(unit)
        if not ns.CanRead(guid) then
            once("back", "a plate came up whose GUID is secret: cannot tell whether it is the enemy")
        elseif guid == victimGUID then
            say("the enemy is back, recognised by its GUID (now %s; type the command again)", unit)
            victim = unit
        end
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        if noted.mouseover or not UnitExists("mouseover") then return end
        local can = UnitCanAttack("player", "mouseover")
        if not (ns.CanRead(can) and can) then return end
        once("mouseover", "mouseover on an enemy: plate found %s", plateOf("mouseover") and "yes" or "no")
    elseif event == "PLAYER_TARGET_CHANGED" then
        if sizeIndex > 0 and square:IsShown() and square:IsMouseOver() and isVictim("target") then
            say("click area: plate size %d: YES", SIZES[sizeIndex])
        end
    elseif event == "GLOBAL_MOUSE_UP" then
        if sizeIndex > 0 and square:IsShown() and square:IsMouseOver() then
            square.attempts = square.attempts + 1
            local size = SIZES[sizeIndex]
            C_Timer.After(0.4, function()
                if square.attempts == 1 and not isVictim("target") then
                    say("click area: plate size %d: no", size)
                end
            end)
        end
    else    -- the cast events, registered for the enemy's own token only
        if not victim or isVictim("target") then return end
        local name = UnitCastingInfo(victim)
        local dur = UnitCastingDuration(victim)
        once("cast", "cast of an enemy that is not the target: name %s, duration %s",
            state(name), type(dur))
    end
end

-- ----------------------------------------------------------------- panel --

local function build()
    panel = CreateFrame("Frame", nil, UIParent)
    panel:SetSize(WIDTH, 34 + (#TESTS + 1) * ROW + 10)
    panel:SetPoint("LEFT", 40, 0)
    panel:SetFrameStrata("HIGH")
    panel:EnableMouse(true)
    panel:Hide()
    local bg = panel:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.05, 0.06, 0.08, 0.92)
    panel.title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    panel.title:SetPoint("TOPLEFT", 12, -11)
    panel.title:SetPoint("TOPRIGHT", -12, -11)
    panel.title:SetJustifyH("LEFT")
    panel.title:SetWordWrap(false)
    for i, test in ipairs(TESTS) do buttons[i] = newButton(i, test) end

    local area = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    area:SetSize(WIDTH - 20, ROW - 2)
    area:SetPoint("TOPLEFT", 10, -34 - #TESTS * ROW)
    area:SetText((#TESTS + 1) .. "  plate click area: next size")
    area:SetScript("OnClick", nextSize)

    events = CreateFrame("Frame")
    events:SetScript("OnEvent", onEvent)
end

local function close()
    events:UnregisterAllEvents()
    restoreArea()
    panel:Hide()
    victim, victimGUID = nil, nil
    say("click probe closed; /reload writes the results to disk")
end

function Probe.Toggle()
    if InCombatLockdown() then
        ns:Print("Not while in combat.")
        return
    end
    local plate = UnitExists("target") and plateOf("target")
    local token = plate and NP.UnitOf(plate)
    local can = UnitExists("target") and UnitCanAttack("player", "target")
    if not (token and ns.CanRead(can) and can) then
        if panel and panel:IsShown() then return close() end
        ns:Print("Click probe: target an enemy whose nameplate is showing, then type it again.")
        return
    end
    if not panel then build() end
    if sizeIndex > 0 then restoreArea() end
    wipe(noted)
    victim, victimGUID = token, ns.Readable(UnitGUID(token))
    local name = UnitName(token)
    panel.title:SetText(name)       -- may be secret: shown, never looked at
    local plain = ns.Readable(name)
    for _, b in ipairs(buttons) do setTest(b, token, plain) end
    events:UnregisterAllEvents()
    for _, event in ipairs({ "PLAYER_REGEN_DISABLED", "NAME_PLATE_UNIT_ADDED",
        "NAME_PLATE_UNIT_REMOVED", "UPDATE_MOUSEOVER_UNIT", "PLAYER_TARGET_CHANGED",
        "GLOBAL_MOUSE_UP" }) do
        events:RegisterEvent(event)
    end
    pcall(events.RegisterUnitEvent, events, "UNIT_SPELLCAST_START", token)
    panel:Show()
    say("click probe: enemy is %s, plate object is a %s, takes clicks from code: %s", token,
        plate:GetObjectType(), type(plate.Click) == "function" and "yes" or "no")
    facts("standing still")
end
