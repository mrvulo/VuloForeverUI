-- Shared popup-menu helper, drawn in the suite's own style (the client's
-- MenuUtil draws Blizzard's).
--
-- A root menu and flyouts, as deep as the entries nest. An entry with `submenu`
-- (a table of entries, or a function returning one) grows an arrow and opens the
-- flyout on hover, anchored to its right edge, or to its left one where the
-- screen ends. Long flyouts (sound lists) window themselves to MAX_VISIBLE rows
-- and scroll on the mouse wheel. Clicking anywhere outside closes the whole
-- thing -- GLOBAL_MOUSE_DOWN, the same event the client's own menus close on.
local _, ns = ...

local MAX_VISIBLE = 18

-- _levels[1] = root, _levels[2..] = flyouts; each { frame, buttons }
local _levels = {}

local function menuColors()
    local ac = (ns.COLORS and ns.COLORS.accent) or { r = 0.608, g = 0.424, b = 1 }
    local bd = (ns.COLORS and ns.COLORS.borderDark) or { r = 0.02, g = 0.02, b = 0.03 }
    return ac, bd
end

local renderLevel -- forward: the wheel handler re-renders its own level

local function hideFrom(levelIndex)
    for i = #_levels, levelIndex, -1 do
        local lv = _levels[i]
        if lv then lv.frame:Hide() end
    end
end

local function createLevel(i)
    local lv = _levels[i]
    if lv then return lv end
    -- the root gets the global name for ESC; a flyout is PARENTED to the
    -- level before it, so hiding or escaping the root takes them all with it
    local name   = (i == 1) and "VFUI_SharedPopupMenu" or nil
    local parent = (i == 1) and UIParent or createLevel(i - 1).frame
    local f = CreateFrame("Frame", name, parent,
        BackdropTemplateMixin and "BackdropTemplate")
    f:SetFrameStrata("DIALOG")
    -- the flyout must beat the root wherever they overlap
    f:SetFrameLevel(20 * i)
    f:SetWidth(200)
    f:SetHeight(30)
    f:Hide()
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    if f.SetBackdrop then
        ns.PixelBackdrop(f, { fill = true, inset = true })
        local _, bd = menuColors()
        f:SetBackdropColor(ns.TC("popup"))
        f:SetBackdropBorderColor(bd.r, bd.g, bd.b, 1)
    end
    if ns.UI and ns.UI.CreateShadow then ns.UI:CreateShadow(f) end

    if i == 1 then
        tinsert(UISpecialFrames, name)
        -- Click-elsewhere closes. Registered only while shown; the down event
        -- fires BEFORE any OnClick, so clicks on the open anchor are left to
        -- the anchor's own toggle (hiding here would make its click reopen).
        f:SetScript("OnShow", function(self) self:RegisterEvent("GLOBAL_MOUSE_DOWN") end)
        f:SetScript("OnHide", function(self)
            self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
            hideFrom(2)
        end)
        f:SetScript("OnEvent", function(self)
            if self:IsMouseOver() then return end
            for n = 2, #_levels do
                local fly = _levels[n].frame
                if fly:IsVisible() and fly:IsMouseOver() then return end
            end
            local a = self._openAnchor
            if type(a) == "table" and a.IsMouseOver and a:IsMouseOver() then return end
            self:Hide()
        end)
    end

    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel", function(self, delta)
        local me = _levels[i]
        if not (me.entries and #me.entries > MAX_VISIBLE) then return end
        local maxOff = #me.entries - MAX_VISIBLE
        local off = math.min(math.max((me.offset or 0) - delta, 0), maxOff)
        if off ~= me.offset then
            me.offset = off
            renderLevel(i, me.entries, nil)
            -- the rows just re-mapped to different entries; a flyout still
            -- anchored to one of them would be lying about its parent
            hideFrom(i + 1)
        end
    end)

    lv = { frame = f, buttons = {} }
    _levels[i] = lv
    return lv
end

local function getMenuButton(lv, idx)
    local btn = lv.buttons[idx]
    if btn then return btn end
    btn = CreateFrame("Button", nil, lv.frame)
    btn:SetHeight(20)

    local ac = menuColors()

    btn.check = btn:CreateTexture(nil, "OVERLAY")
    btn.check:SetSize(6, 6)
    btn.check:SetPoint("LEFT", btn, "LEFT", 8, 0)
    btn.check:SetColorTexture(ac.r, ac.g, ac.b, 1)
    btn.check:Hide()

    btn.text = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    if ns.UI and ns.UI.Font then ns.UI.Font(btn.text, 11) end
    btn.text:SetPoint("LEFT", btn, "LEFT", 22, 0)
    btn.text:SetPoint("RIGHT", btn, "RIGHT", -10, 0)
    btn.text:SetJustifyH("LEFT")

    -- flyout marker; plain ">" because the bundled font has no triangle glyph
    btn.arrow = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    if ns.UI and ns.UI.Font then ns.UI.Font(btn.arrow, 11) end
    btn.arrow:SetPoint("RIGHT", btn, "RIGHT", -8, 0)
    btn.arrow:SetText(">")
    btn.arrow:Hide()

    -- An optional icon on the right: a list of spells reads far faster with
    -- the artwork beside the name, and a list without icons loses nothing --
    -- the texture simply stays hidden.
    btn.iconTex = btn:CreateTexture(nil, "ARTWORK")
    btn.iconTex:SetSize(16, 16)
    btn.iconTex:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
    btn.iconTex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    btn.iconTex:Hide()

    btn.hl = btn:CreateTexture(nil, "BACKGROUND")
    btn.hl:SetAllPoints(btn)
    btn.hl:SetColorTexture(ac.r, ac.g, ac.b, 0.22)
    btn.hl:Hide()

    btn:SetScript("OnEnter", function(self)
        if self._clickable then self.hl:Show() end
        if self._submenu then
            ns._OpenPopupSubmenu(self)
        else
            hideFrom(self._level + 1)
        end
    end)
    btn:SetScript("OnLeave", function(self) self.hl:Hide() end)
    lv.buttons[idx] = btn
    return btn
end

-- level i of the shared menu from `entries`; anchorFn places the frame (nil on
-- a wheel re-render keeps the current position)
renderLevel = function(i, entries, anchorFn)
    local lv = createLevel(i)
    local menu = lv.frame
    lv.entries = entries
    if anchorFn then lv.offset = 0 end

    for _, b in ipairs(lv.buttons) do b:Hide() end

    local first = 1 + (lv.offset or 0)
    local last  = math.min(#entries, first + MAX_VISIBLE - 1)

    local y, maxTextWidth, shown = -6, 0, 0
    local anyIcon, anyShift = false, false
    for ei = first, last do
        if entries[ei] and entries[ei].icon then anyIcon = true; break end
    end

    for ei = first, last do
        local entry = entries[ei]
        shown = shown + 1
        local btn = getMenuButton(lv, shown)
        btn:Show()
        btn.check:Hide()
        btn.arrow:Hide()
        btn.iconTex:Hide()
        btn._clickable = false
        btn._level = i
        btn._submenu = nil

        -- The icon goes on before the branches below, because every kind of
        -- row may carry one -- a title with an icon is a heading with a
        -- picture, which is what a spell group wants.
        if entry.icon and not entry.separator then
            btn.iconTex:SetTexture(entry.icon)
            btn.iconTex:Show()
            -- beside the flyout arrow, not under it
            local shift = (entry.submenu and not entry.disabled) and 14 or 0
            if shift > 0 then anyShift = true end
            btn.iconTex:SetPoint("RIGHT", btn, "RIGHT", -6 - shift, 0)
            btn.text:SetPoint("RIGHT", btn, "RIGHT", -26 - shift, 0)
        else
            btn.text:SetPoint("RIGHT", btn, "RIGHT", -10, 0)
        end

        if entry.separator then
            btn:SetHeight(6)
            btn.text:SetText("")
            btn:EnableMouse(false)
            btn:SetScript("OnClick", nil)
        elseif entry.title then
            btn:SetHeight(20)
            btn.text:SetText(entry.text or "")
            local ac = menuColors()
            btn.text:SetTextColor(ac.r, ac.g, ac.b)
            btn:EnableMouse(false)
            btn:SetScript("OnClick", nil)
        else
            btn:SetHeight(20)
            btn.text:SetText(entry.text or "")
            if entry.disabled then
                btn.text:SetTextColor(ns.TC("textMuted"))
                -- mouse stays ON: hovering a dead flyout parent must still
                -- close an open flyout, and a tooltipless dead row is inert
                btn:EnableMouse(true)
                btn._clickable = false
                btn:SetScript("OnClick", nil)
            else
                btn.text:SetTextColor(ns.TC("textHi"))
                btn:EnableMouse(true)
                btn._clickable = true
                btn:RegisterForClicks("LeftButtonUp")
                local fn        = entry.func
                local keepOpen  = entry.keepOpen
                local checkedFn = entry.checked
                local hasSub    = entry.submenu ~= nil
                btn._submenu = entry.submenu
                btn:SetScript("OnClick", function(self)
                    if hasSub then
                        -- a flyout parent only opens its flyout; hover
                        -- already did, so a click is a no-op there
                        ns._OpenPopupSubmenu(self)
                        return
                    end
                    if not keepOpen then hideFrom(1) end
                    if fn then fn() end
                    -- keepOpen items must re-evaluate their checkmark in place
                    if keepOpen and checkedFn then
                        local ok, isChecked = pcall(checkedFn)
                        self.check:SetShown(ok and isChecked)
                    end
                    -- a keepOpen radio set (one dot among siblings) needs the
                    -- WHOLE level repainted, not just the clicked row
                    if keepOpen and entry.radio then
                        renderLevel(i, _levels[i].entries, nil)
                    end
                end)
                if hasSub then btn.arrow:Show() end
            end
            if entry.checked then
                local ok, isChecked = pcall(entry.checked)
                if ok and isChecked then btn.check:Show() end
            end
        end

        local stringWidth = btn.text:GetStringWidth() or 0
        if stringWidth > maxTextWidth then maxTextWidth = stringWidth end

        btn:ClearAllPoints()
        btn:SetPoint("TOPLEFT",  menu, "TOPLEFT",  4, y)
        btn:SetPoint("TOPRIGHT", menu, "TOPRIGHT", -4, y)
        y = y - btn:GetHeight() - 1
    end

    -- more rows than the window shows: say so, instead of a list that just ends
    if #entries > MAX_VISIBLE then
        shown = shown + 1
        local btn = getMenuButton(lv, shown)
        btn:Show()
        btn.check:Hide()
        btn.arrow:Hide()
        btn._clickable = false
        btn._level = i
        btn._submenu = nil
        btn:SetHeight(16)
        btn:EnableMouse(false)
        btn:SetScript("OnClick", nil)
        btn.text:SetText(string.format("%d/%d", last, #entries))
        btn.text:SetTextColor(ns.TC("textMuted"))
        btn:ClearAllPoints()
        btn:SetPoint("TOPLEFT",  menu, "TOPLEFT",  4, y)
        btn:SetPoint("TOPRIGHT", menu, "TOPRIGHT", -4, y)
        y = y - btn:GetHeight() - 1
    end

    -- keep the width over a wheel re-render: only the rows change, and a menu
    -- that breathes sideways under the cursor drops the hover
    local desiredWidth = math.min(360, math.max(180, maxTextWidth + 52 + (anyIcon and 22 or 0) + (anyShift and 14 or 0)))
    if anchorFn or not lv.keptWidth then
        lv.keptWidth = desiredWidth
    end
    menu:SetWidth(math.max(desiredWidth, lv.keptWidth))
    menu:SetHeight(-y + 6)

    if anchorFn then anchorFn(menu) end
    menu:Show()
end

-- flyout for a hovered button with a submenu (module-internal, wired in OnEnter above)
function ns._OpenPopupSubmenu(btn)
    local sub = btn._submenu
    if type(sub) == "function" then sub = sub() end
    if type(sub) ~= "table" or #sub == 0 then hideFrom(btn._level + 1); return end
    local level = btn._level + 1
    local fly = createLevel(level).frame
    -- re-hovering the same parent must not reset an open, scrolled flyout
    if fly:IsShown() and fly._openFor == btn then return end
    hideFrom(level + 1)
    fly._openFor = btn
    renderLevel(level, sub, function(menu)
        menu:ClearAllPoints()
        -- slight overlap so the cursor can cross without a gap dropping it
        local width = menu:GetWidth()
        if btn:GetRight() + width > UIParent:GetRight() and btn:GetLeft() > width then
            menu:SetPoint("TOPRIGHT", btn, "TOPLEFT", 2, 6)
        else
            menu:SetPoint("TOPLEFT", btn, "TOPRIGHT", -2, 6)
        end
    end)
end

-- owner (optional): the FRAME whose click opened a cursor-anchored menu. The
-- outside-click close exempts whatever _openAnchor points at, and a string
-- "cursor" cannot be mouse-over-tested -- without the owner, the mouse-DOWN
-- closes the menu and the same click's OnClick reopens it, so the opening
-- button could never toggle its menu shut.
-- `below` opens the menu straight under the anchor, left edges flush, instead
-- of down and to its left.
function ns:ShowPopupMenu(entries, anchor, owner, below)
    if type(entries) ~= "table" then return end
    local menu = createLevel(1).frame

    hideFrom(2)

    -- Toggle: clicking the SAME anchor again closes; a different anchor moves it
    local ident = owner or anchor
    if menu:IsShown() and menu._openAnchor == ident then
        menu:Hide()
        menu._openAnchor = nil
        return
    end
    menu._openAnchor = ident

    renderLevel(1, entries, function(m)
        m:ClearAllPoints()
        if anchor and type(anchor) == "table" and anchor.GetLeft and below then
            m:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
        elseif anchor and type(anchor) == "table" and anchor.GetLeft then
            m:SetPoint("TOPRIGHT", anchor, "BOTTOMLEFT", -2, 0)
        elseif anchor == "cursor" then
            local cx, cy = GetCursorPosition()
            local scale  = UIParent:GetEffectiveScale() or 1
            m:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", cx / scale, cy / scale)
        else
            m:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        end
    end)
end
