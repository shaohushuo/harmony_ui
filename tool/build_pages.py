#!/usr/bin/env python3
"""Assemble GitHub Pages after building the Flutter preview into example/build/web."""
from pathlib import Path
import json
import re
import shutil
import textwrap
import zlib

from gen_ai_catalog import parse_file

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


def gallery_pages(symbols):
    """Read the original category builders, including pages outside the 42 official cases."""
    main = (LIB / 'main.dart').read_text()
    sources = {}
    for filename in re.findall(r"import '(pages/\w+\.dart)';", main):
        path = LIB / filename
        text = path.read_text()
        for match in re.finditer(r'^class (\w+Page) extends ', text, re.M):
            sources[match[1]] = (path, match.start())

    pages = {
        'desktop': ('体验桌面', '点图标打开应用，左右滑动浏览场景。长按可打开快捷菜单，底部可搜索或恢复最近任务。', '体验入口', LIB / 'desktop/desktop_page.dart', 0),
        'themes': ('主题中心', '预览四色主题，更换桌面和所有应用的外观。', '体验入口', LIB / 'desktop/theme_page.dart', 0),
        'scenes': ('场景演示', '在应用场景、动效和完整画廊之间切换。', '体验入口', LIB / 'scenes/scene_gallery.dart', 0),
        'official': ('官方案例', '浏览 41 个库控件和二维码示例。', '体验入口', LIB / 'official/official_gallery.dart', 0),
        'light': ('沉浸光感', '移动触点，比较三种强度、五档材质和按压阴影。', '体验入口', LIB / 'desktop/light_page.dart', 0),
        'settings': ('体验设置', '调整设备、外观、字号、动效速度和光感。', '体验入口', LIB / 'desktop/settings_page.dart', 0),
        'home': ('完整画廊', '选择分类进入示例，使用返回按钮回到目录。', '互动演示',
                 LIB / 'main.dart', main.index('class HomePage ')),
    }
    # These child routes are reachable inside the gallery but not listed on its home.
    nested = [
        ('explore', '探索 · 滚动收起搜索框', '向上滚动，让搜索框收起。向下滚动可重新展开。'),
        ('game', '游戏 · 分类移入标题栏', '向上滚动让分类栏吸顶，再横向切换游戏分类。'),
        ('safe-area', '安全区对照', '切换模拟安全区，比较两栏内容的上下边缘。'),
    ]
    for slug, name, hint in nested:
        if slug == 'safe-area':
            path = LIB / 'pages/safe_area_page.dart'
            group = '专题演示'
        else:
            path = LIB / 'official/immersive_sample.dart'
            group = '沉浸光感'
        pages[slug] = (name, hint, group, path, 0)

    entries = re.findall(r"GalleryCategory\(\s*title: '([^']+)',\s*subtitle: '([^']+)',"
                         r"\s*icon: [^,]+,\s*builder: \([^)]+\) =>\s*(?:const )?(\w+)\([^\n]*\),", main)
    if len(entries) != main.count('GalleryCategory(') - 1:
        raise ValueError('Cannot read every HomePage category builder')
    for name, hint, widget in entries:
        if widget in ('SceneGallery', 'OfficialGallery'):
            continue  # Their individual scenes, cases and immersive examples have direct entries.
        path, start = sources[widget]
        slug = re.sub(r'(?<!^)([A-Z])', r'-\1', widget[:-4]).lower()
        group = '经典示例' if slug.startswith('classic-') else '分类演示' if name.endswith('类') else '专题演示'
        if slug == 'motion':
            group = '互动演示'
        pages[slug] = (name, hint, group, path, start)
    primary = {
        'desktop': 'OhosLightMaterial', 'light': 'OhosLightMaterial',
        'scenes': 'OhosMotionSection', 'official': 'OhosSearchBar', 'settings': 'OhosSlider',
        'home': 'OhosPageRoute', 'motion': 'OhosSharedContainer',
        'explore': 'OhosSearchBar', 'game': 'OhosChipGroup', 'navigation': 'OhosAppBar',
        'app-bar-title': 'OhosAppBar', 'input': 'OhosTextField', 'icons': 'OhosSegmentedButton',
        'kit': 'OhosLightSource', 'classic-feedback': 'OhosProgressIndicator',
    }
    demos = {}
    for slug, (name, hint, group, path, start) in pages.items():
        text = path.read_text()
        end = min((offset for file, offset in sources.values() if file == path and offset > start),
                  default=len(text))
        body = text[start:end]
        titles = re.findall(r"DemoSection\(\s*title: '([^']+)'", body)
        if slug == 'motion':
            titles.extend(re.findall(r"(?:heading|button)\(\s*'([^']+)'", body))
            titles.extend(['动效中心','基础动效','控件微动效','光感动效','列表重排','帧耗时','共享元素', '共享容器', '搜索转场', '新建', '编辑', '层级', '非线性形变'])
        samples = {}
        for call in re.finditer(r'\b((?:show)?Ohos\w+|ExampleQrCode)(?:<[^>()]+>)?(\.\w+)?\(', body):
            symbol = call[1]
            if symbol in samples or symbol not in symbols:
                continue
            rec = symbols[symbol]
            constructor = symbol + (call[2] or '')
            signature = rec if 'params' in rec else next(
                (c for c in rec.get('constructors', []) if c['name'] == constructor), None)
            if not signature or not signature['params']:
                continue
            params = [p for p in signature['params'] if p['name'] != 'key']
            if not params:
                continue
            samples[symbol] = dict(symbol=symbol, params=params,
                                   definition=f"{rec['file']}#L{signature['line']}",
                                   **extract_call(path, symbol, start + call.start()))
        if not samples:
            raise ValueError(f'No public example calls found for {name}')
        focus = primary.get(slug, next(iter(samples)))
        if focus not in samples:
            raise ValueError(f'Missing {focus} in {name}')
        demos['gallery-' + slug] = dict(name=name, hint=hint, group=group, samples=samples,
                                        titles=titles, focus=focus, source=str(path.relative_to(ROOT)))
    return demos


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
        if 'exampleFile' in row:
            if symbol in symbols:
                raise ValueError(f'{symbol} must remain example-only')
            symbols[symbol] = next(s for s in parse_file(row['exampleFile']) if s['name'] == symbol)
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
    return dict(version=api['version'], controls=controls, scenes=scenes, demos=gallery_pages(symbols))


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
    print(f"Built {OUT} with {len(data['controls'])} controls, {len(data['scenes'])} scenes and {len(data['demos'])} gallery pages")


if __name__ == '__main__':
    build()
