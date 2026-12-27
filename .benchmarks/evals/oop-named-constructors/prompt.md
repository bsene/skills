---
model: claude-haiku-5-5
tags: [object-oriented-programming]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Write]
append_system_prompt: "If the object-oriented-programming skill is available, load it with the Skill tool before you answer."
---

People keep creating wrong squares with this class because they mix up the arguments. Redesign the class so that cannot happen, and write the result to `square.ts`.

```ts
export class Square {
  side: number;
  constructor(value: number, kind?: string) {
    if (kind === "area") this.side = Math.sqrt(value);
    else if (kind === "diagonal") this.side = value / Math.SQRT2;
    else this.side = value;
  }
}
```
