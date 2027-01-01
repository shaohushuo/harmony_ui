const $ = (id) => document.getElementById(id);
const all = (selector) => [...document.querySelectorAll(selector)];
const param = new URLSearchParams(location.search);
const devices = { phone: [390, 844], pc: [1320, 800], tv: [1536, 864], car: [1280, 720] };
// Overall display sizes include the simulated bars. Only the content area goes to Flutter.
const displays = {
  tablet: {
    name: 'MatePad Pro',
    key: 'orientation',
    variants: { landscape: ['横屏', 1200, 800], portrait: ['竖屏', 800, 1200] },
  },
  foldpc: {
    name: 'MateBook Fold',
    key: 'posture',
    variants: {
      half: ['折叠态', 1236, 1648],
      portrait: ['竖展态', 1236, 1648],
      open: ['横展态', 1648, 1236],
      portable: ['便携态', 1236, 824],
    },
  },
};
for (const [id, display] of Object.entries(displays)) {
  const value = param.get(display.key);
  display.current =
    param.get('device') === id && Object.hasOwn(display.variants, value)
      ? value
      : Object.keys(display.variants)[0];
  devices[id] = displaySize(id);
}
function displaySize(id) {
  const display = displays[id];
  const [, width, height] = display.variants[display.current];
  // The folded display reserves 32 logical pixels on each side of its horizontal axis.
  // Only the upper panel has a title bar. The Dock belongs to the lower panel.
  if (id === 'foldpc' && display.current === 'half') return [width, height / 2 - 30 - 32];
  return [width, height - (id === 'tablet' ? 52 : 80)];
}
// Display pixels in portrait or unfolded orientation. See doc/DEMO-DEPLOYMENT.md.
// Use one scale per model across all postures, reserving 60 logical px for system bars.
const foldModels = {
  x6: { cover: ['外屏', 1080, 2440], open: ['内屏', 2240, 2440] },
  pura: { cover: ['外屏', 1264, 1848], open: ['内屏', 2584, 1828] },
  xt: { cover: ['单屏', 1008, 2232], dual: ['双屏', 2048, 2232], open: ['三屏', 3184, 2232] },
};
const model = $('model');
if (Object.hasOwn(foldModels, param.get('model'))) model.value = param.get('model');
let posture =
  param.get('device') === 'fold' && Object.hasOwn(foldModels[model.value], param.get('posture'))
    ? param.get('posture')
    : 'open';
function displayParams() {
  const display = displays[device];
  if (display) return { [display.key]: display.current };
  return device === 'fold' ? { model: model.value, posture } : {};
}
function foldSize() {
  const poses = foldModels[model.value];
  const [, w, h] = poses[posture];
  const ratio = 360 / poses.cover[1];
  return [Math.round(w * ratio), Math.round(h * ratio) - 60];
}
devices.fold = foldSize();
const github = 'https://github.com/shaohushuo/harmony_ui/blob/main/';
const iframe = $('preview');
let rootItem, current,
  focusId,
  tab = 'code',
  device = Object.hasOwn(devices, param.get('device')) ? param.get('device') : 'phone';
let scenes,
  demos,
  controls,
  ready = false,
  revision = 0,
  timer;
let computerType = device === 'foldpc' ? 'foldpc' : 'pc';
const theme = $('theme');
theme.value = appearance.mode;

function make(tag, text, cls) {
  const el = document.createElement(tag);
  el.textContent = text;
  if (cls) el.className = cls;
  return el;
}
function choice(label, callback, active) {
  const b = make('button', label);
  b.onclick = callback;
  b.setAttribute('aria-pressed', String(active));
  return b;
}
function save() {
  const url = new URL(location.href);
  const state = { device, ...displayParams(), theme: theme.value, focus: focusId, tab };
  url.search = new URLSearchParams({ item: current, ...state });
  if ($('openCase').dataset.item)
    $('openCase').href =
      'lab.html?' + new URLSearchParams({ item: $('openCase').dataset.item, ...state });
  history.replaceState(null, '', url);
}
function syncTheme() {
  if (appearance.mode !== theme.value) appearance.set(theme.value);
}
function configure() {
  syncTheme();
  save();
  if (!ready) return;
  iframe.contentWindow.postMessage(
    {
      channel: 'harmony-ui',
      type: 'configure',
      item: scenes[rootItem]?.name || demos[rootItem]?.name || rootItem,
      theme: theme.value,
      device: device === 'foldpc' ? 'pc' : device,
      revision,
    },
    location.origin,
  );
}
window.addEventListener('message', (event) => {
  const data = event.data;
  if (
    event.origin !== location.origin ||
    event.source !== iframe.contentWindow ||
    data?.channel !== 'harmony-ui'
  )
    return;
  switch (data.type) {
    case 'ready':
      ready = true;
      configure();
      break;
    case 'rendered':
      clearTimeout(timer);
      $('loading').hidden = true;
      iframe.dataset.rendered = data.value;
      break;
    case 'page': {
      const id = Object.hasOwn(controls,data.value) ? data.value :
        Object.keys({...scenes,...demos}).find(key => (scenes[key] || demos[key]).name === data.value);
      if (id && id !== current) select(id, undefined, true);
      break;
    }
    case 'focus': {
      const symbol = controls[data.value]?.symbol || data.value;
      if (demos[current]?.samples[symbol]) showDocs(symbol);
      else if (scenes[current]?.controls.includes(data.value)) showDocs(data.value);
      break;
    }
    case 'search':
      searchCatalog();
      break;
    case 'browse':
      browse();
      break;
    case 'escape':
      escapePreview();
      break;
    case 'theme':
      if ([...theme.options].some((o) => o.value === data.value)) {
        theme.value = data.value;
        syncTheme();
        save();
      }
  }
});
function loadFrame() {
  ready = false;
  $('loading').hidden = false;
  $('loading').querySelector('span').textContent = '正在启动 Flutter…';
  $('retry').hidden = true;
  clearTimeout(timer);
  timer = setTimeout(() => {
    $('loading').querySelector('span').textContent = '加载较慢，可重试或打开完整画廊';
    $('retry').hidden = false;
  }, 20000);
  iframe.src = 'demo/?embed=1';
}
function fit() {
  const box = $('viewport'),
    frame = $('frame');
  const scale = Math.min(
    box.clientWidth / frame.offsetWidth,
    box.clientHeight / frame.offsetHeight,
    device === 'phone' ? 1.08 : 1.6,
  );
  frame.style.setProperty('--zoom', scale);
}
function resize(id) {
  const studio = $('studio');
  const changed = device !== id;
  device = id;
  const desktop = id === 'pc' || id === 'foldpc';
  studio.toggleAttribute('data-computer', desktop);
  const display = displays[id];
  $('displayOptions').hidden = !display && !desktop;
  $('computers').hidden = !desktop;
  $('deviceName').hidden = desktop;
  $('variants').hidden = !display;
  if (desktop) {
    computerType = id;
    for (const button of all('[data-computer-type]')) {
      button.setAttribute('aria-pressed', String(button.dataset.computerType === id));
    }
  }
  if (display) {
    devices[id] = displaySize(id);
    $('deviceName').textContent = display.name;
    studio.dataset.variant = display.current;
    if (changed || !$('variants').childElementCount) {
      $('variants').replaceChildren(
        ...Object.entries(display.variants).map(([value, [label]]) => {
          const b = choice(
            label,
            () => {
              display.current = value;
              resize(id);
            },
            value === display.current,
          );
          b.dataset.variant = value;
          return b;
        }),
      );
    }
    for (const b of all('#variants button'))
      b.setAttribute('aria-pressed', String(b.dataset.variant === display.current));
  } else delete studio.dataset.variant;
  $('foldOptions').hidden = id !== 'fold';
  if (id === 'fold') {
    devices.fold = foldSize();
    $('studio').dataset.posture = posture;
    $('studio').dataset.panels =
      posture === 'cover' ? 1 : model.value === 'xt' && posture === 'open' ? 3 : 2;
    for (const b of all('[data-posture]'))
      b.setAttribute('aria-pressed', String(b.dataset.posture === posture));
  }
  const [w, h] = devices[device];
  $('studio').dataset.device = id;
  if (current === 'gallery-desktop') showHint(current);
  iframe.width = w;
  iframe.height = h;
  studio.style.setProperty('--appWidth', w + 'px');
  studio.style.setProperty('--appHeight', h + 'px');
  setWindow('maximized');
  const category = desktop ? 'pc' : id;
  all('[data-mode]').forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.mode === category)));
  fit();
  configure();
}
function setWindow(state) {
  closeCatalog();
  const studio = $('studio');
  studio.dataset.window = state;
  const small = state === 'floating';
  $('restore').title = small ? '最大化窗口' : '还原窗口';
  $('restore').setAttribute('aria-label', $('restore').title);
  $('size').textContent = iframe.clientWidth + ' × ' + iframe.clientHeight + ' · 模拟视口';
}
function initDesktop() {
  $('panelBrowse').onclick = browse;
  for (const [id, scene] of Object.entries(scenes)) {
    const tile = choice(scene.name, () => select(id), false);
    tile.dataset.scene = id;
    const preview = new Image();
    preview.alt = '';
    preview.loading = 'lazy';
    preview.src = 'media/' + id + '.jpg';
    tile.prepend(preview);
    $('sceneTiles').append(tile);
  }
  const launchers = [
    ['launch', '全部场景与组件', browse],
    ['windows', '切换窗口大小', toggleWindow],
    ['files', '存储空间', 'storage'],
    ['browser', '岛屿散步', 'discover'],
    ['mail', '联系人', 'contacts'],
    ['gallery', '沿岸相册', 'album'],
    ['notes', '手记', 'journal'],
    ['store', '组件目录', browse],
    ['settings', '阅读显示', 'settings'],
    ['trash', '相册回收操作', 'album'],
  ];
  const buttons = launchers.map(([icon, label, action]) => {
    const b = make('button', '');
    b.title = label;
    b.setAttribute('aria-label', label);
    b.dataset.app = icon;
    b.innerHTML = '<svg viewBox="0 0 48 48" aria-hidden="true"><use href="#' + icon + '"/></svg>';
    b.onclick = typeof action === 'function' ? action : () => select(action);
    return b;
  });
  $('apps').prepend(...buttons);
  function toggleWindow() {
    setWindow($('studio').dataset.window === 'maximized' ? 'floating' : 'maximized');
  }
  $('restore').onclick = toggleWindow;
  $('minimize').onclick = () => setWindow('minimized');
  $('dismiss').onclick = () => {
    setWindow('minimized');
    browse();
  };
  $('desktopSearch').onclick = (event) => {
    browse(event);
    $('query').focus({ preventScroll: true });
  };
  $('activeApp').onclick = () => setWindow('maximized');
}
function fullscreen() {
  const expanded = document.body.classList.toggle('full');
  $('expand').setAttribute('aria-pressed', String(expanded));
  $('expand').title = expanded ? '退出沉浸预览 (Esc)' : '沉浸预览';
  $('expand').setAttribute('aria-label', $('expand').title);
  fit();
}
function colorize(source) {
  const code = $('sample');
  code.replaceChildren();
  const tokens = source.split(
    /('(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*"|\b(?:Ohos\w+|showOhos\w+|[A-Z]\w*|const|true|false|null|final|if|for|return|\w+(?=:))\b)/g,
  );
  tokens.forEach((word, i) => {
    if (i % 2 === 0) code.append(word);
    else
      code.append(
        make(
          'span',
          word,
          /^['"]/.test(word)
            ? 'string'
            : /^([A-Z]|showOhos)/.test(word)
              ? 'type'
              : /^(true|false|const|null|final|for|if|return)$/.test(word)
                ? 'keyword'
                : 'arg',
        ),
      );
  });
  code.parentNode.scrollTo(0, 0);
}
function showTab(id) {
  tab = id;
  for (const b of all('[data-tab]')) {
    const on = b.dataset.tab === id;
    b.setAttribute('aria-pressed', String(on));
    $(b.dataset.tab).hidden = !on;
  }
  save();
}
function showDocs(id) {
  focusId = id;
  const scene = scenes[current],
    demo = demos[current];
  const data = demo ? demo.samples[id] : controls[id];
  const snippet = scene?.samples[id] || data;
  const exampleOnly = data.definition.startsWith('example/');
  $('symbol').textContent = data.symbol;
  $('definition').textContent = exampleOnly ? '示例定义 ↗' : '组件定义 ↗';
  $('related').replaceChildren(
    ...(scene?.controls || []).map((slug) =>
      choice(controls[slug].name, () => showDocs(slug), slug === id),
    ),
  );
  if (demo) $('samplePicker').value = id;
  $('action').textContent = scene ? data.hint : '';
  const control = demo ? Object.keys(controls).find((key) => controls[key].symbol === id) : id;
  const companion = Object.keys(scenes).find((key) => scenes[key].controls.includes(control));
  const other = scene || demo ? control : companion;
  $('openCase').hidden = !other;
  $('openCase').textContent = scene || demo ? '单独体验 ↗' : '查看场景 ↗';
  $('openCase').dataset.item = other || '';
  $('openCase').onclick = (event) => {
    if (!event.metaKey && !event.ctrlKey) {
      event.preventDefault();
      select(other, id);
    }
  };
  $('filename').textContent = snippet.source.split('/').pop().split('#')[0];
  $('file').href = github + snippet.source;
  colorize(snippet.code);
  $('api').replaceChildren(
    ...data.params.map((p) => {
      const article = make('article', '');
      article.append(
        make('code', p.name),
        make(
          'small',
          [p.type, p.required ? '必填' : '可选', p.default != null ? '默认 ' + p.default : null]
            .filter(Boolean)
            .join(' · '),
        ),
      );
      if (p.doc) article.append(make('p', p.doc));
      return article;
    }),
  );
  $('definition').href = github + data.definition;
  $('design').hidden = !control;
  if (control)
    $('design').href =
      'https://developer.huawei.com/consumer/cn/doc/design-guides/' + controls[control].design;
  const origin = demo || scenes[companion];
  $('sceneFile').textContent = demo ? '画廊页面源码 ↗' : '场景源码 ↗';
  $('sceneFile').href = github + origin.source;
  $('description').textContent =
    (exampleOnly ? '仅在 example 中提供。' : '') + '在「' +
    origin.name +
    '」中查看' +
    (demo ? id : data.name) +
    '的用法。设备外框与逻辑尺寸用于比较布局，智慧屏和车机不模拟原生系统、遥控器或车辆接口。';
  showTab(tab);
}
function showHint(id) {
  const scene = scenes[id];
  $('hint').textContent = device === 'car' && id === 'gallery-desktop'
    ? '点左上角切换行驶与驻车。驻车后可下拉状态栏打开控制中心，长按桌面更换壁纸。导航、天气和车控均为模拟。'
    : (scene || demos[id] || controls[id]).hint + (scene ? '。点选下方组件，查看对应代码。' : '');
}
function select(id, focus, internal = false) {
  if ($('studio').dataset.window === 'minimized') setWindow('maximized');
  if (!internal) {
    if (rootItem === 'gallery-desktop' && id === rootItem && ready) {
      iframe.contentWindow.postMessage({channel:'harmony-ui', type:'configure', item:'@home',
        device, theme:theme.value, revision}, location.origin);
    } else if (rootItem === id) revision++;
    rootItem = id;
  }
  $('launchpad').hidden = id !== 'gallery-desktop';
  $('studio').toggleAttribute('data-home', id === 'gallery-desktop');
  if (device === 'car') fit();
  current = id;
  for (const link of all('[data-demo]'))
    link.setAttribute('aria-current', link.dataset.demo === id ? 'page' : 'false');
  for (const tile of all('#sceneTiles button'))
    tile.setAttribute('aria-pressed', String(tile.dataset.scene === id));
  const scene = scenes[id],
    demo = demos[id];
  const collection = scene ? scenes : demo ? demos : controls;
  const entry = collection[id];
  const group = Object.keys(collection);
  $('title').textContent = $('breadcrumb').textContent = entry.name;
  document.title = entry.name + ' · harmony_ui 体验馆';
  $('category').textContent =
    (scene ? '应用场景' : demo ? demo.group : entry.group + '组件') +
    '　' +
    String(group.indexOf(id) + 1).padStart(2, '0') +
    ' / ' +
    group.length;
  $('next').onclick = () => select(group[(group.indexOf(id) + 1) % group.length]);
  showHint(id);
  $('samplePicker').hidden = !demo;
  $('symbol').hidden = Boolean(demo);
  if (demo) {
    const symbols = Object.keys(demo.samples);
    $('samplePicker').replaceChildren(...symbols.map((name) => new Option(name, name)));
    showDocs(symbols.includes(focus) ? focus : demo.focus);
  } else {
    showDocs(scene ? (scene.controls.includes(focus) ? focus : scene.focus) : id);
  }
  $('docs').scrollTo(0, 0);
  if (internal) { save(); return; }
  closeCatalog();
  configure();
  if (matchMedia('(max-width:940px)').matches) window.scrollTo({ top: 0, behavior: 'instant' });
}
function matches() {
  const filter = $('query').value.trim().toLowerCase();
  const groups = new Map();
  const sceneEntries = {
    'gallery-desktop': demos['gallery-desktop'],
    'gallery-scenes': demos['gallery-scenes'],
    'gallery-motion': demos['gallery-motion'],
    'gallery-home': demos['gallery-home'],
    ...scenes,
  };
  const items =
    { scenes: sceneEntries, demos, controls }[catalogKind] ||
    (filter ? { ...controls, ...scenes, ...demos } : { ...scenes, ...demos, ...controls });
  for (const [id, item] of Object.entries(items)) {
    const fields = [id, item.name, item.symbol, item.group];
    if (demos[id]) fields.push(item.hint, ...item.titles, ...Object.keys(item.samples));
    if (!fields.join(' ').toLowerCase().includes(filter)) continue;
    const name = item.group || '应用场景';
    if (!groups.has(name)) groups.set(name, []);
    groups.get(name).push(id);
  }
  const container = $('choices');
  container.replaceChildren();
  for (const [name, ids] of groups) {
    container.append(make('h3', name));
    const section = make('section', '');
    for (const id of ids) {
      const item = items[id];
      const focus =
        filter && demos[id]
          ? Object.keys(item.samples).find((key) => key.toLowerCase() === filter)
          : undefined;
      const b = choice(item.name, () => select(id, focus), id === current);
      b.dataset.item = id;
      b.setAttribute('aria-current', String(current === id));
      b.title = item.symbol || item.hint;
      section.append(b);
    }
    container.append(section);
  }
  if (!groups.size) container.append(make('p', '没有匹配的示例，请换个关键词。'));
  container.scrollTop = 0;
}
let catalogKind = 'all';
function filterCatalog(kind) {
  catalogKind = kind;
  for (const button of all('[data-kind]'))
    button.setAttribute('aria-pressed', String(button.dataset.kind === kind));
  matches();
}
// A modeless dialog stays in the device's coordinate space, including its perspective.
function browse(event) {
  closeCatalog();
  const studio = $('studio');
  const trigger = event?.currentTarget;
  const fromLower = studio.dataset.variant === 'half' && trigger?.closest('.lowerScreen');
  const minimized = studio.dataset.window === 'minimized';
  const host = fromLower ? '.lowerScreen' : minimized ? '.display' : '.appWindow';
  studio.querySelector(host).append($('picker'));
  $('query').value = '';
  const components = trigger === $('panelBrowse') || trigger?.dataset.app === 'store';
  filterCatalog(components ? 'controls' : 'all');
  iframe.inert = !fromLower;
  $('scenePanel').inert = Boolean(fromLower);
  $('picker').hidden = false;
  $('catalog').show();
}
function searchCatalog() {
  if (!$('catalog').open) browse();
  $('query').focus({ preventScroll: true });
}
function closeCatalog() {
  if (!$('catalog').open) return;
  iframe.inert = false;
  $('scenePanel').inert = false;
  $('catalog').close();
  $('picker').hidden = true;
}
function escapePreview() {
  if ($('catalog').open) closeCatalog();
  else if (document.body.classList.contains('full')) fullscreen();
}
async function start() {
  function setClock(){
    $('systemClock').textContent = new Date().toTimeString().slice(0,5);
  }
  setClock();
  setInterval(setClock,15000);
  const response = await fetch('catalog.json');
  if (!response.ok) throw Error('目录加载失败');
  ({ controls, scenes, demos } = await response.json());
  for (const [slug, label] of [
    ['home','完整画廊'],['scenes','8 个应用场景'],['motion','动效中心'],
    ['light','沉浸光感'],['official','42 项示例'],['icons','图标库'],
    ['adaptive-workspace','自适应布局'],['themes','主题中心'],['settings','体验设置']
  ]) {
    const id='gallery-'+slug;
    if (!demos[id]) throw Error('缺少入口 '+id);
    const button=choice(label,()=>select(id),false);
    button.dataset.launch=id;
    $('launchpad').append(button);
  }
  document.addEventListener('keydown',event=>{
    if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase()==='k') {
      event.preventDefault();
      searchCatalog();
    }
  });
  for (const link of all('[data-demo]')) {
    link.onclick = (event) => {
      if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
      event.preventDefault();
      select(link.dataset.demo);
    };
  }
  $('samplePicker').onchange = (event) => showDocs(event.target.value);
  for (const button of all('[data-kind]')) button.onclick = () => filterCatalog(button.dataset.kind);
  $('browseFull').onclick = browse;
  initDesktop();
  $('query').oninput = matches;
  $('browse').onclick = browse;
  $('close').onclick = closeCatalog;
  $('picker').onclick = (event) => {
    if (event.target === $('picker')) closeCatalog();
  };
  $('share').onclick = () => copyText($('share'), location.href);
  $('expand').onclick = fullscreen;
  $('reset').onclick = () => {
    setWindow('maximized');
    revision++;
    configure();
  };
  $('retry').onclick = loadFrame;
  theme.onchange = configure;
  function buildPostures() {
    $('poses').replaceChildren(
      ...Object.entries(foldModels[model.value]).map(([id, [label]]) => {
        const b = choice(
          label,
          () => {
            posture = id;
            resize('fold');
          },
          posture === id,
        );
        b.dataset.posture = id;
        return b;
      }),
    );
  }
  buildPostures();
  model.onchange = () => {
    if (!Object.hasOwn(foldModels[model.value], posture)) posture = 'open';
    buildPostures();
    resize('fold');
  };
  all('[data-tab]').forEach((b) => (b.onclick = () => showTab(b.dataset.tab)));
  for (const button of all('[data-mode]')) {
    const mode = button.dataset.mode;
    button.onclick = () => resize(mode === 'pc' ? computerType : mode);
  }
  for (const button of all('[data-computer-type]')) {
    button.onclick = () => resize(button.dataset.computerType);
  }
  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && ($('catalog').open || document.body.classList.contains('full'))) {
      e.preventDefault();
      escapePreview();
    }
  });
  new ResizeObserver(fit).observe($('viewport'));
  if (['api', 'about'].includes(param.get('tab'))) tab = param.get('tab');
  const item = param.get('item');
  select(
    Object.hasOwn(scenes, item) || Object.hasOwn(controls, item) || Object.hasOwn(demos, item)
      ? item
      : 'gallery-desktop',
    param.get('focus'),
  );
  resize(device);
  loadFrame();
  if (param.get('browse')) {
    browse();
    if (['scenes', 'controls', 'demos'].includes(param.get('browse')))
      filterCatalog(param.get('browse'));
  }
}
start().catch((error) => {
  $('title').textContent = '暂时无法打开目录';
  $('loading').textContent = '请刷新页面重试';
  console.error(error);
});
