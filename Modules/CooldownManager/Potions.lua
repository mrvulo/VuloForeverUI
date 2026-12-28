-- VuloForeverUI / Modules / CooldownManager / Potions
--
-- Every potion of this client by family, for the add menu (Picker.lua): what
-- can go on a bar before the first one is in the bags.
--
-- Ids from Forever's own tables (wago.tools, product wowf, 1.60.1.71619),
-- strongest first. Left out: deprecated and test items, and the soulbound
-- copies that share name and icon with the real potion. Whoever carries one
-- of those finds it under "In your bags".
local _, ns = ...
local CM = ns.CM

-- label: locale key. The first item lends the family its icon.
CM.POTIONS = {
    { label = "Healing potions", items = {
        13446, 3928, 1710, 929, 858, 118,                    -- Major .. Minor
        241650, 247242, 247241, 247240, 4596, 247239,        -- Discolored
        17348, 17349, 18839, 282011,                         -- Draughts, Combat, Restored
        268883, 268882, 268881 } },                          -- Perishable
    { label = "Mana potions", items = {
        13444, 13443, 6149, 3827, 3385, 2455,                -- Major .. Minor
        17351, 17352, 18841, 282013, 3087 } },               -- Draughts, Combat, Restored, Shimmer Stout
    { label = "Health and mana", items = {
        18253, 2456, 9144, 274935, 20002, 12190 } },         -- Rejuvenation, Wildvine, Tessa's, Dreamless Sleep
    { label = "Rage potions", items = { 13442, 5633, 5631 } },
    { label = "Protection potions", items = {
        13457, 13456, 13458, 13459, 13461, 13460,            -- Greater: fire, frost, nature, shadow, arcane, holy
        6049, 6050, 6052, 6048, 6051,                        -- the smaller ones, no arcane
        13455, 4623, 9036, 3384, 3387 } },                   -- Stoneshield, Magic Resistance, Invulnerability
    { label = "Spellblasting potions", items = { 250937, 250936, 250935, 250934, 250933, 250932 } },
    { label = "Frenzy potions", items = { 250943, 250942, 250941, 250940, 250939, 250938 } },
    { label = "Mender's potions", items = { 250949, 250948, 250947, 250946, 250945, 250944 } },
    { label = "Damage and slaying", items = {
        250951, 250953, 250950,                              -- Caustic Smog, Dragonfire, Venomous Blood
        250955, 250954, 9224 } },                            -- Beast, Elemental, Demon
    { label = "Other potions", items = {
        2459, 5634, 20008, 9172, 3823,                       -- Swiftness, Free and Living Action, Invisibility
        9030, 13462, 2633, 3386,                             -- Restorative, Purification, Jungle Remedy, Poison Cleansing
        1450, 6372, 250327, 281234 } },                      -- Fervor, Swim Speed, Predatory Senses, Winterspring
}

-- The client fetches the name of an item it has not met yet and answers a
-- moment later, so the names are asked for when the plus button is made, well
-- before the menu can be open.
function CM.LoadPotionNames()
    for _, family in ipairs(CM.POTIONS) do
        for _, id in ipairs(family.items) do
            if not C_Item.GetItemNameByID(id) then C_Item.RequestLoadItemDataByID(id) end
        end
    end
end
