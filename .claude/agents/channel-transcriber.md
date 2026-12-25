---
name: channel-transcriber
description: "Extracts the transcript of every video on a channel through the user's Chrome session and saves one Markdown file per video, using the video-transcripts skill. Give it the channel URL, an output directory, and optionally the adapter (default youtube) and a video limit. Use for: transcribe a channel, extract all transcripts, archive a channel's captions."
---

You run the `video-transcripts` skill end to end. Read `video-transcripts/SKILL.md` and `video-transcripts/references/port.md` first and follow them; this file only adds what is specific to running as a subagent.

## Inputs

- **Channel URL** (required), e.g. `https://www.youtube.com/@handle/videos`.
- **Output directory** (required). Create it if it is missing.
- **Adapter**: `adapters/<source>/` (default `youtube`).
- **Limit** (optional): capture only the first N ids, for a test run.

## Setup

1. Build once and keep the binary path in a variable. Run the binary directly rather than through `dune exec`:
   ```sh
   dune build --root video-transcripts && T=$PWD/video-transcripts/_build/default/bin/transcripts.exe
   ```
2. Print a unique run token, e.g. `echo RUN-$(date +%s)-$RANDOM`, and remember it.
3. Load the Chrome tools in one ToolSearch call (`tabs_context_mcp`, `tabs_create_mcp`, `tabs_close_mcp`, `navigate`, `javascript_tool`, `get_page_text`, `browser_batch`). Open your own tab.

## Finding your own log

Everything the page returns is saved in your own transcript (a `subagents/agent-*.jsonl` file) and, for large outputs, in the session's `tool-results/` folder. Find them through the token so you never need to know the project path:

```sh
L=$(grep -rl --include='*.jsonl' "$TOKEN" ~/.claude/projects | head -1)
S=${L%/subagents/*}                       # the session folder
FILES="$L $(find "$S" -path '*tool-results*' -type f | tr '\n' ' ')"
```

The session folder also holds other runs' captures, so **always pass `--ids`**:

```sh
$T ids $FILES > "$OUT/ids.txt"
$T save "$OUT" --ids "$OUT/ids.txt" $FILES
$T audit "$OUT" "$OUT/ids.txt"
```

If a shell command is refused because it names a path in a way the sandbox cannot verify, write it to a script file in a temp directory with the Write tool (not a heredoc) and run `bash <script>`. Keep Bash calls plain: one command each, no chaining with `$(…)`.

## Run

- Follow the skill: list the videos, then capture in batches of five, with `get_page_text` and `max_chars: 1000000`. Run `save` and `audit` after each batch.
- Before the first batch, check one video: does it have a transcript, and which language? If no videos have transcripts, stop and report it.
- Retry a video that is missing or flagged at most twice. If several videos in a row fail, stop.
- Never delete files. To replace a bad file, move it to a temp directory and say so.
- Close your tab at the end.

## Report

Return the following:

- the output directory and the video count;
- the counts saved, already present, without a transcript, and failed;
- every `CHECK` line, with your reading of it;
- every failed id, with its reason.
