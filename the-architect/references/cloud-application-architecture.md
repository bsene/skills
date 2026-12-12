# Cloud Application Architecture

How to shape a distributed application for the cloud: pick a style, apply design principles, solve recurring problems with patterns, then choose technology. Styles and principles are largely cloud-agnostic.

Source: [Azure Architecture Center: Application architecture fundamentals](https://learn.microsoft.com/en-us/azure/architecture/guide/).

## Cloud vs traditional design

| Traditional on-premises                      | Cloud                                             |
| -------------------------------------------- | ------------------------------------------------- |
| Monolithic, colocated functionality and data | Decomposed, distributed functionality and data    |
| Overprovisioned for predictable scale        | Elastic scale                                     |
| One relational database                      | Polyglot persistence                              |
| Synchronous processing                       | Asynchronous processing                           |
| Avoid failure, measured by MTBF              | Withstand failure, recover fast, measured by MTTR |
| Hand-provisioned "pet" servers               | Infrastructure as code, immutable and replaceable |

Rehosting an app built for fixed resources runs in the cloud but is not cloud-native.

## Design sequence

1. Respect organizational constraints (landing zones, security boundaries). They narrow technology, not the style.
2. Weigh the five quality pillars and their trade-offs: reliability, security, cost optimization, operational excellence, performance efficiency.
3. Choose an architecture style and data store models.
4. Decompose requirements into named design patterns with known trade-offs: [Cloud Design Patterns](cloud-design-patterns.md).
5. Make the essential technology choices: compute, data stores, messaging, AI.
6. Start from a reference architecture and adapt it; check service-specific reliability guidance.

## Architecture styles

A style is a family of architectures that share constraints on elements and relationships; respecting the constraints yields its properties. Choose by the problem, business drivers, and prioritized nonfunctional requirements, and revisit as they change.

| Style            | Dependency management                                           | Domain fit                                                 | Watch out for                                         |
| ---------------- | --------------------------------------------------------------- | ---------------------------------------------------------- | ----------------------------------------------------- |
| N-tier           | Horizontal layers; each calls only the layer below              | Traditional business domain, infrequent change; migrations | Horizontal layering makes frequent change costly      |
| Web-Queue-Worker | Web front end and worker decoupled by an async queue            | Simple domain with some heavy or long-running tasks        | Both parts can grow into monoliths                    |
| Microservices    | Vertical services per bounded context, own data, call via APIs  | Complex domain, frequent releases, autonomous teams        | Discovery, data consistency, ops; needs mature DevOps |
| Event-driven     | Producers and consumers decoupled by brokers (pub-sub, streams) | IoT, real-time, high-volume streaming                      | Delivery guarantees, ordering, eventual consistency   |
| Big data         | Split huge datasets into chunks processed in parallel           | Batch and real-time analytics, predictive ML               | Pipeline and storage complexity                       |
| Big compute      | Distribute work across thousands of cores                       | Simulation, risk, rendering, scientific computing          | Tightly coupled jobs need fast interconnects          |

General challenges across distributed styles: complexity that must match the domain, async messaging and eventual consistency, interservice communication overhead, manageability.

## Design principles

| Group       | Principle                       | Gist                                                                                                |
| ----------- | ------------------------------- | --------------------------------------------------------------------------------------------------- |
| Core        | Design for self-healing         | Detect, degrade gracefully, recover automatically (retry, health checks, circuit breaker, bulkhead) |
| Core        | Make all things redundant       | No single point of failure; replicas, zones, regions sized to business risk                         |
| Core        | Minimize coordination           | Async, decoupled components; eventual consistency; domain events                                    |
| Core        | Design to scale out             | Horizontal scale, no session stickiness, autoscale on live metrics                                  |
| Core        | Partition around limits         | Horizontal, vertical, or functional partitions; keys that avoid hotspots                            |
| Operational | Design for operations           | Logging, distributed tracing, standard metrics, automation                                          |
| Operational | Use managed services            | Prefer PaaS to IaaS for less ops and built-in scaling                                               |
| Operational | Use an identity service         | Managed identity platform, never home-grown auth                                                    |
| Strategic   | Design for evolution            | Loose coupling, encapsulated domain knowledge, async messaging, versioned APIs                      |
| Strategic   | Build for the needs of business | Decide from RTO, SLA/SLO, and domain models                                                         |
| Strategic   | Perform failure mode analysis   | List failure points at design time, rate risk and impact, plan responses                            |

## Related

- Resilience details: [Circuit Breaker](circuit-breaker.md); cross-service consistency: [Sagas](../../data-systems/references/sagas.md).
- Partitioning, replication, and data store choice: [data-systems](../../data-systems/SKILL.md).
- Record the chosen style and rejected alternatives as an [ADR](../../repo-docs/references/adrs.md).
