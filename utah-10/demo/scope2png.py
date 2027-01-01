#!/usr/bin/env python3
"""scope2png.py: the LDS-1's picture from its scope file, as a PNG.

The simulator's LDS1 device (set lds1 scope=FILE; run.sh with LDS1=1 writes
media/lds1.scope) writes every line and point the scope gets as a line of
text: "L x0 y0 x1 y1 z" (a line), "P x y z" (a point), and "R" at each
1/30 s of display time.  Coordinates are the scope's, -2048..2047, y up; z
is the intensity, 0 brightest.  The picture is what the last refreshes
drew: the items of the last NREF groups between R markers that have any.

    scope2png.py [-n NREF] [-s SIZE] SCOPE OUT.png    (OUT.pgm: a grey map)
    scope2png.py --items SCOPE      the last picture's items, one per line
    scope2png.py --check SCOPE      exit 0 if it is DPTEST's square and
                                    diagonal (demo/DPTEST.MAC), else 1

Python 3, standard library only.  Only the file's last 256 KB are read: it
grows while a display program runs (the device appends), and a file that
was emptied under the simulator (truncated: it writes on at its offset)
reads as NULs before the new text, which are skipped.
"""
import struct
import sys
import zlib

TAIL = 256 * 1024


def read_tail(path):
    with open(path, 'rb') as f:
        f.seek(0, 2)
        n = f.tell()
        f.seek(max(0, n - TAIL))
        b = f.read()
    b = b.replace(b'\0', b'')
    if n > TAIL and b'\n' in b:
        b = b[b.index(b'\n') + 1:]          # the first line may be cut
    return b.decode('ascii', 'replace').splitlines()


def picture(lines, nref=2):
    """The items (tuples) of the last NREF refreshes that drew anything."""
    groups, cur = [], []
    for ln in lines:
        f = ln.split()
        if not f:
            continue
        if f[0] == 'R':
            if cur:
                groups.append(cur)
            cur = []
        elif f[0] == 'L' and len(f) == 6:
            cur.append(('L',) + tuple(int(v) for v in f[1:]))
        elif f[0] == 'P' and len(f) == 4:
            cur.append(('P',) + tuple(int(v) for v in f[1:]))
    if cur:
        groups.append(cur)
    items = []
    for g in groups[-nref:]:
        items += g
    return items


def render(items, size=512):
    """A grey map SIZE x SIZE: lines and points at their intensity, with a
    faint halo (the phosphor's)."""
    img = bytearray(size * size)

    def px(v):
        return min(size - 1, max(0, (v + 2048) * size // 4096))

    def plot(x, y, v):
        for dx, dy, w in ((0, 0, 1.0), (1, 0, .35), (-1, 0, .35), (0, 1, .35), (0, -1, .35)):
            xx, yy = x + dx, y + dy
            if 0 <= xx < size and 0 <= yy < size:
                i = yy * size + xx
                img[i] = max(img[i], int(v * w))

    for it in items:
        z = it[-1]
        v = 255 - min(4095, max(0, z)) * 160 // 4095
        if it[0] == 'L':
            x0, y0, x1, y1 = px(it[1]), size - 1 - px(it[2]), px(it[3]), size - 1 - px(it[4])
            n = max(abs(x1 - x0), abs(y1 - y0), 1)
            for k in range(n + 1):
                plot(x0 + (x1 - x0) * k // n, y0 + (y1 - y0) * k // n, v)
        else:
            plot(px(it[1]), size - 1 - px(it[2]), v)
    return img


def png(img, size):
    """A PNG of the grey map, green as a P31 phosphor."""
    raw = bytearray()
    for y in range(size):
        raw.append(0)
        for v in img[y * size:(y + 1) * size]:
            raw += bytes((v * 3 // 10, v, v * 4 // 10))

    def chunk(t, d):
        return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
    return (b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', size, size, 8, 2, 0, 0, 0)) +
            chunk(b'IDAT', zlib.compress(bytes(raw), 9)) + chunk(b'IEND', b''))


def is_dptest(items):
    """DPTEST's picture: the square of side 2*1500 (octal) about the centre
    and one of its diagonals (either way: X flips it)."""
    a = 0o1500
    segs = {frozenset(((it[1], it[2]), (it[3], it[4]))) for it in items if it[0] == 'L'}
    square = [frozenset(((-a, -a), (a, -a))), frozenset(((a, -a), (a, a))),
              frozenset(((a, a), (-a, a))), frozenset(((-a, a), (-a, -a)))]
    diag = [frozenset(((-a, -a), (a, a))), frozenset(((-a, a), (a, -a)))]
    return all(s in segs for s in square), any(d in segs for d in diag)


def main(argv):
    nref, size = 2, 512
    args = []
    it = iter(argv)
    for a in it:
        if a == '-n':
            nref = int(next(it))
        elif a == '-s':
            size = int(next(it))
        else:
            args.append(a)
    if len(args) == 2 and args[0] in ('--items', '--check'):
        items = picture(read_tail(args[1]), nref)
        if args[0] == '--items':
            for i in items:
                print(' '.join(str(v) for v in i))
            return 0
        sq, dg = is_dptest(items)
        print('square: %s, diagonal: %s (%d items in the last %d refreshes)' % (
            'yes' if sq else 'no', 'yes' if dg else 'no', len(items), nref))
        return 0 if sq and dg else 1
    if len(args) != 2:
        print(__doc__.split('\n\n')[2], file=sys.stderr)
        return 2
    items = picture(read_tail(args[0]), nref)
    img = render(items, size)
    with open(args[1], 'wb') as f:
        if args[1].endswith('.pgm'):
            f.write(b'P5\n%d %d\n255\n' % (size, size) + bytes(img))
        else:
            f.write(png(img, size))
    print('%s: %d items' % (args[1], len(items)))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
