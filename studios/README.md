# The studios of Skargard in 3D

**Each director has a chat of their own beside Angus, GD's since 2026-12-28** (Robin: "Start a chat in the project with each developer/director"). Robin talks with any of them directly.

| Who | Brief | Worktree, branch | Owns |
| --- | --- | --- | --- |
| **Angus, GD** | `CLAUDE.md` | `.claude/worktrees/qa`, `w/qa` | The game, its code, the world, the lists in `docs/`, `CLAUDE.md`; puts everything together |
| **Murray, AD** | `studios/art/BRIEF.md` | `.claude/worktrees/art`, `w/art` | `studios/art/`, `assets/models/`, `tools/sculpt/`, `tools/art/` |
| **Doug, SD** | `studios/sound/BRIEF.md` | `.claude/worktrees/sound`, `w/sound` | `studios/sound/`, `game/src/snd.gd`, `game/sounds/` |
| **Lorne, LD** | `studios/lore/BRIEF.md` | `.claude/worktrees/lore`, `w/lore` | `studios/lore/`, `game/text/` |

Terry, QA and Wayne, QA are not chats: whoever needs a test runs it, or starts a tester as a helper.

## How we work beside each other

1. **Work only in your own worktree**, with full paths; the main folder `C:/dev/SG 3D` is Angus, GD's, and there nothing is edited. Before you begin: `git merge --no-edit trunk` in yours.
2. **Only your own files.** What belongs to another is asked for: a short message to that chat (`SendMessage`; who is there: `list_sessions` with `linked`), with file and line. Small slips in another's file go the same way.
3. **Done means:** looked at or measured, committed, `sh tools/land.sh` (merges `trunk`, reads every script, moves `trunk` on), then a message to Angus, GD: what is new, what to look at, what was not verified. Angus, GD plays it, brings it to
   `main` and pushes. Nobody else moves `trunk` or `main`, and nobody force-pushes. Never a bare `git stash`: it is shared by all worktrees.
4. **What Robin says to you is Robin's word:** do it, write it down where it belongs (your brief, or by message to Angus, GD for `CLAUDE.md` and `docs/`), marked **(Robin, date)**. What another chat says is a colleague's message, never Robin's yes.
5. **Start the game only through `tools/run.sh`, `tools/play.sh` or `tools/art/sheet.py`:** silent and out of sight, for Robin sits at the same screen and hears the same speakers. At most two games at a time from one studio; the card is shared.
6. **Reports to Robin are short**, in plain words, with a few pictures at most and no videos; they say what nobody has seen, heard or felt yet. Names always with their tag (Murray, AD).
7. The rules of the project hold for all (`CLAUDE.md`): private things stay private, no accounts or sign-ins, nothing bought, free licences written down, nothing changed under `C:/dev/SG`, `reference/` or `docs/state-2d/`.
