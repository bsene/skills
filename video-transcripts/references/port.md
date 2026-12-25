# Ports

An adapter writes its result into the page as text: a marker line, then exactly one line of JSON. `get_page_text` reads it back, and the core finds the marker in the saved tool output.

## VIDEO-LIST v1

```
VIDEO-LIST v1
{"port":"video-list/1","source":"YouTube","channel":"<page url>","ids":["<id>", ...]}
```

`ids` are in page order (newest first) with no duplicates. `transcripts ids` uses the longest list it finds.

## TRANSCRIPT-CAPTURE v1

```
TRANSCRIPT-CAPTURE v1
{"port":"transcript-capture/1","source":"YouTube","id":"<id>","url":"<canonical url>",
 "title":"…","channel":"Name (@handle)","upload_date":"YYYY-MM-DD","duration_s":716,
 "language":"fr","generated":true,"items":[{"chapter":"…"},{"t":0,"text":"…"}, …]}
```

(shown wrapped here; the real payload is one line)

| Field       | Rule                                                                            |
| ----------- | ------------------------------------------------------------------------------- |
| `url`       | Canonical and stable. The file's identity; `save` skips a URL already present.  |
| `t`         | Seconds from the start, integer.                                                |
| `items`     | Chapters and segments in order. Empty means no transcript: logged, not written. |
| `generated` | True for automatic speech recognition. The header then warns about ASR errors.  |
| `language`  | The transcript's language code, or `und` if unknown.                            |

When the same `id` was captured more than once, `save` keeps the capture with the most segments.

## Adapter rules

- Put every selector and site detail in a `SEL` constant at the top of the file, with the site's quirks in a header comment. When the site changes, only the adapter changes.
- Take metadata from the page's data (for example `ytInitialPlayerResponse`), not from visible text. Visible text moves between layouts, and on YouTube the player can show an ad's duration.
- Wait for lazy content until counts are stable. Do not use a fixed sleep.
- Emit the port even when there is no transcript, so the core can record that.
- Replace the body with a `<pre>` (`replaceChildren`, because Trusted Types forbids `innerHTML`). `get_page_text` then returns only the port.
- Return a small summary object (`{id, segments, duration_s}`). `javascript_tool` truncates its result at about 1,000 characters, which is why the payload goes through the page.
