import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { test } from "node:test";

const scanner = path.join(import.meta.dirname, "scan.mjs");

function scan(files, ...flags) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "js-security-scan-"));
  try {
    for (const [name, content] of Object.entries(files)) {
      fs.mkdirSync(path.dirname(path.join(dir, name)), { recursive: true });
      fs.writeFileSync(path.join(dir, name), content);
    }
    const { stdout, status } = spawnSync(process.execPath, [scanner, ...flags, "."], { cwd: dir, encoding: "utf8" });
    const lines = stdout.trim().split("\n").map((line) => JSON.parse(line));
    return { status, summary: lines.pop().summary, findings: lines };
  } finally {
    fs.rmSync(dir, { recursive: true });
  }
}

test("scans every JS/TS flavour, including the ones analyseFile() rejects", () => {
  const typed = "const a: number = 1;\neval(String(a));";
  const { findings, summary } = scan({
    "find.ts": typed, "a.mts": typed, "a.cts": typed,
    "cast.ts": "const a = <any>1;\neval(a);",
    "c.tsx": "const C = (p: { a: string }) =>\n<div>{eval(p.a)}</div>;",
    "c.jsx": "const C = (p) =>\n<div>{eval(p.a)}</div>;",
    "bin/cli": "#!/usr/bin/env node\neval(process.argv[2]);",
  });
  assert.deepEqual(summary.unscanned, []);
  assert.equal(summary.scanned, 7);
  assert.equal(summary.kinds["unsafe-stmt"], 7);
  assert.ok(findings.every((f) => f.line === 2), JSON.stringify(findings));
});

test("skips node_modules, declarations and other files; reports unparsable ones", () => {
  const { status, summary } = scan({
    "ok.js": "export const a = 1;", "broken.js": "const = ;",
    "types.d.ts": "declare const a: number;", "README.md": "# hi",
    "node_modules/x/index.js": "eval(a);",
  });
  assert.equal(status, 0);
  assert.equal(summary.scanned, 1);
  assert.equal(summary.notJsOrTs, 2);
  assert.deepEqual(summary.unscanned.map((u) => u.file), ["broken.js"]);
  assert.deepEqual(summary.kinds, {});
});

test("--aggressive flags every child_process call", () => {
  const files = { "a.js": 'const cp = require("child_process");\nexport const f = (q) => cp.exec(`ls ${q}`);' };
  assert.equal(scan(files).summary.kinds["unsafe-command"], undefined);
  assert.equal(scan(files, "--aggressive").summary.kinds["unsafe-command"], 1);
});

test("fails when nothing was scanned", () => {
  assert.equal(scan({ "README.md": "# hi" }).status, 2);
});
