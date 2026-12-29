"""The leather bag, the knife out in the field, the view from the top (Angus, GD's list of 2026-12-29), Doug, SD's.   `python satchel.py bag_open ...`, no name = all."""
import sys
from gear import *
from places import _raw
import new_effects as E
from new_effects import SH, R2, squelch, shaken, hide, strap, tap_wood, played
MINE_ = set(E.RECIPES)


def flap(i, r, tail=.09): return strike(lowpass(highpass(rate(ref(E.U_cloth(i)), r), 130), 2600), tail)      # a flap of thick hide falls or is thrown back
def belly(i, r=1.0): return norm(strike(band(rate(ref("impactSoft_heavy_00%d.ogg" % (i % 5), -14), 1.5 * r), 140, 700), .035), 0)      # what is in it settles


@sound("bag_open", like="take", up=-1, kind="soft", spread=.04)
def bag_open():
    """The strap slips out of its loop, the flap is thrown back: leather, and a toggle of horn that ticks once."""
    return many(5, lambda i: fade(lay(.42, (strap(i, (.92, .98, .88, 1.02, .95)[i]), 0, -3), (tap_wood(i, 1.7, 900, .014), .075 + .006 * i, -11), (flap(i, (.86, .8, .92, .84, .78)[i]), .12, 0), (hide(i + 1, .2, 900), .13, -10)), .002, .07))


@sound("bag_shut", like="take", up=-1, kind="soft", spread=.04)
def bag_shut():
    """The flap falls to and lies, the strap goes through: shorter and lower than when it is opened."""
    return many(5, lambda i: fade(lay(.36, (flap(i + 2, (.7, .74, .66, .72, .69)[i], .07), 0, 0), (belly(i, 1.1), .008, -5), (fade(strap(i + 1, (1.08, 1.14, 1.04, 1.1, 1.17)[i])[:int(.16 * SR)], .004, .06), .11, -5), (tap_wood(i + 2, 1.5, 800, .012), .2 + .005 * i, -13)), .001, .06))


@sound("bag_hang", like="take", up=1, kind="soft", spread=.04)
def bag_hang():
    """A bag hung where it belongs: lifted on, the strap takes the weight and creaks, the belly of it falls against him."""
    B = ("beltHandle1.ogg", "beltHandle2.ogg", "clothBelt.ogg", "clothBelt2.ogg", "beltHandle1.ogg")
    def one(i): s = fade(norm(highpass(rate(ref(ken(B[i])), (.88, .92, 1.0, .95, .82)[i]), 200), 0)[:int(.3 * SR)], .004, .08); return fade(lay(.55, (hide(i, .16), 0, -7), (s, .06, -2), (belly(i, .85), .2 + .01 * i, 0), (flap(i, .62, .08), .2 + .01 * i, -4), (strap(i, .72), .28 + .01 * i, -10)), .002, .1)
    return many(5, one)


@sound("skin_field", like="cut", up=-1, kind="soft", spread=.05)
def skin_field():
    """A knife through hide, out in the grass: the point goes in, and two short pulls part skin from what is under it; no table that answers."""
    def pull(i, sec):      # hide that lets go bit by bit: many small tears close after one another over something wet
        g = np.random.default_rng(4100 + i); n = int(sec / .011); y = lay(sec + .08, *[(strike(band(ref(E.U_cloth(int(g.integers(0, 4))), -20)[int(g.uniform(.02, .1) * SR):], 700, 6500), .007), j * .011 + g.uniform(0, .007), -g.uniform(0, 9)) for j in range(n)]); e = np.sin(np.linspace(0, np.pi, len(y))) ** .7; return norm(y * e, 0)
    def one(i):
        a = .19 + .012 * i; m = strike(lowpass(highpass(ref(F + "meat_%d.wav" % (1 + i % 5), -14), 150), 1500), .07)
        return fade(lay(.72, (strike(highpass(ref(F + "slap_%02d.wav" % (15, 19, 20, 9, 13)[i], -16), 900), .012), 0, -7), (m, .002, -6), (pull(i, .16), .05, 0), (squelch(i, .16, 300, 2200), .06, -9), (pull(i + 20, .22), .05 + a, -1), (squelch(i + 5, .22, 260, 2000), .06 + a, -8), (hide(i, .14, 500), .3 + a, -12)), .001, .1)
    return many(5, one)


@sound("vista", like="rise", up=-5, kind="long", spread=0)
def vista():
    """The land lies open under him: a great harp alone, five tones from low to high with air between, no third in it, so that it stands in whatever is played; nothing is proclaimed."""
    T = ("D3:e A3:q D4:q E4:q A4:h.", "A2:e E3:q A3:q B3:q E4:h.", "G2:e D3:q A3:q D4:q G4:h.")
    def one(i): return fade(played(4.6, 620 + i, lambda q: (q.part("harp2", 0, 0, -3), q.play("harp2", "bigharp", T[i], 1, .5, tj=.012)), 2.8), 0, 1.7)
    return many(3, one)


if __name__ == "__main__": make(sys.argv[1:] or [n for n in E.RECIPES if n not in MINE_])
