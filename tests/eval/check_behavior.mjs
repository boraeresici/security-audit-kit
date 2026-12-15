#!/usr/bin/env node
// tests/eval/check_behavior.mjs — the behaviour grader's own test (F57; dev-only, zero deps).
// Grades every answer in fixtures.behavior.json against the REAL patterns of cases.behavior.yaml:
// each `pass` answer must pass its case and each `fail` answer must fail it. A fixture whose case
// is gone, and a case with no fixture of each kind, are errors too.
// Usage: check_behavior.mjs <cases as JSON> [fixtures.json]
//   (e2e turns the yaml into JSON with PyYAML, so this file needs no parser of its own.)
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import grade from './grade_behavior.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const [casesFile, fxFile = path.join(here, 'fixtures.behavior.json')] = process.argv.slice(2);
if (!casesFile) { console.error('usage: check_behavior.mjs <cases.json> [fixtures.json]'); process.exit(2); }
const cases = JSON.parse(fs.readFileSync(casesFile, 'utf8'));
const fx = JSON.parse(fs.readFileSync(fxFile, 'utf8'));
let bad = 0, n = 0;
for (const [key, f] of Object.entries(fx)) {
  const c = cases.find((x) => x.description.startsWith(key));
  if (!c) { bad++; console.log(`  NO CASE  "${key}"`); continue; }
  for (const want of ['pass', 'fail']) {
    if (!(f[want] || []).length) { bad++; console.log(`  NO ${want.toUpperCase()} FIXTURE  "${key}"`); }
    for (const a of f[want] || []) {
      n++;
      const g = grade(a, { vars: c.vars });
      if (g.pass !== (want === 'pass')) {
        bad++;
        console.log(`  WRONG  "${key}" should ${want}: ${g.reason}\n         ${a.replace(/\n/g, ' ⏎ ').slice(0, 160)}`);
      }
    }
  }
}
for (const c of cases) if (!Object.keys(fx).some((k) => c.description.startsWith(k))) { bad++; console.log(`  NO FIXTURES  "${c.description}"`); }
console.log(`behaviour grader: ${n - (bad > n ? n : bad)}/${n} fixture answers graded as expected${bad ? `, ${bad} problems` : ''}`);
process.exit(bad ? 1 : 0);
