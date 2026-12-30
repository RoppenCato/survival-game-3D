"""Has Windows forget the game's sounds, so that they come from the disk as on the first evening: python cold.py
A file opened past the cache loses what the cache held of it. Reads nothing, changes nothing. For measuring only (game/tests/heard_raids.gd, rec=)."""
import ctypes, os, sys
from ctypes import wintypes
K = ctypes.WinDLL("kernel32", use_last_error=True); K.CreateFileW.restype = wintypes.HANDLE
K.CreateFileW.argtypes = [wintypes.LPCWSTR, wintypes.DWORD, wintypes.DWORD, wintypes.LPVOID, wintypes.DWORD, wintypes.DWORD, wintypes.HANDLE]; K.CloseHandle.argtypes = [wintypes.HANDLE]
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "game", "sounds"); n = bad = 0
for d, _, F in os.walk(D):
    for f in F:
        h = K.CreateFileW(os.path.abspath(os.path.join(d, f)), 0x80000000, 7, None, 3, 0x20000000, None)      # read, share all, open existing, FILE_FLAG_NO_BUFFERING
        if h in (None, ctypes.c_void_p(-1).value): bad += 1; continue
        K.CloseHandle(h); n += 1
print("%d files forgotten, %d not" % (n, bad))
