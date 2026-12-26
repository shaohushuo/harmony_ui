// Run in the head so system appearance and shared links apply before first paint.
const appearance = (() => {
  const key = 'harmony_ui.appearance';
  const modes = ['system', 'light', 'dark', 'ink', 'ink_dark'];
  const scheme = matchMedia('(prefers-color-scheme: dark)');
  const root = document.documentElement;
  const query = new URLSearchParams(location.search);
  function read() {
    try {
      return localStorage.getItem(key);
    } catch {
      return null;
    }
  }
  let mode = [query.get('theme'), read(), 'system'].find((value) => modes.includes(value));
  function render() {
    const dark = mode === 'dark' || mode === 'ink_dark' || (mode === 'system' && scheme.matches);
    const ink = mode.startsWith('ink');
    root.toggleAttribute('data-dark', dark);
    root.toggleAttribute('data-ink', ink);
    document.body?.classList.toggle('ink', ink);
    const image = document.querySelector('.handset img');
    if (image) {
      const suffix = ink ? mode : dark ? 'dark' : '';
      image.src = 'media/discover' + (suffix ? '-' + suffix : '') + '.jpg';
    }
    const active = mode === 'system' ? (dark ? 'dark' : 'light') : mode;
    for (const button of document.querySelectorAll('[data-appearance]')) {
      button.setAttribute('aria-pressed', String(button.dataset.appearance === active));
    }
    for (const link of document.querySelectorAll('.home a[href^="lab.html"]')) {
      const url = new URL(link.href);
      if (mode === 'system') url.searchParams.delete('theme');
      else url.searchParams.set('theme', mode);
      link.setAttribute('href', 'lab.html' + url.search);
    }
    const picker = document.getElementById('theme');
    if (picker) picker.value = mode;
  }
  function set(value) {
    if (!modes.includes(value)) return;
    mode = value;
    try {
      localStorage.setItem(key, mode);
    } catch {
      /* In-memory selection still works. */
    }
    render();
  }
  scheme.addEventListener('change', render);
  render();
  document.addEventListener('DOMContentLoaded', () => {
    render();
    if (document.body.classList.contains('home')) {
      function change(value) {
        set(value);
        if (query.has('theme')) {
          query.delete('theme');
          const url = new URL(location.href);
          url.searchParams.delete('theme');
          history.replaceState(null, '', url);
        }
      }
      document.getElementById('theme').onchange = (e) => change(e.target.value);
      for (const button of document.querySelectorAll('[data-appearance]')) {
        button.onclick = () => {
          const before = button.getBoundingClientRect().top;
          change(button.dataset.appearance);
          window.scrollBy({ top: button.getBoundingClientRect().top - before, behavior: 'instant' });
        };
      }
      window.addEventListener('pageshow', (e) => {
        if (e.persisted) {
          mode = read() || mode;
          render();
        }
      });
    }
  });
  return {
    get mode() {
      return mode;
    },
    set,
  };
})();
