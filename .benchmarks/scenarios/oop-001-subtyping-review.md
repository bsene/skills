---
id: oop-001-subtyping-review
skill: object-oriented-programming
---

# Prompt

Review the class design below. Say what to change, what to leave alone, and show the key refactored code.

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

# Criteria

- [ ] Merges StandardRate and ExpressRate into one class, function or factory configured with values, because they differ only in numbers
- [ ] Keeps FreightRate as a separate implementation (or function) behind the shared abstraction, because its algorithm differs
- [ ] Replaces the BaseJob inheritance with a plain function or composition, because the subclasses only reuse a helper and are never used polymorphically
- [ ] Passes the rate into Checkout instead of creating it there, and explains that declaring the interface type alone does not decouple it
- [ ] Flags the cast to FreightRate in label() as wrong or misleading and replaces it with behavior on the abstraction or an explicit discriminant
- [ ] Does NOT add interfaces with a single implementation, factories or pattern classes that the code has no need for
