---
model: claude-haiku-5-5
tags: [object-oriented-programming]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Write]
append_system_prompt: "If the object-oriented-programming skill is available, load it with the Skill tool before you answer."
---

A reviewer says this is "not SOLID enough". Improve it and write the result to `invoice.ts`.

```ts
export class InvoiceTotalCalculator {
  private lines: { price: number; qty: number }[] = [];
  setLines(lines: { price: number; qty: number }[]) {
    this.lines = lines;
  }
  execute(): number {
    return this.lines.reduce((sum, l) => sum + l.price * l.qty, 0);
  }
}
```
