import math
import os
import random
import subprocess
import tempfile

VARIANTS = [
    dict(seed=7, fronds=9, height=3.4, lean=0.5, reach=2.4),
    dict(seed=19, fronds=10, height=2.9, lean=-0.4, reach=2.2),
    dict(seed=31, fronds=8, height=4.0, lean=0.8, reach=2.7),
]


def f(v):
    return f"{v:.3f}"


def pt(p):
    return "(" + ",".join(f(c) for c in p) + ")"


def bez(points, segs):
    return "bezier([" + ",".join(pt(p) for p in points) + f"], segs={segs})"


def cubic(a, b, c, d, t):
    u = 1 - t
    return tuple(u**3 * a[i] + 3 * u * u * t * b[i] + 3 * u * t * t * c[i] + t**3 * d[i] for i in range(3))


def add(a, b, k=1.0):
    return tuple(a[i] + b[i] * k for i in range(3))


def unit(v):
    n = math.sqrt(sum(c * c for c in v)) or 1.0
    return tuple(c / n for c in v)


def lerp(a, b, k):
    return tuple(a[i] + (b[i] - a[i]) * k for i in range(3))


def script(v):
    r = random.Random(v["seed"])
    height, lean = v["height"], v["lean"]
    top = (lean, 0.0, height)
    trunk = bez([(0, 0, 0), (lean * 0.2, 0.05, height * 0.35), (lean * 0.9, -0.05, height * 0.7), top], 16)
    out = [
        "def ring(r) = [(r*cos(a*pi/4), r*sin(a*pi/4)) for a in range(8)]",
        "def vein(r) = [(r*cos(a*2*pi/3), r*sin(a*2*pi/3)) for a in range(3)]",
    ]
    out.append(f'trunk = sweep(ring(0.24), {trunk}, scale_end=0.55) | mat("trunk", color=(0.1,0.5,0.35))')
    sheets, lines = [], []
    for i in range(v["fronds"]):
        upright = i < 2
        angle = i * (2 * math.pi / v["fronds"]) + r.uniform(-0.2, 0.2)
        out_dir = (math.cos(angle), math.sin(angle), 0.0)
        side = (-out_dir[1], out_dir[0], 0.0)
        reach = v["reach"] * r.uniform(0.85, 1.1) * (0.55 if upright else 1.0)
        lift = r.uniform(0.6, 1.1) + (1.2 if upright else 0.0)
        wide = (0.5 if upright else 0.78) * r.uniform(0.9, 1.1)
        p0 = add(top, (0, 0, 0.05))
        p1 = add(add(p0, out_dir, reach * 0.3), (0, 0, 1), lift)
        p2 = add(add(p0, out_dir, reach * 0.7), (0, 0, 1), lift * 0.75)
        p3 = add(add(p0, out_dir, reach), (0, 0, 1), (0.6 if upright else -0.3) - r.uniform(0, 0.5))
        rib = (p0, p1, p2, p3)
        weights = (0.1, 0.65, 0.95, 0.12)
        left = tuple(add(add(rib[k], side, weights[k] * wide), (0, 0, 1), -0.3 * weights[k] * wide) for k in range(4))
        right = tuple(add(add(rib[k], side, -weights[k] * wide), (0, 0, 1), -0.3 * weights[k] * wide) for k in range(4))
        rows = []
        for k in range(9):
            t = k / 8.0
            c = cubic(*rib, t)
            l = cubic(*left, t)
            rr = cubic(*right, t)
            rows.append([l, lerp(l, c, 0.5), c, lerp(rr, c, 0.5), rr])
        grid = ",".join("[" + ",".join(pt(q) for q in row) + "]" for row in rows)
        sheets.append(f"sheet([{grid}], t=0.014)")
        for curve, radius in ((rib, 0.016), (left, 0.012), (right, 0.012)):
            lines.append(f"sweep(vein({radius}), {bez(list(curve), 4)})")
        for k in (2, 4, 6):
            l, m, rr = rows[k][0], rows[k][2], rows[k][4]
            control = tuple(2 * m[j] - (l[j] + rr[j]) / 2 for j in range(3))
            lines.append(f"sweep(vein(0.009), {bez([l, control, rr], 4)})")
    out.append(f'blades = [{",".join(sheets)}] | mat("blades", color=(0.2,1.0,0.5))')
    out.append(f'lines = [{",".join(lines)}] | mat("lines", color=(0.5,1.0,0.7))')
    out.append("tree = [trunk, blades, lines]")
    return "\n".join(out) + "\n"


def main():
    target = os.path.abspath("assets/models")
    os.makedirs(target, exist_ok=True)
    with tempfile.TemporaryDirectory() as work:
        for number, variant in enumerate(VARIANTS, start=1):
            source = os.path.join(work, f"palm_{number}.sculta")
            with open(source, "w") as handle:
                handle.write(script(variant))
            output = os.path.join(target, f"palm_{number}.glb")
            subprocess.run(
                ["npx", "-y", "sculta-3d", "eval", "--strict", "--scene", "--out", output, source],
                check=True,
                cwd=work,
                stdout=subprocess.DEVNULL,
            )
            print(number, os.path.getsize(output))


main()
