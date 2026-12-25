// YouTube adapter — capture. Implements port TRANSCRIPT-CAPTURE v1 (references/port.md).
// Run with javascript_tool on a fully loaded https://www.youtube.com/watch?v=<id> page
// (use navigate, not in-page clicks, so ytInitialPlayerResponse belongs to this video).
// Every YouTube-specific detail lives in this file; when YouTube changes, fix it here.
//
// Known YouTube quirks this handles:
// - metadata comes from ytInitialPlayerResponse, not the DOM: the player's visible
//   duration can be an ad's, and DOM titles move between layouts.
// - the language is the default caption track of the default audio track: dubbed
//   videos list other languages' captions first, so captionTracks[0] can be wrong.
// - two transcript panel layouts exist (a dedicated engagement panel, and "In this
//   video" with Timeline/Transcript tabs); the container closest to the first segment
//   covers both, and the panel fills lazily, so wait until the segment count is stable.
// - a segment's innerText lines are [timestamp, spoken duration, text...].
// - Trusted Types forbids innerHTML: replaceChildren with a <pre> instead.
const SEL = {
  expandDescription: 'tp-yt-paper-button#expand',
  transcriptButton: /transcription|transcript/i, // matched on button text or aria-label, any UI language
  segment: 'transcript-segment-view-model',
  chapter: 'timeline-chapter-view-model',
  panel: 'yt-section-list-renderer, ytd-engagement-panel-section-list-renderer',
};
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const seconds = (clock) => clock.split(':').reduce((a, n) => a * 60 + Number(n), 0);

await sleep(3000);
document.querySelector('video')?.pause();

const player = window.ytInitialPlayerResponse || {};
const details = player.videoDetails || {};
const micro = player.microformat?.playerMicroformatRenderer || {};
const captions = player.captions?.playerCaptionsTracklistRenderer || {};
const audio = captions.audioTracks?.[captions.defaultAudioTrackIndex ?? 0];
const track = (captions.captionTracks || [])[audio?.defaultCaptionTrackIndex ?? 0];
const handle = (micro.ownerProfileUrl || '').split('/').pop();

document.querySelector(SEL.expandDescription)?.click();
await sleep(800);
[...document.querySelectorAll('button')]
  .find((b) => SEL.transcriptButton.test(b.innerText || b.getAttribute('aria-label') || ''))
  ?.click();

let els = [];
for (let i = 0, prev = -1, stable = 0; i < 40 && stable < 2; i++) {
  await sleep(500);
  const panel = document.querySelector(SEL.segment)?.closest(SEL.panel);
  els = panel ? [...panel.querySelectorAll(`${SEL.chapter}, ${SEL.segment}`)] : [];
  stable = els.length > 0 && els.length === prev ? stable + 1 : 0;
  prev = els.length;
}

const items = els.map((e) => {
  const lines = e.innerText.split('\n').map((l) => l.trim()).filter(Boolean);
  if (e.matches(SEL.chapter)) return { chapter: lines.join(' ') };
  return { t: seconds(lines[0]), text: lines.slice(2).join(' ').replace(/\s+/g, ' ') };
});

const capture = {
  port: 'transcript-capture/1',
  source: 'YouTube',
  id: details.videoId,
  url: `https://www.youtube.com/watch?v=${details.videoId}`,
  title: details.title,
  channel: handle ? `${details.author} (${handle})` : details.author,
  upload_date: (micro.uploadDate || micro.publishDate || '').slice(0, 10),
  duration_s: Number(details.lengthSeconds),
  language: track?.languageCode || 'und',
  generated: track?.kind === 'asr',
  items, // empty when the video has no transcript: the core logs it, writes nothing
};

const pre = document.createElement('pre');
pre.textContent = 'TRANSCRIPT-CAPTURE v1\n' + JSON.stringify(capture);
document.body.replaceChildren(pre);

({ id: capture.id, segments: items.filter((i) => 'text' in i).length, duration_s: capture.duration_s });
