# Performance and Profiling

Measure, change one thing, measure again. Official roots: [go.dev/doc/diagnostics](https://go.dev/doc/diagnostics) · [go.dev/doc/gc-guide](https://go.dev/doc/gc-guide) · [go.dev/doc/pgo](https://go.dev/doc/pgo).

## Profile Before Optimizing

| Question                             | Tool                                                                                     |
| ------------------------------------ | ---------------------------------------------------------------------------------------- |
| Where does CPU time go?              | CPU profile → `go tool pprof -http :8080 cpu.pprof`                                      |
| Where do allocations come from?      | Heap profile, `-sample_index=alloc_space` (churn) vs `inuse_space` (retention)           |
| Did my change help?                  | `go tool pprof -diff_base=before.pprof after.pprof`                                      |
| Who calls the hot function?          | pprof web UI: flame graph or `peek Foo` in the CLI                                       |
| Rare latency spike, can't reproduce? | `runtime/trace.FlightRecorder` (Go 1.25+): keep the last seconds, dump on the trigger    |
| Scheduler / GC / blocking behavior   | Execution trace: `go test -trace`, `go tool trace`                                       |
| Why is memory high?                  | `GODEBUG=gctrace=1` + `runtime/metrics` `/memory/classes/...` (stacks, unused, released) |

- Services: expose `net/http/pprof` on an internal-only port ([go.dev/blog/pprof](https://go.dev/blog/pprof)).
- Deep recursion or many goroutines show up as **stack** memory, not heap. The heap profile won't show it, but `runtime/metrics` does.
- Heap profile, `MemStats` and RSS measure different things. Don't expect them to match.

## Benchmarks You Can Trust

```bash
go test -run='^$' -bench=Parse -benchmem -count=10 > old.txt
# change code
go test -run='^$' -bench=Parse -benchmem -count=10 > new.txt
benchstat old.txt new.txt   # golang.org/x/perf/cmd/benchstat
```

- Use `for b.Loop()` (Go 1.24+). It stops the compiler from optimizing away the measured body.
- One run is noise. Use `-count` ≥ 6, a quiet machine and benchstat's p-value; ignore deltas it marks `~`.
- Guard allocation counts in tests with `testing.AllocsPerRun`. A small refactor can make a value escape without anyone noticing.
- Allocation counts can change between runs when the code uses `sync.Pool`, GC-dependent caches or randomness. Assert an upper bound, not an exact number.

## Escape Analysis

```bash
go build -gcflags='-m' ./...     # what escapes
go build -gcflags='-m=2' ./...   # why
```

- Escape analysis decides **where** an allocation lives (stack or heap). It doesn't keep objects alive and says nothing about leaks.
- `-m` reports an early compiler pass. Later inlining and devirtualization can still remove allocations, so confirm with `-benchmem`.
- `new(T)` and `&T{}` do not force a heap allocation. Only escaping does.
- Common escape triggers: storing in an interface, calling through a function value or variable that the compiler can't resolve, sending a pointer on a channel, capturing it in a goroutine closure, and slices whose size is unknown at compile time.
- Upgrades to Go can move allocations in both directions. Re-run benchmarks after bumping the toolchain.

## Bounds Checks

Only for a hot loop that a CPU profile points to:

```bash
go build -gcflags='-d=ssa/check_bce/debug=1' ./...   # lists the bounds checks that remain
```

For two slices walked together, `b = b[:len(a)]` before `for i := range a` replaces one check per iteration with a single check. Check `len(b) >= len(a)` first: the slice expression only checks capacity, so a short `b` can panic or expose old data beyond its length. Keep it only if benchstat shows a gain.

## Allocation Habits

- **Hoist constant errors.** `errors.New("x")` inside a hot function allocates on every call. Make it a package-level sentinel, which also makes `errors.Is` work (see `error-handling/`).
- Preallocate: `make([]T, 0, n)`, `strings.Builder.Grow`, `maps` with a size hint.
- Free lists tied to an owner's lifetime beat `sync.Pool` when the lifetime is known.

## `sync.Pool` Pitfalls

```go
var bufPool = sync.Pool{New: func() any { return new(bytes.Buffer) }}

buf := bufPool.Get().(*bytes.Buffer)
buf.Reset()
// ... use buf ...
if buf.Cap() <= 64<<10 { // drop oversized buffers
    bufPool.Put(buf)
}
```

- Pool **pointers**. Putting a bare `[]byte` into an `any` allocates a slice header on every `Put`.
- Cap what you return. If you keep appending and putting buffers back, the pool's memory grows to the largest request ever seen.
- The pool is not a cache. Items can vanish at any GC, and under `-race`, `Put` deliberately drops some items at random. Never rely on getting an item back.
- If Get/Put can't pair with `defer` because ownership crosses several layers, the lifetime is probably unclear. Fix the design before you add a pool.

## GC Tuning (`GOGC`, `GOMEMLIMIT`)

- `GOGC` trades CPU for memory (default 100: let the heap grow to 2× the live heap before the next GC).
- `GOMEMLIMIT` is a **soft** limit for the whole runtime: heap, stacks and metadata. It cannot shrink the live heap.
- If the limit sits close to the real working set, the GC runs nonstop (thrashing). Leave headroom and count goroutine stacks.
- Containers: set `GOMEMLIMIT` to about 90% of the cgroup limit. Since Go 1.25, `GOMAXPROCS` follows the cgroup CPU limit on its own.
- Diagnose before tuning: `GODEBUG=gctrace=1` shows heap goal, live heap and GC CPU per cycle.

## Profile-Guided Optimization

- Put a representative **production** CPU profile at `main`'s package directory as `default.pgo`. `go build` picks it up (`-pgo=auto`).
- It mainly helps inlining and devirtualization of hot calls. Expect single-digit-percent gains, not miracles.
- Only the main module applies PGO. Library authors can't ship profiles, so make hot library paths fast without it.
- Refresh the profile now and then. A stale profile still builds, but its gains fade.
