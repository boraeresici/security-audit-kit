// security-audit-kit for Herdr: the focused repo's last scan, and buttons that run the repo's own
// pinned scanner (tools/security-audit-kit/scan.sh) in a terminal tab. This mod never downloads
// anything, never runs a scanner of its own, and never sets a gate knob: it only starts the
// commands a person would type, in a terminal they can see.
import { View, div } from "gpui-kit";
import { v_flex, h_flex } from "gpui-base";
import { spaces, panes, focused, exec, readTextFile, watchFolder, theme, run, notify, nextCommand, checking, setShared, home, window, agents, knownAgents, hc } from "herdr";

const KIT = "tools/security-audit-kit/scan.sh";
const RECORD = "docs/security/scan-findings";
// `scan.sh ui` came with kit 1.23; an older pinned kit has no local results view.
const UI = "tools/security-audit-kit/lib/ui_server.py";
// R19c: the update check is the repo's own bootstrap.sh --check (read-only: a git ls-remote and one
// CHANGELOG fetch), run through GUARD (F60): the kit must match its install record first. The update
// itself is never run from here: Update… opens a tab with the notes and the exact pinned command.
const BOOT = "tools/security-audit-kit/bootstrap.sh";
// R19b: what "Send to agent" types. Plain words, so it works whether the skills come from the plugin
// (security-audit-kit:sec-triage) or from the repo's .claude/skills (sec-triage), in any agent.
const TRIAGE = "Triage the latest security scan of this repo with the sec-triage skill (record: docs/security/scan-findings/summary.json).";
const DAY = 24 * 60 * 60 * 1000;
// F60 (Mythos review): the repo's kit is a file of its checked-out tree, so a branch can change it.
// Every command this panel runs from the kit goes through GUARD first: it holds the kit to the
// manifest recorded at install (kit_anchor) with the integrity.sh copy install.sh left in the git
// dir, where no branch can change it, and runs nothing on a mismatch. The text tells an agent to
// stop; it does not say how to accept the change. Exit 4 = not run.
const GUARD_HEAD = [
  'unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR',
  'hold() { [ -t 0 ] && { printf "\\n[press any key to close] "; read -r -n 1 _ || true; }; }',
  'root="$(git rev-parse --show-toplevel)" || exit 2',
  'gd="$(git rev-parse --git-common-dir)"; case "$gd" in /*) ;; *) gd="$root/$gd" ;; esac',
  'anchor="$(sed -n "s/^kit_anchor=//p" "$gd/security-audit-install.state" 2>/dev/null | tail -1)"',
  'ic=""; for c in "$gd/security-audit-integrity.sh" "$gd/security-audit-hooks/integrity.sh" "$gd/security-audit-agent/integrity.sh"; do [ -f "$c" ] && { ic="$c"; break; }; done',
];
const GUARD = [
  ...GUARD_HEAD,
  'if [ -z "$anchor" ] || [ -z "$ic" ]; then echo "security-audit-kit: this clone has no install record for the vendored kit that the panel can check against (a kit older than 1.22, or an install from before the git-dir copy), so it was NOT run. An agent stops here and tells the user; updating the pinned kit is theirs to do." >&2; hold; exit 4; fi',
  'if ! out="$(bash "$ic" "$root/tools/security-audit-kit" "$anchor" 2>&1)"; then',
  '  echo "security-audit-kit: STOP. The vendored kit (tools/security-audit-kit) is not the one installed in this clone, so it was NOT run:" >&2',
  '  printf "%s\\n" "$out" | sed "s/^/  /" >&2',
  '  echo "An agent stops here and tells the user; what to do about it is the user\'s decision. Do not run install.sh or bootstrap.sh from this tree to make it pass." >&2',
  '  hold; exit 4',
  'fi',
  'exec "$@"',
].join("\n");
// An old kit's HTML report: data, opened in the browser. A kit with an install record is checked
// first (a deleted ui_server.py is MISSING, not "old"); only a regular report-*.html opens, never a
// link, which could point the opener at something executable (Fable review of F60).
const OPEN_REPORT = [
  ...GUARD_HEAD,
  'if [ -n "$anchor" ] && [ -n "$ic" ]; then bash "$ic" "$root/tools/security-audit-kit" "$anchor" >/dev/null 2>&1 || exit 4; fi',
  'case "$1" in "$root"/docs/security/scan-findings/report-*.html) ;; *) exit 5 ;; esac',
  '[ -f "$1" ] && [ ! -L "$1" ] || exit 5',
  'exec "$2" "$1"',
].join("\n");
const guarded = (argv) => ["bash", "-c", GUARD, "security-audit-kit-guard", ...argv];
// This panel's own version, held by release.sh with the kit's manifests.
const VERSION = "1.28.1";

function semver(v) {
  const m = /^v?(\d+)\.(\d+)\.(\d+)$/.exec(String(v ?? "").trim());
  return m ? [Number(m[1]), Number(m[2]), Number(m[3])] : null;
}
function older(a, b) { // a < b, both X.Y.Z
  const x = semver(a), y = semver(b);
  if (!x || !y) return false;
  for (let i = 0; i < 3; i++) if (x[i] !== y[i]) return x[i] < y[i];
  return false;
}
function storeKey(root) { return `security-audit-kit.update:${root}`; }
function loadUpdate(root) {
  try { return JSON.parse(localStorage.getItem(storeKey(root)) ?? "null"); } catch { return null; }
}
function saveUpdate(root, u) {
  try { localStorage.setItem(storeKey(root), JSON.stringify(u)); } catch { /* per-viewer cache only */ }
}
const BOOTSTRAP = "https://github.com/boraeresici/security-audit-kit#quickstart";

// Where the person is working: the focused terminal's folder. When a mod has focus (this panel,
// say), the shown tab's first terminal; else the shown space's folder.
function location() {
  const space = spaces().find((s) => s.active), f = focused();
  const all = panes();
  let pane = f?.pane ? all.find((p) => p.pane === f.pane) : null;
  if (!pane || pane.terminal === null) pane = all.find((p) => p.tab === f?.tab && p.terminal !== null && p.cwd) ?? null;
  const cwd = pane?.cwd || (f?.pane ? null : f?.cwd) || space?.folder;
  const on = space?.machine ?? null;
  return cwd ? { cwd, on, space: space?.id ?? null } : null;
}

// Paths read better with the home folder as "~".
function tilde(path) {
  const h = home();
  return path && h && (path === h || path.startsWith(`${h}/`)) ? `~${path.slice(h.length)}` : path;
}

function ago(iso) {
  const t = Date.parse(iso);
  if (Number.isNaN(t)) return "";
  const m = Math.round((Date.now() - t) / 60000);
  if (m < 1) return "just now";
  if (m < 60) return `${m} min ago`;
  const h = Math.round(m / 60);
  return h < 48 ? `${h} h ago` : `${Math.round(h / 24)} days ago`;
}

// summary.json -> what the panel shows. Status names are the kit's own (docs/schema).
function verdict(s) {
  const dims = Array.isArray(s?.dimensions) ? s.dimensions : [];
  const blocked = Array.isArray(s?.gate?.blocked_by) ? s.gate.blocked_by : [];
  const notInspected = dims.filter((d) => d.status === "error" || d.status === "skipped").map((d) => d.name);
  const findings = dims.filter((d) => d.status === "findings").map((d) => d.name);
  // A record without dimensions is a run that never scanned (a refused command, say): not clean.
  if (!dims.length) return { level: "error", text: `no result (${s?.command ?? "?"} exited ${s?.exit_code ?? "?"})`, dims, notInspected };
  let level = "success", text = "clean";
  if (blocked.length) { level = "error"; text = `blocked by ${blocked.join(", ")}`; }
  else if (findings.length) { level = "warning"; text = `findings in ${findings.join(", ")} (not blocking)`; }
  if (!blocked.length && notInspected.length) { level = level === "success" ? "warning" : level; }
  return { level, text, dims, notInspected };
}

// The optional top-bar button (see RECIPE.md) shows this as a dot: error, warning, success or null.
const LEVEL = "security-audit-kit.level";
function publish(level) { setShared(LEVEL, level); }

export default class SecurityAuditKit extends View {
  init(_props, cx) {
    this.loc = null;       // { cwd, on, space }
    this.root = null;      // repo root of the focused place
    this.state = "idle";   // idle | no-repo | no-kit | ready
    this.summary = null;
    this.head = null;
    this.runId = null;
    this.watch = null;
    if (checking()) return;
    cx.timer.every(2000, (cx) => this.follow(cx));
    this.follow(cx);
    cx.spawn(async (cx) => {
      for (;;) {
        const c = await nextCommand();
        if (c === "scan-fast") this.scan("fast");
        else if (c === "scan-all") this.scan("all");
        else if (c === "open-results") this.openResults();
        else if (c === "refresh") this.reload(cx);
        else if (c === "check-updates") this.checkUpdates(cx);
        else if (c === "update") this.openUpdate();
        else if (c === "send-to-agent") this.sendToAgent(cx);
        cx.notify();
      }
    });
  }

  // Follow focus: a new place means a new repo to read.
  follow(cx) {
    const loc = location();
    if (!loc) return;
    const key = JSON.stringify([loc.cwd, loc.on]);
    if (key === this.locKey) return;
    this.locKey = key;
    this.loc = loc;
    cx.spawn(async (cx) => {
      // Only git's own "not a git repository" means no repo. Anything else (the app just started and
      // the person's environment is not ready, a slow disk, a timeout) is transient: forget the place
      // so the 2 s follow() tick asks again, instead of showing "not in a git repository" until the
      // focus moves.
      let root = null, transient = false;
      try {
        const r = await exec("git", ["rev-parse", "--show-toplevel"], { cwd: loc.cwd, on: loc.on, timeout: 15000 });
        if (r.code === 0) root = r.stdout.trim();
        else transient = !/not a git repository/i.test(r.stderr);
      } catch { transient = true; }
      if (key !== this.locKey) return;
      if (transient) { this.locKey = null; this.state = "idle"; cx.notify(); return; }
      if (root === this.root && this.state !== "idle") return;
      this.root = root;
      this.runId = null;
      this.watch?.cancel();
      this.watch = null;
      if (!root) { this.state = "no-repo"; this.summary = null; publish(null); cx.notify(); return; }
      await this.reload(cx);
      this.watchRecord(cx, root);
    });
  }

  async reload(cx) {
    const root = this.root, on = this.loc?.on ?? null;
    if (!root) return;
    let kit = false;
    try { kit = (await exec("test", ["-f", `${root}/${KIT}`], { on, timeout: 5000 })).code === 0; } catch { kit = false; }
    if (root !== this.root) return;
    if (!kit) { this.state = "no-kit"; this.summary = null; publish(null); cx.notify(); return; }
    let ui = false;
    try { ui = (await exec("test", ["-f", `${root}/${UI}`], { on, timeout: 5000 })).code === 0; } catch { ui = false; }
    this.hasUi = ui;
    // The newest HTML report (REPORT=html), for a kit without the live view.
    let report = null;
    try {
      const r = await exec("ls", ["-1t", `${root}/${RECORD}`], { on, timeout: 5000 });
      const name = r.code === 0 ? r.stdout.split("\n").find((n) => /^report-[0-9-]+\.html$/.test(n)) : null;
      report = name ? `${root}/${RECORD}/${name}` : null;
    } catch { report = null; }
    this.report = report;
    let summary = null;
    try {
      const text = await readTextFile(`${root}/${RECORD}/summary.json`, { on });
      summary = text ? JSON.parse(text) : null;
    } catch { summary = null; }
    let head = null;
    try {
      const r = await exec("git", ["rev-parse", "HEAD"], { cwd: root, on, timeout: 5000 });
      if (r.code === 0) head = r.stdout.trim();
    } catch { head = null; }
    if (root !== this.root) return;
    const fresh = summary?.run_id && this.runId && summary.run_id !== this.runId;
    this.runId = summary?.run_id ?? null;
    this.summary = summary;
    this.head = head;
    this.state = "ready";
    this.upd = loadUpdate(root);
    if (!this.loc?.on && (!this.upd || Date.now() - (this.upd.at ?? 0) > DAY)) this.checkUpdates(cx);
    publish(summary ? verdict(summary).level : null);
    if (fresh) {
      const v = verdict(summary);
      notify({ title: `Security scan finished: ${v.text}`, body: `${summary.command} in ${root.split("/").pop()}`,
               level: v.level, action: { name: "security-audit-kit.open-results" } });
    }
    cx.notify();
  }

  // bootstrap.sh --check: exit 0 up to date, 1 update available, 2 cannot tell (offline, no tags).
  checkUpdates(cx) {
    const root = this.root, on = this.loc?.on ?? null;
    if (!root || this.state !== "ready" || this.checkingUpdates) return;
    this.checkingUpdates = true;
    cx.notify();
    cx.spawn(async (cx) => {
      let u = { at: Date.now(), code: 2, cur: null, latest: null };
      try {
        const r = await exec("bash", ["-c", GUARD, "security-audit-kit-guard", "bash", `${root}/${BOOT}`, "--check"], { cwd: root, on, timeout: 60000 });
        const pick = (re) => (re.exec(r.stdout) ?? [])[1]?.trim() ?? null;
        u = { at: Date.now(), code: r.code, cur: pick(/^vendored version\s*:\s*(\S+)/m), latest: pick(/^latest tag\s*:\s*(\S+)/m) };
      } catch { /* code 2: cannot tell */ }
      this.checkingUpdates = false;
      if (root !== this.root) return;
      this.upd = u;
      saveUpdate(root, u);
      cx.notify();
    });
  }

  // The agent to hand the triage to: one in the shown space, the focused or most recently active.
  targetAgent() {
    const space = spaces().find((s) => s.active)?.id;
    const here = agents().filter((a) => a.space === space);
    here.sort((a, b) => (b.focused - a.focused) || (b.seq - a.seq));
    return here[0] ?? null;
  }

  // Send to agent (R19b): only on a click. An agent in this space gets the triage request typed
  // into it (not while it is working) and takes focus; with none, an installed agent starts in a new
  // tab in the repo with the request as its first task.
  sendToAgent(cx) {
    if (this.state !== "ready" || !this.summary) return;
    const a = this.targetAgent();
    if (a) {
      if (a.status === "working") return;
      cx.spawn(async () => {
        try { await hc(["send", a.address, TRIAGE]); run("agent.focus", { terminal: a.address }); } catch { /* the agent is gone */ }
      });
      return;
    }
    const root = this.root, on = this.loc?.on ?? null, space = this.loc?.space ?? undefined;
    cx.spawn(async () => {
      let pick = null;
      try {
        const known = await knownAgents({ on });
        pick = known.find((k) => k.installed && k.key === "claude") ?? known.find((k) => k.installed && k.agent) ?? null;
      } catch { pick = null; }
      if (!pick || root !== this.root) return;
      run("tab.new", { name: "security triage", folder: root, space, argv: pick.run, task: TRIAGE });
    });
  }

  // Update…: the notes and the exact command, in a tab the person reads; nothing is updated here.
  openUpdate() {
    if (this.state !== "ready") return;
    run("tab.new", { name: "security update", folder: this.root, space: this.loc?.space ?? undefined,
                     argv: guarded(["bash", BOOT, "--check"]) });
  }

  // The record folder changes when a scan writes summary.json: refresh then (local repos only).
  watchRecord(cx, root) {
    if (this.loc?.on) return;
    cx.spawn(async (cx) => {
      while (this.root === root) {
        const w = watchFolder(`${root}/${RECORD}`);
        this.watch = w;
        let changed;
        try { changed = await w; } catch { return; }
        if (this.root !== root || changed.length === 0) return;
        await this.reload(cx);
      }
    });
  }

  // Runs the repo's own scan.sh in a visible terminal tab: the same command a person would type.
  // SARIF=1 REPORT=html only add output (the evidence file and one HTML report); the gate is the same.
  scan(cmd) {
    if (this.state !== "ready") return;
    run("tab.new", { name: `security ${cmd}`, folder: this.root, space: this.loc?.space ?? undefined,
                     argv: guarded(["env", "SARIF=1", "REPORT=html", "bash", KIT, cmd]) });
  }

  // `scan.sh ui` serves the record on 127.0.0.1 and prints its URL; Cmd/Ctrl-click opens it.
  // A kit older than 1.23 has no live view: open its newest HTML report in the browser instead.
  openResults() {
    if (this.state !== "ready") return;
    if (this.hasUi) {
      run("tab.new", { name: "security results", folder: this.root, space: this.loc?.space ?? undefined,
                       argv: guarded(["bash", KIT, "ui"]) });
    } else if (this.report && !this.loc?.on) {
      const opener = window()?.platform === "linux" ? "xdg-open" : "open";
      exec("bash", ["-c", OPEN_REPORT, "security-audit-kit-report", this.report, opener], { cwd: this.root, timeout: 10000 }).catch(() => {});
    }
  }

  updateRow(t) {
    const u = this.upd, rows = [];
    let line = "Kit version: not checked yet", color = t.dim;
    if (this.checkingUpdates) line = "Checking for updates…";
    else if (u && u.code === 0) { line = `Kit ${u.cur ?? "?"} · up to date`; color = t.done; }
    else if (u && u.code === 1) { line = `Kit ${u.cur ?? "?"} · ${u.latest ?? "?"} is out`; color = t.working; }
    else if (u && u.code === 4) { line = "Kit differs from the installed one · not run"; color = t.working; }
    else if (u) line = "Kit version: could not check (offline, or an older kit)";
    rows.push(div().text_size(11).text_color(color).child(u?.at && !this.checkingUpdates ? `${line} · checked ${ago(new Date(u.at).toISOString())}` : line));
    const buttons = h_flex().gap(6).child(this.button(t, "check-updates", "Check for updates", (cx) => this.checkUpdates(cx), false, this.checkingUpdates || !!this.loc?.on));
    rows.push(u?.code === 1 ? buttons.child(this.button(t, "update", "Update…", () => this.openUpdate(), false, false)) : buttons);
    if (u?.latest && older(VERSION, u.latest)) {
      rows.push(div().text_size(11).text_color(t.working).child(`This panel is ${VERSION}; ${u.latest} is out. Ask your agent to add the Herdr mod again.`));
    }
    return v_flex().gap(6).pt(6).border_t(1).border_color(t.border).children(rows);
  }

  button(t, id, label, onClick, primary, disabled) {
    const b = div().id(id).px(10).py(5).rounded(6).text_size(12)
      .bg(primary ? t.solid : t.raised).text_color(disabled ? t.dim : primary ? t.solid_foreground : t.foreground);
    return (disabled ? b : b.hover((s) => s.bg(primary ? t.accent : t.hover)).on_click((_e, cx) => onClick(cx))).child(label);
  }

  render(cx) {
    const t = theme();
    const head = v_flex().gap(2)
      .child(div().text_size(13).font_semibold().text_color(t.foreground).child("Security Audit Kit"))
      .child(div().text_size(11).text_color(t.dim).truncate().child(tilde(this.root ?? this.loc?.cwd) ?? "Focus a terminal in a repo"));
    const body = [];

    if (this.state === "no-repo") {
      body.push(div().text_color(t.muted).child("This folder is not in a git repository."));
    } else if (this.state === "no-kit") {
      body.push(div().text_color(t.muted).child("The kit is not installed in this repo."));
      body.push(div().text_size(11).text_color(t.dim).child(`Vendor it pinned with bootstrap.sh <tag> (${BOOTSTRAP}). This panel installs nothing.`));
    } else if (this.state === "ready") {
      const s = this.summary;
      if (!s) {
        body.push(div().text_color(t.muted).child("No scan yet in this repo."));
      } else {
        const v = verdict(s);
        const color = v.level === "error" ? t.blocked : v.level === "warning" ? t.working : t.done;
        const stale = this.head && s.provenance?.commit && s.provenance.commit !== this.head;
        body.push(div().text_size(14).font_semibold().text_color(color).child(v.text));
        body.push(div().text_size(11).text_color(t.dim).child(`${s.command} · ${ago(s.timestamp)} · ${s.seconds ?? "?"} s`));
        if (stale) body.push(div().text_size(11).text_color(t.working).child("The code changed since this scan (HEAD moved)."));
        if (v.notInspected.length) body.push(div().text_size(11).text_color(t.working).child(`Not inspected: ${v.notInspected.join(", ")}`));
        body.push(v_flex().gap(2).children(v.dims.map((d) =>
          h_flex().justify_between().text_size(12)
            .child(div().text_color(t.foreground).child(d.name))
            .child(div().text_color(d.status === "pass" ? t.done : d.status === "findings" || d.status === "error" ? t.blocked : t.dim).child(d.status)))));
      }
      body.push(h_flex().gap(6).pt(4)
        .child(this.button(t, "scan-fast", "Scan fast", () => this.scan("fast"), true))
        .child(this.button(t, "scan-all", "Scan all", () => this.scan("all"), false))
        .child(this.button(t, "open-results", this.hasUi === false ? "Report" : "Results", () => this.openResults(), false, this.hasUi === false && !this.report)));
      if (this.hasUi === false) body.push(div().text_size(11).text_color(t.working).child(this.report
        ? `This repo's kit is older than 1.23 (no live view): Report opens ${this.report.split("/").pop()}.`
        : "No report yet. Scan all writes one (this repo's kit is older than 1.23, so there is no live view)."));
      if (s) {
        const v = verdict(s), a = this.targetAgent();
        if (v.level !== "success") {
          const label = a?.status === "working" ? "Triage (busy)" : "Triage";
          body.push(h_flex().child(this.button(t, "send-to-agent", label, (cx) => this.sendToAgent(cx), true, a?.status === "working")));
        }
      }
      body.push(div().text_size(11).text_color(t.dim).child("Runs this repo's own pinned scan.sh in a new tab. Triage happens in your agent: nothing is sent until you click."));
      body.push(this.updateRow(t));
    } else {
      body.push(div().text_color(t.muted).child("Looking for the repo…"));
    }
    return v_flex().id("root").size_full().bg(t.chrome).p(12).gap(10).text_size(12).child(head).child(v_flex().gap(8).children(body));
  }

  async close() { this.watch?.cancel(); }
}
