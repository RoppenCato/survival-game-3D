# The words for fishing (Lorne, LD, 2026-12-31)

The words stand in `game/text/lines.json` (`line.gamli.*`, `line.gudrun.*`, `line.ketil.*`, `line.nanna.gudrun`, `line.folk.gudrun-*`, `line.fish.*`), the quest in `quests.json`
(`quest.gudrun`), goals and things in `ui.json`. All of it is mine, `in-game`; the design is `docs/fishing.md`. Lists of one moment are said one after another where it says "all", else one at a time by turns.

## Who and why

- **Long Gudrun** is the pike, as long as an oar. Gamli says they named her for Ketil's aunt, Ketil says for Gamli's: "The same jaw." Never settled.
- **The rival is Ketil**, the fisher of Brynjasmark, whose dog is called Haddock. He and Gamli shared a boat until the summer of that pike. **Thurid** was Gamli's wife and Ketil's sister (she is the one buried on the big island);
  she carried the words between them, and when she died, six winters ago, nobody did.
- **The two hooks:** Gamli cuts a notch in the shank, Ketil twists the line's end twice. Neither lied. That is what stings.
- **Three truths:** where, Gamli (the reeds where Torstensdal's river runs out, at about 657, 397: straight over the water from Tangholm); when, Nanna of Torstensdal, who rinses wool there (so still that the smoke stands
  straight up, morning or evening); with what, Ketil (a whole perch).

## "Sit down"

| Moment | Key | |
| --- | --- | --- |
| the word on hazel | `line.gamli.hazel` | all; its first line is `line.fisherman.lesson`'s own |
| he comes with the rod | `line.gamli.rod` | |
| he is to sit | `line.gamli.sit` | all |
| before his first cast | `line.gamli.cast` | all |
| the cast fell on land | `line.gamli.cast-land` | |
| the wait begins | `line.gamli.hold` | by turns |
| the fish noses at it | `line.gamli.nod` | once |
| the bite | `line.gamli.bite` | |
| pressed too late | `line.gamli.missed` | by turns |
| the first perch is up | `line.gamli.perch` | all |

## "Turn her"

| Moment | Key | |
| --- | --- | --- |
| the pike runs | `line.gamli.run` | once a run at most |
| her head is round | `line.gamli.turn` | |
| lost | `line.gamli.lost` | by turns |
| she is up | `line.gamli.pike-small` | all |
| over his fire | `line.gamli.soup` | all; the berries are the recipe's |

## An evening beside him

`line.gamli.evening` (twelve, one in a long while), `line.gamli.believes` (six, seldom), `line.gamli.tonight` with `{fish}` (small letters, as in "herring") and `{place}` (a name: "Saltvik", "Tangholm").

## Long Gudrun

| Moment | Key | |
| --- | --- | --- |
| three kinds in his hand: Gamli tells, `talk:gamli:gudrun` | `line.gamli.gudrun` | all |
| asked again before she is caught | `line.gamli.gudrun-wait` | by turns: whom to ask |
| asked of Ketil, once Ketil has been met | `line.gamli.ketil` | all, once |
| Nanna, `talk:nanna:gudrun` | `line.nanna.gudrun` | all |
| Ketil, `talk:ketil:gudrun` | `line.ketil.gudrun` | all |
| Ketil asked again | `line.ketil.gamli` | all, once |
| her shadow, the first time | `line.gudrun.seen` | he thinks it |
| she is up, and he sees the hooks | `line.gudrun.hooks` | all, before the choice |
| let go, kept | `line.gudrun.let-go`, `line.gudrun.kept` | he thinks it |
| the hook given back | `line.gamli.hook`, `line.ketil.hook` | all; in either order |
| and what each says of her | `line.gamli.let-go` or `.kept`, `line.ketil.let-go` or `.kept` | after the hook |
| folk, afterwards | `line.folk.gudrun-let-go`, `line.folk.gudrun-kept` | by turns; the second of `kept` wants the feast to have been |
| the two on one bench | `line.gamli.bench` | **two and two belong together**: the first of a pair says, the second answers |

Things: `item.hookNotch` ("Hook with a notch"), `item.hookTwist` ("Twisted hook"), `item.gudrunHead` ("Long Gudrun's head"). The names in the bag are the Game Developer's; these are what I would call them.

## The page "Fish"

`line.fish.<kind>`: perch, herring, cod, pike, flounder, turbot, garfish, whitefish, eel, trout, salmon, char, burbot, ling. One each, under 110 letters, in the book's voice.

## Left as it was

`line.fisherman.*` stands; `line.fisherman.lesson` 2 and 3 are overtaken by the above once the new fishing is in. The third hint of `quest.fish` says "Then do as Gamli says", which is true of the old fishing and of the new.
