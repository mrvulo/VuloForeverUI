# Changelog

## 0.42.0

**Changed**

- **Minimap** — gear with a bonus against a kind of creature is now offered out
  in the world too: target a Demon and your robe against Demons appears as an
  icon to click. It stays until you target another kind of enemy or leave the
  zone, so you can put it on between the fights. The switch is "Gear against the
  creatures here", as before.

## 0.41.0

**New**

- **Reminders** — elixirs for your role that are not on you now show even when
  you carry none: grey, with a 0, at the end of the row and with nothing to
  click. The switch "Also show elixirs that are not in your bags" is under
  Consumables, Elixirs. On by default.

**Changed**

- **Reminders** — every elixir counts for itself. With the Elixir of the
  Mongoose on you, the row still reminds you of the others for your role, and
  "Possible buffs" lists each one in a line of its own. Only the ranks of the
  same elixir still count as one.

## 0.40.0

**New**

- **Nameplates** — druids see the Rip icon and rogues the Eviscerate icon above
  their target's nameplate as soon as they have 3 combo points and enough
  energy, in the same look as the Overpower icon. While your Rip is still on the
  target the icon stays away until the last 2 seconds. How many points it takes,
  shape, size and position are set with the gear at "Rip Ready" or "Eviscerate
  Ready" under General → Extras. On by default.
- **Quality of Life** — "Ore and herb tracking always on": Find Herbs or Find
  Minerals is switched on again by itself after logging in, a reload, dying or
  whenever it goes off, at the latest with your next key press and never in
  combat. Switched off in the tracking menu, it stays off until the next login
  or reload. On by default, under Professions.

**Fixed**

- **Quality of Life** — tracking that should have come back after logging in
  stayed off.

## 0.39.0

**New**

- **Reminders** — the reminders and "Possible buffs" now cover the consumables
  that make your role stronger, taken from the game's own data and sorted by
  effect: many more elixirs, Forever's own food with spell damage, healing,
  attack power or crit, and Spellblasting, Frenzy and Mender's Potions.
- **Reminders** — potions, oils and stones against elementals, beasts, demons
  and undead. The row reminds you of one you carry when the dungeon or raid is
  full of that kind. The new switches under "More consumables" cover these,
  Juju, Zanza and the like, and scrolls (off by default).
- **Reminders** — your role can be picked on the options page too, under
  Consumables. Until you pick one it follows your talents: a priest with
  Shadowform gets the suggestions for spell damage.
- **Reminders** — priests are reminded when Shadowform is missing. Shadowguard
  can be switched on as well.
- **Reminders** — "Possible buffs" also lists what can be set up at a campfire.
- **Unit Frames** — "Group cast bars" shows what your group members are
  casting, beside the game's party frames, with icon, name and time left. In a
  party only, off by default. This is a new file: if the bars are missing after
  a /reload, restart the game completely once.
- **Minimap** — "Show the target's kind" writes what kind of creature your
  target is beside the biomes, in dungeons and in combat too. "Write Biome in
  front" puts the word in front of the line. Both are off by default.

**Changed**

- **Reminders** — any flask on you settles the flask reminder, and an item that
  is still on cooldown is not asked for.
- **Reminders** — without food for your role in the bags, the food reminder
  only falls back to food that helps you: no strength food for casters.

**Fixed**

- **Reminders** — hunters are no longer reminded of Firewater, which only
  raises melee attack power.

## 0.38.1

**New**

- **Cooldown Manager** — "Potions & healthstone" in the menu behind the plus
  button now offers every potion of the game with its icon, whether you carry
  it or not: healing, mana and rage potions, protection potions, Spellblasting,
  Frenzy and Mender's Potions and more, sorted by kind. What you carry is under
  "In your bags". This is a new file: if the menu is missing after a /reload,
  restart the game completely once.

**Changed**

- **Cooldown Manager** — an item on a bar shows a 0 when you have none left,
  the healthstone and the soulstone too.

## 0.38.0

**New**

- **Minimap** — the biome line can show a round symbol for each biome: a little
  landscape in a golden ring, such as firs, a snowy tree, a crystal cave or a
  castle. The new setting "Biomes as" under Minimap → Biome offers full names,
  short names of one word each (Forest, Snow, City), symbols together with
  either of them, or only symbols. Hover over the line to see which symbol is
  which. Full names stay the default. The symbols are new files: restart the
  game completely once after the update, a /reload does not show them.
- **Auras** — "Look of the game's row" makes your buffs and debuffs look like
  the game's own row at the press of a button: whole icons without border or
  cooldown swipe, the time in gold underneath. The same button brings your own
  look back.
- **Auras** — the time can stand below the icon, and its format and color can
  be set. Weapon enchants can have a purple border.

**Changed**

- **Auras** — a soft dark shadow sets every icon off from the background. On
  from the start; "Soft shadow" sets how strong it is, 0 % switches it off.

## 0.37.1

**Changed**

- **Unit Frames** — "Group targets" and "Flag carriers" are easy to find now:
  in the Standard and Classic styles each has a card of its own right under the
  frame style, with an on/off switch. A click on a card opens its settings below
  both. They used to share one list at the bottom of the page.

**Fixed**

- **Settings** — boxes, cards and buttons in the settings window have an even
  edge all round. At some interface scales one side was missing.

## 0.37.0

**New**

- **Nameplates** — warriors see the Overpower icon above their target's
  nameplate as soon as the target has dodged and Overpower can be used. In
  Berserker and Defensive Stance it shows pale, as a cue to switch to Battle
  Stance. On by default; size, position, rounded or square corners and the cue
  in the other stances are set with the gear at "Overpower Ready" under
  Nameplates → General → Extras.
- **Unit Frames** — "Group targets", a column with the enemies your group
  members have targeted: name, health and who is on it, in class color. A click
  targets that enemy, a middle click makes it your focus, in combat too. Your
  own target has a gold edge. Off by default, for every frame style.
- **Bags** — "Rounded windows" gives the bags, the bank and their search field
  rounded corners. Off by default.
- **Interface** — VuloForeverUI is now also listed in the game's options under
  AddOns, with a button that opens the settings.

**Changed**

- **Nameplates** — the nameplates are also available as a small addon of their
  own, VuloPlates. You only need one of them; with both installed VuloForeverUI
  shows the nameplates and VuloPlates does nothing.
- **Bags** — the help at the search field opens next to the window and no
  longer covers your items.
- **Bags** — the upgrade arrow follows your gear planner when one that supports
  it is installed, so arrow and tooltip say the same.

**Fixed**

- **Profiles** — a shared string without the window layout left out modules
  still on their default settings, so whoever imported it kept their own
  settings there.
- **Unit Frames** — the boss frames in Edit Mode could show a whole sheet of
  class icons next to a placeholder.
- **Unit Frames** — the flag carrier frames, switched off while Edit Mode was
  open, stayed stuck in their editing look after switching them on again.

## 0.36.0

**New**

- **Minimap** — gear that is stronger by day or at night now shows up among the
  biome gear icons at the right time, on its own when night falls or the day
  begins. Hover the biome line to see which it is.

**Fixed**

- **Minimap** — the biomes are right in front of dungeon doors. Places such as
  the ruins outside Zul'Gurub, Stratholme or Gnomeregan were taken for the
  dungeon of the same name, so gear was marked as working that did not.
- **Minimap** — The Barrow Deeps were shown as Haunted everywhere. Only the room
  that is Haunted counts now.
- **Minimap** — dungeons, raids and battlegrounds are recognized by their map,
  whatever the game calls the place inside.
- **Minimap** — a shield and the Defias Enforcer's Garb set, both stronger in
  swamps, were missing from the biome gear.

## 0.35.2

**Fixed**

- **Damage Meter** — hovering or clicking an enemy under Enemy Damage Taken
  listed every player with 0. It now shows how much damage each player did to
  that enemy, with the share in percent, once the fight is over.
- **Chat** — clicking "Show Message" on a message the game held back did
  nothing. The text now appears in place of the notice.
- **Bags** — the gold list could still show an old line with only a first name.
  It now moves to the character's full name, with its gold.

## 0.35.1

**Changed**

- **Bags** — the character list on the gold, the honor and the currencies shows
  names in their class color, with a gold mark in front of the character you
  are on. Under the gold it also names characters of your account that have not
  logged in with the addon yet, instead of leaving them out.

**Fixed**

- **Bags** — characters with the same first name shared one line in the list
  and overwrote each other's gold. Every character now has a line of its own,
  with the full name. Log in once with each of them to fill the list.
- **Bags** — a character could be listed on the wrong realm. The realm shown is
  now the character's own; where the game does not tell the name, none is shown.
- **Quality of Life** — the name list in the mail window no longer offers the
  character you are on, nor bare first names that mail cannot reach.

## 0.35.0

**New**

- **Minimap** — in dungeons and raids the biome gear icons also show gear with
  a bonus against the creatures there, such as Undead in Stratholme: worn
  (green), in your bags (gold, click to put it on), worn before (blue). The
  tooltip of the biome line names the kinds, the most common first. Covers the
  classic instances and the new ones. "Gear against the creatures here" under
  Minimap → Biome turns it off.

**Changed**

- **Minimap** — the gear icons offer shields and off-hand items too, and a set
  no longer gets a second icon next to its pieces.

## 0.34.2

**Changed**

- **Minimap** — with VuloBiom installed as well, the biome line is now always
  the one of VuloForeverUI, with its own settings. VuloBiom does nothing then
  (from its version 0.1.1 on).

## 0.34.1

**Changed**

- **Minimap** — the biome gear icons are rounded, with a thin edge that is
  equally thick on all four sides at every icon size.
- **Minimap** — the biome line is also available as a small addon of its own,
  VuloBiom. You only need one of them; with both installed VuloBiom shows the
  biomes and the line here stays off, so nothing appears twice.

**Fixed**

- **Bags** — gear you take off, bags you unequip and items you take out of the
  bank are no longer marked as new. Loot, purchases and rewards still are.

## 0.34.0

**New**

- **Minimap** — your biome gear as icons under the biome line, no hovering
  needed. Green edge: you wear it and it works here. Gold edge: it is in your
  bags and would work here; a click puts it on. Blue edge: what you wore
  before, offered once the biome piece no longer works; a click puts it back.
  Nothing is swapped without your click, and nothing in a fight. "Show biome
  gear as icons" and "Icon size" are under Minimap → Biome.
- **Minimap** — set bonuses that name a biome count too: Rotmender's Raiment,
  Krol'dok Battlegear and Violet Sorcerer's Vestments show in the icons and
  in the tooltip of the biome line.

## 0.33.1

**New**

- **Minimap** — each biome in the biome line has a colour of its own: green
  forest, ice-blue snow, sandy desert, gold cities. "Colour each biome" turns
  it off.
- **Minimap** — every text around the minimap (biome, clock, zone,
  coordinates, framerate, difficulty) has its own font, outline (also
  monochrome) and shadow with distance and colour.
- **Quality of Life** — middle-click the durability warning to put it away for
  five minutes, or until the next reload.

**Fixed**

- **Quality of Life** — the durability warning names the same percentage as
  the slot in the character window (29 % on both, not 28 % in the warning).

## 0.33.0

**New**

- **Minimap** — a line under the minimap names the biomes you are standing in,
  such as Forest, Snowy and Mountain in Dun Morogh. Hover it to see your worn
  and bagged gear whose effects name a biome; the ones that work here are
  green. Turn it off or move it under Minimap → Biome.
- **Resource Bars** — the Main Hand swing timer shows the icon of a queued
  Heroic Strike, Cleave, Maul or Raptor Strike, in the middle or at the right
  end of the bar.
- **Cooldown Manager** — "Glow in any stance or form" lets the ready glow show
  whenever the ability is off cooldown, as a cue to switch stance. Per bar and
  per spell.

**Changed**

- **Cooldown Manager** — "Glow when it is ready" now glows only while you can
  actually cast the ability: in the right stance or form and with enough rage
  or energy.

**Fixed**

- **Resource Bars** — the spark at a full bar stays inside the border, so a
  full mana bar and the swing timer look exactly the same length.
- **Cooldown Manager** — Fire Nova shows as unusable right after logging in
  with no Fire totem down, and once a Fire totem ends outside combat.

## 0.32.3

**New**

- **Bags** — the upgrade arrow rates gear for your specialization, for every
  class. A druid in cat form gets arrows for strength and agility, a mage for
  spell power. It takes the talent tree with the most points and knows
  different values while leveling and at level 60.
- **Bags** — "Rate gear for" under Icon corners picks the specialization
  yourself, such as bear form, or turns the rating off. Saved per class.

**Changed**

- **Unit Frames** — the glowing buffs you can dispel on an enemy target are a
  little smaller. If you set "Size" yourself, your value stays.
- **Cooldown Manager** — "Hide" under "Without the buff" is now called "Hide,
  keep its place". It works as before; to close the gap, pick "Hide and close
  up".

**Fixed**

- **Quality of Life** — the cooldown swipe on the trinket window has exactly
  the shape of the icon and stays inside its frame.
- **Quality of Life** — when another addon already marks ore, herbs or the
  fishing bobber, VuloForeverUI leaves the marking to it instead of working
  against it. "Leave it to other addons" under Professions turns this off.

## 0.32.2

**New**

- **Cooldown Manager** — a Buffs bar can show only the buffs that are on you,
  side by side, growing from the middle to both sides, in combat too. Set
  "Without the buff" to "Hide and close up" under Range and power.
- **Cooldown Manager** — the button "Move the bar on the screen" at the top of
  the bar's page opens Edit Mode with that bar picked.

**Changed**

- **Cooldown Manager** — icons no longer turn grey for a moment on every cast.
  Only the spell's own cooldown dims them and puts out the ready glow.
- **Cooldown Manager** — "Border size" now works for rounded, round and six
  sided icons too.
- **Cooldown Manager** — the preview in the settings shows buffs that hide
  without their buff at full strength, the way they look in game.
- **Bags** — items you marked as junk yourself now sit in the Junk category.

**Fixed**

- **Cooldown Manager** — the time left shows on the icons of spells on
  cooldown.
- **Cooldown Manager** — the border fits rounded, round and six sided icons.
  The icon is as large as a square one, and the dark swipe has the same shape.
- **Cooldown Manager** — Cannibalize, Bloodrage and Vanish are recognized as
  buffs.
- **Cooldown Manager** — an empty trinket or equipment slot no longer stops
  the rest of the bar from being drawn, and slots show their own name.
- **Cooldown Manager** — with bars that pass their extra icons on, no icon
  shows up twice, and none is lost when you remove the bar that takes them.
- **Bags** — closing the bank window with its X ends the visit, as Escape
  already did.
- **Bags** — splitting a stack only ever splits the stack you clicked, even
  when the bags change while the amount window is open.
- **Bags** — the search finds names with accented capital letters.
- **Bags** — the side bar keeps the same buttons in every view. A category
  that runs empty takes you back to all items.
- **Bags** — an item dragged onto a bank tab's button goes into that tab.
- **Bags** — the bank view away from the bank follows changed settings at once
  and closes when you turn the module off.

## 0.32.1

A full check of the whole addon: about fifty bugs fixed.

**Please save your bar setups again before you load one.** Setups saved with an
older version can be missing macros, and loading them clears those buttons.

**Changed**

- **Bar Setups** — a setup now includes action bars 6 to 8. Older setups leave
  those bars as they are.
- **Bags** — bags you opened yourself stay open when you leave a merchant or a
  mailbox. Bags the merchant opened still close with it.
- **Cooldown Manager** — items and trinkets show their countdown, dim while on
  cooldown and can glow when ready, like spells.
- **Minimap** — "Middle click opens the menu" opens the addon's menu. Before,
  it hid the game's micro menu.

**Fixed**

- **Bar Setups** — macros that show a spell are saved and stay on their
  buttons when a setup is loaded.
- **Skins** — merchant search: buying from the list works, the merchant's own
  items no longer shine through it, and scrolling with the amount window open
  can no longer buy the wrong item.
- **Bags** — the "bags full" helper starts at your cheapest item again for
  every loot, and "Merge duplicate items" no longer hides stacks when you look
  at a single bag.
- **Bags** — the list of enabled categories shows what is really switched on,
  and resetting the bank position works at once.
- **Quality of Life, Nameplates** — the gathering icon, fishing and the
  nameplates give your own game settings back on characters that do not use
  them.
- **Quality of Life** — no combat message anymore when only the crosshair is
  on, one junk item the merchant refuses no longer stops the rest, and
  containers looted in a fight open after it.
- **Cooldown Manager** — the ready sound follows the spell's own cooldown, not
  the global one. Bars stay faded out of combat, icons keep their place in a
  fight, and deleted bars are gone from Edit Mode.
- **Damage Meter** — bar height and spacing apply at once, an overall window
  shows the overall time after a fight, and resetting the data no longer
  leaves a window on an empty fight.
- **Unit Frames** — Standard look: the class color on the target's health bar
  stays when you change targets.
- **Unit Frames** — "Reset this frame" on the game's own frames lasts after
  logging out.
- **Nameplates** — hiding the name while casting works wherever the name sits,
  and auras moved to another slot get the right size at once.
- **Resource Bars** — the cast bar stays up while you channel and another
  spell fails, the swing timers show when your target is out of reach, and
  each DoT bar keeps its color.
- **Classes** — priest: a shield on someone else no longer counts as yours.
- **Chat** — you can scroll up through all restored lines of the last session.
- **Edit Mode** — the opacity of the minimap, the quest tracker and the game's
  unit frames is kept after a reload, and changing a window's scale no longer
  moves it.

## 0.32.0

**New**

- **Bags** — honor in the bag header, with your faction's icon, as soon as one
  of your characters has any. Can be turned off under Bags → Extras.
- **Bags** — hover the honor or a currency in the bag header to see how much
  each of your characters has, with the total. A character shows up once it
  has logged in with this version.
- **Bags** — the upgrade arrow rates gear for shadow priests: spell power,
  shadow damage, hit, crit and more, weighted for your level. It does so by
  itself while most of your talent points are in Shadow; the new list "Rate
  gear for Shadow" sets it to always or off.

**Changed**

- **Unit Frames** — the buffs you can dispel on an enemy target glow in the
  color of their type, magic blue and enrage red, and are larger than the
  rest. Size and colors under Unit Frames → Target buffs.
- **Unit Frames** — only buffs your own character can take off glow, no longer
  those someone else in your group could. Warriors with Shield Slam and a
  shield are included. The "only dispellable" filter of the nameplates follows
  the same rule.
- **Damage Meter** — the combat clock counts exactly your own time in combat,
  from entering to leaving it, and keeps counting after a reload.

**Fixed**

- **Unit Frames** — the buffs on an enemy target stay right below the debuffs
  and move with them, instead of lying across them.
- **Unit Frames** — Classic look: the combo points sit on the ring of the
  target's portrait.
- **Auras** — weapon oils and poisons keep their remaining time after dying
  and after a reload.
- **Bags** — the upgrade arrow compares wands and other ranged weapons with
  your ranged slot instead of your main hand.
- **Damage Meter** — values per second below 1 are rounded in combat too.
- **Reminders** — Omen of Clarity is gone from the druid list: it is passive
  in Forever, so the reminder never went away.
- **Quality of Life** — the gathering icon no longer changes a game setting
  that other addons manage, which led to conflict messages in chat.

## 0.31.3

**Fixed**

- **Unit Frames** — flag carrier frames: an enemy carrier shows the class icon
  instead of a question mark, in both looks. The icon stays while the carrier
  is out of sight.

## 0.31.2

**Fixed**

- **Classes** — priest shield arc: a Power Word: Shield cast in a fight now
  gets its size from the game's own spell text, with your healing power and
  the latest shield buff included. Before, it used the old values and its
  segments ran out too early.

## 0.31.1

**New**

- **Quality of Life** — red error messages: hide "Ability is not ready yet",
  "Not enough rage" and "Out of range" along with their voice, or every red
  error line. Yellow quest progress stays. Under Quality of Life → General →
  Error messages.

**Fixed**

- **Quality of Life** — flight time: a flight between the same two places over different stops
  (for example after learning a new flight point) no longer shows the time
  of the old route.
- **Damage Meter** — a new window opens in a free spot on the screen instead
  of on top of another window.

## 0.31.0

**New**

- **Window Skins** — merchant search: a search field in the merchant window.
  Typing lists every item of every page whose name matches, with icon,
  price and stock; right-click buys, Shift opens the amount, the mouse wheel
  scrolls the hits. Esc or closing the window brings the pages back. On by
  default, under Skins → Window skins → Merchant window.
- **Quality of Life** — screenshots: the game takes a screenshot of the
  score list when you win a battleground. Under Quality of Life → General →
  Screenshots.

**Changed**

- **Unit Frames** — flag carrier frames look like the game's own by default:
  its frame art, class circle, faction badge and gold name. A carrier out of
  sight greys out instead of fading. "Modern" in the new Look list brings
  back the previous style.

**Fixed**

- **Quality of Life** — battleground countdown: no longer dimmed behind the
  "Your battleground is ready!" window.
- **Quality of Life** — gold check: the panel next to the trade and mail
  windows no longer cuts off its labels and observations, and its button no
  longer covers the last line.

## 0.30.0

**New**

- **Unit Frames** — flag carriers in battlegrounds get their own frames in
  every frame style: name in class colour, health, power, percent and class
  icon; a click targets the carrier. A carrier out of sight stays half
  transparent. Moved with Edit Mode, settings under Unit Frames → Flag
  carriers (battlegrounds).
- **Quality of Life** — battleground countdown: the "Your battleground is
  ready!" window shows how long you have left to enter, orange from 30 s,
  red from 10 s. Under Quality of Life → General → Battlegrounds.
- **Quality of Life** — screenshots: the game takes a screenshot on every,
  every 5th or every 10th level-up (10 by default), after a boss kill and on
  an achievement. Under Quality of Life → General → Screenshots.
- **Quality of Life** — minimap tracking: what you switch on in the tracking
  menu (Find Herbs, say) comes back after dying and logging in. If the game
  needs a key press for it, your next key press does it. Under Quality of
  Life → Professions.
- **Quality of Life** — loot roll list: a strip under each roll names who
  picked Need, Transmog, Greed and Pass, in class colours, with their roll
  once it is over.
- **Quality of Life** — the game's roll windows (with the roll list off):
  how many picked each choice under its button, their names and rolls when
  you hover it, and a red "BoP" or green "BoE" on the item icon.

**Changed**

- **Quality of Life** — gold check: the tiles carry small print (critters,
  abandoned quests, deaths in dungeons, gold earned). New "Consumed" section
  with food, drink, healing potions and bandages, also in Compare, and from
  level 20 a note on whether the character uses them. Hearthstone uses and
  accepted summons join the play record.
- **Quality of Life** — gold check: your own characters are saved at login
  and logout without a click; the player list marks them and "My
  characters" filters to them for Compare.
- **Reminders** — Shadow Protection checks your group too ("Missing on n in
  your group"). A click casts the prayer when two or more need it, else the
  single spell on whoever lacks it, you first.
- **Reminders** — Elixirs: one switch per kind (spell power, mana regen,
  health regen, healing, attack power, school damage), all on by default.
  More elixirs from Forever's item list are known, among them Cleric's
  Elixir, the Mageblood ranks and Elixir of Wicked Regeneration.
- **Quality of Life** — loot window: back to the game's own window by
  default. The switch under Quality of Life → Loot turns the framed one on
  again.

**Fixed**

- **Quality of Life** — gold check: an alchemist's First Aid no longer
  shows doubled (600 / 300); saved scans are corrected too.
- **Reminders** — Elixir of Holy Power was taken for a fire elixir; it now
  counts for priests and paladins.

## 0.29.0

**New**

- **Cooldown Manager** — bar glows: tick buffs for a spell, and while one of
  them is on you the spell glows on its bar and on every action button it
  sits on, in combat too.
- **Cooldown Manager** — buff phase in combat: an icon shows its buff (icon,
  reverse swipe, time left, stacks) while it is up and goes back to the
  cooldown afterwards. Buff bars have it from the start.
- **Cooldown Manager** — Healthstone and Soulstone as one row each, using
  the best stone in your bags; an option hides items you are not carrying.
- **Quality of Life** — loot window: the game's flat loot list gets the frame
  of the other windows, with a round portrait (the corpse, fishing or the
  bag) and a name plate behind every item. On by default, under Quality of
  Life → Loot → Loot window.
- **Chat** — hovering the Friends button beside the chat lists who is online:
  Battle.net favourites, guild and friends, with class colours, level and
  zone, sorted by zone. The Guild button shows your guild the same way.
- **Auras** — with Tooltip IDs showing SpellIDs, hovering one of your own
  buff or debuff icons shows a small sign with the aura's icon and SpellID
  right under it, above the game's tooltip. Out of combat only; the game
  keeps that tooltip closed to addons, so the ID cannot go inside it.

**Changed**

- **Cooldown Manager** — the settings are three tabs: Bars (everything of a
  bar on one page, in sections), Per spell and Bar glows. Order and adding
  spells now go through the icon strip at the top.
- **Cooldown Manager** — red while out of range, blue without enough power,
  in combat too. Key bindings also show for spells on stance, form and
  stealth bars.
- **Cooldown Manager** — new per bar or spell: swipe style (dark, light, edge
  only), hide the global cooldown, hide while on cooldown, hide charges at
  zero, numbers only, bar background, own icon, and two new glow styles.
  Buff bars: "Without buff" shows a row normal, grey or not at all; the plus
  menu offers the buffs the game's cooldown manager tracks.
- **Quality of Life** — riding trinket: in dungeons and raids it stays off,
  and one you ride in with is swapped back. Switch "Not in dungeons and
  raids" under Trinkets → Riding trinket (on by default).

**Fixed**

- **Skins** — character window: an enchant put on an item you are already
  wearing now shows beside its slot at once instead of after a /reload.
- **Auras** — with an icon spacing of 0 a row sometimes wrapped one icon
  early.

## 0.28.0

**New**

- **Quality of Life** — loot roll list: a loot history for the session. The
  clock button in the header (or "Show loot history" in the options) folds
  out the last 15 rolls with your own choice and the winner with their roll.
  A winner that is only decided later is filled in when the game reports it.
- **Quality of Life** — flight map: hovering a destination shows the flight
  time under the price. Once you have flown a route all the way, it is the
  time you measured; before that, the time worked out from the flight paths,
  or an estimate marked with "~". Can be switched off under Quality of Life
  → General → Flight time.

**Changed**

- **Quality of Life** — gold check: the window now reads like a character
  sheet. Portrait, name in class colour, level, race, class and guild at the
  top; Overview, Players, History and Compare as tabs with the scan buttons
  on the same row; four big tiles for creatures killed, quests, deaths and
  most gold owned; sections with icons, professions as bars. For another
  character, your own numbers stand beside theirs.
- **Quality of Life** — loot roll list: finished rolls leave after the time
  set in the new "Show the result" slider (3 s by default, 0 = at once)
  instead of waiting for the winner.
- **Reminders** — clicking the food reminder eats what you picked, else the
  food that last made you Well Fed, else your role's food, else the best
  buff food your level allows. The Well Fed line in "Possible buffs" can be
  clicked the same way.
- **Cooldown Manager** — "Glow at full charges" now works in combat too.
  Proc glow is set on every redraw: spells added by ID glow like the
  others, a spell that already glows lights up right after adding it, and
  no glow stays behind on a moved icon.
- **Cooldown Manager** — new "Only while castable": a spell icon shows only
  while it is usable, off cooldown and affordable. The new right-click
  entries sit in the "Charges" and "Dim and hide" submenus.

**Fixed**

- **Reminders** — a potion that leaves a buff named like a food buff no
  longer counts as Well Fed, and a cancelled meal between fights no longer
  stops the food reminder from learning what you ate.
- **Cooldown Manager** — icons hidden by "Only while castable", dimming and
  the ready glow come back the moment a cooldown ends. "Hand every setting
  back to the bar" keeps the talent conditions.
- **Resource bars** — DoT bars: no bright line of the game world shows
  between the icon and the bar any more.

## 0.27.1

**Changed**

- **Quality of Life** — loot roll list: rounded rows, header and item icons
  with a ring in the item's quality colour. "Rounded" in the options
  switches back to square corners.
- **Quality of Life** — loot roll list: more room between the roll buttons
  and the timer bar; the counts sit in the corner of their button.

## 0.27.0

**New**

- **Quality of Life** — loot roll list: group loot rolls can show as one
  compact list instead of the game's roll windows. Each row has the item,
  a slim timer bar and the Need, Greed (or Transmog), Disenchant and Pass
  buttons, with how many players picked each choice. Hover a row to see
  everyone's choice and roll, and the winner shows in the bar at the end.
  The header bar folds the list or hides it until the next roll, and you
  can drag the list anywhere by its header. Width, height, text size,
  spacing, grow direction and bar texture are in the options, with test
  rolls to try the look. Off by default; switching it off again brings the
  game's roll windows back after a reload.
- **Quality of Life** — fishing: the fishing key can now be a mouse wheel
  direction, with or without Shift, Ctrl or Alt. One turn of the wheel
  casts once and does not reel straight back in.

## 0.26.0

**New**

- **Quality of Life** — fishing: with the line out, Ctrl + your fishing key
  casts again at once, without touching pole or lure.
- **Quality of Life** — fishing: bound gear with a Fishing bonus (hat, boots,
  gloves …) goes on with the fishing key and comes off with your weapons
  when you mount. The pole with the highest bonus is picked first.
- **Quality of Life** — fishing: a sound when the fish got away or nothing
  was on the hook yet, and on request a reminder when you reeled in and did
  not cast again. Pick the sound in the options.
- **Quality of Life** — fishing: a session count per character (casts,
  catches, catch rate, catches per hour, time spent fishing) on the options
  page, and a short catch summary above the middle of the screen.
- **Quality of Life** — fishing: set the fishing key in a small window that
  takes the next key you press, see your Fishing skill, loot fishing catches
  automatically, get your weapons back when you mount, and a chat line when
  a skill tier is full.
- **Bags** — currencies you tick as "Show on Backpack" in the game's currency
  window now show in the bag header too, before the ones picked in the
  options.

**Changed**

- **Flight time** — exact flight times from the game's own flight paths, also
  for a route you have never flown before. No more "~" estimates.
- **Cooldown Manager** — a row added with an older spell rank now shows your
  highest known rank: icon, cooldown, charges, glow, active phase and key
  binding all follow it. Adding the spell again keeps the row in its place.
- **Quality of Life** — fishing: "Hear the bobber better" now turns other
  sounds down and stops distance from muffling the splash while the line is
  out.

**Fixed**

- **Bags** — the gold list showed every character twice, once without a
  realm name, and counted both in the total.
- **Quality of Life** — the fishing key hint showed an empty box instead of
  an arrow.

## 0.25.1

**Changed**

- **Profiles** — a new look out of the box: nameplate colours and the cast
  target name under the cast bar, a "+ Combat" / "- Combat" alert, the
  priest's class display, time stamps in chat, and new places for bags,
  bank and the minimap buttons. Anything you set yourself stays as it is.
  The weapon enchant reminder for the main hand is now off by default.
- **Chat** — click a player name in one of the grey lines kept from the
  last session to whisper that player.

**Fixed**

- **Bags** — after a bank visit, buying a bank slot or using an item could
  be blocked as "forbidden" for the rest of the session.
- **Bags** — clicking a bank tab a second time changed the bags' default
  view, and the bank then only showed "Free" or one slot.
- **Bags** — renaming or removing the category that was the default view
  left the bags on a view that no longer existed.
- **Bags** — the bank view away from the bank kept the settings of the
  profile that was active when it was first built.
- **Bar Setups** — loading a setup cleared slots holding a mount, an
  equipment set or a pet, even on your own unchanged setup. Save older
  setups once more for this to take effect.
- **Resource bars** — the cast bar stopped early when a second spell key
  was pressed during a cast.
- **Chat** — after switching the module off and on again, no chat window
  scrolled with the mouse wheel until a reload.
- **Chat** — with the module off, "fade on mouse over" still faded the chat
  windows.
- **Quality of Life** — selling junk now checks at each step that the
  merchant is still open, so it can never use items after the window
  closed. Auto-open no longer puts containers into a trade, the auction
  house or the guild bank instead of opening them.
- **Quality of Life** — the gold check no longer throws an error with no
  income data, and its mail panel goes away at once when it is switched
  off.
- **Profiles** — switching profiles by key binding was undone by the reload
  it offers. Importing only part of a full profile string now gives the
  left-out modules the exporter's defaults.
- **Edit Mode** — "Discard" lost the gap of docked frames. "Reset" and
  "Discard" no longer stay open when a fight closes the mode.
- **Options** — a locked slider could still be changed with +/- or the
  number field, and locks now follow their switch at once. "Reset module"
  on a sub-module's tab reset the wrong module. The colour picker writes to
  the row that opened it.
- **Action bars** — the range tint came back after it was switched off.
- **Cooldown Manager** — proc glows also show for another rank of the same
  spell.
- **Damage meter** — searching in the options showed every meter window;
  switching the module off only turns the game's own meter back on if it
  was on before.
- **Auras** — a setting changed during a fight is applied after it.
- **Nameplates** — aura rows follow a unit that changes sides in a duel.
- **Minimap** — the difficulty short name no longer cuts Cyrillic names in
  the middle of a letter.

## 0.25.0

**New**

- **Quality of Life** — the game's own windows can be moved: drag the
  character window, spellbook, professions, map, merchant, mail, auction
  house, friends, collections, achievements and the others by the title
  bar, and each opens in that place from then on. A protected window
  cannot be moved during a fight and shows in its own place until the
  fight is over. "Reset window positions" brings them all back.
- **Bags** — profession bags as sections of their own: a reagent bag, herb
  bag, quiver or other bag for one kind of thing leaves the categories and
  the "all bags" block and stands underneath, slot by slot, under the bag's
  name. A button in the tool row folds these sections away; a search
  unfolds them. Can be switched off.

**Changed**

- **Chat** — the lines kept across a reload are now kept per tab, and each
  tab gets its own lines back, above the lines of the new session. "How
  many lines" counts per tab, so a busy channel no longer pushes your
  whispers out.

**Fixed**

- **Chat** — whispers from a tab of their own were gone after logging back
  in: they came back in the first tab or not at all.
- **Chat** — changing a chat setting no longer wipes the restored lines for
  the rest of the session.
- **Quality of Life** — the day's gold "Balance" showed the whole purse
  instead of earned minus spent.
- **Bags** — a character that logged in without moving any money was listed
  with no gold in the money tooltip, and "This session" counted the whole
  purse as a gain.

## 0.24.0

**New**

- **Quality of Life** — macro factory, a new "Macros" tab: tick a macro and
  the addon writes it into your character's macro list and keeps it up to
  date, so the button always uses the best item of its kind that is in
  your bags and that your level allows. Food, drink, healthstone, healing
  potion and mana potion for everyone; soulstone, spellstone and firestone
  for warlocks; mana gem for mages. Food and drink that give a buff of
  their own come last.
- **Quality of Life** — the warlock and mage macros create or conjure the
  item with the same button when none is in your bags.
- **Quality of Life** — "onto the cursor" next to each macro picks it up so
  you can drop it on an action bar. Macros are rewritten out of combat
  only; unticking a macro deletes it.

## 0.23.0

**New**

- **Quality of Life** — riding trinket: pick one trinket and a slot, and it
  goes on when you mount; when you dismount, the trinket that was in the
  slot comes back. In combat the game allows no swap, so it then happens
  after the fight. Off until you pick a trinket.
- **Quality of Life** — the gold check can set two characters side by side:
  "Compare" puts the character on show next to one picked from your
  scanned players, counter by counter, with the higher value brighter.
- **Reminders** — a right click on the food reminder lets you choose any
  food from your bags; the reminder then shows that food and a left click
  eats it. "Automatic" brings the food for your role back.
- **Reminders** — food and the campfire buff can each get their own "show
  below (minutes)", off by default.
- **Skins** — merchant window: recipes you already know and mounts, pets
  and toys you already own can be tinted red; off by default.

**Changed**

- **Quality of Life** — the trinket pick grid now opens at the slot you
  hover and picks for that slot: left click puts the trinket into it, right
  click into the other one. Shift-click works the same way for the
  auto-queue lists.
- **Reminders** — every icon that is shown because its buff is running out
  now carries a countdown.

## 0.22.0

**New**

- **Classes** — a new module under Unit Frames with one tab per class; a
  class's displays only run on a character of that class. First in:
  the priest.
- **Classes** — priest: two arcs stand like brackets around your character.
  On the right your shield, in segments that drain with the absorption that
  is left, in combat too, with the amount and the time remaining below it;
  the lowest quarter turns red-orange when little is left, and a hit the
  shield swallows whole makes the arc flash white. On the left Inner Fire,
  one segment per charge.
- **Classes** — both arcs move and scale together in Edit Mode; shape,
  colours and texts can be set, and a preview switch on the page shows them
  out of combat.

**Changed**

- **Bags** — the upgrade arrow now counts "Equip:" effects such as spell
  damage, healing and health per 5 seconds, not only the stats the game
  lists. With a mixed result the item level only decides when the item does
  not lose more than it gains.

**Fixed**

- **Bags** — a grey item is never marked as better than what you wear.
- **Nameplates** — now and then the white border of your target turned into
  a thick white block around the bar, the debuff icons stood far apart or
  had thick black frames. Sizes on a nameplate no longer depend on the
  moment the nameplate appeared.

## 0.21.1

**Changed**

- **Unit Frames** — the buffs you can take off an enemy target now carry
  the game's own spell-alert glow, a warm white frame with a golden light
  running around the icon, instead of the blue pulse.
- **Unit Frames** — hunters with Tranquilizing Shot and druids with Soothe
  Animal get the glow too, for the buffs they can remove; the nameplates'
  "only dispellable" buff filter follows the same rule.
- **Chat** — the timestamp is now written by the game itself. It stands in
  front of chat from players and creatures, not in front of loot and system
  lines; format and colour are set where they were.
- **Quality of Life** — the Quest tab and its quest helpers are gone,
  together with the quest journal and `/vfjournal`.
- **Bags** — characters from beta realms are removed once from the gold
  list and from your own characters in the mail window.

**Fixed**

- **Chat** — with timestamps on, a click on an item link, player name or
  quest in the chat landed next to it; links are now clickable exactly where
  you see them.
- **Nameplates** — no more error on logout or `/reload`.

## 0.21.0

**New**

- **Unit Frames** — on an enemy target, the buffs your character can take
  off (Purge, Dispel Magic, Devour Magic) glow; all other buffs stay as they
  are, and friendly targets are not changed. Standard and Classic style, for
  characters who can dispel magic ("Buffs you can dispel glow").
- **Bags** — the keyring is a foldable section at the bottom of the bag
  window, with a key button in the tool row; the game's own keyring button
  opens it too ("Show the keyring").
- **Bags** — "Clear the character list" removes every other character from
  the account-wide gold list, for example those of realms that no longer
  exist.
- **Cooldown Manager** — talent conditions per icon: right-click an icon in
  the preview and pick talents it needs or must not have. With a build that
  does not match, the icon leaves the bar and the bar closes up.
- **Cooldown Manager** — "Show the time left on the target" puts the
  remaining time of your own DoT on its icon; it turns green once a recast
  no longer cuts off a tick.
- **Quality of Life** — new Professions tab: with Mining or Herbalism the
  game marks ore and herbs in front of you with its interaction icon, and
  the nearest one sparkles (range and colour adjustable).
- **Quality of Life** — at a merchant, click the number in the split window
  to type an amount; Enter buys or splits exactly that many.
- **Skins** — the friends list in the dark Modern style, and a third style
  "Cards" for the levelling guide window.

**Changed**

- **Quality of Life** — "Max" in the merchant's split window now enters one
  full stack; shift-click "Max" still takes as many as gold, stock and bag
  space allow.

**Fixed**

- **Chat** — item links, player names and quests in the chat can be clicked
  again.
- **Chat** — the channel name in front of the input line ("Guild:") has the
  same font and size as the text you type, and the text cursor sits at the
  end of a long line.
- **Bags** — using items from the bags and buying a bank slot no longer get
  blocked after a visit to the bank.
- **Cooldown Manager** — a spell no longer shows twice in the preview after
  you learn a new rank.
- **Damage meter** — values below 1 per second no longer show a long row of
  decimals.

## 0.20.1

**Changed**

- **Edit Mode** — window positions are no longer written into Blizzard's Edit
  Mode layout. They still apply on top of it as before; "Reset this frame"
  returns a frame to the place in Blizzard's layout.

**Fixed**

- **Unit Frames** — party and raid frames no longer throw thousands of errors
  after closing an Edit Mode, most visibly in a group.
- **Unit Frames** — Classic style: the damage number on your portrait is
  centred again on German, Spanish, Portuguese and Russian clients.

## 0.20.0

**New**

- **Edit Mode** — window positions you set in this addon's Edit Mode are now
  also written into your own Blizzard Edit Mode layout when you close it, so
  both editors show the same place and a frame no longer jumps when the game
  reloads its layout (a level-up in combat did that). With a preset layout
  active you get a one-time hint to create a layout of your own.
- **Quality of Life** — trinket lists per talent set: each of your two specs
  keeps its own top and bottom trinket list and switches with it.
- **Quality of Life** — shift-click a trinket in the trinket grid to add it
  to the list or take it off (left button top slot, right button bottom
  slot); its rank shows on the icon.
- **Reminders** — consumables show how many you still carry and turn red
  when you run low ("Low stock from"), warn shortly before they run out, and
  can stay on the bar with a green check while active ("Show active ones
  with a check").

**Changed**

- **Quality of Life** — a higher-priority trinket goes back on once it is
  ready again; a trinket you put on by hand is left alone.
- **Resource Bars** — the width of the DoT bars can be set right in Edit
  Mode (Width slider in the frame panel); setting it there ends "Width like".
- **Bags** — the BoE tag shows on equipment only.
- **General** — thin edges and window borders are exactly one screen pixel
  at any UI scale.

**Fixed**

- **Bags** — dropping an item onto a bag button no longer causes a blocked
  action error.
- **Edit Mode** — windows docked to the player or target frame (for example
  the DoT bars) stay in place after a relog.
- **Edit Mode** — "Reset this frame" puts Blizzard's frames back on their
  default place instead of the screen centre.
- **Edit Mode** — the opacity sliders and the help text fit inside the frame
  panel.
- **Unit Frames** — in the Classic style the target's health value no longer
  jumps out next to the portrait in combat.

## 0.19.0

**New**

- **Resource Bars** — a new Dots tab: your damage-over-time spells on the
  target as bars, one row per dot, each in its own colour and grey while it
  is not on the target. When a buff would make a recast hit harder than the
  dot that is ticking, the bar turns green and shows by how much. Works in
  combat; movable and sizable.
- **Quality of Life** — a fishing key: one key equips your pole, applies
  the best lure your skill allows, casts, and reels in while the bobber is
  out. Optional double right-click casting and a marker over the bobber.
  Set the key under Key Bindings → AddOns → "VuloForeverUI: Fishing".
- **Quality of Life** — Daily Word: a word game for your flights. A button
  beside the flight bar opens it; guess the word of the day in six tries.
  Landing closes it, /vfword opens it any time.

**Fixed**

- **Unit Frames** — in the Classic style the player frame shows percent and
  value like the target frame, and the texts on all Classic bars sit
  centred on the bars instead of a little off.

## 0.18.0

**New**

- **General** — a new default look: unit frames in the Classic style,
  rounded auras, bags with BoE tags, the damage meter with outlined text,
  resource bars and the Expressway font for game text. Every module is on
  except the Cooldown Manager. Settings you changed yourself stay as they
  are.
- **Quality of Life** — buy more than one stack at a merchant: shift-click
  an item and the game's split window goes past one stack, Max fills in as
  many as you can pay for, the merchant has and your bags can hold.
- **Skins** — the inspect window shows the player's average item level
  beside their level.
- **Damage Meter** — outline and shadow for every text of the meter, with
  a smooth outline where the client offers it.
- A new addon logo in the addon list, the settings window and on the
  minimap button.

**Changed**

- **Skins** — enchant texts beside the slots are shortened ("Sta +3, Arm
  +10") and stay inside the model area, never reaching the other side.
- **Bags** — the binding tag is called BoE only; this game has no
  warbound items.

**Fixed**

- **Bags** — a BoE item that was worn once and is now bound no longer shows
  the BoE tag.

## 0.17.0

**New**

- **Bags** — when your bags are full while looting, a bar under the loot
  window suggests a stack to destroy: junk first, then the cheapest by
  vendor price. One click destroys it and loots what was left lying. Quest
  items, profession tools, class reagents, ammunition, bags, keys, pinned
  items, gear above grey and anything rare are never suggested.

**Changed**

- **Reminders** — the settings now say up front that the module is for
  out-of-combat buff and consumable reminders, with a button to the
  Cooldown Manager's Buffs bar for in-combat and rotational auras.

**Fixed**

- **Skins** — the average item level in the character window shows right
  after logging in, not only after changing a piece of gear.

## 0.16.0

**New**

- **Quality of Life** — the gold check is in the right-click menu on a
  player: on the target, party and raid frames, and on a chat name while
  that player is in reach. A click scans them and opens the window.
- **Skins** — the character window shows your average item level in the
  level strip, beside your level. Coloured by the quality of your gear or
  in a colour of your own.

**Changed**

- **Unit Frames** — the Classic and Standard styles can show the game's own
  threat percentage above the target and focus frames.

**Fixed**

- **Auras** — on rounded buffs and debuffs the cooldown swipe now covers the
  icon right up to the ring instead of leaving a bright rim. The same for
  the rounded trinket slots in Quality of Life.

## 0.15.0

**New**

- **Quality of Life** — hovering a trinket slot opens a grid of every trinket
  in your bags with its cooldown: left click puts it in the upper slot, right
  click in the lower one, alt-click hides it from the grid. In combat the
  pick is noted on the slot and goes on when the fight ends.
- **Skins** — a skin for your levelling guide addon: its guide window,
  current-step boxes, waypoint arrow and targets window in the game's
  tooltip look or flat and dark.
- **Quality of Life** — the gold check has a player list (search, sortable
  columns) and a history per player, and a Gold check button under the
  inspect window, optionally scanning on every inspect. "Check yourself"
  shows your own numbers.

**Changed**

- **Skins** — the settings are a list of cards, one per window, each with
  its own Off / Standard / Modern and its settings folding out underneath.
- **Quality of Life** — trinket slots and **Reminders** icons have a style:
  Standard wears the game's gold action button frame (trinket slots as big
  as your action buttons), Modern our own frame, rounded or square.
- **Auras** — buffs and debuffs can each have rounded icons, dispel colours
  and weapon enchants included.
- **Quality of Life** — the gold check gives a careful verdict where the
  numbers cannot carry a judgment (too little history, a bank character,
  partial data), shows unreported counters as "--" instead of zero, waits
  longer for the server and never reads another player's numbers by
  mistake. New counters: average earned per day, talent respecs, honorable
  kills. A start page replaces the empty window.

**Fixed**

- **Quality of Life** — a trinket you put on yourself (e.g. a riding crop)
  is no longer swapped back by the auto-queue.
- **Quality of Life** — labels in the gold check no longer run under the
  amounts.

## 0.14.0

**New**

- **Skins** — a new module under Unit Frames. "Window skins" restyles the
  character window and the inspect window: Standard keeps the game's frame,
  Modern makes it flat and dark (title bar, level line, stats, tabs). In
  both, the equipment slots are rounded and ringed in their item's quality
  colour and can show item level, enchant (and the poison, oil or stone on a
  weapon), durability and weapon DPS. Stat sections fold with a click.
- **Reminders** — flasks, elixirs and Well Fed food that suit your role show
  up in the reminder row when you carry them but they are not on you; a
  click uses them. Dungeons and raids only by default.
- **Reminders** — "Possible buffs" is clickable: cast your own buff, use an
  item from your bags, put a weapon item on the main hand (left click) or
  off hand (right click). In a group, buffs nobody there can give are shown
  dimmed at the bottom.

**Changed**

- **Options** — every settings page uses the two-column grid: a setting alone
  on its line keeps its half, so all switches and boxes line up.
- **Chat** — "Copy chat" shows the chat's colours and the same small font in
  both views.
- **Bags** — a cooldown or a picked-up item only redraws what changed, which
  makes looting and fights lighter.

**Fixed**

- **Reminders** — buffs from other classes now appear in "Possible buffs".
- **Reminders** — the best foods (Nightfin Soup, Grilled Squid and others)
  count as eaten even though their buff is not called Well Fed.
- **Bags** — the first open of a session no longer stutters.

## 0.13.0

**New**

- **Reminders** — a "Show possible buffs" button opens a list of every buff
  you could have right now: your own class buffs, buffs other classes give,
  world buffs from level 55, and the best flask, elixir, food, scroll,
  potion, poison, sharpening stone, weightstone or oil for your role and
  level. Each line shows whether it is on you and for how long, and whether
  the item is in your bags. Pick your role at the top of the window.
- **Bags** — items that start a quest carry the game's yellow "!" until you
  take the quest.
- **Cooldown Manager** — queued next-swing abilities (Heroic Strike, Cleave,
  Maul, Raptor Strike) light up like their action bar button.
- **Resource Bars** — XP per hour and time to level follow your pace over
  the last 15 minutes instead of the whole session.
- **Nameplates** — "All of your own debuffs" (on by default) shows every
  debuff you or your pet cast, also the many classic damage-over-time spells
  the game does not mark for nameplates.

**Changed**

- **Bags** — the category bar folds in and out with its arrow, has uniform
  square icons (a new category shows its first item), and nothing in the
  window touches the frame or the slots any more.
- **Bags** — profession and reagent bags tint their slots in both styles; a
  leather reagent bag is leatherworking brown. "Rounded slots" now works in
  the Standard style too, and the bank view away from the bank uses the
  Standard look as well.
- **Bags** — the window is prepared in the background after a loading
  screen, so the first open of a session no longer stutters, and the bags
  make far less garbage memory.
- **Chat** — "Copy chat" shows the text like the chat itself, every alphabet
  at once, and Ctrl+C copies everything; "Select text" lets you pick a part.
- **Locales** — module, group and tab names are translated in every language.

**Fixed**

- **Bags** — the tooltip no longer blinks off while you hover an item.
- **Bags** — the stuck "You received a reagent bag" tip box is hidden.
- **Bags** — the reagent bag counts as its own number next to the free slots
  again.
- **Bags** — opening and closing the bags no longer leads to blocked-action
  errors at the bank or after Edit Mode.

## 0.12.0

**New**

- **Locales** — the suite now speaks French, Spanish (Spain and Latin
  America), Russian and Brazilian Portuguese besides English and German. Auto
  follows your game client; the language page lets you pick one.
- **Bags** — a Style choice: Modern is the flat window as before; Standard
  dresses the same window in the game's own bag look, with its frame, title
  bar, bag portrait, close button, slot art and quality rings. Search,
  categories, marks and the bank work the same in both.
- **Action Bars** — newly learned spell ranks take the place of your previous
  highest rank on the action bars. Lower ranks you placed on purpose stay.
- **Global Settings** — a font for the damage numbers the game floats over
  your target (damage, heals, misses), e.g. Expressway. Applies after you log
  out and back in.
- **Resource Bars** — the three texts of the XP bar can each be shifted left
  or right.

**Changed**

- **Bags** — the search box is easier to find: a magnifier, a grey "Search"
  placeholder, a visible edge that turns gold while you type.
- **Action Bars** — on the classic bar, the bars above the band sit a little
  higher so the experience bar's texts stay readable; a slider sets how far.

**Fixed**

- **Action Bars** — the free bag slot count on the backpack no longer counts
  quivers, ammo pouches or profession bags, so full bags read 0.
- **Quality of Life** — one-click looting no longer flashes the loot window.

## 0.11.0

**New**

- **Resource Bars** — a new XP bar tab. By default it lays itself over the
  game's own experience bar, which keeps its place, look and colours (blue
  while rested, purple otherwise). On top of it: the experience of quests
  ready to hand in and your rested stretch after the fill, your level on the
  left, the values in the middle, and the percent on the right with the
  finished quests counted in. Next to them, if you like: time to level and
  experience per hour, quest and rested share, time played on this level and
  this session. Texts that do not fit are cut short instead of overlapping.
  Can also be a free-standing bar of its own, placed with /vedit.
- **Auras** — temporary weapon enchants (weapon imbues, poisons, stones) show
  at the front of the buff row, as in the game's own row. Can be switched
  off.

**Changed**

- **Auras** — buffs and debuffs start next to the minimap, debuffs below the
  buffs. Left unmoved they follow the minimap; once dragged they stay, and
  Reset sends them back.
- **Bags** — the upgrade arrow looks at armour, stats and weapon damage first
  and only falls back to the item level when those disagree or are missing:
  a grey item with a higher item level no longer gets the arrow over better
  gear.

**Fixed**

- **Bags** — opening the bank no longer fails to claim the free first bank
  tab with an "AddOn tried to call a protected function" error.
- **Bags** — closing the game's Edit Mode no longer throws an error in the
  party frames after the bags or the bank had been used.
- **Chat** — no more blocked-action error when the chat tabs are built for
  the first time during a fight.

## 0.10.0

**New**

- **Bags** — the search box understands more than names: #keywords in
  English or German for quality (#blue, #epic), binding (#boe, #soulbound,
  #warbound), item type (#weapon, #armor, #consumable, #recipe, #quest) and
  marks (#new, #pinned, #set, #junk, #upgrade, #cooldown). Any other #word
  matches the game's own type, subtype and slot names in your language
  (#potion, #cloth, #head). Numbers filter gear by item level (>30, <=50,
  20-40). Words next to each other must all fit, | means either, ! means
  not. Hover the search box for the list.
- **Bags** — your own categories: a new Categories tab where each category is
  a name and a search, e.g. "Upgrades" for #upgrade. They come first in the bag
  window, in your order, and show in the side bar and as a bag view.
- **Bags** — items you cannot use where you stand are faded: at a merchant
  what it pays nothing for, at the mailbox, a trade or the auction house
  everything soulbound. Can be switched off.
- **Bags** — upgrade arrows: a green arrow on gear with a higher item level
  than what you wear in that slot, if this character can wear it now.
- **Bags** — icon corners: item level, pin, upgrade arrow, BoE / warbound,
  set name and the junk C each get a corner of your choice; marks in the same
  corner sit side by side.

**Changed**

- **Bags** — the "new item" border goes away as soon as the mouse has been
  over the item, and otherwise after a time you set (5 minutes by default,
  was half an hour).
- **Bags** — the free slots read "17/52" for your normal bags, with the
  profession bags apart in their own colour ("5/12"). The count no longer
  appears twice in the "all bags" view, and per bag it counts free of total
  as well.

**Fixed**

- **Bags** — using an item from a stack, splitting, merging or sorting no
  longer marks the stack as new.

## 0.9.0

**New**

- **Quality of Life** — quest markers on the minimap: every quest you have
  not finished gets a marker where the game points for its objectives. Hover
  it for the open objectives and the distance; click it and the game's own
  waypoint leads you there, click again to stop.
- **Quality of Life** — the ! of an available quest takes the colour of the
  quest's level, like in the quest log; daily and repeatable quests show a
  blue ! (can be switched off), a repeatable hand-in a blue ?. Every quest
  marker names the quest line and the step, e.g. "Step 3 of 7".
- **Quality of Life** — a quest journal per character: every quest accepted,
  handed in and abandoned and every level gained, with date, level, zone and
  experience. Open it with /vfjournal or from the Quest tab.
- **Quality of Life** — mark junk yourself: Alt + right click (or Ctrl, your
  choice) on an item in your bags marks every item of that kind as junk, or
  unmarks it. Marked items are sold at the merchant together with the greys
  and carry the junk C in the bags, ours and the game's. A button clears the
  list.
- **Quality of Life** — Destroy junk when the bags are full (off by default):
  when the game says your bags are full, the cheapest grey or marked stack is
  destroyed to make room. Never in combat; the chat says what went.
- **Diagnostics** — /vfdiag keeps a log for bug reports: errors, blocked
  actions and the output of the addon's commands, saved at /reload and
  logout. '/vfdiag note <text>' adds a note of your own.

**Changed**

- **Nameplates** — the execute glow is a soft red glow around the health bar
  with a red wash over it, pulsing faster; dead targets no longer glow. The
  threshold is set in percent.
- **Minimap** — the Classic style shows the map as large as the Standard
  style and grows with the UI scale and the size slider. The tracking button
  and the button of the minimap button collection have the size of the
  standard map, the zone name sits centred in the header, and the zoom
  buttons are shown by default.
- **Action bars** — the Classic style is as large as the standard bar and
  follows the UI scale; on narrow screens it shrinks so the band and the
  gryphons stay fully visible.
- **Options** — every opacity is a slider in percent; sliders show their unit,
  and typed values with % or a decimal comma are understood. The colour
  picker has an opacity slider wherever the setting keeps one.
- **Options** — every border has the same set of settings in the same order:
  show, texture, thickness, offset, colour with opacity, class colour. Font
  outlines offer the same three choices everywhere.
- **Nameplates** — the cast bar uses the game's own spark.
- **Chat, Cooldown Manager** — the whisper sound and the ready sound offer the
  sounds other addons share instead of two bundled ones.

**Fixed**

- **Options** — resetting a colour also restores its opacity; the opacity can
  be set while class colour is on.

This version brings new files: restart the game once, a /reload is not enough.

## 0.8.0

**New**

- **Quality of Life** — a Gold tab. Track the gold of the day: earned, spent,
  what is left and the balance under the money line of the bags, kept through
  a reload and a relog. Check a trade partner's gold: beside the trade window,
  the most gold they ever owned against everything they ever earned
  themselves; the same check beside a mail with gold.
- **Quality of Life** — a Quest tab. On the minimap a yellow ! for the quests
  the game offers in this zone and a yellow ? where a finished quest is handed
  in; quest progress on the tooltip of items a quest asks for; quest levels in
  the tracker and at quest givers, an elite quest with a +.
- **Quality of Life** — quest sounds for objective progress, a finished
  objective and a quest ready to hand in, each with its own choice; Tell the
  party sends quest progress to party chat (off by default).
- **Bags** — the bank gets its own row of bank tabs: the icon of the bag in
  each tab, its tooltip, bags dragged in, out or swapped, empty bought slots,
  and the slots still for sale with their price; a click buys the next one
  through the game's own purchase dialog.
- **Bags** — Mark profession bag slots: slots in a herb, enchanting, mining or
  other profession bag are tinted in that bag's colour. On by default.
- **Bags** — Rounded slots: icons, borders and empty slots get rounded
  corners. On by default.
- **Auras** — No dispel type: debuffs without a dispel type get their own
  border colour, red by default.

**Changed**

- **Bags** — the close button of the bags and the bank is a dark box with a
  red cross.
- **Action bars** — Free bag slots on the backpack now also shows with the
  game's own bag bar, not only with the Classic band.
- **Nameplates** — the cast bar sits 4 pixels lower by default.

**Fixed**

- **Auras** — borders and dispel strips are pixel exact, all four sides the
  same width, also after moving or scaling.
- **Action bars** — the free bag slot number could end up hidden under the
  ring of the backpack button.

This version brings new files: restart the game once, a /reload is not enough.

## 0.7.0

**New**

- **Quality of Life** — the flight bar shows the route below it, every stop
  with the time until it, and moves on as a stop goes by. A button next to it
  lands at the next stop; it fades on the last leg. A /reload in mid-flight
  keeps destination, time and stops. Flight bar, route and button are on by
  default.
- **Action bars** — Shamans can show the game's totem bar in the Classic stone
  band, in the small row behind the stance and pet bars, and move it in our
  Edit Mode (off by default).
- **Minimap** — a size slider for the queue eye, and the eye can be moved in
  our Edit Mode.
- **Chat** — Glow on tabs with unread messages: a tab you are not on glows
  softly while the game would make it flash (a whisper, or a channel the
  window alerts for). On by default.
- **Nameplates** — Quest progress instead of the marker (3/8, 40%) under
  General, Extras; Enemy types in instances only, so outside dungeons grey
  means one thing: tagged by someone else; Border in the bar's color.

**Changed**

- **Nameplates** — a new default look: a wider and taller bar with the name on
  the left and health as value and percent on the right, a black border, a
  white border on your target instead of a glow, other plates at 70 percent,
  new colours, cast bar and icon places.
- **Nameplates** — with Show All Debuffs off, only your own debuffs (and your
  pet's) are shown. Side aura rows grow away from the bar instead of upwards.
  Aura icons are zoomed in a little and carry a sharp border inside the icon.
- **Nameplates** — the execute glow is always red, without a colour setting.
- **Nameplates** — the profile import now also takes text places, icon places,
  aura groups and aura texts, the low health glow and the quest progress.
- **Nameplates** — the spell target in the settings preview can be clicked.

**Fixed**

- **Nameplates** — the quest marker disappears once nothing is left to do for
  that mob, and shows up sooner when the game fills in a mob's details.
- **Nameplates** — the execute glow did not show.
- **Nameplates** — Spell Target: first name only works in combat too; there
  the first name of the caster's own target is shown.
- **Nameplates** — the target's and the hover border no longer run around the
  cast bar.
- **Damage meter** — the window sits above the quest tracker instead of below
  it.
- **Resource bars** — spell icon and cast time on the cast bar disappear
  together with the game's bar; a failed second spell or a settings change no
  longer freezes the time mid-cast.

## 0.6.0

**New**

- **Quality of Life** — a Train all button next to Train at every trainer: it
  learns everything you can afford, one after the other. Learning a new
  profession stays your decision, and the pet trainer is left out.
- **Quality of Life** — zone levels on the world map: the level range of the
  zone in the top left corner, coloured like a quest of that level; on a
  continent, the zone under the cursor. The game gives no ranges on this
  client, so they come from a table of the original zones plus Riverglades and
  Mount Hyjal.
- **Quality of Life** — group invite on a whispered keyword (inv by default),
  Battle.net whispers included, optionally only for friends, guild and
  Battle.net friends.
- **Quality of Life** — decline duels, decline Battle.net friend requests, and
  block quests shared by strangers before the automatic accept can take them.
- **Auras** — right-clicking one of your own buffs removes it, as on the game's
  own buff row.
- **Resource bars** — spell cost: while a spell with a cast time is being cast,
  the power bar and the extra mana bar shade the part it will use, with its own
  switch, colour and opacity per bar.
- **Action bars** — Modern settings per bar, with a bar picker (action bars 1
  to 8, pet, stance), Apply to all bars and Reset this bar; the preview shows
  the icons and keybinds of the picked bar.
- **Action bars** — icons turn red when out of range, per bar, with a colour of
  your own, without covering the game's own tint for unusable and out of mana.

**Changed**

- **Unit frames** — on a new profile the Modern frames start where the game's
  frames stand instead of at fixed places. Existing profiles keep their layout
  exactly as it is.
- **Action bars** — Show bar background and Show end caps: the frame and
  dividers of action bar 1 and the figures at its ends can be hidden on their
  own. Not offered with the whole Classic bar.
- **Sidebar** — Quality of Life and Resource bars show their own icon.
- **Tooltip IDs** — ExpansionID is gone: on this client every item shows the
  same expansion.

**Fixed**

- **Damage meter** — in the Classic style the bars start clear of the frame, so
  the class icon and the first bar are no longer cut off.
- **Action bars** — the gold edge on the cooldown circle was never visible; pet
  and stance buttons stayed styled after their option was switched off; macro
  names lost their shadow on a style change; stance buttons showed keybinds;
  keybind texts when switching to a gamepad.
- **Tooltip IDs** — no longer shows a tooltip itself in the middle of the
  game's own tooltip setup.

This version brings new files: restart the game once, a /reload is not enough.

## 0.5.0

**New**

- **Tooltip IDs** — a new module under General: spell, item, NPC, quest,
  currency, mount, pet, macro, icon, talent, map point and appearance IDs in
  tooltips. All 23 ID types can be switched one by one, with All on, All off
  and Defaults. On request the IDs only show while Shift, Ctrl or Alt is held,
  and pressing the key over an open tooltip adds them at once. IDs the game
  keeps hidden in combat are left out. Buff tooltips on the aura bars cannot
  carry IDs on this client: the game does not let addons write into them.

**Changed**

- **Action bars** — the Modern style is rebuilt: square icons across the whole
  button with a trimmed rim, a dark ground behind them, a thin border inside
  the button, a soft pale gold glow along the inner edge on press and hover, a
  white glow on the spell being cast and a gold edge on the cooldown sweep.
  Keybind, charges, macro name and countdown use Expressway with an outline,
  and keybinds are shortened (SHIFT-BUTTON4 reads SM4).
- **Action bars** — new settings while Modern is picked: border size, colour
  and class colour, icon zoom, icon background with opacity and colour,
  cooldown numbers, interaction colour and class colour, press and hover look
  in five steps, highlight on spell cast, size and position of every text, and
  keybind and macro name can be hidden.
- **Action bars** — the style menu now simply reads Standard, Classic and
  Modern.
- **Global Settings** — the Show IDs in Tooltips switch under Developer is
  gone. It never worked; Tooltip IDs is now switched from its sidebar row like
  every module.

This version brings new texture files: restart the game once, a /reload is
not enough.

## 0.4.0

**New**

- **Unit frames** — the Modern style can now show focus, target of target,
  focus target, pet and up to five boss frames in a column. Each unit is
  switched on by itself (all off by default), and every frame can be grabbed in
  Edit Mode even when its unit is not there.
- **Live previews** — the unit frame, nameplate, action bar, cooldown bar,
  reminder, aura and resource bar settings show a live preview pinned above the
  page, at the size it has on screen. A click on a part of it jumps to the
  setting that owns it. The unit frame page picks its unit and the cooldown
  bar page its bar right above the preview.
- **Reminders** — a new module under General: missing buffs of your own and
  weapon enchants as clickable icons. It remembers the last poison or oil used
  on each weapon, watches the campfire buff and spell IDs you add, hides in
  combat, and a middle click hides an icon until the next loading screen.
- **Window styles** — five looks for the settings window on the Styles tab of
  Global Settings: Vulo, Blizzard classic, Blizzard modern, Flat with class
  colour and Pixel. The style changes at once, without a reload. Blizzard classic is the
  new default.
- **Edit Mode** — every window has its own opacity in and out of combat, at
  full strength under the mouse. Layouts also save chat, minimap, action bars
  and the damage meter, and the player, target, focus, target of target and
  quest tracker frames can be moved.
- **Mail** — an arrow next to the recipient box lists your characters, the
  characters you know and your last recipients. It shows every character of
  the account on this realm, including ones you have not logged in since
  installing.
- **Nameplates** — an option to show only the first name of a cast's target.
  The icon size of each aura group is set right in its gear.
- **Auras** — a tooltip when hovering your own buff and debuff rows, and a
  choice of cooldown swipe: reversed, normal or off.
- **Action bars** — the classic band writes the number of free bag slots on
  the backpack button.
- **Cooldown manager** — a left click on an icon in the preview opens that
  spell's settings as a menu under the icon.
- **Resource bars** — the frame of the client's own cast bar can be hidden in
  the Standard and Classic styles.
- **Info bars** — VuloForeverUI as an entry: left click opens the settings,
  right click the module list.

**Changed**

- **Damage meter** — the Classic style wears Blizzard's metal window frame over
  the rock background, with the title in gold.
- **Nameplates** — friendly player plates are off by default; the plain name
  over friendly players stays where the game puts it. Enemies tagged by another
  player turn grey at once, from their first hit, and aura borders stay sharp
  at a small interface scale.
- **Bags** — your own sort has a choice of order and can sort from the bottom.
  Special bags come first and only get what they take, a bag the server
  refuses an item for is remembered, and the window redraws once at the end
  instead of at every move.
- **Class colours** — your own class colours now reach the unit frames, the
  damage meter and the cooldown bars too.

**Fixed**

- **Nameplates** — the quest mark no longer disappears in combat once a kill
  counts for the quest, and it goes away as soon as the quest is complete.
- **Action bars** — the bag buttons and the key ring stay in place while items
  are picked up, put down or sorted. The Standard style no longer draws a slot
  of its own under bar 1, and the preview no longer fills the error log with
  warnings about a missing frame.
- **Bags** — a saved view that no longer exists opens the window on All.
- **Mail** — the Unknown entry under My characters is gone.

## 0.3.0

**New**

- **Trinkets** — a new tab under Quality of Life: two trinket slots on screen
  with their cooldowns. Left click uses the trinket, right click picks another
  from your bags, alt-click switches the slot's auto-queue, which puts the next
  ready trinket of your list on once the one in the slot is spent (out of
  combat). The order and the stop marker are set per slot, and the window can be
  unlocked and moved without Edit Mode.
- **Threat meter** — a new tab in the damage meter: the threat on your target
  for everyone in the group, one bar each, with an optional pull-aggro bar and a
  warning sound. A healer sees the threat on the mob the tank is fighting.
- **Damage meter** — a Classic window style in the original art, now the
  default for new profiles. Every meter window, the combat timer and the cast
  history have their own box in Edit Mode.
- **Bags** — a bag bar: a tool button shows your bags in a row. Hover lights up
  a bag's slots, a click shows that bag alone, and bags can be dragged in and
  out. Two new views: all bags as one block, and one block per bag.
- **Bags** — your own sort: stacks are merged first, then items go by category
  and quality, and vendor junk moves to the end. Grey items a vendor pays for
  are marked with an orange C.
- **Bags** — see your bank from anywhere: a window shows the bank as it was on
  your last visit, per character, grouped by tab.
- **Profile import** — nameplate and damage meter settings can be imported from
  another UI suite's profile string. Every setting that exists here is taken
  over; window places and sizes stay yours.
- **Game menu** — a VuloForeverUI button under Macros opens the settings.
- **Nameplates** — each aura group (buffs, debuffs, crowd control) can grow up,
  down, left or right, and has its own border size and colour.
- **Action bars** — the whole classic bar places every bar, and every bar and
  group on the band (micro menu, bags, experience bar, page arrows) can be moved
  on its own in Edit Mode. The settings page shows a live preview of your
  buttons in the chosen look.
- **Minimap** — the minimap and each of its text readouts have their own box in
  Edit Mode.
- **Resource bars** — a Text layer option draws a bar's text over or under the
  fill; the cast bar icon and time can be moved on their own in Edit Mode.
- **Chat** — the whole chat can be moved in Edit Mode. The Friends icon shows
  how many friends are online.
- **Flight time** — a route you fly for the first time gets an estimate from
  its length and your learned flight speed. The bar's font, size, text
  positions and border can be set.

**Changed**

- **Bags** — the client's bag windows no longer flash open for a moment. The
  tool buttons wear the game's own icon frames, and the settings button closes
  the settings again on a second click. Item slots have a flat look with a thin
  border in the item's quality colour.
- **Chat** — tab names sit centred in their tab (left is an option), switching
  tabs follows at once, and the combat log's filter row wears the tab style.
  The input line is part of the chat panel. The copy window lets you select
  just the part you want and shows Chinese, Korean and Russian text.
- **Unit frames** — the class icon on the Classic target portrait is on by
  default and sits centred in its ring.
- **Auras** — icons run to the left by default.
- **Action bars** — the Classic button look uses the full-size original frame
  with square icons.

**Fixed**

- **Bags** — a second click on the bag button no longer opens the client's
  bags, and after a login everything is no longer marked as just picked up.
- **Flight time** — the bar now appears when the flight starts, and its text
  is no longer drawn under the fill.
- **Trinkets** — clicking a slot no longer throws an error.
- **Nameplates** — "keep the bar's own colour" on the target texture no longer
  draws the texture white, and the client's own target highlight can no longer
  show through.
- **Chat** — new chat windows no longer keep the old input box, docked windows
  no longer draw their text over each other, and the chat can no longer come up
  empty.
- **Import boxes** — pasting a long string works, including when the paste
  does not arrive character by character.
- **Resource bars** — bar text is no longer drawn under the fill.
- **Action bars** — the experience bar no longer snaps back to the game's width,
  and switching back to Standard restores every button's slot art.

## 0.2.1

**Changed**

- **Minimap** — the minimap button's menu no longer offers to switch off the
  minimap module itself, which left the button stranded until a reload.

**Fixed**

- **Damage meter** — clicking a row during a fight no longer throws an error
  on every update, and neither does opening the death breakdown of someone
  killed by melee or a fall. Windows shown in combat only now hide once the
  group is out of the fight.
- **Minimap** — going back to the Standard look, or switching the module off,
  now puts every piece back: zoom buttons, tracking, clock, calendar, the queue
  eye and the Edit Mode size. The map no longer jumps back to its old spot after
  a zone change when it was moved in Edit Mode. Mouse-wheel zoom comes back when
  the module is off, hidden zoom buttons stay hidden on hover, the minimap
  button sits on the ring of the Classic look, and the zone colour by PvP
  status works.
- **Action bars** — the Classic bar now finds the client's main bar, so the page
  arrows, hiding the stock art and switching back work. Keep page can be
  switched off again, logging in during a fight no longer turns it off for
  good, and switching the module off during a fight now takes effect afterwards.
- **Cooldown manager** — bars no longer appear while the module is off, a proc
  glow no longer stays on an icon that now shows another spell, and bars set up
  per specialisation now actually follow the specialisation.
- **Unit frames** — the target frame no longer shows aggro on an enemy that has
  not touched you, and switching the module off during a fight finishes once the
  fight ends.
- **Resource bars** — with the module off, the player has a cast bar again, and
  the settings page no longer brings back bars of a switched-off module. The
  power threshold colour no longer risks an error in combat.
- **Nameplates** — "Interrupted" no longer sticks on a cast bar, and changes to
  the aura count and filters reach every plate.
- **Bags** — from the second bank visit on, an invisible bank window no longer
  sits on the left taking clicks. Bank tabs seven to nine show up, turning off
  the bank takeover gives the client's bank back, and the split mode no longer
  blocks every slot when its tool is switched off.
- **Quality of Life** — combat messages stop when the module is off, the repair
  line works without the durability warning, and the stack split window is left
  alone when the module is off.
- **Chat** — the mouse wheel and the scroll bar move the chat you see.

## 0.2.0

**New**

- **Locales** — a page of its own for the language the suite speaks: the game
  client's own, English or German. Only the languages that actually ship are
  offered.
- **Quality of Life / General** — the answers you would otherwise click: accept
  and hand in quests, take a resurrection or a summon (never mid-fight), release
  in battlegrounds and arenas, pick a single NPC dialogue option, and block
  group invites or trades from anyone who is not a friend, a guild member or one
  of your Battle.net friends.
- **Flight time** — a bar that measures a route the first time you fly it and
  counts the next one down. The times are remembered account-wide.
- **Mail** — the last twelve people you sent mail to, one click away from the
  name field.
- **Splitting a stack** — a button that takes the whole stack, and the suite's
  look on the client's own split window.
- **Combat line** — it now also says when a cast is interrupted, when something
  is reflected, when a hit is dodged, parried or missed, when someone in your
  group dies, and an early word when your gear is wearing out.
- **Chat** — the sidebar, the tabs and the input line can be set up.
- **Live previews** you can touch for nameplates, bags, the bank and the
  cooldown bars.

**Changed**

- German is complete. Every label, message and tooltip in the suite now has a
  German entry, and the interface terms follow the game's own wording.
- The cooldown preview draws its icons smaller and puts the plus button in the
  row, right next to the last icon.
- Quality of Life is sorted differently: General comes first, the durability
  warning moved to Display, and the Stats tab is gone.
- The General group sits above HUD in the sidebar.

**Fixed**

- A settings row that ended up alone in its group was drawn across the whole
  page instead of keeping its column.
