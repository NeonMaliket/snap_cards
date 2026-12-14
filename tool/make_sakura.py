import math
import os
import json
import random
import struct
import subprocess
import tempfile

VARIANTS = [
    dict(seed=11, limbs=6, height=3.4, lean=0.15, reach=(1.0, 1.5), per=90, radius=0.55),
    dict(seed=22, limbs=8, height=2.5, lean=-0.1, reach=(1.6, 2.3), per=85, radius=0.6),
    dict(seed=33, limbs=6, height=3.0, lean=0.45, reach=(1.2, 1.9), per=100, radius=0.55),
    dict(seed=44, limbs=7, height=2.7, lean=0.05, reach=(1.0, 1.4), per=115, radius=0.65),
    dict(seed=55, limbs=7, height=3.2, lean=-0.3, reach=(1.3, 2.0), per=95, radius=0.6),
]


def f(v):
    return f"{v:.3f}"


def pt(p):
    return "(" + ",".join(f(c) for c in p) + ")"


def bez(points, segs):
    return "bezier([" + ",".join(pt(p) for p in points) + f"], segs={segs})"


def quad(a, c, e, t):
    u = 1 - t
    return tuple(u * u * a[i] + 2 * u * t * c[i] + t * t * e[i] for i in range(3))


def script(v):
    r = random.Random(v["seed"])
    height, lean = v["height"], v["lean"]
    limbs, twigs, centers = [], [], []
    for i in range(v["limbs"]):
        angle = i * (2 * math.pi / v["limbs"]) + r.uniform(-0.25, 0.25)
        reach = r.uniform(*v["reach"])
        base = height * (0.6 + 0.34 * i / v["limbs"])
        start = (0.1 * math.cos(angle) + lean * base / height * 0.4, 0.1 * math.sin(angle), base)
        control = (start[0] + 0.5 * reach * math.cos(angle), start[1] + 0.5 * reach * math.sin(angle), base + 0.7)
        end = (start[0] + reach * math.cos(angle), start[1] + reach * math.sin(angle), base + 1.1 + r.uniform(0, 0.5))
        limbs.append((start, control, end))
        centers.append(end)
        for j in range(4):
            s = quad(start, control, end, 0.4 + 0.15 * j)
            spread = angle + r.uniform(-0.9, 0.9)
            length = r.uniform(0.5, 0.9)
            e = (s[0] + length * math.cos(spread), s[1] + length * math.sin(spread), s[2] + r.uniform(0.1, 0.6))
            mid = ((s[0] + e[0]) / 2, (s[1] + e[1]) / 2, (s[2] + e[2]) / 2 + 0.1)
            twigs.append((s, mid, e))
            centers.append(e)
    out = [
        "def circle(r) = [(r*cos(a*pi/3), r*sin(a*pi/3)) for a in range(6)]",
        "def vein(r) = [(r*cos(a*2*pi/3), r*sin(a*2*pi/3)) for a in range(3)]",
    ]
    trunk = bez([(0, 0, 0), (lean * 0.5, 0.05, height * 0.37), (-lean * 0.4, 0, height * 0.7), (lean, 0.02, height)], 14)
    out.append(f'trunk = sweep(circle(0.2), {trunk}, scale_end=0.5) | mat("trunk", color=(0.1,0.04,0.18))')
    radii = (0.2, 0.18, 0.14, 0.1)
    centre = [(0, 0, 0), (lean * 0.5, 0.05, height * 0.37), (-lean * 0.4, 0, height * 0.7), (lean, 0.02, height)]
    rails = []
    for turn in range(4):
        a = turn * math.pi / 2 + 0.4
        rails.append(bez([(c[0] + radii[k] * math.cos(a), c[1] + radii[k] * math.sin(a), c[2]) for k, c in enumerate(centre)], 12))
    items = ",".join(f"sweep(vein(0.014), {rail})" for rail in rails)
    out.append(f'rails = [{items}] | mat("rails", color=(1.0,0.4,0.87))')
    items = ",".join(f"sweep(circle(0.075), {bez(list(l), 10)}, scale_end=0.35)" for l in limbs)
    out.append(f'limbs = [{items}] | mat("limbs", color=(0.14,0.05,0.22))')
    items = ",".join(f"tube({bez(list(t), 4)}, r=0.024)" for t in twigs)
    if twigs:
        out.append(f'twigs = [{items}] | mat("twigs", color=(0.18,0.06,0.26))')
    out.append("tree = [trunk, rails, limbs, twigs]")
    return "\n".join(out) + "\n", centers


def crown(path, centers, radius):
    data = bytearray(open(path, "rb").read())
    size, _ = struct.unpack("<I4s", data[12:20])
    document = json.loads(data[20 : 20 + size])
    rest = bytes(data[20 + size :])
    for c in centers:
        document["nodes"].append(
            {
                "name": "crown",
                "translation": [round(c[0], 3), round(c[2], 3), round(-c[1], 3)],
                "scale": [radius, radius, radius],
            }
        )
        document["scenes"][0]["nodes"].append(len(document["nodes"]) - 1)
    text = json.dumps(document, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    total = 12 + 8 + len(text) + len(rest)
    open(path, "wb").write(
        b"glTF" + struct.pack("<II", 2, total) + struct.pack("<I4s", len(text), b"JSON") + text + rest
    )


def main():
    target = os.path.abspath("assets/models")
    os.makedirs(target, exist_ok=True)
    with tempfile.TemporaryDirectory() as work:
        for number, variant in enumerate(VARIANTS, start=1):
            text, centers = script(variant)
            source = os.path.join(work, f"sakura_{number}.sculta")
            with open(source, "w") as handle:
                handle.write(text)
            output = os.path.join(target, f"sakura_{number}.glb")
            subprocess.run(
                ["npx", "-y", "sculta-3d", "eval", "--strict", "--scene", "--out", output, source],
                check=True,
                cwd=work,
                stdout=subprocess.DEVNULL,
            )
            crown(output, centers, variant["radius"])
            print(number, len(centers), os.path.getsize(output))


main()
