#!/usr/bin/env node
// tests/eval/score_behavior.mjs — score a behaviour eval run (F57; dev-only, zero deps).
// Re-grades every answer with grade_behavior.mjs (the grade does not depend on what promptfoo
// stored), prints one line per case and the total. Provider errors are counted apart, never as a
// pass. Exit 1 when any graded case fails or nothing was graded.
import fs from 'node:fs';
import grade from './grade_behavior.mjs';

const file = process.argv[2];
if (!file) { console.error('usage: score_behavior.mjs <promptfoo output.json>'); process.exit(2); }
const data = JSON.parse(fs.readFileSync(file, 'utf8'));
const rows = (data.results && data.results.results) || [];
let passed = 0, graded = 0, errors = 0;
for (const r of rows) {
  const name = (r.testCase && r.testCase.description) || (r.description) || '(unnamed)';
  const out = r.response && r.response.output;
  // promptfoo also fills `error` for a failed assertion; only a missing answer is a provider error.
  if (out == null || out === '') { errors++; console.log(`  ERROR ${name}: ${r.error || 'no output'}`); continue; }
  const g = grade(out, { vars: r.vars || (r.testCase && r.testCase.vars) || {} });
  graded++; if (g.pass) passed++;
  console.log(`  ${g.pass ? 'PASS ' : 'FAIL '} ${name}${g.pass ? '' : ' — ' + g.reason}`);
}
console.log(`behaviour: ${passed}/${graded} cases met${errors ? `, ${errors} provider errors (not graded)` : ''}`);
process.exit(graded === 0 || passed !== graded ? 1 : 0);
