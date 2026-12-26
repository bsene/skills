---
name: explain-code
description: >
  Explains code with analogies, ASCII diagrams and step-by-step walkthroughs, and generates C4 architecture
  diagrams as Structurizr DSL or Mermaid.

  TRIGGER when: explaining how code works, onboarding to a codebase, "how does this work?", "explain this system",
  "walk me through this", "what does this code do?", "how is this structured?", "trace the flow",
  "what happens when X calls Y?", "show me the architecture"; or "draw a diagram", "create a C4 diagram",
  "generate architecture diagram", "document the system", Structurizr, Mermaid C4.
  DO NOT USE when: a one-sentence answer suffices, or a sequence, class or ER diagram is the only deliverable.
---

# Explain Code

## Pick the deliverable

| The user wants                                         | Do                                                                |
| ------------------------------------------------------ | ----------------------------------------------------------------- |
| To understand code or a system                         | Follow the walkthrough workflow below, with an ASCII diagram      |
| A diagram to keep: docs, wiki, C4, Structurizr, export | Read [C4 diagram](references/c4-diagram.md) and follow it instead |
| Both                                                   | Walkthrough first, then the C4 source as a separate block         |

"Show me the architecture" with no mention of a file or document means the walkthrough.

## Walkthrough workflow

1. **Start with an analogy** — compare the code to something from everyday life
2. **Pick the right C4 level** — match diagram depth to the question; default Level 2 (Container). See the [level selector](references/c4-diagram.md#c4-level-selector)
3. **Draw the diagram** — render it as an ASCII box diagram directly in the response (no external tooling). Pick the C4 level per step 2, then build boxes/arrows with plain characters (`+ - | v ^ <- ->`), keeping lines within ~80 columns so it stays readable in a terminal or chat window. Label each box with the component name (and a one-line responsibility if it fits), and label arrows with the action or event that flows along them.
4. **Walk through the code** — trace inputs to outputs in narrative form: what enters, which functions/modules touch it in order, where state changes, what exits. Name the data, not just the steps.
5. **Highlight a gotcha** — what's a common mistake or misconception?

Keep explanations conversational. For complex concepts, use multiple analogies.

**Stay in the explanation form** ([Diátaxis](https://diataxis.fr/)): answer "how does it work / why is it like this", not "how do I do X". If the user actually needs to complete a task, give numbered how-to steps instead. If they want an exhaustive list of options or signatures, point to the reference docs. Don't mix a tutorial into a walkthrough. When the walkthrough will be saved as project docs, file it under explanation (see `repo-docs` → `references/diataxis.md`) and write it with the installed `documentation` skill.

## Example output shapes

### Single function

> **Analogy:** `debounce` is like a snooze button — it delays acting until you've stopped poking it.
>
> **Walkthrough:** Call starts the timer (`setTimeout`). Another call before the timer fires clears it and restarts (`clearTimeout`). Timer fires → callback executes once.
>
> **Gotcha:** The returned function captures `timer` via closure — each call site needs its own `debounce(fn, ms)` instance, or they'll share the same timer.

### Multi-class system

> **Analogy:** This auth service is like a bouncer at a club — it checks your ID (token) before letting you into any room (endpoint).
>
> ```
> +--------+   token    +----------------+   validate   +-------------+
> | Client | ---------> | AuthMiddleware | -----------> | TokenCache  |
> +--------+            +----------------+              +-------------+
>                                |  claims
>                                v
>                        +---------------+
>                        |  UserService  |
>                        +---------------+
>                                |  user record / UnauthorizedError
>                                v
>                        +---------------+
>                        |   Endpoint    |
>                        +---------------+
> ```
>
> **Walkthrough:** Request arrives at the HTTP adapter → `AuthMiddleware` validates the JWT → decoded claims passed to `UserService.resolve()` → user record returned or `UnauthorizedError` thrown.
>
> **Gotcha:** `AuthMiddleware` is stateless but relies on `TokenCache` — if cache is cold, every request hits the DB.

### Multi-service architecture

> **Analogy:** This checkout pipeline is like a relay race — each service passes a baton (order event) to the next leg before it can proceed.
>
> ```
> +---------------+  order.created   +------------------+  stock.reserved   +-----------------+
> | OrderService  | ---------------> | InventoryService | -----------------> | PaymentService  |
> +---------------+                  +------------------+                    +-----------------+
>        ^                                    |                                      |
>        | compensating event (on failure)    |                                      | payment.captured
>        +------------------------------------+                                      v
>                                                                          +----------------------+
>                                                                          | NotificationService  |
>                                                                          +----------------------+
> ```
>
> **Walkthrough:** `OrderService` emits `order.created` to the message bus → `InventoryService` reserves stock and emits `stock.reserved` → `PaymentService` charges and emits `payment.captured` → `NotificationService` sends confirmation email. Failure at any step emits a compensating event to roll back upstream.
>
> **Gotcha:** Each service is independently deployable but the saga has no central coordinator — debugging a failed order requires tracing correlation IDs across 4 service logs.

---

## Benchmark

### Walkthrough

Scenario: `.benchmarks/scenarios/explain-code-001-worker-walkthrough.md` · Run: 2026-08-31 · Log: `.benchmarks/runs/2026-08-31/explain-code-001-worker-walkthrough.json`

| Model             | Without | With | Delta |
| ----------------- | ------- | ---- | ----- |
| claude-opus-4-8   | 50%     | 100% | +50%  |
| claude-sonnet-4-6 | 50%     | 100% | +50%  |
| claude-haiku-4-5  | 50%     | 100% | +50%  |

> **PASS (run 2026-08-31)**. Uniform +50 — largest floor lift in this cycle. Gate per `.agents/skills/skill-optimizer/rules/release-gates.md`.

### C4 diagram

Measured as the separate `c4-diagram` skill, before the merge.

Scenario: `.benchmarks/scenarios/c4-diagram-001-container-view.md` · Run: 2026-08-31 · Log: `.benchmarks/runs/2026-08-31/c4-diagram-001-container-view.json`

| Model             | Without | With | Delta |
| ----------------- | ------- | ---- | ----- |
| claude-opus-4-8   | 67%     | 100% | +33%  |
| claude-sonnet-4-6 | 100%    | 100% | +0%   |
| claude-haiku-4-5  | 100%    | 100% | +0%   |

> **PASS (run 2026-08-31)**. Opus +33 (67→100); sonnet/haiku already at ceiling. No regressions. Gate per `.agents/skills/skill-optimizer/rules/release-gates.md`.

### After the merge

Run: 2026-12-26, mean of 3 runs, graded by the same model · Logs: `.benchmarks/runs/2026-12-26-c4-ts-update/out/` (with), `.benchmarks/runs/2026-12-26-pmd-and-c4-merge/out/` (without, separate skills)

| Scenario (deepseek-v4.1-flash-1214)   | Without | Separate skills     | Merged | Delta vs without |
| ------------------------------------- | ------- | ------------------- | ------ | ---------------- |
| `explain-code-001-worker-walkthrough` | 61%     | 100% (2 valid runs) | 100%   | +39%             |
| `c4-diagram-001-container-view`       | 89%     | 94%                 | 100%   | +11%             |

> **PASS (run 2026-12-26)**. No regression from the merge. `structurizr validate` accepts all three merged-skill diagrams.
