# Circuit Breaker

Stop calling a dependency that keeps failing. After enough failures the breaker fails calls fast for a while, so the caller stops burning threads, connections, and memory, and the dependency gets room to recover.

Source: [Azure Architecture Center: Circuit Breaker pattern](https://learn.microsoft.com/en-us/azure/architecture/patterns/circuit-breaker). Other patterns: [Cloud Design Patterns](cloud-design-patterns.md).

## Problem

- Transient faults (brief overload, slow network, a timeout) clear quickly: use Retry for those.
- Long faults (lost connectivity, a dead service) make retries wasteful. Callers waiting on timeouts hold resources, exhaust shared pools, and spread the failure to unrelated features (cascading failure).
- A shorter timeout helps but must stay long enough for normal calls to succeed.

## States

The breaker is a proxy around the risky operation, modelled as a state machine.

| State     | Behaviour                                                                                            | Leaves when                                                                          |
| --------- | ---------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| Closed    | Calls pass through. A time-windowed failure counter, reset periodically, ignores isolated failures   | Failures exceed the threshold within the window: go Open and start the timer         |
| Open      | Calls fail immediately (exception or a meaningful default)                                           | Timer expires: go Half-Open                                                          |
| Half-Open | A limited number of trial calls pass. Success counter resets on entry; protects a recovering service | N consecutive successes: Closed, failure counter reset. Any failure: Open, new timer |

The breaker only detects recovery; something external (a restart, a repaired link) causes it. Emit an event on each state change for monitoring and alerting.

Variants: grow the Open timeout (seconds, then minutes) while the fault persists; adapt thresholds from live traffic and failure history instead of fixed values.

## Design considerations

| Concern                  | Guidance                                                                                                                   |
| ------------------------ | -------------------------------------------------------------------------------------------------------------------------- |
| Caller handling          | Callers must handle the open-circuit error: degrade, use an alternative source, or ask the user to retry later             |
| Exception types          | Weigh failures by kind, e.g. trip after more timeouts than "service unavailable" errors                                    |
| Monitoring               | Record successes and failures; use distributed tracing across services                                                     |
| Recoverability           | Match the timer to the dependency's recovery profile: too long rejects healthy calls, too short oscillates                 |
| Active probing           | Instead of only a timer, ping the dependency or a health endpoint to decide when to try Half-Open                          |
| Manual override          | Let an admin force Closed (reset counters) or force Open (restart the timer)                                               |
| Concurrency              | Many instances may share a breaker; do not block concurrent calls or add heavy per-call overhead                           |
| Resource differentiation | One breaker per independent provider (e.g. per shard); a shared one blocks healthy shards and still hits failing ones      |
| Accelerated breaking     | If the response says how long to wait (429 throttled, 503 unavailable, with a delay), trip at once and stay open that long |
| Request replay           | While Open, journal requests and replay them once the dependency is back, instead of failing them                          |
| Long dependency timeouts | A breaker cannot help much if each call blocks for a long timeout before it counts as a failure                            |
| Where it lives           | In application code, or as a cross-cutting service-mesh / sidecar feature with no code change                              |
| Multiregion, compute mix | Use region-aware breaking or global load balancers for failover; account for serverless cold starts and container scaling  |

## When to use

- Prevent cascading failures from calls to a remote service or shared resource likely to fail.
- Route traffic on real-time failure signals across regions.
- Protect SLOs from slow, high-latency dependencies.
- Absorb intermittent connectivity in distributed systems.

## When not to use

- Local in-process resources (in-memory structures): pure overhead.
- As a substitute for exception handling in business logic.
- When plain retries suffice and the dependency is built to absorb them.
- When waiting for the breaker to reset is an unacceptable delay.
- Message- or event-driven flows that already dead-letter failed messages.
- When the platform already handles recovery (load-balancer health checks, service mesh).

## Combine with Retry

Retry through the breaker, and stop retrying as soon as the breaker reports the fault is not transient. Retry handles short faults; the breaker handles long ones.

## Example

A noncritical store on a fixed-throughput database tier returns 429 during demand spikes. The first 429 trips the breaker; the app serves cached or default data and tells users some data is temporarily unavailable, while alerts ask operations to add capacity or wait. After the timeout, trial requests go through: no 429s closes the breaker, more failures reopen it.

## Boundary placement

Put the breaker in the outbound adapter (or the mesh), never in the core: the core sees a port that may return "unavailable" and decides how to degrade. See [Ports and Adapters](ports-adapters.md).
