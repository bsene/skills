#!/usr/bin/env node
// Usage: node scan.mjs [--aggressive] <file|dir>...
// Prints one JSON finding per line, then one {"summary": ...} line.
// Only parses the target, never runs it. Exit: 0 scan completed (findings or not), 2 usage error or nothing scanned.
import fs from "node:fs";
import path from "node:path";
import { parseArgs } from "node:util";
import { AstAnalyser, JsSourceParser, TsSourceParser } from "@nodesecure/js-x-ray";

// js-x-ray's own analyseFile() rejects any path containing "d.ts" (find.ts, build.ts), uses the JS
// parser for .tsx/.mts/.cts, and rejects `<T>x` casts in .ts. So we read files and pick the parser here.
const ts = new TsSourceParser();
const js = new JsSourceParser();
const tsNoJsx = { parse: (source) => ts.parse(source, { jsx: false }) };
const PARSERS = {
  ".js": js, ".cjs": js, ".mjs": js, ".jsx": js,
  ".tsx": ts, ".ts": tsNoJsx, ".mts": tsNoJsx, ".cts": tsNoJsx,
};
const SKIPPED_DIRS = new Set(["node_modules", ".git"]);

function parserFor(file) {
  if (/\.d(\.[^./\\]+)?\.[mc]?ts$/.test(file)) return undefined;
  const ext = path.extname(file);
  if (ext !== "") return PARSERS[ext];
  // npm "bin" files often have no extension
  const fd = fs.openSync(file, "r");
  try {
    const head = Buffer.alloc(64);
    fs.readSync(fd, head);
    return /^#!.*\bnode\b/.test(head.toString()) ? js : undefined;
  } finally {
    fs.closeSync(fd);
  }
}

function* walk(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      if (!SKIPPED_DIRS.has(entry.name)) yield* walk(full);
    } else if (entry.isFile()) yield full; // symlinks are not followed
  }
}

function fail(message) {
  console.error(message);
  process.exit(2);
}

let args;
try {
  args = parseArgs({ allowPositionals: true, options: { aggressive: { type: "boolean", default: false } } });
} catch (error) {
  fail(error.message);
}
const targets = args.positionals;
if (targets.length === 0) fail("usage: scan.mjs [--aggressive] <file|dir>...");
for (const target of targets) if (!fs.existsSync(target)) fail(`no such file or directory: ${target}`);

const sensitivity = args.values.aggressive ? "aggressive" : "conservative";
const analyser = new AstAnalyser({ sensitivity, optionalWarnings: ["crypto.*"] });
const summary = { sensitivity, scanned: 0, notJsOrTs: 0, unscanned: [], kinds: {} };

const files = new Set(targets.flatMap((t) => (fs.statSync(t).isDirectory() ? [...walk(t)] : [t])));
for (const file of files) {
  let warnings;
  try {
    const customParser = parserFor(file);
    if (!customParser) {
      summary.notJsOrTs++;
      continue;
    }
    // Comment the shebang out instead of letting js-x-ray drop the line, which shifts line numbers by one.
    const source = fs.readFileSync(file, "utf8").replace(/^\uFEFF/, "").replace(/^#!/, "//");
    ({ warnings } = analyser.analyse(source, {
      customParser,
      location: path.dirname(file),
      isMinified: path.basename(file).includes(".min."),
    }));
  } catch (error) {
    summary.unscanned.push({ file, error: String(error.message).slice(0, 200) });
    continue;
  }
  summary.scanned++;
  for (const { kind, severity, value, location, experimental } of warnings) {
    summary.kinds[kind] = (summary.kinds[kind] ?? 0) + 1;
    // location is [[line, col], [line, col]], or a list of those when a warning groups several places
    const line = location?.flat(Infinity)[0] ?? null;
    console.log(JSON.stringify({
      file, line, kind, severity, experimental: Boolean(experimental),
      value: value === null || value === undefined ? null : String(value).slice(0, 200),
    }));
  }
}
console.log(JSON.stringify({ summary }));
if (summary.scanned === 0) process.exitCode = 2;
