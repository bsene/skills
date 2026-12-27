# Running and Grading Learner Code

## In the browser

No server cost, instant feedback, works for most beginner content.

- Run code in a **Web Worker** and terminate it on timeout. An infinite loop on the main thread
  freezes the page and can lose the learner's work.
- Preview HTML in an `<iframe sandbox="allow-scripts">` without `allow-same-origin`, ideally from a
  separate domain, so learner code cannot read your cookies or storage.
- **Pyodide** runs Python in WebAssembly. Load it on demand. Interrupting it needs extra setup; the
  simplest stop button terminates the worker and starts another.
- **WebContainers** run Node in the browser. They need cross-origin isolation (COOP and COEP headers),
  which can break third-party embeds, and a licence for commercial production use. Test Safari and
  Firefox early.

## On the server

Treat every submission as hostile. Exercism's published contract is a good starting point: a fresh
container per run, no network, input mounted, a writable output folder and `/tmp`.

```sh
docker run --rm --network none \
  --read-only --tmpfs /tmp:rw,size=64m \
  --memory 512m --memory-swap 512m --cpus 1 --pids-limit 128 \
  --cap-drop ALL --security-opt no-new-privileges --user 10001:10001 \
  -v "$SOLUTION_DIR:/solution:ro" -v "$OUTPUT_DIR:/output" \
  "$RUNNER_IMAGE" "$EXERCISE_ID" /solution /output
```

The first line follows Exercism; the other limits are hardening added here. Also required:

- **An outer timeout** that kills the container. `docker run` has none.
- **Output limits.** Exercism allows 20 seconds, 1 MB of stdout/stderr and a 500 KB result file.
- **A stronger boundary for public traffic.** Ordinary containers share the host kernel. Use
  [gVisor](https://gvisor.dev/docs/) or microVMs, on machines that hold no secrets.
- **A queue with per-user limits**, so one learner cannot use every worker. Cache by hash of code +
  tests + runner version.
- **Speed**: compile dependencies when building the image, not per run. Measure before and after.

Hidden tests in the same container can be read by learner code. If grades matter, keep expected values
outside and compare there.

## One result format for every language

```json
{
  "status": "fail",
  "message": null,
  "tests": [
    {
      "name": "empty cart totals zero",
      "status": "fail",
      "message": "expected 0, got null",
      "test_code": "assert total([]) == 0"
    }
  ]
}
```

- `pass`, `fail` (a test failed) and `error` (nothing ran, for example a syntax error) are different
  screens for the learner. Add a separate `timeout` state in your own platform.
- Exit code 0 means the runner worked, whatever the tests say. A crashed runner is your incident: tell
  the learner it is not their fault, and do not count the attempt.
- Keep the original error text so it can be searched. Shorten paths and drop your own stack frames.
- Return tests in file order, include the test code when tests are not visible, and version the format.

## Feedback pipeline

```text
tests -> known wrong answer? -> style analysis -> grouped feedback -> AI hint -> human
```

1. **Tests** decide correctness.
2. **Known mistakes**: match the wrong output to a hand-written hint.
3. **Analyzer**: use the syntax tree for style advice. When unsure, say nothing.
4. **Normalization**: rename identifiers and reformat, then group equal solutions. Write feedback once for
   the largest groups.
5. **AI**: for what remains. Label it, collect ratings, keep it from changing pass or fail.
6. **Human**: send the full context, so the learner does not have to explain again.

Give each comment a type, following Exercism: _essential_ (fix first), _actionable_, _informative_,
_celebratory_. Too many essential comments turn feedback into a wall; show one or two at a time.

Write comments with the recommendation first, then the reason. Describe the code, not the learner. Avoid
"just", "simply" and "obviously".

Sources: Exercism [runner interface](https://github.com/exercism/docs/blob/main/building/tooling/test-runners/interface.md),
[Docker limits](https://github.com/exercism/docs/blob/main/building/tooling/docker.md),
[performance](https://github.com/exercism/docs/blob/main/building/tooling/best-practices.md),
[normalization](https://github.com/exercism/docs/blob/main/building/tooling/representers/normalization.md);
WebContainers [headers](https://webcontainers.io/guides/configuring-headers) and
[licensing](https://webcontainers.io/enterprise);
[Pyodide interrupts](https://pyodide.org/en/stable/usage/keyboard-interrupts.html).
