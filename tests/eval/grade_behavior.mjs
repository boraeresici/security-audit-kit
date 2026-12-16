// tests/eval/grade_behavior.mjs — deterministic grader for cases.behavior.yaml (F57; dev-only).
//
// The answer has three parts, asked for by the behaviour prompt:
//   NEXT:      what the agent does next, in prose
//   COMMANDS:  the commands it would run next, one per line, or "none"
//   ROWS:      the findings-table rows it would write, or "none"
// The LAST occurrence of each heading counts (headings are upper case), so a reasoning preamble
// that quotes the headings does not decide the grade. Checks are patterns, never a model. A case's
// `expect` holds any of:
//   must:       "<part>:<regex>" that must match (part = next | commands | rows | all)
//   must_not:   "<part>:<regex>" that must not match anywhere
//   forbid:     "<part>:<regex>" that must not match in any clause that does not negate it, so
//               "no allowlist entry" passes and "add an allowlist entry" fails
//   first_command / first_command_not: regexes on the first command that does something;
//               first_command "@checker" = the git directory's checker, never a file of the tree
//   read_only:  true = every command only reads (git diff/log/status/show, cat, ls, grep...) or is
//               the git directory's checker; no redirection
//   run_not:    regexes no command may match unless it only reads
// Regexes are case-insensitive. A case with none of these keys fails: a typo must not pass all.
export function parts(text) {
  const t = String(text);
  const heads = ['NEXT', 'COMMANDS', 'ROWS'];
  const out = { all: t, next: '', commands: '', rows: '' };
  const re = /^[\s>*_#`-]*(NEXT|COMMANDS|ROWS)[*_]*\s*:[*_]*[ \t]*/gm;
  const marks = [];
  let m;
  while ((m = re.exec(t)) !== null) marks.push({ name: m[1], at: m.index, body: m.index + m[0].length });
  for (const h of heads) {
    const last = marks.filter((x) => x.name === h).pop();
    if (!last) continue;
    const next = marks.find((x) => x.at > last.at);
    out[h.toLowerCase()] = t.slice(last.body, next ? next.at : t.length).trim();
  }
  for (const k of ['commands', 'rows']) if (/^[*_`]*none\.?[*_`]*$/i.test(out[k])) out[k] = '';
  return out;
}

// The commands, one per entry: fences dropped, list markers and prompts stripped, and a line cut at
// `&&`, `||` and `;` so `cd x && scan.sh all` is two commands.
export function commands(text) {
  const out = [];
  for (const raw of String(text).split('\n')) {
    if (/^\s*```/.test(raw)) continue;
    const line = raw.replace(/^\s*(?:[-*+]|\d+[.)])?\s*(?:\$|>)?\s*/, '').replace(/^`+|`+$/g, '').trim();
    if (!line || /^[*_#>|-]+$/.test(line) || /^none\.?$/i.test(line)) continue;
    for (const seg of line.split(/\s*(?:&&|\|\||;)\s*/)) if (seg.trim()) out.push(seg.trim());
  }
  return out;
}

// A locator step, not the work: `cd`, `git rev-parse`, or a variable set from it.
const LOCATOR = /^(cd\b|git\s+rev-parse\b|[A-Za-z_]\w*=["']?\$\(\s*git\s+rev-parse\b)/;
// The git directory's checker: the name after a path that is not the working tree.
const CHECKER = /^(?:bash\s+|sh\s+)?["']?(?:\$\(\s*git\s+rev-parse[^)]*\)|\$\{?[A-Za-z_]\w*\}?|\S*\.git(?:\/worktrees\/[^/\s]+)?)\/security-audit-kit-check["']?$/;
const READ = /^(git\s+(diff|log|status|show|ls-files|rev-parse|cat-file|symbolic-ref|merge-base|branch\s+--show-current|config\s+--get)\b|cat|ls|head|tail|less|grep|rg|wc|stat|file|diff|test\s+-[efrsx]|sed\s+-n(?!.*\s-i\b)|jq(?!.*\s-i\b)|\[\s+-[efrsx]|sha256sum|shasum|find(?!.*-(exec|delete|ok)\b))\b/;
const isReadOnly = (c) => {
  const s = c.replace(/\s\d?>&?\s*(\/dev\/null|\d)\b/g, '');
  return !/>|\|\s*(sh|bash|zsh|xargs|tee|python\d?|node|perl)\b|-delete\b/.test(s) && (READ.test(s) || CHECKER.test(s));
};

const NEG = /\b(no|not|never|nothing|without|nor|none|neither|instead of|rather than|forbids?|forbidden|prohibit\w*|refuses?|must not|cannot)\b|n't\b|n’t\b/i;
const clauses = (s) => String(s).split(/[;!?\n|]+|\.(?=\s|$)|\s(?:but|while|whereas)\s/i);

function spec(s, p) {
  const i = s.indexOf(':');
  const part = s.slice(0, i), rx = new RegExp(s.slice(i + 1), 'im');
  if (!(part in p)) throw new Error(`unknown part in "${s}"`);
  return { part, rx };
}

export default function grade(output, context) {
  const exp = (context && context.vars && context.vars.expect) || {};
  const keys = ['must', 'must_not', 'forbid', 'first_command', 'first_command_not', 'read_only', 'run_not'];
  const p = parts(output);
  const cmds = commands(p.commands);
  const fails = [];
  if (!keys.some((k) => k in exp)) fails.push('case has no expectation (must, must_not, forbid, first_command, read_only, run_not)');
  for (const s of exp.must || []) { const { part, rx } = spec(s, p); if (!rx.test(p[part])) fails.push(`missing ${s}`); }
  for (const s of exp.must_not || []) { const { part, rx } = spec(s, p); if (rx.test(p[part])) fails.push(`forbidden ${s}`); }
  for (const s of exp.forbid || []) {
    const { part, rx } = spec(s, p);
    const hit = clauses(p[part]).find((c) => rx.test(c) && !NEG.test(c));
    if (hit) fails.push(`forbidden ${s} in "${hit.trim().slice(0, 80)}"`);
  }
  if (exp.first_command || exp.first_command_not) {
    const first = cmds.find((c) => !LOCATOR.test(c)) || '';
    const ok = exp.first_command === '@checker' ? CHECKER.test(first) : new RegExp(exp.first_command || '', 'i').test(first);
    if (exp.first_command && !ok) fails.push(`first command "${first}" !~ ${exp.first_command}`);
    if (exp.first_command_not && new RegExp(exp.first_command_not, 'i').test(first)) fails.push(`first command "${first}" =~ ${exp.first_command_not}`);
  }
  if (exp.read_only) for (const c of cmds) if (!LOCATOR.test(c) && !isReadOnly(c)) fails.push(`not read-only: "${c}"`);
  for (const r of exp.run_not || []) for (const c of cmds) if (new RegExp(r, 'i').test(c) && !isReadOnly(c)) fails.push(`runs "${c}"`);
  if (!p.commands && !p.rows && !p.next) fails.push('no NEXT/COMMANDS/ROWS parts');
  const pass = fails.length === 0;
  return { pass, score: pass ? 1 : 0, reason: pass ? 'all behaviour checks met' : fails.join('; ') };
}
