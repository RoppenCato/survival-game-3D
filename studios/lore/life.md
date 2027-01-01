# The words of `game/text/life.json` (Lorne, LD, 2026-12-31)

What people say in passing, the children, and those one meets by the way. The design is `docs/village-life.md`. All of it is mine, `in-game`; `node studios/lore/check.js` minds its rules.

## Remarks and talks (`talk`, `season`)

- **By situation, then by voice.** `all` is said anywhere. `home` is the big island's three villages, `hamlet` Saltvik, `town` Steinborg, `north` Skuggaby. Each place draws from `all` and its own; a voice named in `alone` draws **only** from its own
  (snow is not rain; in the town hay is carried, not mown). `south` is Humleby, Epleton, Sildevik and Tarwick together: twenty-three of their own beside `all` (the jarl's tenth,
  the road, the bell on the wind), none of which belongs to one village alone. `murmurs.gd` has to give them that voice; until it does they speak from `all`.
- **A line alone** is one person's. **A list** is a talk by turns: a, b, a. Who a and b are stands in `who`: at a stall a buys and b sells.
- **A season in brackets** before a line, as in `lines.json`. `season` is said at any work, one among several.
- **Nothing twice before the rest has been said.** Many are dry; the driest wears out first. One order drawn by lot for each village and situation, and gone through, is enough.
- No line names anybody who lives in that place, so anybody may say anything. Leave the jarl, the lady, the captain and the priests out as speakers in the town: they are spoken of.
- `watch` at home and in Saltvik is one who sits up by the shore: they have done so since Ormr's men came last winter.

## Children (`children`)

`who`: name, `girl`, `age`, `at` (a village of home water by its name, elsewhere the place's id), `of` (whose; the child sleeps in that house), `is` (a line for the book, if it is wanted).
**Beds, counted in the game:** Dagnysnes, Saltvik and the town have one free in each such house. In the houses of Brynjasmark and Torstensdal every bed is taken: there a child lies on a hide by the hearth, as a guest does.
In Sildevik Bo's two have the two that are free. Skuggaby: Asgerd's and Oddny's houses have one each. Dunn has no parents: Osric found him on the church step.

`say.play` is to each other, `to_him` to the hero, `scatter` when he turns round, `blade` as they run in, `bed` in the evening.

## By the way (`wayside`)

- `calling` over the head until the first talk is over, then the name. `near` is where they belong; where they stand is the builder's. The camp has to be near Torstensdal, for Vigdis lets them clear the wood there.
- **First meeting:** `first` is called to him from some way off; then `lines` in their order, and one of `news`. **Second:** `again`, and the other `news`. A name in brackets says who speaks.
- `news` is true in the game as it stands. `until`: when that condition is met, it is no longer said (Hogni's going by, once his adze is found).
- The camp has three more: `meal` when they are given a meal, `roof` the next time after it, `gives` if they give him a thing.
- The pedlar never forgets a name and does not say it: no line in the game says the hero's name.
- Aud is a child: nothing hurts her and nothing tries.

## The households (`game/text/households.json`)

Twenty-four more for home water, half of them women and girls, eight of them children. `who` are the grown, with `calling` as `folk.gd` has its callings; `children` are as in `life.json`. `of` says whose kin, `house` whose house. Nothing reads the file yet.

**Room, by the beds there are now (counted in the game):**

| Village | Who comes | Where they sleep |
| --- | --- | --- |
| Dagnysnes | Herdis; Hrapp; Torfi and Vala; Steinvor and Orri; Bjalfi, Gerd and Ama; Glum | a bed for every one: Bjalfi's three take the house that stands empty |
| Saltvik | Hrani, Dotta, Finna; Bork | the first three with Jorunn, where three beds are free; Bork on a hide by Asa's hearth |
| Brynjasmark | Alfdis, Thorbrand and Tjorvi; Bergthora, Vestein and Solva; Eldgrim | **two new houses wanted**: Gorm's household, who then leaves the full longhouse, and Bergthora's. Eldgrim on a hide in Ketil's |
| Torstensdal | Thorkatla; Hallfred and Geira | **one new house wanted**, Hallfred's; with a third bed Mundi could lodge there and leave his to Thorkatla |

- **Each village has one who only sits**: Hrapp, Finna, Thorbrand, Thorkatla. Their calling is `elder`, and over their heads stands whose they are ("Frida's father").
- **New callings** that no errand knows yet: netmaker (as a fisher), ropemaker (as cloth), thatcher (as wood), goatherd, shepherd and beekeeper (as field), dairy (as field and kitchen).
- **No child was added in Saltvik**: Tova and Odd say that there are only the two of them.
- Dis is Herdis's too, Ingolf's as she stands in `life.json`; her place there need not change.
