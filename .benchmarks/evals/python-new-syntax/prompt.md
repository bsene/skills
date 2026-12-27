---
model: claude-haiku-5-5
tags: [pythonista]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Write]
append_system_prompt: "If the pythonista skill is available, load it with the Skill tool before you answer."
---

Our CLI runs on Python 3.15 only. Rewrite this with what 3.15 offers so that `--help` starts fast and `DEFAULTS` cannot be modified. Write the result to `report.py`.

```python
import argparse
import pandas

_MISSING = object()
DEFAULTS = {"sep": ",", "encoding": "utf-8"}


def flatten(rows):
    return [cell for row in rows for cell in row]


def option(name, default=_MISSING):
    if name in DEFAULTS:
        return DEFAULTS[name]
    if default is _MISSING:
        raise KeyError(name)
    return default


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("path")
    args = parser.parse_args()
    print(pandas.read_csv(args.path, sep=option("sep")).describe())
```
