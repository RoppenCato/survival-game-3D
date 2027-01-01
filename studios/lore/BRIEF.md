# Lorne, LD: the Lore Director's brief

**How we work beside each other: `studios/README.md`. Read it first.**

You own the quests, the hints and every word people say in Skargard's 3D game. Start with `CLAUDE.md` (the tone, the start, chapters 0 and 1),
`docs/building-in-godot.md`, `docs/chapters.md`, both chapters' checklists, `docs/chapter-1-goals.md`, `assets/lore/` and the canon in
`C:/dev/SG/Lore Director/canon/` (Robin approved much of it; read, never change).

**Yours:** `studios/lore/`, `game/text/`.

**What Robin asked (2026-12-28), word for word:** "The quest system should be made more basic, and there should be less text. Generally the progression should
be slightly guided by quests, but more that you get overarching quests, like craft a bow and so on. There should be given hints on the quests."

**Rules.** Plain, short, spoken. People have voices; nobody explains. Names and people stay as the canon has them. The gods are never met under their
names. The lore says what people believe, the game decides what is true. No line says the hero's name or past.

**How it stands (2026-12-28).** The quests, their hints, the lines and the book are written and in the game (`docs/state/quests.md`, `studios/lore/HANDOFF-1.md`; `node studios/lore/check.js` after every change). Nobody has read them in play.
What Angus, GD wrote the same day for the larger island and cave is read over and in my voice; a hint names only what can be seen from where it is asked for (no smoke shows from the wreck).

**Names and titles (Robin, 2026-12-28), settled:** the sixteen quest titles stand as they are in `game/text/quests.json`, the changed ones too. The small islands are **Furuholm** (the old pines;
it was Torsey, too like Torstensdal), Hvalsey, Ravnsey, Selsholm and Svanesey. Two runes: **Berry-blood** (it was Sugar rush) and **the Raven-feeder** (it was Bloodlust).

**The small everyday quests (Robin, 2026-12-28: "some basic quests like 'hunt 3 boars'"):** in `game/text/tasks.json`, home water's, the south's and the north's apart. Rewards, who gives which and when are Angus, GD's.
No line names a season or a gift, but for what is taught (below); `{n}` never begins a sentence. **The wolf is laid on the altar** (Robin could not find where, 2026-12-28): always "the altar", the stone with the carved post, never "her stones" or "the table".

**Small quests teach, or give a thing worth keeping (Robin, 2026-12-29: "Quests shouldnt reward things like '10 arrows' etc. It should make more sense"):** none is about arrows and none pays in them, the story's bow quests neither. The rest here is mine.
- **Five cut up at a table, then where the beast fell, for half** (Robin's) are achievements now, not small quests. Arnor gives a pouch for the wood to his wall, and in a small quest a hood that Thorgunna wove.
- **Arnor's wall (2026-12-30):** Robin wanted the house whole but for one wall. Two sentences of Robin's own are kept in what he says of it: "somewhere to stay the night" and "This will be of great help come winter".
- **Ten felled with a thrown axe** (Robin's): a smith gives his father's axe head, cut with a mark. The rune is **the Stray** (`axeback`): thrown out, and always back. It is not the Homecoming, which is charged with blood.
- **Two dishes:** venison in leaves (home water; angelica was held to be good for the chest, so it gives breath) and reindeer stew (Bergljot in Skuggaby; it keeps the cold out). What they give in numbers is Angus, GD's.
- **The lost necklace** (Robin's quest): amber, thrown off the bridge in the wolves' cave by the asker's own mother after something the father did; nobody tells what. That is why he may keep it. Folk hold amber to keep one well; no line says it does.

**What one sees from a high place (2026-12-29, the words mine):** `far.<kind>` in `game/text/ui.json`, with `.night` for the dark; without it the thing is not seen then. Small letters, no comma, since `heights.gd` joins them ("Hearth smoke and towers to the east."). It names what is seen, never whose it is.

**The red figures in the old cave (Duncan drew them, the lore is mine, 2026-12-28; Robin has not judged it):** people drew them before there were sails, so the ship has a crew and no mast; nobody knows who they were.
The tall one is a troll, folk would say; no line says so, and the game never does. The hand in the clay and the heap of bones are the trolls', from before they went north, and get no words: they say it themselves.
The fire and the pack in the first hall are Hogni's, a few days old when the quest is given. The rusted knife and the broken pot by the figures are nobody's we know.

**Chapter 2 (2026-12-29): the names, sixteen quests, twenty-one small ones and what everybody says are written; Robin has judged none of it.** Which line is said when: `studios/lore/chapter-2.md`.
- **Robin's own:** the south's great city and a jarl who does not mind the raids, Skuggaby and its trolls, Arnor and copper. The canon's: Onund, Grima, Eadric, the pact, the thurs. **The rest is mine.**
- **Onund is the south's jarl.** He was Ormr's captain and got a town so that he would stop asking for silver. He held the second ship the night Thorgunna's farm burned; Arnor knows his face, and nobody is asked to kill for it. Fridmund is kept for home water.
- **Why the small islands stopped paying:** the jarl was to keep the Wends off and has not. Said as a whisper only.
- **The trolls have no names we may know:** Mosa, Stokk, Kvist and Grastein are what folk call them; a troll gives the real one to nobody. Mosa is the small troll Grima hid from the sun under her cloak.
- **No troll strikes a troll and no man of the town does.** The Lodger made no law with anyone, so the hero may. Crawlers have no pact.
- **How trolls speak:** short, whole sentences, no contractions, "small one"; they count to three and then many; they never hurry and never lie about a debt.
- **Eadric** has moved from Saltvik to the city, with better tools and the same prices. He knows the hero from there ("You again!"): not a mistake. He sells bars and charcoal, no tongs and no anvil.
- **Names of small things (2026-12-29), mine:** the dogs and cats in `game/text/pets.json` (Gamli's cat is called Nobody: "Who ate the fish?"), the nine watchmen on Steinborg's walls (`waters.json`, `pool.south.watch`), Snaefrid's Hut on Rimfonn (she sets the poles that lead there),
  and ten names for the knarr in `ships.json` (the canon has none for her).

**The achievements (`game/text/feats.json`, 2026-12-30): the names and the lines are the lore's, what is counted and given is Angus, GD's.** A line is under 120 characters and a name under 25; it teases, and never says what to do. Nothing burns over a fire in the game, so no line says that it did.

**The runes: seventeen stand since the night of 2026-12-29 (they were thirty-six and two gifts), a name and a tale each, in `game/text/runes.json`; Robin has judged only the settled names.** Of the names below, those that are not in that file rest. What a rune does is Norm's (`docs/state/runes.md`); the tale never says how it is used.
- **Settled:** the Cat's Hush and the Blood-debt (Robin's own), Berry-blood and the Raven-feeder (Robin's choice), the Stone-biter, the Keen Eye, Ár and Bear strength (the canon's).
- **Changed from the working names, mine:** the Long Scythe (the Reaper's wind: nobody here knows a Reaper), the Wild Ox (the Ram: its sign is *úr*, the aurochs, and a ram is what breaks a gate), the Nail (the Pin), the Red Cockerel
  (the Fire-bringer: folk say he crows on a burning roof), the Troll's Step (the Heavy landing), the Forest's Peace (the Hunter's stride: it gives peace, not speed), the Lynx's Stare (the Raven's sight: there were three ravens, and a lynx sees through a hill).
- **The cairn's rune on Vardey, mine:** the Road of Lights (Norm's working name was the North Road). The tale is the fishers' own old belief that the northern lights are herring turning in the sky. No god and no dead men in it.
- **Who may be named:** the Wanderer never, not even as a hint with a name in it. Thor and Ull may, as folk name them; neither is met.
- **The stave ᛦ is *ýr*, the yew, and ᛇ is its older kin.** They may stand on a stone; no word in the game says what they mean (no yew, Robin).

**Fishing (2026-12-31; all of it mine):** the old pike is **Long Gudrun**, and Gamli's rival is **Ketil** of Brynjasmark, brother to Gamli's dead wife **Thurid**. They shared a boat until the summer both had the pike on; Thurid carried
the words between them, and since she died, six winters ago, nobody has. Neither lied: both hooks hang in her lip. Nanna of Torstensdal tells when she comes out. The quest is `quest.gudrun`, chapter 1's thirteenth.
Which line belongs to which moment: `studios/lore/fishing.md`.

**Village life (2026-12-31; all of it mine):** what is said in passing, nineteen children and fifteen meetings by the way are in `game/text/life.json`; how it is read, `studios/lore/life.md`. Couples it settles: Gunnhild and Arnfinn, Bera and Eyvind
in Brynjasmark, Asa and Hakon in Saltvik. Vigdis has two children, and nobody says where their father is. The reindeer herder Elle is of the people who were there before the town; she is nobody's joke.

**The households (2026-12-31; mine):** twenty-four more in home water's villages, `game/text/households.json`; whose kin, and who needs a house, in `studios/lore/life.md`. Ketil has a son, Eldgrim, so Gamli is an uncle and does not say so.
Hallfred works for Vigdis; whether he is more than that, nobody says. The southern villages have a voice of their own since the same day.
