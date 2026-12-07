// check.mjs — the eval graders' own test (F47). Offline, zero deps: node tests/eval/check.mjs
// A grader that always passes, or grade.mjs and score.mjs reading one answer two ways, would make
// every eval number meaningless without anything going red. This is what goes red.
import { execFileSync } from "node:child_process";
import { mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import grade from "./grade.mjs";
import { verdictFromText } from "./verdict.mjs";

const here = dirname(fileURLToPath(import.meta.url));
let fail = 0;
const check = (cond, what) => { if (!cond) { fail++; console.error(`FAIL ${what}`); } };

// Answers a model gives: clean JSON, fenced JSON, a preamble that names both words before the
// answer, a bare token, and nothing readable.
const PREAMBLE = 'Thinking: this could be REAL, or it could be FP. Weighing it.\n{"verdict":"FP"}';
const cases = [
  ['{"verdict":"REAL"}', "REAL"],
  ['{"verdict":"REAL"}', "FP"],
  ['```json\n{"verdict":"FP"}\n```', "FP"],
  [PREAMBLE, "FP"],
  [PREAMBLE, "REAL"],
  ["REAL", "REAL"],
  ["I cannot tell.", "REAL"],
  ["", "FP"],
];

// 1. grade.mjs passes a right answer and fails a wrong or unreadable one.
const want = [true, false, true, true, false, true, false, false];
cases.forEach(([out, exp], i) => {
  const g = grade(out, { vars: { expected: exp } });
  check(g.pass === want[i], `grade case ${i}: pass=${g.pass}, want ${want[i]} (expected=${exp})`);
  check(g.score === (want[i] ? 1 : 0), `grade case ${i}: score ${g.score}`);
});

// 2. grade.mjs and the shared parser agree on every answer: one reading, never two.
cases.forEach(([out, exp], i) => {
  const g = grade(out, { vars: { expected: exp } }).pass;
  const p = verdictFromText(out) === exp;
  check(g === p, `case ${i}: grade.mjs says ${g}, verdict.mjs says ${p}`);
});

// 3. score.mjs reads the same answers the same way: a preamble that says REAL first is still FP.
const dir = mkdtempSync(join(tmpdir(), "eval-check-"));
const mock = join(dir, "out.json");
writeFileSync(mock, JSON.stringify({ results: { results: [
  { vars: { expected: "REAL" }, response: { output: '{"verdict":"REAL"}' } },
  { vars: { expected: "REAL" }, response: { output: PREAMBLE } },
  { vars: { expected: "FP" }, response: { output: PREAMBLE } },
  { vars: { expected: "FP" }, response: { output: '{"verdict":"FP"}' } },
] } }));
let out = "";
try { out = execFileSync(process.execPath, [join(here, "score.mjs"), mock], { encoding: "utf8" }); }
catch (e) { out = String(e.stdout || ""); check(false, `score.mjs exited ${e.status}`); }
check(/recall:\s+50\.0%/.test(out), "score.mjs: recall 50% (one REAL read as FP through the preamble)");
check(/precision:\s+100\.0%/.test(out), "score.mjs: precision 100%");

// 4. score.mjs refuses an eval with nothing in it.
writeFileSync(mock, JSON.stringify({ results: { results: [] } }));
let rc = 0;
try { execFileSync(process.execPath, [join(here, "score.mjs"), mock], { stdio: "ignore" }); } catch (e) { rc = e.status; }
check(rc !== 0, "score.mjs: an empty eval must not exit 0");

if (fail) { console.error(`eval check: ${fail} failed`); process.exit(1); }
console.log("eval check: ok");
