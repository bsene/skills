# Sagas

Keep data consistent across services without a distributed transaction. A saga is a sequence of local transactions: each service commits its own change and triggers the next step with an event or message. If a step fails, compensating transactions undo the steps already committed.

Source: [Azure Architecture Center: Saga design pattern](https://learn.microsoft.com/en-us/azure/architecture/patterns/saga).

## Problem

- ACID holds inside one service's database, not across several.
- Database per service buys encapsulation, free choice of store, independent scaling, and fault isolation, at the cost of cross-service atomicity.
- Two-phase commit fits poorly with independently managed stores and message-based communication (see [Transactions and isolation](transactions-and-isolation.md)).

## Transaction types

| Type        | Meaning                                                                                                         |
| ----------- | --------------------------------------------------------------------------------------------------------------- |
| Compensable | Can be undone by an opposite transaction; rolled back if a later step fails                                     |
| Pivot       | Point of no return: once it commits, no compensation; the rest must finish. Last compensable or first retryable |
| Retryable   | Follows the pivot; must be idempotent so the saga reaches its end state despite transient failures              |

Order the steps: compensable first, then the pivot, then retryable ones.

## Coordination

|           | Choreography: services react to each other's domain events                        | Orchestration: a central orchestrator commands each step and tracks state                   |
| --------- | --------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------- |
| Fits      | Simple workflows, few services, little coordination logic                         | Complex workflows, services added over time                                                 |
| Benefits  | No extra service; no single point of failure                                      | No cyclic dependencies; clear ownership of the flow; participants stay simple               |
| Drawbacks | Hard to follow as steps grow; risk of cyclic dependencies; hard integration tests | Coordination logic to build; the orchestrator is a single point of failure for the workflow |

## Considerations

- Committed local changes cannot be rolled back, only compensated, and compensations can themselves fail and leave inconsistency.
- Handle transient failures; make every step idempotent (idempotent consumer).
- Monitor and trace each saga instance; debugging gets harder as participants grow.

## Anomalies (no isolation between participants)

| Anomaly     | What happens                                                                 |
| ----------- | ---------------------------------------------------------------------------- |
| Lost update | One saga overwrites another's change without accounting for it               |
| Dirty read  | A saga reads data another saga changed but has not finished                  |
| Fuzzy read  | Two steps of one saga read different values because of an interleaved update |

Countermeasures:

- **Semantic lock**: an application-level "update in progress" flag on the record.
- **Commutative updates**: operations that give the same result in any order.
- **Pessimistic view**: reorder so data-changing work happens in retryable steps, avoiding reads of values that may be compensated.
- **Reread value**: check the data is unchanged before updating; if not, abort the step and restart the saga.
- **Version file**: log operations per record and apply them in the right order.
- **Risk-based concurrency**: sagas for low-risk updates, distributed transactions for high-risk ones.

## When to use

- Consistency across distributed services without tight coupling.
- A failed step must roll back or compensate the earlier ones.

Poor fit: tightly coupled transactions, compensations that fall on earlier participants, cyclic dependencies.

Publish each step's event reliably with an outbox (state change and outgoing message in one local transaction); see [Batch and stream](batch-and-stream.md) for log-based delivery.
