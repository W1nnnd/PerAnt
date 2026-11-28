// SPDX-License-Identifier: MIT

const menu = document.querySelector('.menu-toggle');
const nav = document.querySelector('#site-nav');
const menuLabel = menu.querySelector('.menu-toggle-label');

function setMenu(open) {
  nav.classList.toggle('is-open', open);
  menu.setAttribute('aria-expanded', String(open));
  menuLabel.textContent = open ? '关闭' : '菜单';
}

menu.addEventListener('click', () => setMenu(!nav.classList.contains('is-open')));
nav.addEventListener('click', event => {
  if (event.target.closest('a')) setMenu(false);
});
document.addEventListener('click', event => {
  if (!nav.contains(event.target) && !menu.contains(event.target)) setMenu(false);
});
document.addEventListener('keydown', event => {
  if (event.key === 'Escape' && nav.classList.contains('is-open')) {
    setMenu(false);
    menu.focus();
  }
});
window.matchMedia('(min-width: 861px)').addEventListener('change', event => {
  if (event.matches) setMenu(false);
});

const tabs = [...document.querySelectorAll('[data-tabs] [role="tab"]')];
function selectTab(index) {
  tabs.forEach((tab, position) => {
    const selected = position === index;
    const panel = document.getElementById(tab.getAttribute('aria-controls'));
    panel.classList.toggle('is-entering', selected && panel.hidden);
    panel.hidden = !selected;
    tab.setAttribute('aria-selected', String(selected));
    tab.tabIndex = selected ? 0 : -1;
  });
}

tabs.forEach((tab, index) => {
  tab.addEventListener('click', () => selectTab(index));
  tab.addEventListener('keydown', event => {
    let next;
    switch (event.key) {
      case 'ArrowRight': next = (index + 1) % tabs.length; break;
      case 'ArrowLeft': next = (index - 1 + tabs.length) % tabs.length; break;
      case 'Home': next = 0; break;
      case 'End': next = tabs.length - 1; break;
      default: return;
    }
    event.preventDefault();
    selectTab(next);
    tabs[next].focus();
  });
});

const copyButton = document.querySelector('[data-copy]');
const hash = document.querySelector(copyButton.dataset.copy);
const copyStatus = document.querySelector('.copy-status');

copyButton.addEventListener('click', async () => {
  try {
    await navigator.clipboard.writeText(hash.textContent.trim());
    copyStatus.textContent = '已复制到剪贴板';
  } catch {
    const selection = window.getSelection();
    selection.selectAllChildren(hash);
    copyStatus.textContent = '已选中校验值，请手动复制';
  }
});

document.documentElement.classList.add('js');
