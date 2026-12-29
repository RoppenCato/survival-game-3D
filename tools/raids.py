"""Counts up what game/tests/raid_plays.gd printed:  python tools/raids.py see/plays_*.txt"""
import sys, json, glob, collections
L = []
for a in sys.argv[1:]:
    for f in glob.glob(a):
        for s in open(f, encoding='utf8', errors='ignore'):
            if s.startswith('RAID '): L.append(json.loads(s[5:]))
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
