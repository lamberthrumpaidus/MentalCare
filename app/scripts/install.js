/* Create by LamberthRumpaidus */
(() => {
  let deferred = null;
  window.addEventListener('beforeinstallprompt', event => {
    event.preventDefault();
    deferred = event;
  });
  window.addEventListener('appinstalled', () => { deferred = null; });
  window.mentalCareInstall = () => {
    if (window.matchMedia('(display-mode: standalone)').matches || navigator.standalone === true) return 'installed';
    if (!deferred) return 'manual';
    const event = deferred;
    deferred = null;
    try {
      const result = event.prompt();
      Promise.resolve(result).catch(() => {});
      return 'prompt';
    } catch (_) { return 'manual'; }
  };
})();
