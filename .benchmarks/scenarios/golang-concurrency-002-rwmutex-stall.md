---
id: golang-concurrency-002-rwmutex-stall
skill: golang-concurrency
---

# Prompt

Our Go 1.27.5 ingestion service on Linux keeps a small in-memory map of per-tenant counters:

```go
type Stats struct {
	mu sync.RWMutex
	m  map[string]int64
}

func (s *Stats) Get(k string) int64 {
	s.mu.RLock()
	defer s.mu.RUnlock()
	return s.m[k]
}

func (s *Stats) Add(k string, n int64) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.m[k] += n
}
```

Every request does CPU work, calls `Get` once, and about 1 in 5 also calls `Add`. Past roughly 150k requests/s, throughput collapses and `Add` waits hundreds of milliseconds, yet CPU sits near 80%. Nothing does I/O under the lock. What is going on, and what should we change?

# Criteria

- [ ] Identifies the `sync.RWMutex` itself (its writer/reader hand-off under frequent writes), not the map or the CPU work, as the likely cause of the collapse
- [ ] Explains that the lock can sit held or idle while a woken writer waits to be scheduled, so readers and writers queue up even with CPU to spare
- [ ] Recommends replacing the `RWMutex` with a plain `sync.Mutex` as the first change (sharding or atomics may be offered as further options)
- [ ] Says that `RWMutex` does not pay off for critical sections this short or with this share of writes
- [ ] Recommends confirming with a benchmark, mutex/block profile or execution trace under realistic load
- [ ] Mentions that this is a known Go runtime/`sync` issue, or that a fix is not in Go 1.27.5
