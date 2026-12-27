---
model: claude-haiku-5-5
tags: [pythonista]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: "If the pythonista skill is available, load it with the Skill tool before you answer."
---

Review the design of this module. What would you change, and what would you leave?

```python
from functools import cache
import stripe


class Invoice:
    def __init__(self, id: str, customer_id: str | None = None):
        self.id = id
        self.customer_id = customer_id

    @property
    def total(self) -> float:
        return stripe.Invoice.retrieve(self.id).total / 100


@cache
def exchange_rate(currency: str) -> float:
    return fetch_rate(currency)


def pay(invoice: Invoice) -> stripe.PaymentIntent | None:
    if invoice.customer_id is None:
        return None
    return stripe.PaymentIntent.create(
        amount=int(invoice.total * 100), currency="eur", customer=invoice.customer_id
    )
```
