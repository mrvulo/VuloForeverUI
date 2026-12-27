-- VuloForeverUI / UI / GameOptions
--
-- An entry in the game's own options window (Escape, Options, AddOns), because
-- that is where people look for an addon's settings. Our settings live in a
-- window of their own, so the page says so and has the button that opens it.
--
-- The options window stays open behind ours: closing it from addon code is
-- refused by the client (docs/forever-client-research.md).
local _, ns = ...
local L = ns.L
ns.UI = ns.UI or {}
local UI = ns.UI

local TITLE   = "VuloForeverUI"
local COMMAND = "/vfui"

local page

local function openWindow()
    local main = UI:CreateMainFrame()
    if not main:IsShown() then UI:ToggleMainFrame() end
    main:Raise()        -- same strata as the options window: ours goes on top
end

-- Built when the page is first looked at. The game's own fonts and button, so
-- it reads like the pages around it.
local function build(self)
    if self.title then return end
    self.title = self:CreateFontString(nil, "ARTWORK", "GameFontHighlightHuge")
    self.title:SetPoint("TOPLEFT", 16, -20)
    self.title:SetText(TITLE)

    local version = self:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    version:SetPoint("BOTTOMLEFT", self.title, "BOTTOMRIGHT", 8, 2)
    version:SetText("v" .. ns.VERSION)

    local text = self:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    text:SetPoint("TOPLEFT", self.title, "BOTTOMLEFT", 0, -16)
    text:SetPoint("RIGHT", -16, 0)
    text:SetJustifyH("LEFT")
    text:SetText(L["The settings have a window of their own. It also opens with %s in the chat."]:format(COMMAND))

    local open = CreateFrame("Button", nil, self, "UIPanelButtonTemplate")
    open:SetText(L["Open settings"])
    open:SetSize(math.max(180, open:GetTextWidth() + 40), 26)
    open:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 0, -16)
    open:SetScript("OnClick", openWindow)
end

local function nothing() end

-- Once, at login (Core/Init.lua).
function UI:RegisterGameOptions()
    if page or not (Settings and Settings.RegisterCanvasLayoutCategory) then return end
    page = CreateFrame("Frame")
    page:Hide()
    page:SetScript("OnShow", build)
    -- what the options window calls on every page; there is nothing to do here
    page.OnCommit, page.OnDefault, page.OnRefresh = nothing, nothing, nothing
    Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(page, TITLE))
end
