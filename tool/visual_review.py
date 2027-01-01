#!/usr/bin/env python3
"""查询评审记录，或由本地官方镜像和 Flutter 目录重建对照页。"""
import argparse
from collections import Counter
from html import escape
import json
from pathlib import Path
import re
import sys

from gen_ai_catalog import parse_file

ROOT = Path(__file__).resolve().parents[1]
DOC = ROOT / 'doc'
VIS = DOC / 'visual'
REF = DOC / 'reference'
BASE = 'https://developer.huawei.com/consumer/cn/doc/'
THEMES = ('light', 'dark', 'ink', 'ink-dark')


def read(path):
    return path.read_text(encoding='utf-8')


def load(path):
    return json.loads(read(path))


def require(condition, message):
    if not condition:
        raise ValueError(message)


def records(notes):
    ux = load(DOC / 'ux-images.index.json')
    catalog = load(DOC / 'ai/catalog.json')
    symbols = {x['name']: x for x in catalog['symbols']}
    fixture = read(ROOT / 'example/test/visual_review_test.dart').split('void _open(')[0]
    require(set(notes) == set(ux) == set(catalog['designSlugs']) and len(notes) == 42,
            '评审、设计索引与公开目录的控件集合不一致')
    cases = {p.stem for p in (VIS / 'official/controls').glob('*.webp')}
    require(cases == set(notes), '官方案例截图与 42 项控件不一致')
    for slug, row in notes.items():
        require(row.get('caseNote', '').strip(), f'{slug} 缺少示例差异')
        with (VIS / 'official/controls' / (slug + '.webp')).open('rb') as source:
            header = source.read(12)
        require(header[:4] == b'RIFF' and header[8:] == b'WEBP', f'{slug} 示例截图损坏')
        require(row['design'] == ux[slug]['doc'], f'{slug} 设计文档已变化')
        require(f"'{slug}':" in fixture, f'{slug} 缺少渲染样本')
        require(row['priority'] in ('P1', 'P2', 'P3') and all(row.values()), slug)
        require(row.get('interaction', '').strip(), f'{slug} 缺少光感与交互复审记录')
        if 'exampleFile' in row:
            symbol = next(s for s in parse_file(row['exampleFile']) if s['name'] == row['symbol'])
        else:
            symbol = symbols[row['symbol']]
        test_file = row.get('testFile', 'test/' + row['priority'].lower() + '_test.dart')
        suite = read(ROOT / test_file)
        regression = []
        for name in row['tests']:
            match = re.search(r"testWidgets\(\s*'" + re.escape(name) + "'", suite)
            require(match, f'{slug} 找不到回归用例 {name}')
            regression.append(dict(name=name, file=test_file,
                                   line=suite.count('\n', 0, match.start()) + 1))
        require(all(re.fullmatch('[a-f0-9]{40}', sha) for sha in row['commits']),
                f'{slug} 提交标识无效')
        image = f"{slug}_{row['image']:02}.png"
        require(row['image'] in [e['n'] for e in ux[slug]['images']], image)
        require((REF / 'design/img' / image).is_file(), image)
        design = read(REF / 'design' / (row['design'] + '.md'))
        require(design.splitlines()[0].strip() == '# ' + row['name'], slug)
        api = read(REF / 'api' / (row['api'] + '.md'))
        heading = re.search(r'^#+ 示例', api, re.M)
        start = heading.start() if heading else 0
        offset = api.find(row['example'], start)
        require(offset >= 0, f"{slug} 官方示例变化，检查 {row['example']}")
        line = api.count('\n', 0, offset) + 1
        ref = row['api'].lower().removeprefix('hds-')
        if ref.startswith('hds'):
            ref = 'ui-design-' + ref
        if 'source' in row:
            require((REF / 'source' / (row['source'] + '.ets')).is_file(), slug)
        changed = []
        for theme in THEMES:
            path = Path(theme) / (slug + '.png')
            current = (VIS / 'current' / path).read_bytes()
            require(current[:8] == b'\x89PNG\r\n\x1a\n', str(path))
            before = VIS / 'before' / path
            if before.exists() and before.read_bytes() != current:
                changed.append(theme)
        yield dict(row, slug=slug, imageFile=image, changed=changed, regression=regression,
                   designUrl=BASE + 'design-guides/' + row['design'],
                   apiUrl=BASE + 'harmonyos-references/' + ref,
                   sampleLine=line, file=symbol['file'], line=symbol['line'])


def markdown(rows):
    lines = ['# 42 项视觉差异和验收清单', '',
             '由 tool/visual_review.py 生成。修改 review.json 后重新生成。'
             ' [执行计划](README.md) · [并排对照](index.html) · [交互关键帧和模拟器实拍](motion.html)', '',
             'P1 至 P3 表示原计划批次。每项已做首轮修改，待办和验收目标仍须逐条核验。'
             '图号是本次选取的代表图。'
             '单个样本只覆盖注明的状态，示例行号对应本地官方快照。', '']
    for priority in ['P1', 'P2', 'P3']:
        group = [r for r in rows if r['priority'] == priority]
        lines.extend([f'## {priority} · {len(group)} 项', ''])
        for r in group:
            slug = r['slug']
            images = ' · '.join(f'[{title}](current/{mode}/{slug}.png)'
                                for mode, title in zip(THEMES, ('浅色', '深色', '墨屏', '深纸墨屏')))
            old = ' · '.join(f'[改前 {mode}](before/{mode}/{slug}.png)'
                             for mode in r['changed'])
            if old:
                images += ' · ' + old
            extra = ''
            if 'source' in r:
                extra = f" · [{r['source']}.ets](../reference/source/{r['source']}.ets)"
            commits = '、'.join(f"`{sha[:7]}`" for sha in r['commits'])
            tests = ' · '.join(f"[{t['name']}](../../{t['file']}#L{t['line']})"
                               for t in r['regression'])
            lines.extend([
                f"### {r['name']} · {slug} · {r['area']}", '',
                f"[设计]({r['designUrl']}) · [图 {r['image']:02}](../reference/design/img/{r['imageFile']})"
                f" · [开发文档]({r['apiUrl']}) · [示例 L{r['sampleLine']}](../reference/api/{r['api']}.md#L{r['sampleLine']})"
                f" · [`{r['symbol']}`](../../{r['file']}#L{r['line']}){extra}", '',
                f"- **对照**　{r['difference']}",
                f"- **首轮**　{r['change']}",
                f"- **本次复审**　{r['interaction']}",
                f"- **[官方案例渲染对照](index.html?mode=case#{slug})**　{r['caseNote']}"
                f" [查看截图](official/controls/{slug}.webp)",
                f"- **首轮提交与回归**　{commits} · {tests}",
                f"- **待办**　{r['gap']}",
                f"- **验收**　{r['acceptance']}", '', images, ''])
    return '\n'.join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('keyword', nargs='?', help='按控件、优先级、效果或代码搜索')
    parser.add_argument('--check', action='store_true', help='校验镜像、样本和生成物，不写文件')
    args = parser.parse_args()
    notes = load(VIS / 'review.json')
    if args.keyword:
        for slug, row in notes.items():
            if args.keyword.casefold() in (slug + str(row)).casefold():
                print(slug, json.dumps(row, ensure_ascii=False, indent=2))
        return
    rows = list(records(notes))
    require((VIS / 'motion.html').is_file(), '缺少交互关键帧对照页')
    for theme in THEMES:
        for state in ('idle', 'down', 'hold', 'move', 'release', 'rest'):
            for phase in ('before', 'after'):
                frame = VIS / 'motion' / phase / f'{theme}-{state}.webp'
                with frame.open('rb') as source:
                    header = source.read(12)
                require(header[:4] == b'RIFF' and header[8:] == b'WEBP', str(frame))
    rows_html = read(VIS / 'motion.html')
    photos = set(re.findall(r'motion/simulator/([a-z-]+[.]jpg)', rows_html))
    require(photos and photos == {p.name for p in (VIS / 'motion/simulator').glob('*.jpg')},
            '模拟器实拍文件与对照页不一致')
    payload = json.dumps(rows, ensure_ascii=False, indent=1).replace('<', r'\u003c')
    template = read(ROOT / 'tool/visual_review.html')
    date = load(REF / 'manifest.json')['referenceFetchedAt'][:10]
    html = template.replace('__ROWS__', payload).replace('__DATE__', escape(date))
    for path, content in [(VIS / 'index.html', html), (VIS / 'CHECKLIST.md', markdown(rows))]:
        if args.check:
            require(path.exists() and read(path) == content, f'{path} 需要重新生成')
        else:
            path.write_text(content, encoding='utf-8')
    print('OK', len(rows), '项', dict(Counter(r['priority'] for r in rows)),
          sum(bool(r['changed']) for r in rows), '项静态变化',
          sum(len(r['changed']) for r in rows), '张前后差异')


if __name__ == '__main__':
    try:
        main()
    except (OSError, KeyError, ValueError) as error:
        sys.exit(f'校验失败，检查本地镜像和评审记录。{error}')
