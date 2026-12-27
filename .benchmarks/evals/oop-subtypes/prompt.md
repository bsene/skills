---
model: claude-haiku-5-5
tags: [object-oriented-programming]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Write]
append_system_prompt: "If the object-oriented-programming skill is available, load it with the Skill tool before you answer."
---

Refactor this and write the result to `shipping.ts`. Keep the behaviour of every price.

```ts
abstract class BaseJob {
  protected formatDate(d: Date) {
    return d.toISOString().slice(0, 10);
  }
}
class InvoiceMailer extends BaseJob {
  sendFor(d: Date) {
    return `invoice ${this.formatDate(d)}`;
  }
}
class StockSync extends BaseJob {
  syncFor(d: Date) {
    return `stock ${this.formatDate(d)}`;
  }
}

interface ShippingRate {
  cost(weightKg: number): number;
}
class StandardRate implements ShippingRate {
  cost(w: number) {
    return 4 + w * 1.2;
  }
}
class ExpressRate implements ShippingRate {
  cost(w: number) {
    return 9 + w * 2.5;
  }
}
class FreightRate implements ShippingRate {
  cost(w: number) {
    const pallets = Math.ceil(w / 500);
    return pallets * 80 + (pallets > 3 ? 150 : 0);
  }
}

class Checkout {
  private rate: ShippingRate = new StandardRate();
  total(subtotal: number, weightKg: number) {
    return subtotal + this.rate.cost(weightKg);
  }
  label(rate: ShippingRate) {
    return (rate as FreightRate).cost(1) > 50 ? "FREIGHT" : "PARCEL";
  }
}
```
