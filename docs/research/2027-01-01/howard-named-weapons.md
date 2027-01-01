# Named weapons (Howard)

Checked by search: Skofnung, Fotbitr, Kvernbit, Hneitir, Dragvandil, Ulfberht, bent swords, Dwarf Fortress, Aerondight. **Everything else is from memory** and marked (m).

## 1. What the sagas and the best games do

**The sagas: a named weapon is a rule, a chain of hands and a place, never a number.**

- **Skofnung** (Kormak's saga, Laxdaela): taken by Skeggi from Hrolf Kraki's mound; lent with rules (the pommel kept from the sun, never drawn with a woman near); its wounds heal only by its own stone; lost in a shipwreck and washed ashore stuck in a timber.
- **Fotbitr**, Leg-biter (Laxdaela): stolen from Geirmund, who curses it to kill the best man of the thief's kin; Bolli kills Kjartan with it.
- **Kvernbit** (Heimskringla): Athelstan's gift to Hakon, named only after it cut a millstone to the eye. **A name is earned by a deed.**
- **Hneitir**: St Olaf's, picked up on the field at Stiklestad, ends over an altar in Constantinople. A sword in a church is historical.
- **Dragvandil** (Egil's saga): Ketil Haeng, Grim, Thorolf, Skallagrim, Arinbjorn, Egil. Its worth is who held it, and it moves as a gift between friends (Egil gives two gold rings).
- (m) **Tyrfing**: dwarf-made, must kill whenever drawn; Hervor takes it from her father's barrow. **Gram**: broken, reforged from its shards. **Karsnaut**: Grettir wrestles the mound-dweller for it. *-nautr* means "leaving of" the former owner: Karsnaut, Jokulsnaut. Axes and spears were named too (Skarphedin's Rimmugygr, St Olaf's axe Hel). Unsure: Angrvadall's glowing runes may be Tegner's 1825 poem more than the saga.
- **Real things:** about 170 blades inlaid +VLFBERH+T, Frankish, 9th to 11th century, with period fakes (a misspelled one from a Finnish grave identified in 2026). Swords in Norwegian graves were often bent or folded on purpose, read as "killing" a thing that had a life of its own. (m) Pattern-welded blades, hilts inlaid with silver and copper wire.

**Games, and why players like it**

- **Elden Ring / Dark Souls** (m): each unique lies in one place, has one move of its own, and can be upgraded to the end. Players keep what they love.
- **Witcher 3:** relic swords freeze at the level found, and a popular mod exists so gear is not "obsolete in 20 minutes"; Aerondight, which grows with the player, is the loved one.
- **Dwarf Fortress:** a dwarf grows attached to a weapon and names it; its kill list is its history.
- (m) **Ghost of Tsushima:** one family sword all game, only its dress changes. **Monster Hunter:** a weapon shows what you slew to make it. **Kingdom Come:** a sword found in pieces and reforged. **Zelda:** the Master Sword is the one thing that never breaks for good. **AC Valhalla:** few weapons, each upgradeable to the end, praised until the shop flooded it.

## 2. The traps

- Outclassed an hour later (Witcher relics, Skyrim's uniques (m)).
- Bloat: Diablo 4 players say uniques no longer feel unique; colour tiers and stat sheets.
- A "unique" that is a recolour with +5.
- Curses that punish: the saga taboo must become a rule that rewards.
- A second buff system beside the runes.

## 3. Ideas, best first

1. **Seven or eight in the whole world, two a water (three in the south), each with one way.** Numbers equal the best forged weapon of its kind there, never above. The way is about the weapon's own verbs (draw, throw, parry, break), always on, no slot. **Against runes:** a rune is his and is chosen; a way belongs to the thing and he takes it by choosing what to carry. No way repeats a rune. *Why:* a reason to open a mound or spare a church. *Small*: a flag and one hook each in `goods.gd`/`arms.gd`. Grows out of the jarl's sword, which already exists.
2. **"A new edge" at the anvil:** any named weapon is brought up to the metal he now works; name, look and way stay. This alone cures the worst trap. *Small*, `smithy.gd`.
3. **Each kind of place holds one, by rule (works in generated worlds):** a mound with its dweller, where the sword lies **bent** and a smith at home must straighten it (his own goal, Arnor's use); a church, over the altar, and the south hears of it; the jarl's hall; one quest; the sea after a storm; a gift from a friend for a gift. *Middle.*
4. **A page in the book for each: whose it was, where he took it, and deeds, firsts only** (the Old Man fell to it, a jarl, a troll, a gate). Never counts. People name it when they see it on him (Angus's idea 2). *Small to middle*, `ui/lore.gd`, `murmurs.gd`.
5. **His own blade earns its name (Kvernbit's way).** Once Arnor lives at his home and he has forged a sword, one **master blade** can be made: pattern-welded, the hilt his choice of inlay, and **one rare thing in the hilt gives its way** (tusk, fang, the stag's heart bone that has no use yet, troll hide). It stays nameless until its first deed; then the game offers a name after what it bit, or he writes one. One at a time; reforging it keeps the name. *Middle.* Grows out of the rare things and the anvil.
6. **It can be hung and handed on:** on his hall's wall (`faces.gd`), or given to a hirdman, who is known by it; if he falls it lies with him until taken (already a rule). *Small.*

**Examples (every name a placeholder, LORE?)**

| Name | Meaning | Kind, where | Its one way |
| --- | --- | --- | --- |
| Hognanaut | Hogni's leaving | seax; Old Aslak, after the cave | a blow from behind is not heard by the others |
| Mar | Gull | spear; in a wreck's timber after a storm, home water | thrown twice as far, dead straight |
| Haugnaut | the mound's leaving | sword, bent; a mound on the big island | the first blow after it is drawn bites double, once a fight |
| Gardbrjot | Fence-breaker | bearded axe; a southern mound | doors and palisades in half the blows |
| +VLFBERHT+ | the maker's mark | sword; over a church altar | mail turns nothing of it |
| Jarlsnaut | the jarl's leaving | the jarl's sword, his hall | one fewer dares come at him at once |
| Vingjof | Friend's gift | wave-forged sword; given for a gift | a parry costs no breath |
| Bergrisi | Hill-giant | great mace; a troll's hoard, north | a heavy blow throws a man off his feet |
| Isarn | Iron | Dane axe; Skuggaby's quest | a troll it strikes does not strike back at once |
| (his own) | he names it | master blade, his forge | by the rare thing in its hilt |

Also cheap and true: Skjalm sells a misspelled "+VLFBEHRT+" that is a plain sword, and says so if asked.

## 4. What I would not do

- Rarity colours, random affixes, sets, durability, kill-count levelling.
- Curses that hurt the bearer.
- More than one made blade with a way (that would be runes again).
- Naming from a menu at any time: the name should cost a deed.
- Named armour and shields now.

## 5. Sources

- https://en.wikipedia.org/wiki/Skofnung
- https://www.gutenberg.org/files/17803/17803-h/17803-h.htm (Laxdaela)
- https://en.wikisource.org/wiki/Heimskringla/Hakon_the_Good%27s_Saga
- https://www.wisdomlib.org/scandinavia/book/heimskringla/d/doc5996.html (Hneitir)
- https://hcmc.uvic.ca/~scancan/barreiro_1_28.htm (Dragvandil)
- https://en.wikipedia.org/wiki/Ulfberht_swords
- https://www.medievalists.net/2026/12/viking-age-sword-found-in-finland-identified-as-a-counterfeit/
- https://www.medievalists.net/2019/05/charisma-violence-and-weapons-the-broken-swords-of-the-vikings/
- https://dwarffortresswiki.org/index.php/Attachment
- https://www.nexusmods.com/witcher3/mods/1732
- https://us.forums.blizzard.com/en/d4/t/state-of-unique-items-3-problems-that-weigh-on-diablo-4/208008
