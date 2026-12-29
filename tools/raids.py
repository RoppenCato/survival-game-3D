"""Counts up what game/tests/raid_plays.gd printed:  python tools/raids.py see/plays_*.txt"""
import sys, json, glob, collections
L = []
M = []
for a in sys.argv[1:]:
    for f in glob.glob(a):
        for s in open(f, encoding='utf8', errors='ignore'):
            if s.startswith('RAID '): L.append(json.loads(s[5:]))
            if s.startswith('METER '): M.append(json.loads(s[6:]))
by = collections.OrderedDict()
order = ['skarvey', 'skarvik', 'alderholt', 'kirkholm', 'havrestad', 'torgnes', 'vesterborg']
for r in sorted(L, key=lambda r: (order.index(r['place']), r['manner'], r['crew'])): by.setdefault((r['place'], r['manner'], r['crew']), []).append(r)
print('%-11s %-8s crew  n  home%%  min  fell  half+  lost  dead/men  stuck quiet' % ('place', 'manner'))
for k, R in by.items():
    n = len(R); m = lambda f: sum(f(r) for r in R) / n
    print('%-11s %-8s %4d %3d  %4.0f  %4.1f  %3.0f%%  %3.0f%%  %4.1f  %4.1f/%-3.0f  %4.1f  %3.0f%%' % (*k, n, 100 * m(lambda r: r['home'] / max(1, r['of'])), m(lambda r: r['secs'] / 60), 100 * m(lambda r: r['how'] != 'away' or r['fell'] > 0),
          100 * m(lambda r: r['how'] == 'away' and r['home'] * 2 >= r['of']), m(lambda r: r['lost']), m(lambda r: r['dead']), m(lambda r: r['men']), m(lambda r: r['stuck']), 100 * m(lambda r: not r['roused'])))
print(len(L), 'raids')
via = collections.Counter((r['place'], r['via'], 'home' if r['how'] == 'away' and r['home'] else 'nothing') for r in L if r.get('via'))
for k, n in sorted(via.items()): print('%-11s in by %-6s %-8s %d' % (*k, n))
if M:      # how his own fight was (game/tests/raid_meter.gd): men at him on the average, share of the time with four or more, the most; how long and how many blows a man lasts under his hand; whom one blow bites
    by = collections.OrderedDict()
    for r in sorted(M, key=lambda r: (order.index(r['p']), r['m'], r['c'])): by.setdefault((r['p'], r['m'], r['c']), []).append(r)
    print('\n%-11s %-8s crew  n  at him  4+    most  felled  lasts  blows  bites  parries  chained' % ('place', 'manner'))
    for k, R in by.items():
        F = [r for r in R if r['felled']]
        m = lambda f, Q=R: sum(r[f] for r in Q) / max(1, len(Q))
        print('%-11s %-8s %4d %3d  %5.2f  %3.0f%%  %4.1f  %5.1f  %5.1f  %5.1f  %5.2f  %6.1f  %6.1f' % (*k, len(R), m('at_him'), 100 * m('crowd'), max(r['most'] for r in R), m('felled'), m('lasts', F), m('blows', F), m('bites'), m('parry'), m('chained')))
