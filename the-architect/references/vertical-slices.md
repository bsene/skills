# Vertical Slices, Modules and Contexts

How to group code by feature without pretending that features are autonomous.
Paraphrased from Oskar Dudycz,
[Vertical slices, their ownership and external dependencies](https://www.architecture-weekly.com/p/vertical-slices-their-ownership-and).

## Three different things

| Term            | What it is                                                    | Example              |
| --------------- | ------------------------------------------------------------- | -------------------- |
| Slice           | One operation, cut through every layer: a verb, not an entity | Verify an order      |
| Module          | A group of slices that change together                        | Orders               |
| Bounded context | A zone where the business gives each word a single meaning    | Transport vs billing |

Several features of one application are usually slices or modules of **one** context. Calling
each a bounded context makes every connection between them look like a violation. A frontend
and its backend are two deployment targets, not two contexts.

Name slices after business operations (`verifying-order/`, `confirming-order/`). A generic
"update order" endpoint with a `status` field leaves nothing to slice and records the new
state, not what somebody did. This holds for CRUD too: the body may be a single `UPDATE`.

## A slice declares what it needs

Needing something from outside does not mean the cut is wrong. From inside a slice, the
neighbouring slice, another module, the database and a third-party API are all **external**.

```ts
// orders/verifying-order: the need, in this slice's words
export type CheckContractor = (
  id: ContractorId,
) => Promise<"Active" | "Unknown" | "Suspended">;

export const verifyOrderHandler = async (
  deps: {
    getOrder: GetOrder;
    saveOrder: SaveOrder;
    checkContractor: CheckContractor;
  },
  command: VerifyOrder,
) => {
  const order = await deps.getOrder(command.orderId);
  const contractor = await deps.checkContractor(order.contractorId);
  await deps.saveOrder(verifyOrder({ ...command, contractor }, order)); // pure rule
};
```

- Declare **narrow function types next to the consumer**, not a wide provider interface.
- Fetch in the handler; hand plain data to a pure rule. Tests pass stubs, no mocking library.
- Supply the real functions in one **composition root** near the entry point. It is the only
  place that knows both vocabularies and maps one to the other.
- Keep the dependencies visible. The aim is cohesion, not hiding the coupling.

**Module API and declared need are two directions of one boundary.** The module's public file
says what it offers and shields its internals; the slice's type says what it asks for and
shields it from the provider's shape. Use both.

**Cycles between modules:** if Orders needs Pricing and Pricing needs Orders, let each declare
its own narrow need and connect them in the composition root. Prefer this to a `common`
module, which ends up collecting everything without an owner.

## What to share, and where data lives

| Concern                    | Scope                   | Why                                                    |
| -------------------------- | ----------------------- | ------------------------------------------------------ |
| State rules, transitions   | Per entity or aggregate | One place decides what an order may become             |
| Read model                 | Per query or screen     | One query stretched over five screens serves none well |
| Database schema            | Per module              | Per slice, one screen would join many schemas          |
| Pure policies, calculators | Shared between slices   | They depend only on their arguments                    |
| Handlers                   | Duplicated              | They differ in what they load, check and record        |

Two triggers for one operation (a user's click, a partner's event) sit in the same folder as
two handlers sharing one rule, each declaring only the dependencies it uses.

## Frontend

Do not mirror backend modules one to one. Compose at the page, or write a slice that serves
that screen (backend for frontend). Return the currently allowed actions with the data so the
client does not re-derive them from status fields.

## Payoff

The first grouping will be partly wrong; a slice that states its needs is cheap to move. It
also suits coding agents: one folder holds the command, rules, entry points and tests, so
less has to be read before a safe change.
