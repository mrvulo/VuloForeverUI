-- VuloForeverUI / Modules / CooldownManager / Bindings
--
-- Which key casts the spell on an icon, and how that key is written on it.
--
-- The answer comes from the ACTION BARS, not from the icon: a cooldown icon is
-- not a button anyone presses, so the key it shows is the key of the action
-- slot that holds the same spell. That is plain data about our own interface,
-- never about a fight -- but GetActionInfo is still read only out of combat,
-- because an action slot is one of the things this client may close off, and a
-- stale map costs nothing while a throw costs the whole paint pass.
local _, ns = ...
local CM = ns.CM

local B = {}
CM.Bindings = B

-- Action slot ranges and the binding command each one answers to. The main
-- bar is the only one with a plain name; every other bar is a MULTIACTIONBAR
-- with its own numbering.
-- The four pages a stance, form or stealth swaps onto the main bar (slots
-- 73-120, one page of 12 each) are pressed with the main bar's own keys: a
-- warrior's Berserker Stance page answers to ACTIONBUTTON1-12. A spell that
-- lives only there still gets its key (the player's call, 2026-11-28).
local RANGES = {
    { first = 1,   last = 12,  command = "ACTIONBUTTON%d" },
    { first = 73,  last = 84,  command = "ACTIONBUTTON%d" },
    { first = 85,  last = 96,  command = "ACTIONBUTTON%d" },
    { first = 97,  last = 108, command = "ACTIONBUTTON%d" },
    { first = 109, last = 120, command = "ACTIONBUTTON%d" },
    { first = 61,  last = 72,  command = "MULTIACTIONBAR1BUTTON%d" },
    { first = 49,  last = 60,  command = "MULTIACTIONBAR2BUTTON%d" },
    { first = 25,  last = 36,  command = "MULTIACTIONBAR3BUTTON%d" },
    { first = 37,  last = 48,  command = "MULTIACTIONBAR4BUTTON%d" },
    { first = 145, last = 156, command = "MULTIACTIONBAR5BUTTON%d" },
    { first = 157, last = 168, command = "MULTIACTIONBAR6BUTTON%d" },
    { first = 169, last = 180, command = "MULTIACTIONBAR7BUTTON%d" },
}

-- "SHIFT-BUTTON4" is longer than the icon it would sit on. The short forms
-- below are the ones people read at a glance; anything unknown keeps its own
-- text and is cut to four characters.
-- In this order: BACKSPACE before the SPACE inside it.
local SHORT = {
    { "SHIFT%-", "s" }, { "CTRL%-", "c" }, { "ALT%-", "a" },
    { "BUTTON", "m" }, { "MOUSEWHEELUP", "mu" }, { "MOUSEWHEELDOWN", "md" },
    { "NUMPAD", "n" }, { "PAGEUP", "pu" }, { "PAGEDOWN", "pd" },
    { "BACKSPACE", "bs" }, { "SPACE", "sp" }, { "INSERT", "ins" }, { "HOME", "hm" },
    { "DELETE", "del" }, { "CAPSLOCK", "cl" },
}

function B.Abbreviate(key)
    if type(key) ~= "string" or key == "" then return "" end
    local out = key
    for _, e in ipairs(SHORT) do
        out = out:gsub(e[1], e[2])
    end
    if #out > 5 then out = out:sub(1, 5) end
    return out
end

-- spellID -> key text, itemID -> key text. Rebuilt, never patched: a single
-- pass over 180 slots is cheaper than working out which slot a change touched.
local spells, items, byName = {}, {}, {}

function B.Rebuild()
    if ns:InCombat() then
        -- a reload in the middle of a fight starts with an empty map
        ns:RunOutOfCombatOnce("cm_bindings", function()
            if not CM.mod.active then return end
            B.Rebuild()
            CM.RequestRefresh()
        end)
        return
    end
    wipe(spells)
    wipe(items)
    wipe(byName)
    if not (GetActionInfo and GetBindingKey) then return end
    for _, range in ipairs(RANGES) do
        for slot = range.first, range.last do
            -- A macro is a slot like any other; what matters is the spell
            -- it currently casts, which is what the icon shows as well.
            local kind, id = ns.ActionContent(slot)
            if type(id) == "number" then
                local command = range.command:format(slot - range.first + 1)
                local okb, binding = pcall(GetBindingKey, command)
                if okb and type(binding) == "string" and binding ~= "" then
                    local text = B.Abbreviate(binding)
                    if kind == "spell" and spells[id] == nil then
                        spells[id] = text
                        local name = C_Spell.GetSpellName(id)
                        if type(name) == "string" and byName[name] == nil then
                            byName[name] = text
                        end
                    elseif kind == "item" and items[id] == nil then
                        items[id] = text
                    end
                end
            end
        end
    end
end

function B.For(entry)
    if type(entry) ~= "table" or type(entry.id) ~= "number" then return nil end
    if entry.kind == "item" then return items[entry.id] end
    -- A slot row is whatever item is worn there now; a healthstone row the
    -- stone you carry.
    if entry.kind == "slot" or entry.kind == "preset" then
        local rid = CM.Resolve(entry)
        return rid and items[rid] or nil
    end
    -- A row saved at an older rank still finds the button that casts the
    -- new one: same spell, same name.
    local text = spells[CM.Resolve(entry)] or spells[entry.id]
    if text then return text end
    local name = C_Spell.GetSpellName(entry.id)
    return type(name) == "string" and byName[name] or nil
end
