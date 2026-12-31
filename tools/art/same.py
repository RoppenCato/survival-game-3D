"""After a set of shapes was made anew: puts back every one that came out as it was (only the few bytes that name the file differ), so that a commit holds what changed and nothing else.
    python tools/art/same.py [far] [keep=a,b] [back=_shake,_tile]        far: the near shapes (.0) are put back whatever they are, but for those named after keep=; back: ends of names that are put back, near and far"""
import subprocess, sys, os
far = 'far' in sys.argv[1:]; opt = lambda n: next((a.split('=')[1].split(',') for a in sys.argv[1:] if a.startswith(n + '=')), []); keep, ends = opt('keep'), tuple(opt('back')); D = 'assets/models/shapes/'; run = lambda *a: subprocess.run(a, capture_output=True, check=True).stdout
L = [l for l in run('git', 'diff', '--name-only', '--', D).decode().split() if l.endswith('.res')]; back, left = [], []
for f in L:
    a, b = run('git', 'show', 'HEAD:' + f), open(f, 'rb').read(); d = 9e9 if len(a) != len(b) else sum(x != y for x, y in zip(a, b))
    n, lod = os.path.basename(f).rsplit('.', 2)[:2]; (back if d <= 16 or (far and lod == '0' and n not in keep) or (ends and n.endswith(ends)) else left).append((f, d))
for i in range(0, len(back), 50): run('git', 'checkout', '--', *[f for f, _ in back[i:i + 50]])
print(len(back), 'put back;', len(left), 'changed:', ' '.join(os.path.basename(f)[:-4] for f, _ in left))
