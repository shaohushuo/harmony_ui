#!/usr/bin/env python3
"""校验 42 项场景证据并生成可逐项查看的并排对照和 Markdown 清单。"""
import argparse
import json
from html import escape
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
VISUAL = ROOT / 'doc' / 'visual'
REFERENCE = VISUAL.parent / 'reference' / 'design' / 'img'
EVIDENCE = VISUAL / 'scene-shots'
BASELINE = '23af372'
TITLE = '42 个控件的场景视觉复审'
METHOD = (
    '左栏取组件对照页使用的官方配图。中、右栏从同一组实际 Flutter 场景录取，'
    '浅色主题，逻辑视口 360 × 780vp，2 倍像素比，截图统一压缩为 WebP。'
    f'改前基线为 {BASELINE}。'
    '每项标出取样动作，原场景缺少对应形态时保留当时的实际状态。'
    '平台状态栏、键盘、触觉和原生材质需在设备复核。'
)


def require(condition, message):
    if not condition:
        raise ValueError(message)


def load(path):
    return json.loads(path.read_text(encoding='utf-8'))


def records():
    official = load(VISUAL / 'review.json')
    notes = load(VISUAL / 'scene_review.json')
    require(len(notes) == 42 and set(notes) == set(official), '复审必须覆盖同一组 42 个控件')
    fixture = (ROOT / 'example/test/scene_visual_review_test.dart').read_text(encoding='utf-8')
    samples = re.findall(r"collector\.shot\(\s*'([^']+)'", fixture)
    require(len(samples) == 42 and set(samples) == set(notes), '复审截图用例与清单不一致')
    for phase in ('before', 'after'):
        shots = {file.stem: file for file in (EVIDENCE / phase).glob('*.webp')}
        require(set(shots) == set(notes), f'{phase} 截图必须恰好覆盖全部 42 项')
        for slug, file in shots.items():
            with file.open('rb') as source:
                header = source.read(12)
            require(header[:4] == b'RIFF' and header[8:] == b'WEBP', f'{slug} 的截图不是 WebP')
    for slug, note in notes.items():
        ref = official[slug]
        require(set(note) == {'scene', 'state', 'difference', 'change', 'gap'}
                and all(note.values()), f'{slug} 的复审说明不完整')
        picture = f"{slug}_{ref['image']:02}.png"
        if REFERENCE.is_dir():
            require((REFERENCE / picture).is_file(), f'官方镜像缺图 {picture}')
        yield {
            **note,
            'slug': slug,
            'name': ref['name'],
            'picture': '../reference/design/img/' + picture,
            'figure': f"图 {ref['image']:02}",
            'design': f"https://developer.huawei.com/consumer/cn/doc/design-guides/{ref['design']}",
        }


def markdown(rows):
    lines = [
        '# ' + TITLE, '',
        '[并排查看官方图、改前及改后](scene-review.html) · [运行场景与操作路径](SCENES.md)', '',
        METHOD, '',
        '| 控件和证据 | 改前差异 | 本轮调整 | 剩余差异 |',
        '| --- | --- | --- | --- |',
    ]
    for row in rows:
        slug = row['slug']
        lines.append(
            f"| [{row['name']} · {row['figure']}](scene-review.html#{slug})<br>"
            f"{row['scene']} · {row['state']} | {row['difference']} | {row['change']} | {row['gap']} |"
        )
    return '\n'.join(lines) + '\n'


def html(rows):
    def frame(url, label, missing):
        return (
            f'<figure><figcaption>{escape(label)}</figcaption>'
            f'<a href="{escape(url)}"><img loading="lazy" decoding="async" '
            f'alt="{escape(label)}" src="{escape(url)}" data-missing="{escape(missing)}"></a></figure>'
        )

    def card(row):
        slug = row['slug']
        shots = ''.join(
            frame(f'scene-shots/{phase}/{slug}.webp', title, '缺少场景截图')
            for phase, title in [('before', '场景 · 改前'), ('after', '场景 · 改后')]
        )
        ref = frame(row['picture'], '官方 · ' + row['figure'], '缺少本地镜像，可打开官方设计')
        notes = ''.join(f'<dt>{term}</dt><dd>{escape(row[key])}</dd>' for key, term in [
            ('difference', '改前差异'), ('change', '本轮调整'), ('gap', '剩余差异'),
        ])
        return (
            f'<article id="{slug}" data-scene="{escape(row["scene"])}">'
            f'<h2>{escape(row["name"])}</h2>'
            f'<p class="state">{escape(row["scene"])} · {escape(row["state"])}</p>'
            f'<p class="links"><a href="{row["design"]}">官方设计</a> · '
            f'<a href="index.html#{slug}">组件对照</a> · <a href="#{slug}">本项链接</a></p>'
            f'<div class="evidence">{ref}{shots}</div><dl>{notes}</dl></article>'
        )

    scenes = ''.join(
        f'<option>{escape(scene)}</option>' for scene in dict.fromkeys(row['scene'] for row in rows)
    )
    cards = '\n'.join(map(card, rows))
    template = (ROOT / 'tool' / 'scene_review.html').read_text(encoding='utf-8')
    return (template.replace('__TITLE__', TITLE).replace('__METHOD__', METHOD)
            .replace('__SCENES__', scenes).replace('__CARDS__', cards))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true', help='检查生成物')
    args = parser.parse_args()
    rows = list(records())
    for path, content in [
        (VISUAL / 'SCENE-REVIEW.md', markdown(rows)),
        (VISUAL / 'scene-review.html', html(rows)),
    ]:
        if args.check:
            require(path.read_text(encoding='utf-8') == content, f'{path} 需要重新生成')
        else:
            path.write_text(content, encoding='utf-8')
    print(f'OK {len(rows)} 个控件，{2 * len(rows)} 张场景前后截图')


if __name__ == '__main__':
    try:
        main()
    except (OSError, KeyError, ValueError) as error:
        raise SystemExit(f'复审校验失败。{error}') from error
