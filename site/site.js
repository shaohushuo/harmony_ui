const icons = {
  phone: 'M9 2h6a3 3 0 0 1 3 3v14a3 3 0 0 1-3 3H9a3 3 0 0 1-3-3V5a3 3 0 0 1 3-3Zm2 17h2',
  pc: 'M4 17V6q0-2 2-2h12q2 0 2 2v11M2 17h20l-2 3H4Z',
  tv: 'M4 4h16q2 0 2 2v10H2V6q0-2 2-2Zm5 12-3 4m9-4 3 4',
  car: 'M4 10l2-5h12l2 5M2 16v-4l2-2h16l2 2v5H2Zm4-3h2m8 0h2M5 17v2m14-2v2',
  resize: 'M4 9V4h5m6 0h5v5M4 15v5h5m6 0h5v-5',
  reset: 'M4 10a8 8 0 1 1 1 7M4 5v5h5',
  grid: 'M3 3h7v7H3zm11 0h7v7h-7zM3 14h7v7H3zm11 0h7v7h-7z',
  share: 'M9 15l6-6m-5-2 2-2a5 5 0 0 1 7 7l-2 2m-3 3-2 2a5 5 0 0 1-7-7l2-2',
};
for (const icon of document.querySelectorAll('[data-icon]')) {
  icon.innerHTML =
    '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="' + icons[icon.dataset.icon] + '"/></svg>';
}
async function copyText(button, value) {
  if (button.disabled) return;
  button.disabled = true;
  const before = button.innerHTML;
  try {
    await navigator.clipboard.writeText(value);
    button.textContent = '已复制';
  } catch {
    window.prompt('手动复制', value);
  }
  setTimeout(() => {
    button.innerHTML = before;
    button.disabled = false;
  }, 1600);
}
for (const b of document.querySelectorAll('[data-copy]')) {
  b.onclick = () => copyText(b, b.parentNode.querySelector('code').textContent);
}

// Update only the active surface. Let the browser handle scrolling and taps.
const lightCard = document.querySelector('#lightCard');
const motion = matchMedia('(prefers-reduced-motion: reduce)');
function illuminate(el, x, y) {
  if (motion.matches || document.body.classList.contains('ink')) return;
  el.dataset.lit = '';
  el.style.setProperty('--mx', x + '%');
  el.style.setProperty('--my', y + '%');
  if (el === lightCard) {
    const gain = document.documentElement.dataset.light === 'strong' ? 7 : 4;
    el.style.setProperty('--rx', Math.tanh((y - 50) / 34) * gain + 'deg');
    el.style.setProperty('--ry', -Math.tanh((x - 50) / 34) * gain + 'deg');
  }
}
for (const el of document.querySelectorAll(
  '.pill,.float,.deviceswitch button,.actions button,.choose,#lightCard,#levels button,.deviceLinks a',
)) {
  el.classList.add('luminous');
  let active;
  function move(e) {
    if (active != null && active !== e.pointerId) return;
    const box = el.getBoundingClientRect();
    illuminate(
      el,
      (100 * (e.clientX - box.left)) / box.width,
      (100 * (e.clientY - box.top)) / box.height,
    );
  }
  function clear() {
    active = null;
    delete el.dataset.lit;
    delete el.dataset.press;
  }
  el.addEventListener('pointerdown', (e) => {
    if (!e.isPrimary || e.button !== 0) return;
    active = e.pointerId;
    el.dataset.press = '';
    move(e);
  });
  el.addEventListener('pointermove', move);
  for (const event of ['pointerleave', 'pointerup', 'pointercancel', 'lostpointercapture', 'blur'])
    el.addEventListener(event, clear);
  window.addEventListener('blur', clear);
}
if (lightCard) {
  const onScroll = () => document.body.classList.toggle('scrolled', scrollY > 48);
  onScroll();
  window.addEventListener('scroll', onScroll, { passive: true });
  const layers = {
    ultraThin: [4, 0.2, '顶部悬浮导航适合超薄材质，渐变模糊让下方内容自然延伸。'],
    thin: [9, 0.28, '底部悬浮页签适合薄材质，搭配渐变蒙层分隔内容与操作。'],
    regular: [16, 0.37, '常规材质适合独立控件，在内容与背景之间留出层次。'],
    thick: [25, 0.56, '临时菜单使用较厚的材质，文字在复杂背景上仍然清晰。'],
    ultraThick: [36, 0.78, '弹出框和半模态面板承载更多内容，超厚材质能减弱背景干扰。'],
  };
  const options = [...document.querySelectorAll('[data-level]')];
  function setLevel(level) {
    const [blur, density, tip] = layers[level];
    lightCard.style.setProperty('--blur', blur + 'px');
    lightCard.style.setProperty('--density', density);
    document.getElementById('materialName').textContent = level;
    document.getElementById('purpose').textContent = tip;
    for (const option of options)
      option.setAttribute('aria-pressed', String(option.dataset.level === level));
  }
  setLevel('regular');
  options.forEach((b) => (b.onclick = () => setLevel(b.dataset.level)));
  const intensity = document.querySelector('#intensity');
  intensity.onchange = () => (document.documentElement.dataset.light = intensity.value);
  intensity.onchange();
  let x = 50,
    y = 50;
  lightCard.addEventListener('keydown', (e) => {
    if (e.key === ' ') {
      e.preventDefault();
      options[
        (options.findIndex((b) => b.getAttribute('aria-pressed') === 'true') + 1) % options.length
      ].click();
    } else if (['ArrowLeft', 'ArrowRight', 'ArrowDown', 'ArrowUp'].includes(e.key)) {
      e.preventDefault();
      x = Math.min(
        100,
        Math.max(0, x + (e.key === 'ArrowLeft' ? -10 : e.key === 'ArrowRight' ? 10 : 0)),
      );
      y = Math.min(100, Math.max(0, y + (e.key === 'ArrowUp' ? -10 : e.key === 'ArrowDown' ? 10 : 0)));
      illuminate(lightCard, x, y);
    }
  });
}
