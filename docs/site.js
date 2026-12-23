// Keep the walkthrough inline when JavaScript is unavailable.
const demo = document.querySelector('#demo');
const player = demo.querySelector('video');
const closeButton = demo.querySelector('button');
const dialog = document.createElement('dialog');
dialog.setAttribute('aria-label', 'ScreenTuck walkthrough');
if (dialog.showModal) {
  demo.before(dialog);
  dialog.append(demo);
  closeButton.hidden = false;
  closeButton.onclick = () => dialog.close();
  dialog.onclick = event => {
    if (event.target === dialog) dialog.close();
  };
  dialog.onclose = () => {
    player.pause();
    if (location.hash === '#demo') history.replaceState(null, '', location.pathname + location.search);
  };
}
function showSection() {
  const target = document.getElementById(location.hash.slice(1));
  if (target === demo && dialog.showModal) {
    if (!dialog.open) dialog.showModal();
  } else {
    if (dialog.open) dialog.close();
    if (target instanceof HTMLDetailsElement) {
      target.open = true;
      target.scrollIntoView();
    }
  }
}
window.addEventListener('hashchange', showSection);
document.addEventListener('click', event => {
  const link = event.target.closest('a[href^="#"]');
  if (!link || event.defaultPrevented || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
  if (link.hash === '#demo' && dialog.showModal) {
    event.preventDefault();
    if (location.hash !== link.hash) history.pushState(null, '', link.hash);
    showSection();
    player.play().catch(() => {}); // Native controls remain available.
  } else if (link.hash === location.hash) showSection();
});
showSection();
