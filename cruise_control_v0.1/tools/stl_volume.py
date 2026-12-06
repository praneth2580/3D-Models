#!/usr/bin/env python3
# Prints the enclosed volume (mm3) of an STL, ASCII or binary. Used by check.sh.
import struct, sys
def tris(p):
    data = open(p, 'rb').read()
    if data[:5] == b'solid' and (b'facet' in data[:300] or b'endsolid' in data):
        cur = []
        for line in data.decode(errors='replace').splitlines():
            t = line.split()
            if t and t[0] == 'vertex':
                cur.append(tuple(map(float, t[1:4])))
                if len(cur) == 3: yield cur; cur = []
    else:
        n = struct.unpack('<I', data[80:84])[0]
        for i in range(n):
            v = struct.unpack('<12f', data[84 + 50 * i:84 + 50 * i + 48])
            yield [v[3:6], v[6:9], v[9:12]]
vol = 0.0
for a, b, c in tris(sys.argv[1]):
    vol += (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
print(f"{abs(vol):.3f}")
