#!/usr/bin/env python3
"""Capture device, foldable, TV or cockpit window matrices and audit each rendered PNG."""
import argparse
import hashlib
import json
import math
import os
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
PROFILES = ("legacy", "phone", "2in1")
THEMES = ("light", "dark", "ink", "ink-dark")
SIZES = ("320x568", "360x780", "480x640", "600x720", "780x360",
         "840x640", "1200x800", "1440x900", "360x240", "360x640")
VISION_SIZES = ("480x360", "640x360", "800x600", "960x540", "1280x720",
                "1600x900", "1920x1080", "2560x1080")
INDEX = json.loads((ROOT / "doc/visual/review.json").read_text(encoding="utf-8"))

FOLDS = json.loads((ROOT / "test/fixtures/fold_windows.json").read_text(encoding="utf-8"))


COCKPIT = json.loads((ROOT / "test/fixtures/cockpit_windows.json").read_text(encoding="utf-8"))


def profiles(folds, vision, cockpit=False):
    if cockpit:
        return ("car",)
    if vision:
        return ("tv",)
    return FOLDS if folds else PROFILES


def capture(out, args):
    env = {k: v for k, v in os.environ.items()
           if k.lower() not in ("http_proxy", "https_proxy", "all_proxy", "node_options")}
    flutter = shutil.which(args.flutter)
    if not flutter:
        sys.exit("Provide --flutter or set PATH to the pinned SDK's bin directory.")
    icons = args.icons or Path(flutter).resolve().parent / (
        "cache/artifacts/material_fonts/MaterialIcons-Regular.otf")
    for font in (args.font, icons):
        if not font or not font.is_file():
            sys.exit("Provide a local CJK --font and the SDK's --icons font.")
    for profile in profiles(args.folds, args.vision, args.cockpit):
        cmd = [flutter, "test", "--no-pub", "-r", "expanded",
               f"--dart-define=HARMONY_UI_DEVICE={profile}",
               "--dart-define=DEVICE_MATRIX=true"]
        if args.folds:
            cmd.append("--dart-define=FOLD_MATRIX=true")
        subprocess.run([*cmd, "test/device_detection_test.dart"], check=True, env=env, cwd=ROOT)
        # The full design matrix includes the gallery-only QR code.
        example_flutter = str(args.example_flutter.resolve()) if args.example_flutter else flutter
        subprocess.run([example_flutter, *cmd[1:], f"--dart-define=VISUAL_OUT={out}",
                        f"--dart-define=VISUAL_FONT={args.font.resolve()}",
                        f"--dart-define=ICON_FONT={icons.resolve()}",
                        "test/visual_review_test.dart"],
                       check=True, env=env, cwd=ROOT / "example")
        if args.example_flutter and profile != "legacy":
            extra = ["test/official_cases_test.dart"]
            if args.vision or args.cockpit:
                scene = "cockpit" if args.cockpit else "vision"
                extra += [f"test/{scene}_page_test.dart", f"--dart-define={scene.upper()}_OUT={out}",
                          f"--dart-define=SCENE_FONT={args.font.resolve()}",
                          f"--dart-define=SCENE_ICON_FONT={icons.resolve()}"]
            subprocess.run([str(args.example_flutter.resolve()), *cmd[1:], *extra],
                           check=True, env=env, cwd=ROOT / "example")


def audit(out, folds=False, qr=False, vision=False, cockpit=False):
    from PIL import Image
    if qr:
        import zxingcpp
    crease_images = qr_images = 0
    if len(INDEX) != 42:
        sys.exit("Update the review inventory before regenerating coverage.")
    records = {}
    problems = []
    poses = {}
    center_lines = {}
    passive = None
    states = ("car", "moving", "passenger")
    for profile in (states if cockpit else profiles(folds, vision)):
        windows = {}
        if folds:
            for name, w, h, kind, axes, region, *stress in FOLDS[profile]:
                slot = f"{name}-{w}x{h}"
                scale, rtl = stress or (1, False)
                poses[name] = dict(profile=profile, slot=slot, width=w, height=h,
                                   kind=kind, axes=axes, region=region, scale=scale, rtl=rtl)
                windows[slot] = (w, h, scale, rtl, region)
                if kind == "table":
                    center_lines[slot] = [(0, y-1, w, y+1) for y in axes]
                if kind in ("book", "hinge"):
                    centers = axes if kind == "book" else [sum(axes)//2]
                    center_lines[slot] = [(x-1, 0, x+1, h) for x in centers]
        elif cockpit:
            for name, w, h, kind, _, region, scale, rtl in COCKPIT:
                slot = f"{w}x{h}"
                windows[slot] = (w, h, scale, rtl, region)
                poses[slot] = dict(name=name, kind=kind, region=region, scale=scale, rtl=rtl)
        elif vision:
            for slot in VISION_SIZES:
                w, h = map(int, slot.split("x"))
                stress = slot == "800x600"
                windows[slot] = (w, h, 1.3 if stress else 1, stress, [56, 22, w-56, h-22])
        else:
            for slot in SIZES:
                w, h = map(int, slot.split("x"))
                windows[slot] = (w, h, {"320x568": 1.3, "360x640": 2}.get(slot, 1),
                                 slot == "360x640", [0, 0, w, h])
        for mode in THEMES:
            for slot, (width, height, scale, rtl, region) in windows.items():
                base = out / profile / mode / slot
                meta = out / "car" / mode / slot if cockpit else base
                data = json.loads((meta / "checks.json").read_text())
                rects = data["rects"]
                if (set(rects) != set(INDEX) or
                        set(p.stem for p in base.glob("*.png")) != set(INDEX) or
                        data["rtl"] != rtl or data["scale"] != scale):
                    problems.append(str(base))
                    continue
                if vision:
                    if passive is None:
                        passive = set(data["passive"])
                    if (set(data["passive"]) != passive or len(passive) != 12 or
                            set(data["focus"]) != set(INDEX) - passive):
                        problems.append(f"{base} focus inventory")
                for slug, rect in rects.items():
                    name = f"{profile}/{mode}/{slot}/{slug}.png"
                    path = out / name
                    boxes = {} if cockpit and profile != "car" else {"rect": rect}
                    if vision and slug not in passive:
                        boxes["focus"] = data["focus"][slug]
                    for label, box in boxes.items():
                        x, y, w, h = box
                        if not (all(map(math.isfinite, box)) and w > 0 and h > 0 and
                                x >= region[0]-.01 and y >= region[1]-.01 and
                                x+w <= region[2]+.01 and y+h <= region[3]+.01):
                            problems.append(f"{name} {label} {box}")
                    # Read rendered pixels only. Compare RGB channels separately
                    # so that an opaque single-colour canvas cannot pass.
                    with Image.open(path) as image:
                        colors = (image.crop(region) if cockpit else image).getextrema()
                        if (image.size != (width, height) or image.mode not in ("RGB", "RGBA")
                                or max(b-a for a, b in colors[:3]) < 8 or
                                (image.mode == "RGBA" and colors[3][1] == 0)):
                            problems.append(f"{name} {image.size} {colors}")
                        # In these single-page samples the crease itself must
                        # contain only a uniform background or modal scrim.
                        if slot in center_lines:
                            crease_images += 1
                            for line in center_lines[slot]:
                                extrema = image.crop(line).getextrema()
                                if max(b-a for a, b in extrema[:3]) > 8:
                                    problems.append(f"{name} pixels on crease {line}")
                        if qr and slug == "qrcode":
                            qr_images += 1
                            result = zxingcpp.read_barcode(image)
                            if cockpit and profile == "moving":
                                if result:
                                    problems.append(f"{name} QR exposed while driving")
                            elif not result or result.text != "harmony_ui":
                                problems.append(f"{name} QR decode failed")
                    records[name] = {k: [round(v, 2) for v in b] for k, b in boxes.items()}
                    records[name]["sha256"] = hashlib.sha256(path.read_bytes()).hexdigest()
    if problems:
        sys.exit("\n".join(problems[:30]) + f"\n{len(problems)} failed checks")
    (out / "checks.json").write_text(json.dumps(records, separators=(",", ":")))
    coverage = ROOT / "doc/harmony-design" / (
        "COCKPIT.md" if cockpit else "VISION.md" if vision else "DEVICE-COVERAGE.md")
    notes = {}
    for line in coverage.read_text(encoding="utf-8").splitlines():
        fields = [cell.strip() for cell in line.strip("|").split("|")]
        if cockpit and len(fields) == 2 and fields[0] in INDEX:
            notes[INDEX[fields[0]]["name"]] = fields[1]
        elif vision and len(fields) == 3 and fields[1] in ("展示", "确认", "横向", "下"):
            notes[fields[0]] = fields[1:]
        elif not vision and len(fields) == 4 and fields[0].isdigit():
            notes[fields[1].split("]")[0].lstrip("[")] = fields[2:]
    if set(notes) != {row["name"] for row in INDEX.values()}:
        sys.exit("Update the per-control device coverage notes.")
    items = {}
    for slug, row in INDEX.items():
        if vision and ((slug in passive) != (notes[row["name"]][0] == "展示")):
            sys.exit(f"{slug} focus coverage differs from {coverage.name}")
        ref = ROOT / "doc/reference/design/img" / f"{slug}_{row['image']:02}.png"
        items[slug] = dict(name=row["name"], symbol=row["symbol"], notes=notes[row["name"]],
                           url="https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/" + row["design"],
                           reference=ref.as_uri() if ref.exists() else None,
                           image=row["image"],
                           changed=0 if folds or vision or cockpit else sum(records[f"phone/{m}/{s}/{slug}.png"]["sha256"] !=
                                       records[f"2in1/{m}/{s}/{slug}.png"]["sha256"]
                                       for m in THEMES for s in SIZES))
    view = "vision_review.html" if vision else "fold_review.html" if folds else "device_review.html"
    if cockpit:
        view = "cockpit_review.html"
    template = (ROOT / "tool" / view).read_text(encoding="utf-8")
    dataset = dict(items=items, modes=THEMES, sizes=SIZES, profiles=PROFILES, poses=poses,
                   bounds={k:v["rect"] for k,v in records.items() if "rect" in v})
    if cockpit:
        scenes = (["parked", "moving", "passenger", "right", "hicar", "offline"]
                  if (out / "scenes").exists() else [])
        for scene in scenes:
            size = (520, 600) if scene == "hicar" else (1280, 720)
            for mode in THEMES:
                with Image.open(out / "scenes" / mode / f"{scene}.png") as image:
                    if image.size != size or len(image.getcolors(1) or []) == 1:
                        sys.exit(f"Invalid scene: {mode}/{scene}")
        dataset.update(sizes=list(poses), profiles=states, scenes=scenes)
        print(f"{len(scenes)*len(THEMES)} cockpit scenes")
    if vision:
        scenes = ["home", "library", "player", "menu", "settings"] if (out / "scenes").exists() else []
        for scene in scenes:
            for mode in THEMES:
                with Image.open(out / "scenes" / mode / f"{scene}.png") as image:
                    if image.size != (1280, 720) or len(image.getcolors(1) or []) == 1:
                        sys.exit(f"Invalid scene: {mode}/{scene}")
        dataset.update(sizes=VISION_SIZES, profiles=["tv"], scenes=scenes,
                       focus={k: v["focus"] for k, v in records.items() if "focus" in v})
    (out / "index.html").write_text(template.replace("/*DATA*/", json.dumps(
        dataset, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")), encoding="utf-8")
    if vision:
        print(f"{len(dataset['focus'])} focus checks, {len(scenes)*len(THEMES)} scene images, "
              f"{qr_images} QR checks")
    elif cockpit:
        print(f"{qr_images} QR checks")
    else:
        print(f"{crease_images} crease checks, {qr_images} QR checks")
    print(f"{len(records)} verified screenshots · {out / 'index.html'}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path, help="local report directory outside the source tree")
    parser.add_argument("--audit-only", action="store_true", help="check existing captures")
    parser.add_argument("--flutter", default="flutter")
    parser.add_argument("--font", type=Path)
    parser.add_argument("--icons", type=Path)
    parser.add_argument("--example-flutter", type=Path, help="SDK for the gallery matrix and additional scene interactions")
    profile = parser.add_mutually_exclusive_group()
    profile.add_argument("--cockpit", action="store_true", help="run cockpit and HiCar checks")
    profile.add_argument("--vision", action="store_true", help="run the TV and remote matrix")
    profile.add_argument("--folds", action="store_true", help="run the foldable posture matrix")
    parser.add_argument("--qr", action="store_true", help="decode QR samples with zxing-cpp")
    args = parser.parse_args()
    out = args.out.resolve()
    if not args.audit_only:
        capture(out, args)
    audit(out, args.folds, args.qr, args.vision, args.cockpit)


if __name__ == "__main__":
    main()
