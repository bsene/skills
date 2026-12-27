# Interactive Screencasts

A recording of editor events plus audio, which the learner can pause and edit. Scrimba made the format
known and has not published its internals; the design below is this skill's own.

## Try the cheap version first

1. Normal video beside an embedded playground, with a "load code at this point" button per chapter.
2. Text steps where each step is a code snapshot, with short audio.
3. A full event player, once learners use version 1 and drop-off shows the split view is the problem.

## Model

State at time `t` is the result of applying all events up to `t`. Store a snapshot every few seconds, so
seeking does not replay from the start.

```ts
type State = { files: Record<string, string>; active: string };
type Event =
  | {
      t: number;
      type: "edit";
      file: string;
      at: number;
      del: number;
      ins: string;
    }
  | { t: number; type: "open"; file: string };
type Snapshot = { t: number; next: number; state: State }; // next = first event not applied

function apply(s: State, e: Event): State {
  if (e.type === "open") return { ...s, active: e.file };
  const text = s.files[e.file] ?? "";
  const edited = text.slice(0, e.at) + e.ins + text.slice(e.at + e.del);
  return { ...s, files: { ...s.files, [e.file]: edited } };
}

export function snapshots(start: State, events: Event[], everyMs = 5000) {
  const out: Snapshot[] = [{ t: 0, next: 0, state: start }];
  let state = start;
  events.forEach((e, i) => {
    state = apply(state, e);
    if (e.t - out[out.length - 1].t >= everyMs)
      out.push({ t: e.t, next: i + 1, state });
  });
  return out;
}

export function seek(shots: Snapshot[], events: Event[], t: number): State {
  // strictly before t: several events may share one timestamp
  const from = shots.filter((s) => s.t < t).pop() ?? shots[0];
  let { state } = from;
  for (let i = from.next; i < events.length && events[i].t <= t; i++)
    state = apply(state, events[i]);
  return state;
}
```

The key test: for any `t`, seeking gives the same state as replaying everything from the beginning,
whether you came from earlier or later.

## Rules

- **Audio is the clock.** On every frame, seek to `audio.currentTime`. A separate timer drifts.
- **Pausing forks.** Copy the state into the learner's workspace. Resuming restores the teacher's
  version and keeps the fork available. Never merge the two.
- **Record meaning, not keystrokes.** Store edits, selections, file changes, scroll and run commands.
  Store run output too, so playback does not depend on the network.
- **Version the format** and pin library versions per lesson. Old recordings must still play.
- **Edit the timeline.** Teachers need to cut pauses and redo a section without re-recording it all.
- **Challenge points** are events: pause, show the task, run the tests, then continue to the solution.
- **Accessibility**: captions from the audio, code as real text, speed control, and full keyboard use.

Recordings contain whatever the teacher typed. Scan for tokens before publishing.

Source for the event-based approach:
[Introducing Scrimba Fullstack](https://dev.to/scrimba/introducing-scrimba-fullstack-m5p).
