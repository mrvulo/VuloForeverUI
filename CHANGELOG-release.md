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
