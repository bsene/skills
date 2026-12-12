# Cloud Design Patterns

A catalog of technology-agnostic patterns for distributed systems, valid on any cloud, on-premises, or hybrid. Pick a pattern by the problem it solves, not by the technology, and accept that each one has trade-offs. Patterns often combine (Retry through a Circuit Breaker, Saga with Idempotent Consumer).

Source: [Azure Architecture Center: Cloud design patterns](https://learn.microsoft.com/en-us/azure/architecture/patterns/). Each pattern page lives at `https://learn.microsoft.com/en-us/azure/architecture/patterns/<slug>`.

Pillars (Azure Well-Architected Framework): R reliability, S security, CO cost optimization, OE operational excellence, PE performance efficiency. The grouping below is ours; the catalog itself is a flat list.

## Resilience

| Pattern                    | Slug                         | Solves                                                       | Pillars      | Local reference                                                                           |
| -------------------------- | ---------------------------- | ------------------------------------------------------------ | ------------ | ----------------------------------------------------------------------------------------- |
| Retry                      | `retry`                      | Transient failures: retry the operation                      | R            | [Go resilience](../../golang/references/microservice-resilience.md)                       |
| Circuit Breaker            | `circuit-breaker`            | Faults of variable duration: fail fast, then probe           | R, PE        | [Circuit Breaker](circuit-breaker.md)                                                     |
| Bulkhead                   | `bulkhead`                   | Isolate resource pools so one failure does not sink the rest | R, S, PE     | [Go resilience](../../golang/references/microservice-resilience.md)                       |
| Health Endpoint Monitoring | `health-endpoint-monitoring` | Functional health checks polled by external tools            | R, OE, PE    |                                                                                           |
| Rate Limiting              | `rate-limiting-pattern`      | Control your own consumption to avoid being throttled        | R            |                                                                                           |
| Throttling                 | `throttling`                 | Cap consumption by an application, tenant, or service        | R, S, CO, PE |                                                                                           |
| Leader Election            | `leader-election`            | One instance coordinates a group of distributed instances    | R            | [Distributed systems](../../data-systems/references/distributed-systems-and-consensus.md) |
| Scheduler Agent Supervisor | `scheduler-agent-supervisor` | Coordinate and recover actions across distributed resources  | R, PE        |                                                                                           |
| Geode                      | `geodes`                     | Geographic nodes, each able to serve any region              | R, PE        |                                                                                           |
| Deployment Stamps          | `deployment-stamp`           | Independent copies of the whole stack, data stores included  | OE, PE       |                                                                                           |

## Data management and consistency

| Pattern                  | Slug                       | Solves                                                     | Pillars   | Local reference                                                                               |
| ------------------------ | -------------------------- | ---------------------------------------------------------- | --------- | --------------------------------------------------------------------------------------------- |
| Saga                     | `saga`                     | Consistency across services without distributed commit     | R         | [Sagas](../../data-systems/references/sagas.md)                                               |
| Compensating Transaction | `compensating-transaction` | Undo completed steps of an eventually consistent operation | R         | [Sagas](../../data-systems/references/sagas.md)                                               |
| Idempotent Consumer      | `idempotent-consumer`      | A duplicate message has the effect of one                  | R         | [Batch and stream](../../data-systems/references/batch-and-stream.md)                         |
| CQRS                     | `cqrs`                     | Separate read and update models                            | PE        | [Application patterns](application-patterns.md)                                               |
| Event Sourcing           | `event-sourcing`           | Store changes as an append-only event log                  | R, PE     | [Batch and stream](../../data-systems/references/batch-and-stream.md)                         |
| Materialized View        | `materialized-view`        | Prebuilt views when the stored shape does not fit queries  | PE        | [Batch and stream](../../data-systems/references/batch-and-stream.md)                         |
| Cache-Aside              | `cache-aside`              | Load data into a cache on demand                           | R, PE     |                                                                                               |
| Index Table              | `index-table`              | Secondary indexes over frequently queried fields           | R, PE     | [Storage and encoding](../../data-systems/references/storage-and-encoding.md)                 |
| Sharding                 | `sharding`                 | Horizontal partitions of a data store                      | R, CO     | [Replication and partitioning](../../data-systems/references/replication-and-partitioning.md) |
| Valet Key                | `valet-key`                | Restricted direct token to one resource                    | S, CO, PE |                                                                                               |
| Static Content Hosting   | `static-content-hosting`   | Serve static assets straight from storage                  | CO        |                                                                                               |

## Messaging and workflow

| Pattern                    | Slug                         | Solves                                                          | Pillars          |
| -------------------------- | ---------------------------- | --------------------------------------------------------------- | ---------------- |
| Publisher-Subscriber       | `publisher-subscriber`       | Async events to many consumers without coupling                 | R, S, CO, OE, PE |
| Competing Consumers        | `competing-consumers`        | Several consumers drain one channel concurrently                | R, CO, PE        |
| Queue-Based Load Leveling  | `queue-based-load-leveling`  | A queue buffers bursts in front of a service                    | R, CO, PE        |
| Priority Queue             | `priority-queue`             | Higher-priority requests processed first                        | R, PE            |
| Sequential Convoy          | `sequential-convoy`          | Ordered processing per group without blocking other groups      | R                |
| Claim Check                | `claim-check`                | Store the large payload, send only a reference                  | R, S, CO, PE     |
| Asynchronous Request-Reply | `asynchronous-request-reply` | Slow back-end work behind a front end that needs a quick answer | PE               |
| Choreography               | `choreography`               | Services react to events with no central orchestrator           | OE, PE           |
| Pipes and Filters          | `pipes-and-filters`          | Split processing into reusable independent steps                | R                |
| Messaging Bridge           | `messaging-bridge`           | Connect incompatible messaging systems                          | CO, OE           |

## Gateways, edges, and boundaries

| Pattern                        | Slug                             | Solves                                                      | Pillars          | Local reference                                                                         |
| ------------------------------ | -------------------------------- | ----------------------------------------------------------- | ---------------- | --------------------------------------------------------------------------------------- |
| Gateway Routing                | `gateway-routing`                | One endpoint routes to many services                        | R, OE, PE        |                                                                                         |
| Gateway Aggregation            | `gateway-aggregation`            | One request fans out and combines several calls             | R, S, OE, PE     |                                                                                         |
| Gateway Offloading             | `gateway-offloading`             | Move shared concerns (TLS, auth) to the gateway             | R, S, CO, OE, PE |                                                                                         |
| Gatekeeper                     | `gatekeeper`                     | A dedicated host validates requests before private backends | S, PE            |                                                                                         |
| Backends for Frontends         | `backends-for-frontends`         | One backend per frontend type                               | R, S, PE         |                                                                                         |
| Ambassador                     | `ambassador`                     | Helper proxy makes network calls for the client             | R, S             |                                                                                         |
| Sidecar                        | `sidecar`                        | Isolated companion process or container                     | S, OE            |                                                                                         |
| Anti-Corruption Layer          | `anti-corruption-layer`          | Translation façade between a new system and a legacy one    | OE               | [Event Storming follow-ups](../../event-storming/references/architecture-follow-ups.md) |
| Strangler Fig                  | `strangler-fig`                  | Replace legacy functionality piece by piece                 | R, CO, OE        | [Large-scale refactoring](../../large-scale-refactoring/SKILL.md)                       |
| Federated Identity             | `federated-identity`             | Delegate authentication to an external identity provider    | R, S, PE         |                                                                                         |
| Quarantine                     | `quarantine`                     | External assets must pass a quality bar before use          | S, OE            |                                                                                         |
| External Configuration Store   | `external-configuration-store`   | Configuration outside the deployment package                | OE               |                                                                                         |
| Compute Resource Consolidation | `compute-resource-consolidation` | Several tasks in one compute unit                           | CO, OE, PE       |                                                                                         |

## Use it

1. Name the failure mode or quality attribute at stake (pillar), then scan that section.
2. Read the pattern's "when not to use" before adopting it; several patterns are pure overhead for in-process or single-instance code.
3. Keep the pattern at the edge: gateways, resilience policies, and messaging belong in adapters or infrastructure, not in the domain core.
