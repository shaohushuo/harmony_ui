#!/usr/bin/env python3
"""Assemble GitHub Pages after building the Flutter preview into example/build/web."""
from pathlib import Path
import json
import re
import shutil
import textwrap
import zlib

ROOT = Path(__file__).resolve().parents[1]
LIB = ROOT / "example/lib"
OUT = ROOT / "example/build/pages"

# Organize by user task. The sample source and public declaration can differ
# from the representative design symbol (e.g. a wheel in a date picker).
GROUPS = {
    "导航": "bottomtab titlebar chipsgroup swiper",
    "展示": ("subheader alphabetindexer scrollbar divider blank badge text textclock "
            "image datapanel progress qrcode toast popup component_snackbar"),
    "操作": "button togglebutton chips select toolbar component_actionbar menu",
    "输入": "search textinput textselection patternlock counter",
    "选择": "checkbox radio toggleswitch slider rating segmentbutton picker color",
    "容器": "list dialog bindsheet",
}
SCENES = {
    "discover": "bottomtab", "album": "togglebutton", "settings": "toggleswitch",
    "contacts": "search", "player": "slider", "journal": "textclock",
    "booking": "counter", "storage": "datapanel",
}
CASES = {
    "navigation": "bottomtab titlebar chipsgroup swiper subheader toolbar select search chips",
    "content": "alphabetindexer scrollbar list divider blank badge text textclock image textinput patternlock",
    "selection": "button togglebutton counter rating segmentbutton checkbox radio toggleswitch picker color",
    "feedback": "datapanel progress qrcode slider component_actionbar",
    "overlay": "textselection menu popup dialog bindsheet toast component_snackbar",
}


def extract_call(path, symbol, start=0):
    """Return a real invocation with its source anchor, including nested callbacks."""
    source = path.read_text()
    call = re.search(rf"\b{symbol}(?:<[^>]+>)?(?:\.\w+)?\(", source[start:])
    if not call:
        raise ValueError(f"Cannot find {symbol} in {path}")
    offset = start + call.start()
    depth = 1
    for token in re.finditer(r"""//[^\n]*|'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*"|[()]""",
                             source[start + call.end():]):
        if token.group() == '(':
            depth += 1
        if token.group() == ')':
            depth -= 1
        if not depth:
            end = start + call.end() + token.end()
            line = source.count('\n', 0, offset) + 1
            head, _, tail = source[offset:end].partition('\n')
            return {"code": (head + '\n' + textwrap.dedent(tail)).strip(),
                    "source": f"{path.relative_to(ROOT)}#L{line}"}
    raise ValueError(f"Unclosed call to {symbol}")


def catalog():
    api = json.loads((ROOT / 'doc/ai/catalog.json').read_text())
    symbols = {x['name']: x for x in api['symbols']}
    notes = json.loads((ROOT / 'doc/visual/review.json').read_text())
    official = LIB / 'official'
    cases = (official / 'catalog.dart').read_text()
    hints = dict(re.findall(r"OfficialCase\(\s*'(\w+)',\s*'[^']+',\s*\d+,\s*'([^']+)'", cases))
    files = {k: f for f, keys in CASES.items() for k in keys.split()}
    groups = {k: name for name, keys in GROUPS.items() for k in keys.split()}
    if not (notes.keys() == groups.keys() == hints.keys() == files.keys() and len(notes) == 42):
        raise ValueError('Gallery, documentation and preview samples must cover the same 42 controls')
    controls = {}
    for slug, group in groups.items():
        row = notes[slug]
        symbol = {'picker': 'OhosDatePicker', 'chipsgroup': 'OhosChipGroup'}.get(slug, row['symbol'])
        rec = symbols[symbol]
        path = official / f'{files[slug]}_cases.dart'
        entry = {'list': 'listCase', 'subheader': 'subheadCase', 'search': 'searchCase',
                 'button': 'buttonCase', 'divider': 'dividerCase', 'text': 'textCase'}.get(slug)
        start = path.read_text().index(f'Widget {entry}(') if entry else 0
        params = rec['params'] if 'params' in rec else rec['constructors'][0]['params']
        controls[slug] = dict(name=row['name'], symbol=symbol, group=group, hint=hints[slug],
                              definition=f"{rec['file']}#L{rec['line']}", design=row['design'],
                              params=[p for p in params if p['name'] != 'key'],
                              **extract_call(path, symbol, start))

    scenes = {}
    gallery = (LIB / 'scenes/scene_gallery.dart').read_text()
    for slug, focus in SCENES.items():
        path = LIB / f'scenes/{slug}_scene.dart'
        name = slug.capitalize() + 'Scene'
        match = re.search(r"GalleryScene\(\s*'([^']+)',\s*'([^']+)',\s*Icons\.\w+,\s*" +
                          name + r"\(\),\s*\[(.*?)\]", gallery, re.S)
        if not match:
            raise ValueError(f"Missing gallery scene {slug}")
        title, summary, ids = match.groups()
        links = re.findall(r"'(\w+)'", ids)
        if focus not in links:
            raise ValueError(f"Missing primary control for {slug}")
        samples = {}
        for key in links:
            symbol = controls[key]['symbol']
            if re.search(rf'\b{symbol}\b', path.read_text()):
                samples[key] = extract_call(path, symbol)
        scenes[slug] = dict(name=title, hint=summary, controls=links, focus=focus,
                            source=str(path.relative_to(ROOT)), samples=samples)
    if sorted(k for s in scenes.values() for k in s['controls']) != sorted(controls):
        raise ValueError('Every control must have a scene')
    return dict(version=api['version'], controls=controls, scenes=scenes)


def palette():
    """Translate the package's ARGB tokens to the CSS RGBA order."""
    source = (ROOT / 'lib/src/theme/ohos_colors.dart').read_text()
    colors = {name: '#' + value[2:] + value[:2] for name, value in
              re.findall(r'static const Color (\w+) = Color\(0x([0-9A-Fa-f]{8})\);', source)}
    pairs = {
        'page': ('background', 'backgroundDark'),
        'surface': ('compBackgroundPrimary', 'compBackgroundPrimaryDark'),
        'popup': ('popup', 'popupDark'),
        'accent': ('highlight', 'highlightDark'),
        'blue': ('highlight', 'highlightTextDark'),
        'ink': ('textPrimaryLight', 'textPrimaryDark'),
        'muted': ('textSecondaryLight', 'textSecondaryDark'),
        'tint': ('emphasizeTertiary', 'emphasizeSecondaryDark'),
        'hover': ('interactiveHover', 'interactiveHoverDark'),
        'line': ('interactivePressed', 'interactivePressedDark'),
        'paper': ('inkBackground', 'inkBackgroundDark'),
        'print': ('inkForeground', 'inkForegroundDark'),
    }
    return ''.join(selector + '{' + ''.join(f'--{key}:{colors[names[i]]};'
                                           for key, names in pairs.items()) + '}\n'
                   for i, selector in enumerate((':root', ':root[data-dark]')))


def build():
    data = catalog()
    web = ROOT / 'example/build/web'
    if not (web / 'main.dart.js').is_file():
        raise SystemExit("Build example/web_preview/main.dart for web first")
    if OUT.exists():
        shutil.rmtree(OUT)
    shutil.copytree(ROOT / 'site', OUT)
    shutil.copytree(web, OUT / 'demo')
    (OUT / 'palette.css').write_text(palette())
    shutil.copyfile(ROOT / 'assets/brand/logo.svg', OUT / 'logo.svg')
    shutil.copyfile(ROOT / 'assets/brand/themes.jpg', OUT / 'media/themes.jpg')
    (OUT / 'catalog.json').write_text(json.dumps(data, ensure_ascii=False))
    shutil.copyfile(ROOT / 'example/assets/scenes/coast_1.jpg', OUT / 'media/sunset.jpg')
    # WebKit may lose gradient paint servers on external SVG <use> elements.
    # Keep all symbols and their referenced fills in the same document.
    sprite = (OUT / 'media/desktop.svg').read_text()

    def asset_url(match):
        name = match.group(1)
        return f'"{name}?v={zlib.crc32((OUT / name).read_bytes()):08x}"'

    for page in OUT.glob("*.html"):
        html = page.read_text().replace('{{version}}', data['version'])
        html = html.replace('<!-- desktop-symbols -->', sprite)
        # Avoid pairing cached layout rules with updated markup on Pages.
        page.write_text(re.sub(r'"([a-z]+\.(?:css|js))"', asset_url, html))
    print(f"Built {OUT} with {len(data['controls'])} controls and {len(data['scenes'])} scenes")


if __name__ == '__main__':
    build()
