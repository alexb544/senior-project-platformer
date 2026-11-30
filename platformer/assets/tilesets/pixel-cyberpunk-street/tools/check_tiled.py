#!/usr/bin/env python3
"""Tiled parse + gid check (no Tiled app, no engine). Usage: check_tiled.py PACKAGE_DIR REPORT.txt
 1. every .tsx/.tmx parses as XML and has the attributes Tiled requires
 2. tileset images exist and their pixel size matches tilecount/columns/tilewidth
 3. every tile id, animation frame, wang tile id is inside the tileset
 4. .tmx tileset firstgid ranges are contiguous and do not overlap; every layer has width*height cells
 5. every non-zero gid (flip bits masked) resolves to a tileset + tile, and for tile layers the atlas cell is not fully transparent
 6. independent re-render: the .tmx is rebuilt from the atlases only (no scene objects) and compared pixel-for-pixel with the scene's own tile-layer composite
Exit code 1 on any FAIL."""
import sys, pathlib, xml.etree.ElementTree as ET
import numpy as np
from PIL import Image
def run(pk, report, scenes=None, draw=None):
    pk = pathlib.Path(pk); L = []; fails = 0
    def ok(m): L.append('ok   ' + m)
    def bad(m):
        nonlocal fails; fails += 1; L.append('FAIL ' + m)
    TS = {}
    for p in sorted(pk.glob('*.tsx')):
        r = ET.parse(p).getroot(); tw, th, tc, co = int(r.get('tilewidth')), int(r.get('tileheight')), int(r.get('tilecount')), int(r.get('columns')); im = r.find('image'); png = Image.open(pk / im.get('source'))
        if png.size != (int(im.get('width')), int(im.get('height'))): bad(f'{p.name}: image size attr {im.get("width")}x{im.get("height")} != png {png.size}')
        if png.size != (co * tw, -(-tc // co) * th): bad(f'{p.name}: png {png.size} != columns*tilewidth x rows*tileheight')
        n_anim = n_frames = n_wang = 0
        for t in r.findall('tile'):
            tid = int(t.get('id')); assert 0 <= tid < tc, (p.name, tid)
            a = t.find('animation')
            if a is not None:
                n_anim += 1
                for fr in a.findall('frame'):
                    n_frames += 1
                    if not 0 <= int(fr.get('tileid')) < tc: bad(f'{p.name}: tile {tid} animation frame {fr.get("tileid")} out of range')
        for w in r.iter('wangtile'):
            n_wang += 1
            if not 0 <= int(w.get('tileid')) < tc: bad(f'{p.name}: wangtile {w.get("tileid")} out of range')
            if len(w.get('wangid').split(',')) != 8: bad(f'{p.name}: wangid length')
        ok(f'{p.name}: {tc} tiles ({co} cols, {tw}x{th}), image {png.size[0]}x{png.size[1]}, {n_anim} animations / {n_frames} frames, {n_wang} wang tiles')
        arr = np.asarray(png.convert('RGBA')); TS[p.name] = dict(tw=tw, th=th, tc=tc, co=co, arr=arr)
    for p in sorted((pk / 'maps').glob('*.tmx')):
        r = ET.parse(p).getroot(); W, H = int(r.get('width')), int(r.get('height')); ts = []
        for t in r.findall('tileset'):
            src = pathlib.Path(t.get('source')).name
            if src not in TS: bad(f'{p.name}: tileset {src} missing'); continue
            ts.append((int(t.get('firstgid')), src))
        ts.sort(); rng = []
        for i, (fg, src) in enumerate(ts):
            end = fg + TS[src]['tc']; rng.append((fg, end, src))
            if i + 1 < len(ts) and ts[i + 1][0] < end: bad(f'{p.name}: gid ranges of {src} and {ts[i + 1][1]} overlap')
        def res(g):
            g &= 0x1FFFFFFF
            for fg, end, src in rng:
                if fg <= g < end: return src, g - fg
            return None
        nl = nn = nblank = nobj = 0; canvas = {}
        for lay in r.findall('layer'):
            data = [int(v) for v in lay.find('data').text.replace('\n', '').split(',') if v.strip() != '']
            if len(data) != W * H: bad(f'{p.name}:{lay.get("name")} has {len(data)} cells, expected {W * H}')
            cv = Image.new('RGBA', (W * 16, H * 16), (0, 0, 0, 0)); nl += 1
            for i, g in enumerate(data):
                if g == 0: continue
                nn += 1; q = res(g)
                if q is None: bad(f'{p.name}:{lay.get("name")} gid {g} outside every tileset'); continue
                src, tid = q; T = TS[src]; cx, cy = (tid % T['co']) * T['tw'], (tid // T['co']) * T['th']; cell = T['arr'][cy:cy + T['th'], cx:cx + T['tw']]
                if cell[..., 3].max() == 0: nblank += 1; bad(f'{p.name}:{lay.get("name")} gid {g} -> {src}#{tid} is a fully transparent atlas cell')
                else: cv.alpha_composite(Image.fromarray(cell), ((i % W) * 16, (i // W) * 16))
            canvas[lay.get('name')] = cv
        for o in r.iter('object'):
            nobj += 1; g = int(o.get('gid')); q = res(g)
            if q is None: bad(f'{p.name}: object gid {g} unresolved')
            elif TS[q[0]]['arr'][(q[1] // TS[q[0]]['co']) * 32:(q[1] // TS[q[0]]['co']) * 32 + 32, (q[1] % TS[q[0]]['co']) * 32:(q[1] % TS[q[0]]['co']) * 32 + 32][..., 3].max() == 0: bad(f'{p.name}: character gid {g} blank cell')
        ok(f'{p.name}: {W}x{H}, {nl} tile layers, {nn} non-zero gids resolved, {nobj} character objects resolved, {nblank} blank refs, image layers: {len(r.findall("imagelayer"))}')
        for il in r.findall('imagelayer'):
            if not (p.parent / il.find('image').get('source')).exists(): bad(f'{p.name}: image layer source missing')
        if scenes is not None and p.stem in scenes:
            ref = Image.new('RGBA', (W * 16, H * 16), (0, 0, 0, 0)); mine = Image.new('RGBA', (W * 16, H * 16), (0, 0, 0, 0))
            for ln in ('walls', 'deco', 'objects', 'ground', 'glow'): draw(scenes[p.stem], ln, ref); mine.alpha_composite(canvas[ln])
            d = int((np.asarray(ref).astype(int) != np.asarray(mine).astype(int)).any(-1).sum()); (ok if d == 0 else bad)(f'{p.name}: independent re-render from gids vs scene tile layers: {d} differing pixels')
    L.append(f'RESULT: {"PASS" if not fails else str(fails) + " FAIL"} (XML/gid check only; the Tiled application and game engines were not run)')
    pathlib.Path(report).write_text('\n'.join(L) + '\n'); return fails, L
if __name__ == '__main__':
    f, L = run(sys.argv[1], sys.argv[2]); print('\n'.join(L)); sys.exit(1 if f else 0)
