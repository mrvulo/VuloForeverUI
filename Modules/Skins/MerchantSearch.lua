-- VuloForeverUI / Modules / Skins / MerchantSearch
--
-- A search field in the merchant window. While it holds text, a list of our
-- own lies over the merchant's cells: every item of every page whose name
-- matches, with icon, name, price and stock. Empty field, list gone, the
-- merchant's own pages are back.
--
-- WHY A LIST OF OUR OWN
--
-- The client pages the merchant by index (page 2 = items 11 to 20) and its
-- update writes price, link and index onto its own ten buttons, which a
-- purchase reads back. Filtering those cells would mean writing on them;
-- so the client's cells stay as they are, and ours lie on top.
--
-- A row buys exactly like a cell of the client: it carries the same fields
-- (`price`, `extendedCost`, `showNonrefundablePrompt`, `link`, `texture`,
-- `name`, `hasItem`, `count` = stack size) and its ID is the merchant index, and its scripts call
-- the client's own MerchantItemButton_* functions. Right-click buys, Shift
-- opens the amount popup, a modified click links, and the confirmations for
-- expensive or non-refundable items are the client's. None of it is
-- protected, so it works in a fight too.
--
-- TAINT: no client frame is hidden or moved; the field and the list are
-- frames of our own, anchored to the client's. The client's update is only
-- post-hooked, never called. While the list is up, the cells and the page
-- controls under it are faded to alpha 0 (the client never sets their alpha,
-- so the old value comes back as it was) -- the list alone did not cover
-- them, the cells showed through it in game (2026-12-18).
local _, ns = ...
local L = ns.L

local Skins = ns.Skins
local Search = {}
Skins.MerchantSearch = Search
table.insert(Skins.parts, Search)

local ROW_H, ROW_GAP = 32, 2

local box, list         -- our search field and the list over the cells
local rows = {}         -- pooled row buttons
local hits = {}         -- merchant indices that match, in merchant order
local offset = 0        -- first hit shown
local faded = {}        -- client region -> its alpha before we faded it

-- What lies under the list: the twelve cells and the page controls.
local UNDER = { "MerchantPrevPageButton", "MerchantNextPageButton", "MerchantPageText" }
for i = 1, 12 do UNDER[#UNDER + 1] = "MerchantItem" .. i end

local function fadeUnder(on)
    if on then
        for _, name in ipairs(UNDER) do
            local f = _G[name]
            if f and faded[f] == nil then
                faded[f] = f:GetAlpha()
                f:SetAlpha(0)
            end
        end
    else
        for f, a in pairs(faded) do f:SetAlpha(a) end
        wipe(faded)
    end
end

-- Above every cell, whatever level the client's frames have reached since.
local function raise()
    local top = _G.MerchantFrame:GetFrameLevel()
    for _, name in ipairs(UNDER) do
        local f = _G[name]
        if f and f.GetFrameLevel then top = math.max(top, f:GetFrameLevel()) end
    end
    if list:GetFrameLevel() <= top + 5 then
        list:SetFrameLevel(math.min(9000, top + 10))
        for _, row in ipairs(rows) do row:SetFrameLevel(list:GetFrameLevel() + 1) end
    end
end

local function wanted()
    return Skins.mod.active and Skins.db().merchantSearch ~= false
end

local function merchantShown()
    local mf = _G.MerchantFrame
    return mf and mf:IsShown() and (mf.selectedTab or 1) == 1
end

-- ------------------------------------------------------------ matching --

-- string.lower leaves UTF-8 capitals alone; the ones a German, French,
-- Spanish or Portuguese item name starts a word with are folded by hand.
local FOLD = {
    ["Ä"] = "ä", ["Ö"] = "ö", ["Ü"] = "ü", ["É"] = "é", ["È"] = "è", ["Ê"] = "ê",
    ["À"] = "à", ["Á"] = "á", ["Â"] = "â", ["Ç"] = "ç", ["Í"] = "í", ["Ó"] = "ó",
    ["Ú"] = "ú", ["Ñ"] = "ñ", ["Ô"] = "ô", ["Õ"] = "õ", ["Ã"] = "ã",
}
local function fold(s)
    s = s:lower()
    for up, low in pairs(FOLD) do
        if s:find(up, 1, true) then s = s:gsub(up, low) end
    end
    return s
end

-- Every word of the query must appear in the name, in any order.
local function matches(name, words)
    if type(name) ~= "string" or not ns.CanRead(name) then return false end
    name = fold(name)
    for _, w in ipairs(words) do
        if not name:find(w, 1, true) then return false end
    end
    return true
end

local function query()
    local text = box and box:GetText() or ""
    local words = {}
    for w in fold(text):gmatch("%S+") do words[#words + 1] = w end
    return words
end

-- ----------------------------------------------------------------- rows --

local function costText(index, info, canAfford)
    local parts = {}
    if (info.price or 0) > 0 then
        local money = C_CurrencyInfo.GetCoinTextureString(info.price)
        parts[1] = canAfford == false and ("|cff808080" .. money .. "|r") or money
    end
    if info.hasExtendedCost then
        for i = 1, (GetMerchantItemCostInfo(index) or 0) do
            local tex, value = GetMerchantItemCostItem(index, i)
            if tex and value then parts[#parts + 1] = value .. " |T" .. tex .. ":0|t" end
        end
    end
    return table.concat(parts, "  ")
end

local function nameColour(index, info, link)
    if not info.isPurchasable or not info.isUsable
        or (Skins.Merchant.Owned and Skins.Merchant.Owned(index)) then
        return 1, 0.1, 0.1
    end
    local quality = link and select(3, C_Item.GetItemInfo(link))
    local c = quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
    if c then return c.r, c.g, c.b end
    return 1, 0.82, 0
end

local function fillRow(row, index)
    local info = C_MerchantFrame.GetItemInfo(index)
    if type(info) ~= "table" then row:Hide(); return end
    if info.currencyID and CurrencyContainerUtil then
        info.name, info.texture, info.numAvailable = CurrencyContainerUtil.GetCurrencyContainerInfo(
            info.currencyID, info.numAvailable, info.name, info.texture, nil)
    end
    local link = GetMerchantItemLink(index)
    local canAfford = CanAffordMerchantItem(index)

    -- What the client's merchant update writes on its own cell, so that the
    -- client's click and confirmation code reads the same from ours.
    row.price = (info.price or 0) > 0 and info.price or nil
    row.extendedCost = info.hasExtendedCost or nil
    row.name, row.link, row.texture = info.name, link, info.texture
    row.showNonrefundablePrompt = not C_MerchantFrame.IsMerchantItemRefundable(index)
    row.hasItem = true
    -- Scrolled on to another item while the amount popup is open for this row:
    -- "Okay" buys by the row's ID, so the popup goes first.
    if row.hasStackSplit == 1 and row:GetID() ~= index and StackSplitFrame then StackSplitFrame:Hide() end
    row:SetID(index)

    row.icon:SetTexture(info.texture)
    row.icon:SetDesaturated(info.numAvailable == 0)
    row.count = info.stackCount or 1     -- a number, as SetItemButtonCount leaves it on a cell
    row.stackText:SetText(row.count > 1 and row.count or "")
    row.label:SetText(info.name or "")
    row.label:SetTextColor(nameColour(index, info, link))
    row.cost:SetText(costText(index, info, canAfford))
    row.stock:SetText((info.numAvailable or -1) >= 0 and ("(" .. info.numAvailable .. ")") or "")
    row:Show()
end

local function onRowClick(self, button)
    if IsModifiedClick() then
        MerchantItemButton_OnModifiedClick(self, button)
    else
        MerchantItemButton_OnClick(self, button)
    end
end

local function makeRow(i)
    local row = CreateFrame("Button", nil, list)
    row:SetHeight(ROW_H)
    row:SetPoint("TOPLEFT", list, "TOPLEFT", 4, -22 - (i - 1) * (ROW_H + ROW_GAP))
    row:SetPoint("RIGHT", list, "RIGHT", -4, 0)
    row.vfMerchantRow = true             -- StackSplit: a merchant item like the client's cells

    local bg = row:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(1, 1, 1, 0.04)
    local hl = row:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 0.82, 0.3, 0.12)

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(ROW_H - 4, ROW_H - 4)
    row.icon:SetPoint("LEFT", row, "LEFT", 2, 0)
    row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    -- Not `count`: the client's purchase confirmation reads `button.count` as
    -- the stack size, a number (MerchantFrame_ConfirmExtendedItemCost).
    row.stackText = row:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    row.stackText:SetPoint("BOTTOMRIGHT", row.icon, "BOTTOMRIGHT", 0, 1)

    row.stock = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    row.stock:SetPoint("TOPRIGHT", row, "TOPRIGHT", -4, -3)
    row.label = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    row.label:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 6, -1)
    row.label:SetPoint("RIGHT", row.stock, "LEFT", -4, 0)
    row.label:SetJustifyH("LEFT")
    row.label:SetWordWrap(false)
    row.cost = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    row.cost:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 6, 1)
    row.cost:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.cost:SetJustifyH("LEFT")

    -- The client's own cell behaviour (MerchantFrame.xml, MerchantItemTemplate).
    MerchantItemButton_OnLoad(row)
    row:SetScript("OnClick", onRowClick)
    row:SetScript("OnDragStart", function(self) MerchantItemButton_OnClick(self, "LeftButton") end)
    -- As the client's cell: leaving clears the hover mark, or the window's
    -- OnUpdate keeps drawing the buy cursor over everything after the row.
    local function unhover(self)
        if self.vfHover and MerchantFrame.itemHover == self:GetID() then MerchantFrame.itemHover = nil end
        self.vfHover = nil
    end
    row:SetScript("OnEnter", function(self) self.vfHover = true; MerchantItemButton_OnEnter(self) end)
    row:SetScript("OnLeave", function(self) GameTooltip:Hide(); ResetCursor(); unhover(self) end)
    row:SetScript("OnHide", function(self)
        if self.vfHover then
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
            ResetCursor()
            unhover(self)
        end
        if self.hasStackSplit == 1 and StackSplitFrame then StackSplitFrame:Hide() end
    end)
    return row
end

local function visibleRows()
    return math.max(1, math.floor((list:GetHeight() - 24) / (ROW_H + ROW_GAP)))
end

local function draw()
    local n = visibleRows()
    offset = math.max(0, math.min(offset, #hits - n))
    for i = 1, n do
        rows[i] = rows[i] or makeRow(i)
        local index = hits[offset + i]
        if index then fillRow(rows[i], index) else rows[i]:Hide() end
    end
    for i = n + 1, #rows do rows[i]:Hide() end
    if #hits == 0 then
        list.header:SetText(L["No item of this merchant matches."])
    elseif #hits > n then
        list.header:SetFormattedText(L["%d matches (%d-%d), scroll for more"], #hits, offset + 1, math.min(offset + n, #hits))
    else
        list.header:SetFormattedText(L["%d matches"], #hits)
    end
    -- An open tooltip follows the row it was opened on.
    for i = 1, n do
        local row = rows[i]
        if row:IsShown() and row:IsMouseOver() and GameTooltip:IsOwned(row) then MerchantItemButton_OnEnter(row) end
    end
end

-- Looks again: hides or shows the list, finds the hits, draws them.
local function refresh()
    if not list then return end
    local words = wanted() and merchantShown() and query() or {}
    if #words == 0 then
        list:Hide()
        fadeUnder(false)
        wipe(hits)
        return
    end
    wipe(hits)
    for index = 1, GetMerchantNumItems() do
        local info = C_MerchantFrame.GetItemInfo(index)
        if type(info) == "table" and matches(info.name, words) then hits[#hits + 1] = index end
    end
    raise()
    fadeUnder(true)
    list:Show()
    draw()
end
Search.Refresh = refresh

-- ---------------------------------------------------------------- build --

-- Right of the portrait; where the client shows its filter list (a game
-- rule can switch it off), the field ends short of it.
local function place(mf)
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", mf, "TOPLEFT", 66, -33)
    local dd = mf.FilterDropdown
    if dd and dd:IsShown() then
        box:SetPoint("TOPRIGHT", dd, "TOPLEFT", -6, -3)
    else
        box:SetWidth(150)
    end
end

local function build()
    local mf = _G.MerchantFrame

    -- The field: magnifier, grey "Search" while empty, an edge that turns
    -- gold while typing -- the same field the bags window has.
    box = CreateFrame("EditBox", nil, mf)
    box:SetAutoFocus(false)
    box:SetHeight(20)
    box:SetFontObject("GameFontHighlightSmall")
    box:SetMaxLetters(40)
    box:SetFrameLevel(mf:GetFrameLevel() + 10)
    local sbg = box:CreateTexture(nil, "BACKGROUND")
    sbg:SetAllPoints()
    sbg:SetColorTexture(0, 0, 0, 0.5)
    local edges = ns.MakeEdges(box, "BORDER")
    local glass = box:CreateTexture(nil, "ARTWORK")
    glass:SetTexture("Interface\\Common\\UI-Searchbox-Icon")
    glass:SetSize(14, 14)
    glass:SetPoint("LEFT", box, "LEFT", 5, -1)
    box:SetTextInsets(22, 18, 0, 0)
    local hint = box:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    hint:SetPoint("LEFT", box, "LEFT", 22, 0)
    hint:SetText(L["Search"])

    local clear = CreateFrame("Button", nil, box)
    clear:SetSize(14, 14)
    clear:SetPoint("RIGHT", box, "RIGHT", -3, 0)
    clear:SetNormalTexture("Interface\\FriendsFrame\\ClearBroadcastIcon")
    clear:GetNormalTexture():SetAlpha(0.6)
    clear:SetScript("OnEnter", function(self) self:GetNormalTexture():SetAlpha(1) end)
    clear:SetScript("OnLeave", function(self) self:GetNormalTexture():SetAlpha(0.6) end)
    clear:SetScript("OnClick", function() box:SetText(""); box:ClearFocus() end)

    local function look()
        local focused, empty = box:HasFocus(), (box:GetText() or "") == ""
        if focused then
            ns.LayoutEdges(edges, box, 1, 1, 0.82, 0.3, 0.9, 0)
            glass:SetVertexColor(1, 0.82, 0.3)
        else
            ns.LayoutEdges(edges, box, 1, 0.6, 0.6, 0.65, 0.55, 0)
            glass:SetVertexColor(0.75, 0.75, 0.8)
        end
        hint:SetShown(empty and not focused)
        clear:SetShown(not empty)
    end
    box:SetScript("OnEditFocusGained", look)
    box:SetScript("OnEditFocusLost", look)
    box:SetScript("OnEscapePressed", function(self) self:SetText(""); self:ClearFocus() end)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    box:SetScript("OnTextChanged", function() offset = 0; look(); refresh() end)
    look()

    -- The list: over the ten cells and the page buttons, opaque, catching
    -- the mouse so nothing reaches the cells below and the wheel scrolls the
    -- hits instead of turning the merchant's pages.
    list = CreateFrame("Frame", nil, mf)
    list:SetPoint("TOPLEFT", _G.MerchantItem1, "TOPLEFT", -4, 4)
    list:SetPoint("RIGHT", _G.MerchantItem2, "RIGHT", 4, 0)
    list:SetPoint("BOTTOM", _G.MerchantPrevPageButton, "BOTTOM", 0, -2)
    list:SetFrameLevel(mf:GetFrameLevel() + 20)
    list:EnableMouse(true)
    list:EnableMouseWheel(true)
    list:Hide()
    local lbg = list:CreateTexture(nil, "BACKGROUND")
    lbg:SetAllPoints()
    lbg:SetColorTexture(0.06, 0.06, 0.07, 1)
    ns.LayoutEdges(ns.MakeEdges(list, "BORDER"), list, 1, 0.3, 0.3, 0.33, 1, 0)
    list.header = list:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    list.header:SetPoint("TOPLEFT", list, "TOPLEFT", 8, -6)
    list.header:SetPoint("RIGHT", list, "RIGHT", -8, 0)
    list.header:SetJustifyH("LEFT")
    list:SetScript("OnMouseWheel", function(_, delta)
        offset = offset - delta * 3
        draw()
    end)
    list:SetScript("OnSizeChanged", function(self) if self:IsShown() then draw() end end)
    list:SetScript("OnHide", function() fadeUnder(false) end)

    -- The client redraws its page on every change of stock, money, filter
    -- and tab; the list follows it. Closing the window empties the field.
    hooksecurefunc("MerchantFrame_Update", function()
        if not wanted() then return end
        if (mf.selectedTab or 1) ~= 1 and box:GetText() ~= "" then box:SetText("") end
        place(mf)
        box:SetShown(merchantShown())
        refresh()
    end)
    mf:HookScript("OnHide", function()
        if box:GetText() ~= "" then box:SetText("") end
        box:ClearFocus()
    end)
end

function Search.Apply()
    local mf = _G.MerchantFrame
    if not (mf and _G.MerchantItem1 and type(_G.MerchantFrame_Update) == "function") then return end
    if wanted() and not box then build() end
    if not box then return end
    if not wanted() then
        if box:GetText() ~= "" then box:SetText("") end
        box:ClearFocus()
        box:Hide()
        list:Hide()
        fadeUnder(false)
        return
    end
    place(mf)
    box:SetShown(merchantShown())
    refresh()
end

function Search.Enable(mod)
    -- A name the client had not loaded yet matches nothing; when it arrives
    -- the hits are looked for again, once per frame.
    local queued
    mod:RegisterEvent("GET_ITEM_INFO_RECEIVED", function()
        if queued or not (list and list:IsShown()) then return end
        queued = true
        ns.NextFrame(function() queued = false; refresh() end)
    end)
end
