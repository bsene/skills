---
name: video-transcripts
description: "Extracts the transcripts of every video on a channel through the user's own Chrome session (Claude in Chrome) and saves one Markdown file per video. Source-specific page logic lives in swappable adapters; an OCaml core renders, names, deduplicates and audits. Trigger terms: transcribe channel, YouTube transcripts, extract video transcripts, download captions, channel transcript archive."
---

## Shape (hexagonal)

```
 adapters/<source>/list.js ──VIDEO-LIST v1──────────┐
 adapters/<source>/capture.js ──TRANSCRIPT-CAPTURE v1┤  (text in the page, read by get_page_text,
                                                     │   persisted in the session log)
                                                     ▼
                         bin/transcripts.ml (core: ids · save · audit)
                                                     ▼
                                    OUT_DIR/<upload_date>-<slug>.md
```

- **Adapters** are browser scripts run with `javascript_tool`. Every selector and site quirk lives there, in a `SEL` constant at the top.
- **Ports** are a text marker plus one line of JSON. The contracts are in [references/port.md](references/port.md).
- **Core** never sees a page. It reads ports from any saved tool output: the session `.jsonl`, the `tool-results/*` files, or plain text.

Adapters available: `youtube`. To add a source, write `adapters/<source>/{list,capture}.js` that emit the same ports. The core does not change.

## How to run

Build once (OCaml with `yojson`):

```sh
dune build --root <skill-dir>
T="dune exec --root <skill-dir> --no-print-directory bin/transcripts.exe --"
```

1. **Settle conventions with the user:** the channel URL, the output directory (must exist), the order (newest first), and what to do when a video has no transcript (log it and skip).
2. **Open a tab:** call `tabs_context_mcp`, then work in a new tab (see the `chrome-browser` skill).
3. **List:** run one `browser_batch` of navigate (the channel's videos page) → `javascript_tool` (the contents of `adapters/<source>/list.js`) → `get_page_text`. Then:
   ```sh
   $T ids <session-files> > ids.txt   # stderr: "<n> ids from <channel>"
   ```
4. **Capture in batches of five videos:** one `browser_batch` with navigate → `javascript_tool` (`capture.js`) → `get_page_text` **with `max_chars: 1000000`** for each video. The default limit is 50,000 characters and cuts long transcripts. Use navigate, never in-page clicks, so the page metadata belongs to the video.
5. **After each batch:**
   ```sh
   $T save <out-dir> <session-files>  # never overwrites; skips ids whose url: is already present
   $T audit <out-dir> ids.txt         # CHECK lines + files= flagged= missing=
   ```
   Retry a video that is missing or flagged at most twice. Stop and ask the user if several videos in a row fail.
6. **Finish:** close the tab and report the counts saved, already present, without a transcript, and failed.

## Session files

The ports are read back from the agent's own log. In Claude Code these are the session's `.jsonl` under `~/.claude/projects/<project-dir>/` and the large outputs saved next to it in `<session-id>/tool-results/`. Pass both:

```sh
P=~/.claude/projects/<project-dir>; S=<session-id>
$T save <out-dir> --ids ids.txt $P/$S.jsonl $P/$S/tool-results/*
```

The project folder follows the working directory. After entering a worktree, look in the worktree's project folder. A subagent's log is `$P/$S/subagents/agent-*.jsonl` instead. The `channel-transcriber` agent (`.claude/agents/`) finds its log by searching for a token it printed. These folders also hold captures from other runs, so pass `--ids` to keep only this channel's videos.

## Reading the audit

| CHECK reason                     | Meaning                                                      | Action                                                               |
| -------------------------------- | ------------------------------------------------------------ | -------------------------------------------------------------------- |
| `ends Ns before the video`       | Transcript stops early: truncated, or the source's own cut   | Recapture with a larger `max_chars`; keep the file if segments match |
| `contains tool output`           | Tool noise (`[navigate]`, `[output truncated…`) in the file  | Move the file aside, recapture, `save` again                         |
| `only N segments`                | Very short, or the panel was read before it finished loading | Recapture                                                            |
| `header says N segments, file …` | File was edited by hand                                      | Re-render from the capture                                           |

`save` never overwrites a file. To replace a bad file, move it aside first.

`transcripts selftest` (also `dune test`) checks slugs, clocks, port parsing, rendering and URL matching.
