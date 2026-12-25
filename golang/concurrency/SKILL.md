---
name: concurrency
description: >
  Go concurrency — goroutines, channels, select, sync primitives, context, and data race prevention.
  TRIGGER when: user asks about goroutines, Go channels, Go select, sync.Mutex, sync.WaitGroup,
  sync.Once, Go context, context.WithCancel, context.WithTimeout, Go data race, race condition in Go,
  Go concurrency patterns, fan-in fan-out, worker pool, Go channel direction, buffered channel,
  Go deadlock, -race flag, errgroup, Go concurrent map, Go goroutine leak.
  DO NOT USE when: user needs general concurrency theory unrelated to Go, or is asking about
  goroutines only as background context with no code to write or review.
metadata:
  user-invocable: "false"
---

# Go Concurrency

"Don't communicate by sharing memory; share memory by communicating."

Concurrency is not parallelism. Goroutines structure concurrent code; the runtime decides parallelism.

---

## Reviewing concurrent Go — check every time

Before approving any goroutine-spawning code, confirm all of these:

1. **Exit path** — every goroutine can stop (ctx cancel, done channel, or input channel closing). No exit path = leak.
2. **Cancellation** — a slow/hung call is bounded by `context` (`ctx.Done()` / `WithTimeout`). Without it, one stuck call leaks the goroutine and can block its collector forever.
3. **Bounded fan-out** — never one goroutine per item unbounded. Use a **worker pool** with fixed concurrency under load.
4. **Channel coupling** — an **unbuffered** channel blocks the sender until a receiver is ready; default to unbuffered; add a justified buffer or use a pool only when you need to decouple.
5. **Errors** — propagate goroutine errors and cancel siblings with **`errgroup.Group`**; don't silently drop them.
6. **Loop-variable capture** — pre-Go 1.22, a goroutine closing over a `range` variable captures the _shared_ var. See [Closures](../references/functions-methods-pointers.md#closures) for the pin fix and Go 1.22+ per-iteration scoping.
7. **No shared mutable state** without a `sync.Mutex`/atomic — and prove it with **`go test -race ./...`**.
8. **Lock choice** — for a short critical section (a map lookup, a counter) use a plain **`sync.Mutex`**, not `sync.RWMutex`. With frequent writes, `RWMutex` can collapse while CPU is still free. If you see that, swap in `Mutex` first and measure; shard or use atomics only if that is not enough. Read [Sync & Context](references/sync-context.md#syncmutex--syncrwmutex) for the known Go issue.

---

## Channel vs Mutex Decision Table

| Need                                  | Tool                    | Why                                       |
| ------------------------------------- | ----------------------- | ----------------------------------------- |
| Transfer ownership of data            | Channel                 | Data flows, no shared state               |
| Protect shared state (cache, counter) | `sync.Mutex`            | Simpler than channel for guarding         |
| Wait for N goroutines to finish       | `sync.WaitGroup`        | Counting semaphore                        |
| One-time initialization               | `sync.Once`             | Thread-safe lazy init                     |
| Cancellation / deadline propagation   | `context.Context`       | Hierarchical cancellation                 |
| Collect errors from goroutines        | `errgroup.Group`        | WaitGroup + first error capture           |
| Rate limiting                         | `time.Ticker` + channel | Ticker feeds a channel at fixed intervals |

---

## Goroutine Lifecycle Rules

1. **Always know how a goroutine ends.** Every goroutine must have an exit path — a done channel, context cancellation, or input channel closing.

2. **Never fire and forget.** If you can't answer "how does this goroutine stop?", you have a leak.

3. **The caller decides concurrency.** Don't start goroutines inside library functions — let the caller choose.

```go
// Bad: library starts goroutine — caller can't control lifecycle
func FetchAll(urls []string) []Result {
    for _, u := range urls {
        go fetch(u) // who waits? who cancels?
    }
}

// Good: caller controls concurrency
func Fetch(ctx context.Context, url string) (Result, error) { ... }
```

---

## Channel Direction Annotations

Annotate direction in function signatures for compile-time safety: `chan<- T` is send-only, `<-chan T` is receive-only, plain `chan T` is bidirectional. The producer owns and `close`s the channel; consumers `range` over it.

---

## Buffered vs Unbuffered

**Default to unbuffered** (sender blocks until a receiver is ready). Add a buffer only when you can justify the size. Examples: [Unbuffered vs Buffered](references/goroutines-channels.md#unbuffered-vs-buffered-channels).

---

## Select Statement

Multiplexes across multiple channel operations:

```go
select {
case msg := <-msgCh:
    handle(msg)
case err := <-errCh:
    log.Error(err)
case <-ctx.Done():
    return ctx.Err()
case <-time.After(5 * time.Second):
    return errors.New("timeout")
}
```

`select` with `default` makes a non-blocking check:

```go
select {
case msg := <-ch:
    handle(msg)
default:
    // ch not ready, do something else
}
```

---

## Anti-patterns

| Anti-pattern                  | Problem                                  | Fix                                                    |
| ----------------------------- | ---------------------------------------- | ------------------------------------------------------ |
| Goroutine leak (no exit path) | Memory/CPU grows forever                 | Use `ctx.Done()`, done channel, or close input channel |
| Unbounded goroutine creation  | OOM under load                           | Use worker pool with bounded concurrency               |
| Channel as mutex              | Overcomplicates simple state protection  | Use `sync.Mutex` for shared state                      |
| Ignoring context cancellation | Goroutine runs long after caller gave up | Check `ctx.Done()` in loops and before expensive ops   |
| Missing `-race` in tests      | Data races go undetected                 | Always run `go test -race ./...` in CI                 |

---

## Read On Demand

| Read When                                                                       | File                                                       |
| ------------------------------------------------------------------------------- | ---------------------------------------------------------- |
| Goroutine lifecycle, channel patterns, fan-in/fan-out, pipeline, worker pool    | [Goroutines & Channels](references/goroutines-channels.md) |
| sync.Mutex, RWMutex stalls, WaitGroup, Once, sync.Map, context, errgroup, -race | [Sync & Context](references/sync-context.md)               |

---

## Benchmark

Scenario: `.benchmarks/scenarios/golang-concurrency-001-goroutine-leak.md`

| Model             | Without | With | Delta |
| ----------------- | ------- | ---- | ----- |
| claude-opus-4-8   | 78%     | 94%  | +16%  |
| claude-sonnet-4-6 | 61%     | 72%  | +11%  |
| claude-haiku-4-5  | 50%     | 78%  | +28%  |

> **PASS** (run 2026-06-25, N=3 averages). First pass was NEUTRAL (zero lift) — the leak/race/errgroup guidance was buried in tables. After front-loading the **"Reviewing concurrent Go — check every time"** checklist, the skill lifts every model — haiku 50→78 (+28). Imperative top-level checklist > buried table for salience (per `activation-design`). Gate per `.agents/skills/skill-optimizer/rules/release-gates.md`.

> **PASS (run 2026-12-24, `deepseek/deepseek-v4.1-flash-1214`, 3 runs without, 6 with)**. `golang-concurrency-001`: 78% → 94%. `golang-concurrency-002-rwmutex-stall`: 44% → 94%. In the first pass the second scenario reached only 56%, because the model did not open `sync-context.md`; checklist item 8 fixed that.
