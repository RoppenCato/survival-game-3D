"""What Robin has told the game with N (game/src/report.gd), for me to read and to answer.

  python tools/reports.py                          those not yet read, and those sent back: words, place, what was near, faults, pictures
  python tools/reports.py all                      every one, a line each
  python tools/reports.py show <id>                one, with all that is known of it
  python tools/reports.py sheet <id> <out.jpg>     its pictures on one sheet: before, at the press, meanwhile, at the end
  python tools/reports.py mark <id> read|mended|asked ["what I answer"]      Robin sees it in the Esc menu under Reports
  python tools/reports.py clear                    the mended ones out of the folder and into the Recycle Bin (Robin, 2026-12-29: "when the reports are fixed you can remove them"); first bring the mending to main, and see
                                                   that Robin's words and the answer stand in docs/
  python tools/reports.py stand <id> <folder>      the line that puts him where he stood (game/tests/stand.gd)

An id may be shortened as long as only one begins or ends so. The folder is reports/ beside the game in the main folder, or REPORTS=<folder>. It is never committed.
"""
import json, os, re, subprocess, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent
STATES = ("new", "read", "mended", "asked", "good", "again")


def main_folder():
    r = subprocess.run(["git", "-C", str(HERE), "rev-parse", "--path-format=absolute", "--git-common-dir"], capture_output=True, text=True)
    return Path(r.stdout.strip()).parent if r.returncode == 0 else HERE


ROOT = Path(os.environ.get("REPORTS") or main_folder() / "reports")


def read(p):
    return json.loads((p / "report.json").read_text(encoding="utf8"))


def write(p, d):
    new = p / "report.json.new"
    new.write_text(json.dumps(d, ensure_ascii=False, indent="\t"), encoding="utf8")
    new.replace(p / "report.json")


def every():
    return [(p, read(p)) for p in sorted(ROOT.iterdir()) if (p / "report.json").exists()] if ROOT.is_dir() else []


def one(want):
    L = [q for q in every() if q[0].name.startswith(want) or q[0].name.endswith(want)]
    if len(L) != 1:
        sys.exit(f"{len(L)} reports are called {want}")
    return L[0]


def words(p, d):
    """The voice written out here if the game was closed before it was done."""
    if d.get("words") is not None or not (p / "voice.wav").exists():
        return d
    j = p / "words.json"
    if not j.exists():
        w = main_folder() / "engine" / "whisper"
        if not (w / "bin/Release/whisper-cli.exe").exists():
            return d
        names = re.search(r'const NAMES := "(.*?)"', (HERE / "game/src/report.gd").read_text(encoding="utf8")).group(1)
        subprocess.run(["cmd", "/c", "call", str(HERE / "tools" / "words.cmd"), str(w), str(p), names])
    if j.exists():
        t = json.loads(j.read_text(encoding="utf8", errors="replace"))
        d.update(words="".join(s["text"] for s in t.get("transcription", [])).strip(), lang=t.get("result", {}).get("language", ""), written=True)
        write(p, d)
    return d


def doubtful(p):
    """The words Whisper itself was in doubt of: a word is as sure as its weakest piece."""
    j = p / "words.json"
    if not j.exists():
        return []
    L = []
    for s in json.loads(j.read_text(encoding="utf8", errors="replace")).get("transcription", []):
        for t in s.get("tokens", []):
            x = t["text"]
            if x.startswith("[_"):
                continue
            if x.startswith(" ") or not L:
                L.append([x.strip(), t["p"]])
            elif re.match(r"\w", x):
                L[-1] = [L[-1][0] + x, min(L[-1][1], t["p"])]
    return [f"{w} ({round(q * 100)}%)" for w, q in L if q < 0.55 and re.search(r"\w{3}", w)]


def unsure(p):
    d = read(p)
    if d.get("loud", 1) < 0.006:
        return "the microphone heard nothing"
    if d.get("loud", 1) < 0.05:
        return "very low voice: the words may be wrong"
    L = doubtful(p)
    return "not sure of: " + ", ".join(L) if L else ""


def tell(p, d, whole=False):
    hour = f"{int(d['hour'])}:{int(d['hour'] % 1 * 60):02d}"
    print(f"\n== {p.name}  [{d.get('state')}]  {d.get('seconds', '?')} s, {d.get('lang', '')}")
    print(f"   \"{d.get('words')}\"")
    if unsure(p):
        print(f"   ?? {unsure(p)}")
    if d.get("answer"):
        print(f"   answered before: {d['answer']}")
    print(f"   at {d['p']} {d.get('isle')} ({d['water']}{', raid ' + d['raid'] if d.get('raid') else ''}{', arena' if d.get('arena') else ''}{', ground ' + d['ground'] if d.get('ground') else ''}), "
          f"day {int(d['day'])} {hour} {d['season']} {d['weather']}; hp {d['hp']}, in hand {d.get('hand')}, quest {d.get('quest')}, board {d.get('board') or '-'}, E {d.get('E') or '-'}")
    print(f"   {d['fps']} frames a second, the worst lately {d['worst']} ms, {d['size']}; version {d.get('version') or '?'}")
    print("   near: " + "; ".join(f"{q[1]} {q[0]} m" + (f" ({q[3]})" if len(q) > 3 else "") for q in d["near"][: 14 if whole else 6]))
    for q in d.get("faults", []):
        print(f"   FAULT x{int(q['n'])} {q['where']}: {q['what']}")
    if whole:
        print("   keys: " + " ".join(f"{q[0]:.1f}:{q[1]}" for q in d.get("keys", [])))
        print("   way (second, x, y, z, faces, eye, hp, ms):")
        for q in d.get("trail", []):
            print("     ", *q)
        print("   after:", json.dumps(d.get("after"), ensure_ascii=False)[:600])
    print("   pictures: " + ", ".join(q.name for q in pictures(p)) + f"\n   in {p}")


def pictures(p):
    b = sorted(p.glob("before_*.jpg"), key=lambda q: -int(q.stem.split("_")[1]))
    return [q for q in b + [p / "at.jpg"] + sorted(p.glob("while_*.jpg")) + [p / "end.jpg"] if q.exists()]


def sheet(p, out):
    from PIL import Image, ImageDraw
    L = pictures(p)
    w = 860
    I = [Image.open(q).convert("RGB") for q in L]
    I = [i.resize((w, round(w * i.height / i.width))) for i in I]
    h = max(i.height for i in I)
    cols = 2 if len(I) < 9 else 3
    o = Image.new("RGB", (w * cols, h * -(-len(I) // cols)))
    for n, (q, i) in enumerate(zip(L, I)):
        o.paste(i, (n % cols * w, n // cols * h))
        ImageDraw.Draw(o).text((n % cols * w + 10, n // cols * h + 8), q.stem, fill="white", stroke_width=2, stroke_fill="black")
    o.save(out, quality=88)
    print(out)


def go(a):
    if not a:
        L = [(p, words(p, d)) for p, d in every() if d.get("state") in ("new", "again")]
        for p, d in L:
            tell(p, d)
        f = ROOT / "faults.txt"
        if f.exists():
            print(f"\nFaults the game noted by itself, the last of them ({f}):\n" + "\n".join(f.read_text(encoding="utf8").splitlines()[-12:]))
        n = {}
        for _, d in every():
            n[d.get("state")] = n.get(d.get("state"), 0) + 1
        print(f"\n{len(L)} to read; in all: " + (", ".join(f"{v} {k}" for k, v in n.items()) or "none"))
    elif a[0] == "all":
        for p, d in every():
            print(f"{p.name}  {d.get('state', ''):7} {str(d.get('isle')):16.16} {str(d.get('words'))[:110]}")
    elif a[0] == "show":
        p, d = one(a[1])
        tell(p, words(p, d), True)
    elif a[0] == "sheet":
        sheet(one(a[1])[0], a[2])
    elif a[0] == "mark" and a[2] in STATES[1:4]:      # "good" and "again" are Robin's to say
        p, d = one(a[1])
        d["state"] = a[2]
        if len(a) > 3:
            d["answer"] = a[3]
        write(p, d)
        print(p.name, a[2], d.get("answer", ""))
    elif a[0] == "clear":
        for p, d in every():
            if d.get("state") not in ("mended", "good"):
                print(f"{p.name}  stays: {d.get('state')}")
                continue
            q = str(p).replace("'", "''")
            subprocess.run(["powershell", "-NoProfile", "-c", "Add-Type -AssemblyName Microsoft.VisualBasic; [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory('" + q + "', 'OnlyErrorDialogs', 'SendToRecycleBin')"], check=True)
            print(f"{p.name}  {'is still there' if p.exists() else 'in the Recycle Bin'}: {str(d.get('words'))[:90]}")
    elif a[0] == "stand":
        p, _ = one(a[1])
        print(f'W=1720 H=720 sh tools/run.sh bot=stand report="{p.as_posix()}" out="{a[2]}"')
    else:
        print(__doc__)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf8")
    go(sys.argv[1:])
