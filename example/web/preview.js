// Only the enclosing, same-origin documentation page drives a preview.
window.notifyPreview = (type, value) => {
  window.parent.postMessage({ channel: 'harmony-ui', type, value }, location.origin);
};
window.connectPreview = (configure) => {
  window.addEventListener('message', (event) => {
    if (event.source !== window.parent || event.origin !== location.origin) return;
    const data = event.data;
    if (data?.channel !== 'harmony-ui' || data.type !== 'configure') return;
    const { item, device, theme, revision } = data;
    if (
      [item, device, theme].every((value) => typeof value === 'string') &&
      Number.isSafeInteger(revision)
    )
      configure(item, device, theme, revision);
  });
  notifyPreview('ready', '');
};

if (window.parent !== window) {
  window.addEventListener('keydown', (event) => {
    if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === 'k') {
      event.preventDefault();
      notifyPreview('search', '');
    }
    if (event.key === 'Escape') notifyPreview('escape', '');
  });
}
