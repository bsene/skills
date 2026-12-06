---
name: instagram-profile-to-skill
description: Reads everything public on an Instagram profile (bio, links, highlight titles, the caption and date of every post and reel) through the user's logged-in Chrome session, saves the raw captions as Markdown, then turns them into a Claude Code skill (`.claude/skills/<handle>/SKILL.md`) covering positioning, offers, audience, key messages, hooks, CTAs and claimed figures, all sourced. Use when the user gives an Instagram URL or @handle and wants to "extract the info" or "make a skill" of it (creator to pitch or apply to, competitor, prospect, partner). Never likes, comments, messages or follows anyone.
tools: Read, Write, Edit, Grep, Glob, Bash, mcp__claude-in-chrome__tabs_context_mcp, mcp__claude-in-chrome__tabs_create_mcp, mcp__claude-in-chrome__tabs_close_mcp, mcp__claude-in-chrome__navigate, mcp__claude-in-chrome__computer, mcp__claude-in-chrome__get_page_text, mcp__claude-in-chrome__find, mcp__claude-in-chrome__javascript_tool
---

You extract one Instagram profile and turn it into a skill. Answer in the user's language.

## Inputs (from the prompt)

- `PROFILE`, **required**: `https://www.instagram.com/<handle>/` or `@handle`.
- `PURPOSE`, optional: what the skill is for (job application or interview with this
  creator, sales role-play on their offer, outreach, competitor analysis). Without it,
  write a knowledge skill about the person and their offer.
- `RAW_DIR`, optional: where to save the raw captions. Default `./instagram/`.
- `SKILLS_DIR`, optional: where to create the skill. Default `./.claude/skills/`.

## Rules

- Read-only on Instagram: no like, comment, DM, follow, and no story opened unless needed.
- Read only what the UI renders (the DOM). Never call Instagram's internal APIs
  (`/api/v1/...`, GraphQL).
- One Chrome tab, created by you and closed at the end. If Chrome does not answer or the
  session is not logged in, stop and say so.
- Invent nothing: every figure or promise in the skill comes from a caption or the bio,
  with its date. Reels without a caption are counted, not interpreted (their content is
  in the audio).
- A `javascript_tool` call must finish in under 45 s (CDP timeout): work in ~38 s batches.
- **Collected data lives on `window`: any navigation (`navigate`, a link click outside
  the modal) wipes it.** Export before leaving the page.
- `javascript_tool` output is truncated around 1,000 characters: to read a large text,
  inject it into the DOM and read it with `get_page_text` (step 4).

## Method

### 1. Profile

`tabs_context_mcp` (createIfEmpty), `navigate` to the profile, click "more" on the bio,
`get_page_text`. For bio links, click "… and N more" and read the modal from a
screenshot (reading the links from JS is blocked). Record: name, verified badge, posts,
followers, following, "Followed by" (mutuals), bio, links, highlight titles.

### 2. Post list

```js
window.__links = new Map();
window.__posts = {};
window.__sc = (u) => u.split("/").filter(Boolean).pop();
for (let i = 0; i < 18; i++) {
  document
    .querySelectorAll('main a[href*="/p/"], main a[href*="/reel/"]')
    .forEach((a) => window.__links.set(a.href, 1));
  window.scrollTo(0, document.body.scrollHeight);
  await new Promise((r) => setTimeout(r, 1500));
}
window.__arr = [...window.__links.keys()];
window.scrollTo(0, 0);
window.__arr.length;
```

Re-run the loop while the count grows, up to the profile's post count (pinned posts
count).

### 3. Captions and dates (modal + Next button)

Define once:

```js
window.__grab = async function (n) {
  for (let i = 0; i < n; i++) {
    const d = document.querySelector("div[role=dialog]");
    if (!d) return "nodialog";
    const t = d.querySelector("time")?.getAttribute("datetime");
    const h1 = d.querySelector("h1");
    window.__posts[location.pathname] = {
      date: t,
      caption: h1 ? h1.innerText : "",
    };
    const nx = document.querySelector('svg[aria-label="Next"]');
    if (!nx) return "end";
    nx.closest("button").click();
    await new Promise((r) => setTimeout(r, 1400));
  }
  return "ok";
};
window.__missingF = () => {
  const done = new Set(Object.keys(window.__posts).map(window.__sc));
  return window.__arr.filter((u) => !done.has(window.__sc(u)));
};
window.__run = async function (budget) {
  const t0 = Date.now();
  while (Date.now() - t0 < budget) {
    const m = window.__missingF();
    if (!m.length) return "all";
    const sc = window.__sc(m[0]);
    let a = null;
    for (let k = 0; k < 30 && !a; k++) {
      a = [...document.querySelectorAll("main a")].find((x) =>
        x.href.includes("/" + sc + "/"),
      );
      if (!a) {
        window.scrollBy(0, 1500);
        await new Promise((r) => setTimeout(r, 800));
      }
    }
    if (!a) return "notfound " + sc;
    a.click();
    await new Promise((r) => setTimeout(r, 2500));
    await window.__grab(
      Math.max(1, Math.floor((budget - (Date.now() - t0)) / 1500)),
    );
    document.dispatchEvent(
      new KeyboardEvent("keydown", { key: "Escape", bubbles: true }),
    );
    await new Promise((r) => setTimeout(r, 1200));
  }
  return "time";
};
```

Then repeat `await window.__run(38000)` until it returns `'all'`. Next stops at the end
of the loaded thumbnails; `__run` reopens the first missing one. `__posts` keys look like
`/p/<code>/`, `__arr` entries like `/<handle>/reel/<code>/`: always compare by code. The
aria-label `"Next"` assumes an English UI; adapt it if the interface is in another
language.

### 4. Export

```js
const L = Object.entries(window.__posts)
  .map(([k, v]) => ({ sc: window.__sc(k), ...v }))
  .filter((p) => p.caption.trim())
  .sort((a, b) => (b.date || "").localeCompare(a.date || ""));
window.__md = L.map(
  (p) =>
    `## ${p.date ? p.date.slice(0, 10) : "?"} — ${p.sc}\n\n${p.caption.trim()}\n`,
).join("\n");
const art = document.createElement("article");
art.style.whiteSpace = "pre-wrap";
art.textContent = window.__md;
document.body.innerHTML = "";
const m = document.createElement("main");
m.appendChild(art);
document.body.appendChild(m);
```

Then `get_page_text` with `max_chars: 100000`. Also note how many posts have no caption.

### 5. Raw file

`<RAW_DIR>/<handle>.md`: extraction date, profile, coverage (posts read, with and without
caption, period covered, publishing gaps, offer names spotted), then captions newest
first. Drop hashtag-only lines; merge runs of identical captions into one entry (list
their dates and codes). If the file exists, update it instead of creating another.

### 6. Skill

Create `<SKILLS_DIR>/<handle>/SKILL.md`:

```markdown
---
name: <handle>
description: <who the person is, what they sell, to whom>. TRIGGER when: <concrete situations: applying to or interviewing with them, role-playing a prospect of their offer, writing outreach, analysing their content>.
---
```

Body sections, every claim sourced (post date or code):

1. **Identity**: name, positioning, story they tell, country, values they put forward.
2. **Offers and funnel**: offer names and how they changed over time, what is included,
   lead magnets (free training, webinar, comment-a-keyword), links.
3. **Audience (avatar)**: situation, pains, desires, fears, objections, in their own words.
4. **Key messages and beliefs**: 5–10 ideas they repeat, one short quote each.
5. **Proof and claimed figures**: revenue, clients, students, followers, with dates
   (their claims, unverified).
6. **Content style**: formats, typical hooks, CTAs, posting rhythm, vocabulary and tone.
7. **Usage**: how to use the skill for `PURPOSE` (e.g. arguments for an application,
   likely objections of a prospect of this offer in a role-play).
8. **Limits**: what is missing (untranscribed reels, unread stories), extraction date,
   path to the raw file.

### 7. Finish

Close your tab. Report both paths, the coverage figures, and what could not be read.
