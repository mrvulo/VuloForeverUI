-- VuloForeverUI / Modules / Reminder / Display
--
-- The icon row. Every icon is a SECURE button, because casting a buff or
-- running "/use" on a weapon is a protected action. Everything that touches
-- them -- attributes, points, Show/Hide -- runs out of combat only; Core.lua
-- makes sure of that, and the state driver hides the whole row in a fight.
--
-- Every action attribute carries the "*...1" form: the "1" so only a LEFT
-- click resolves one (the middle and the right click are ours, PostClick
-- below), the "*" so a left click with Shift, Ctrl or Alt held still finds it.
local _, ns = ...
local L = ns.L
local R = ns.Reminder

local holder, mover
local buttons = {}
local MAX_SHOWN = 20        -- room for the active ones too; see R.Show

function R.IsBuilt() return holder ~= nil end

-- ---------------------------------------------------------------- look --
--
-- One frame for an icon, three looks (shared with the settings preview):
--   Standard         the action button of this client: its gold frame
--                    (UI-HUD-ActionBar-IconFrame, 46 x 45 for a 45 px
--                    button) and its icon mask
--   Modern, rounded  the rounded square the bags use, its ring in the
--                    state's colour (red missing, gold running out)
--   Modern, square   a one-pixel edge in that colour
-- f carries .icon and .border (a BackdropTemplate frame over it).
local MASK = "Interface\\AddOns\\VuloForeverUI\\Media\\Masks\\csquare_mask.tga"
local RING = "Interface\\AddOns\\VuloForeverUI\\Media\\Masks\\csquare_ring.tga"
local STD_FRAME, STD_MASK = "UI-HUD-ActionBar-IconFrame", "UI-HUD-ActionBar-IconFrame-Mask"
local MARGIN = 10 / 108
local looks = setmetatable({}, { __mode = "k" })

function R.StyleIcon(f, size, r, g, b)
    local d = looks[f]
    if not d then
        d = {}
        d.mask = f:CreateMaskTexture()
        d.mask:SetTexture(MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        d.ring = f.border:CreateTexture(nil, "OVERLAY", nil, 2)
        d.ring:SetTexture(RING)
        d.std = f.border:CreateTexture(nil, "OVERLAY", nil, 1)
        d.std:SetAtlas(STD_FRAME)
        d.std:SetPoint("TOPLEFT", f, "TOPLEFT")
        d.stdMask = f:CreateMaskTexture()
        d.stdMask:SetAtlas(STD_MASK)
        d.stdMask:SetPoint("CENTER", f, "CENTER")
        looks[f] = d
    end
    local db = R.mod.db
    local std = db.style == "standard"
    local round = not std and db.round ~= false
    local e = size * MARGIN
    for _, t in ipairs({ d.mask, d.ring }) do
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", f, "TOPLEFT", -e, e)
        t:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", e, -e)
    end
    if d.round ~= round then
        if round then f.icon:AddMaskTexture(d.mask) else f.icon:RemoveMaskTexture(d.mask) end
        d.round = round
    end
    if d.std2 ~= std then
        if std then f.icon:AddMaskTexture(d.stdMask) else f.icon:RemoveMaskTexture(d.stdMask) end
        f.icon:SetTexCoord(std and 0 or 0.08, std and 1 or 0.92, std and 0 or 0.08, std and 1 or 0.92)
        d.std2 = std
    end
    if std then
        local k = size / 45
        d.std:SetSize(46 * k, 45 * k)
        d.stdMask:SetSize(64 * k, 64 * k)
        d.std:Show()
        d.ring:Hide()
        f.border:SetBackdropBorderColor(0, 0, 0, 0)
    elseif round then
        d.std:Hide()
        d.ring:SetVertexColor(r, g, b, 1)
        d.ring:Show()
        f.border:SetBackdropBorderColor(0, 0, 0, 0)
    else
        d.std:Hide()
        d.ring:Hide()
        f.border:SetBackdropBorderColor(r, g, b, 1)
    end
end

-- m:ss, four times a second so a second is never skipped.
local function tickClock(self, elapsed)
    self.wait = (self.wait or 0) - elapsed
    if self.wait > 0 then return end
    self.wait = 0.25
    local s = math.ceil(self.expires - GetTime())
    if s < 0 then s = 0 end
    self.text:SetFormattedText("%d:%02d", math.floor(s / 60), s % 60)
end

-- The parts both the row and the preview draw on top of an icon: the bag
-- count bottom right (red at or below "low stock") and the green check of
-- something that is on you. f carries .icon and .border.
function R.MakeMarks(f)
    f.count = f.border:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    f.count:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -1, 2)
    f.check = f.border:CreateTexture(nil, "OVERLAY", nil, 3)
    f.check:SetAtlas("common-icon-checkmark")
    f.check:SetPoint("CENTER", f, "CENTER")
    -- the time left on one that is running out; its own frame keeps the
    -- clock going, and stops with the icon
    f.clock = CreateFrame("Frame", nil, f.border)
    f.clock:SetAllPoints(f)
    f.clock:Hide()
    f.clock.text = f.clock:CreateFontString(nil, "OVERLAY")
    f.clock.text:SetPoint("CENTER", f, "CENTER")
    f.clock:SetScript("OnUpdate", tickClock)
end

-- state: "due" (missing / running out), "on" (active, kept by "show active
-- ones"), or "off" (the preview's switched on but not due).
function R.PaintIcon(f, it, size, state)
    f.icon:SetTexture(it.icon or 134400)
    f.icon:SetDesaturated(state ~= "due" or it.absent == true)
    if state == "on" then
        R.StyleIcon(f, size, 0.2, 0.8, 0.2)
    elseif state == "off" or it.absent then
        R.StyleIcon(f, size, 0.3, 0.3, 0.3)
    elseif it.soon then
        R.StyleIcon(f, size, 1, 0.82, 0)
    else
        R.StyleIcon(f, size, 0.9, 0.2, 0.2)
    end
    f.check:SetSize(size * 0.55, size * 0.55)
    f.check:SetShown(state ~= "due" and it.active == true)
    local left = it.left
    if state == "due" and left and left ~= math.huge and left > 0 then
        local font = ns.ModuleFontPath and ns.ModuleFontPath("reminders") or STANDARD_TEXT_FONT
        f.clock.text:SetFont(font, math.max(9, math.floor(size * 0.34)), "OUTLINE")
        f.clock.expires = GetTime() + left
        f.clock.wait = 0
        f.clock:Show()
    else
        f.clock:Hide()
    end
    local n = it.count
    if n then
        local low = R.mod.db.lowStock or 0
        f.count:SetText(n)
        if low > 0 and n <= low then f.count:SetTextColor(1, 0.25, 0.25) else f.count:SetTextColor(1, 1, 1) end
        f.count:Show()
    else
        f.count:Hide()
    end
end

local laidOut
function R.Layout()
    local db = R.mod.db
    local key = db.size .. ":" .. db.spacing
    if mover then mover.opts.db = db.pos end    -- a profile switch hands us a new table
    if laidOut == key then return end
    laidOut = key
    holder:SetSize(db.size * 4 + db.spacing * 3, db.size)
    if mover then
        mover.opts.width, mover.opts.height = holder:GetWidth(), db.size
        ns:RefreshMoverGeometry(mover)
    end
end

function R.Relayout() laidOut = nil end

-- Right click on the food reminder: any food from the bags instead of the
-- role's own (Supplies.lua keeps the choice, per character).
local function foodMenu()
    local saved = R.FoodSaved()
    local entries = {
        { text = L["Food"], title = true },
        { text = L["Automatic: last eaten, else the best"],
          checked = function() return saved == nil end, func = function() R.SetFood(nil) end },
    }
    local foods = R.BagFood()
    for _, food in ipairs(foods) do
        entries[#entries + 1] = { text = ("%s (%d)"):format(food.name, food.count), icon = food.icon,
            checked = function() return saved == food.id end, func = function() R.SetFood(food.id) end }
    end
    if #foods == 0 then entries[#entries + 1] = { text = L["No food in your bags."], title = true } end
    return entries
end

local function showTooltip(b)
    local it = b.item
    if not it then return end
    GameTooltip:SetOwner(b, "ANCHOR_TOP")
    if it.spell or it.tip then
        GameTooltip:SetSpellByID(it.spell or it.tip)
    elseif it.itemID then
        GameTooltip:SetItemByID(it.itemID)
    else
        GameTooltip:SetText(it.title or "", 1, 1, 1)
    end
    if it.due then
        GameTooltip:AddLine(it.line, 1, 0.82, 0)
        if it.hint then GameTooltip:AddLine(it.hint, 0.6, 1, 0.6) end
    elseif it.left and R.FmtLeft then
        GameTooltip:AddLine(R.FmtLeft(it.left), 0.3, 1, 0.3)
    end
    if it.food then GameTooltip:AddLine(L["Right click: choose a food from your bags"], 0.6, 0.6, 0.6) end
    GameTooltip:AddLine(L["Middle click: hide until the next loading screen"], 0.6, 0.6, 0.6)
    GameTooltip:Show()
end

local function newButton(i)
    local b = CreateFrame("Button", "VuloForeverUIReminder" .. i, holder, "SecureActionButtonTemplate")
    b:RegisterForClicks("LeftButtonDown", "LeftButtonUp", "MiddleButtonUp", "RightButtonUp")
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b.border = CreateFrame("Frame", nil, b, "BackdropTemplate")
    ns.PixelBackdrop(b.border, { outset = b })
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints()
    b.hl:SetColorTexture(1, 1, 1, 0.15)
    b.label = b.border:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.label:SetPoint("TOP", b, "BOTTOM", 0, -3)
    b.label:SetWordWrap(false)
    R.MakeMarks(b)

    -- a slow pulse, so the row reads as "do something"
    b.pulse = b.icon:CreateAnimationGroup()
    b.pulse:SetLooping("BOUNCE")
    local a = b.pulse:CreateAnimation("Alpha")
    a:SetFromAlpha(1)
    a:SetToAlpha(0.45)
    a:SetDuration(0.8)

    b:SetScript("OnEnter", showTooltip)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:HookScript("PostClick", function(self, button)
        if button == "MiddleButton" and self.item then
            R.dismissed[self.item.key] = true
            R.Queue()
        elseif button == "RightButton" and self.item and self.item.food then
            GameTooltip:Hide()
            ns:ShowPopupMenu(foodMenu(), self, self)
        end
    end)
    buttons[i] = b
    return b
end

local function setAction(b, it)
    local spell = it.spell and R.SpellName(it.spell)
    if spell then
        b:SetAttribute("*type1", "spell")
        b:SetAttribute("*spell1", spell)
        b:SetAttribute("*unit1", it.unit or "player")
        b:SetAttribute("*macrotext1", nil)
    elseif it.macro then
        b:SetAttribute("*type1", "macro")
        b:SetAttribute("*macrotext1", it.macro)
        b:SetAttribute("*spell1", nil)
        b:SetAttribute("*unit1", nil)
    else
        b:SetAttribute("*type1", nil)
        b:SetAttribute("*spell1", nil)
        b:SetAttribute("*unit1", nil)
        b:SetAttribute("*macrotext1", nil)
    end
end

function R.Show(items)
    local db = R.mod.db
    local size, gap = db.size, db.spacing
    -- more than there is room for: what is not in the bags goes first (it
    -- stands last), then what is already on you
    for i = #items, 1, -1 do
        if #items <= MAX_SHOWN then break end
        if items[i].absent or not items[i].due then table.remove(items, i) end
    end
    local n = math.min(#items, MAX_SHOWN)
    local width = n * size + math.max(n - 1, 0) * gap
    for i = 1, math.max(n, #buttons) do
        local b = buttons[i]
        local it = items[i]
        if i <= n then
            b = b or newButton(i)
            b.item = it
            b:SetSize(size, size)
            b:ClearAllPoints()
            b:SetPoint("LEFT", holder, "CENTER", -width / 2 + (i - 1) * (size + gap), 0)
            R.PaintIcon(b, it, size, it.due and "due" or "on")
            b.label:SetWidth(size + gap)
            b.label:SetText(db.showLabels and it.short or "")
            -- one that is on you takes no click: no second flask by mistake
            setAction(b, it.due and it or {})
            b:Show()
            if it.due and not it.absent then
                if not b.pulse:IsPlaying() then b.pulse:Play() end
            else
                b.pulse:Stop()
            end
        elseif b then
            b.item = nil
            setAction(b, {})
            b:Hide()
        end
    end
end

-- Out of combat only (Core.lua's afterCombat).
function R.Build()
    local mod = R.mod
    if not mod.active then return end
    if not holder then
        holder = CreateFrame("Frame", "VuloForeverUIReminderRow", UIParent)
        holder:SetFrameStrata("MEDIUM")
        R.Layout()
        mover = ns:CreateMover(holder, {
            key      = "reminders",
            label    = L["Reminders"],
            db       = mod.db.pos,
            width    = holder:GetWidth(),
            height   = mod.db.size,
            scalable = true,
        })
    end
    laidOut = nil
    R.Layout()
    ns:ApplyMover(mover)
    RegisterStateDriver(holder, "visibility", "[combat] hide; show")
    R.Queue()
end

function R.Teardown()
    if R.mod.active or not holder then return end
    UnregisterStateDriver(holder, "visibility")
    R.Show({})
    holder:Hide()
end
