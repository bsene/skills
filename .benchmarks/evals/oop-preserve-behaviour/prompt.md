---
model: claude-haiku-5-5
tags: [object-oriented-programming]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Write]
append_system_prompt: "If the object-oriented-programming skill is available, load it with the Skill tool before you answer."
---

Review this class with SOLID, then write the refactored code to `orders.py`. The database schema and the Stripe call are shared with other services.

```python
class OrderService:
    def __init__(self, db_conn, smtp_host):
        self.db = db_conn
        self.smtp_host = smtp_host

    def place_order(self, cart, user):
        # validate the cart
        if not cart.items:
            raise ValueError("empty cart")
        total = sum(i.price * i.qty for i in cart.items)
        # charge the card by talking to Stripe directly
        import stripe
        stripe.api_key = "sk_live_xxx"
        charge = stripe.Charge.create(amount=int(total * 100), source=user.card_token)
        # persist with a raw SQL string
        self.db.execute(
            f"INSERT INTO orders (user_id, total, charge_id) "
            f"VALUES ({user.id}, {total}, '{charge.id}')"
        )
        # send a confirmation email via raw SMTP
        import smtplib
        s = smtplib.SMTP(self.smtp_host)
        s.sendmail("noreply@shop.com", user.email, f"Order confirmed: ${total}")
        s.quit()
        return charge.id
```
