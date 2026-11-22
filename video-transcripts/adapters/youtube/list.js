// YouTube adapter — list. Implements port VIDEO-LIST v1 (references/port.md).
// Run with javascript_tool on https://www.youtube.com/@<handle>/videos — the tab is
// newest first by default. Scrolls until no new cards load, then emits every long-form
// video id in page order (Shorts and live tabs are separate pages, not listed here).
const SEL = {
  card: 'ytd-rich-item-renderer',
  link: 'a[href*="/watch?v="]',
};
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

for (let i = 0, prev = -1, stable = 0; i < 100 && stable < 3; i++) {
  window.scrollTo(0, document.documentElement.scrollHeight);
  await sleep(1500);
  const n = document.querySelectorAll(SEL.card).length;
  stable = n === prev ? stable + 1 : 0;
  prev = n;
}

const ids = [];
for (const card of document.querySelectorAll(SEL.card)) {
  const href = card.querySelector(SEL.link)?.getAttribute('href') || '';
  const id = new URLSearchParams(href.split('?')[1] || '').get('v');
  if (id && !ids.includes(id)) ids.push(id);
}

const list = { port: 'video-list/1', source: 'YouTube', channel: location.href, ids };
const pre = document.createElement('pre');
pre.textContent = 'VIDEO-LIST v1\n' + JSON.stringify(list);
document.body.replaceChildren(pre);

({ count: ids.length, first: ids[0], last: ids[ids.length - 1] });
