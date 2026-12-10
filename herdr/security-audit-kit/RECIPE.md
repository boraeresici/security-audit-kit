# Security Audit Kit

A side panel that shows the security scan record of the repo you are working in, and starts a scan
or the local results view with one click. It reads what [security-audit-kit](https://github.com/boraeresici/security-audit-kit)
already wrote in the repo and runs only that repo's own pinned `tools/security-audit-kit/scan.sh`, in
a terminal tab you can see. Triage stays with your agent (`/sec-triage`).

![Security Audit Kit](preview.png)

## What you see

- **Header:** "Security Audit Kit" (13px, semibold, `foreground`), then the repo root in `dim` 11px,
  with the home folder shown as `~`.
- **Verdict** (14px, semibold): `blocked by <dimension, …>` in `blocked`, `findings in <…> (not
  blocking)` in `working`, or `clean` in `done`.
- **Run line** (11px, `dim`): the command (`fast` or `all`), how long ago, and how many seconds it
  took.
- **Warnings** (11px, `working`), each only when true: "The code changed since this scan (HEAD
  moved)." and "Not inspected: <dimensions>" (status `error` or `skipped`).
- **Dimensions:** one row each, the name on the left in `foreground`, the status on the right:
  `pass` in `done`; `findings` and `error` in `blocked`; anything else in `dim`.
- **Buttons:** *Scan fast* (`solid` / `solid_foreground`), *Scan all* and *Results*
  (`raised`), 12px, rounded 6.
- A last line in `dim`: "Runs this repo's own pinned scan.sh in a new tab. Triage stays in your
  agent: /sec-triage."
- Other states, one line in `muted`: "Looking for the repo…", "This folder is not in a git
  repository.", "The kit is not installed in this repo." (plus where to read how to vendor it; the
  panel installs nothing), "No scan yet in this repo."
- Background `chrome`, padding 12, gap 10. Default width 300.

## How it behaves

- **Which repo:** (a failed `git rev-parse` other than git's "not a git repository", e.g. right after
  the app starts, is retried on the next tick, never shown as "not in a git repository") the focused terminal's folder; when a mod has focus, the shown tab's first
  terminal; else the shown space's folder. `git rev-parse --show-toplevel` there gives the repo. It
  re-checks every 2 s and only re-reads when the place changes.
- **The kit:** present when `<repo>/tools/security-audit-kit/scan.sh` is a file.
- **The record:** `<repo>/docs/security/scan-findings/summary.json`, read with `readTextFile`. For a
  local repo the panel watches that folder (`watchFolder`) and re-reads when a scan writes it.
- **A new run** (its `run_id` changed while the panel was watching) posts a notification with the
  verdict; clicking it opens the results.
- **Scan fast / Scan all:** `tab.new` in the shown space, folder = the repo root, `argv: ["env",
  "SARIF=1", "REPORT=html", "bash", "tools/security-audit-kit/scan.sh", "fast" | "all"]`. The scan runs
  in that visible terminal, with the person's environment, as if they typed it. `SARIF=1 REPORT=html`
  only add output (`evidence.json` and `report-<date>.html`); the gate is the same.
- **Results:** with kit 1.23 or later, `tab.new` with `argv: ["bash",
  "tools/security-audit-kit/scan.sh", "ui"]`: the kit serves the record on 127.0.0.1 and prints a
  one-time link; Cmd-click (Ctrl-click) it in the tab to open it. The panel does not pass `--open`,
  which would put the link in a process's arguments. With an older kit the button reads **Report** and opens the newest
  `report-<date>.html` with `open` (macOS) or `xdg-open` (Linux); with no report yet it is dimmed and
  says that Scan all writes one.
- **Triage (R19b):** when the verdict is not clean, a primary button. With an agent in the shown
  space (`agents()`, the focused one or the most recent), it types a
  fixed request into it with `hc(["send", address, TRIAGE])` and focuses it; while that agent is
  working the button reads "Triage (busy)" and is dimmed. With none, it opens a tab in the repo with an
  installed agent from `knownAgents()` (Claude Code first) and the request as its first task
  (`tab.new {argv, task}`). The request is plain words, "Triage the latest security scan of this repo
  with the sec-triage skill (record: docs/security/scan-findings/summary.json).", so it works with the
  plugin's or the repo's skills. Nothing is sent without a click.
- **Update check (R19c), a row under a thin top border:** "Kit v1.20.0 · v1.30.0 is out · checked 3 min
  ago" in `working`, "Kit v1.30.0 · up to date" in `done`, or "could not check" in `dim`, with
  *Check for updates* and, when behind, *Update…*. The check is the repo's own `bash
  tools/security-audit-kit/bootstrap.sh --check` through `exec` (read-only: a `git ls-remote` and one
  CHANGELOG fetch; exit 0 up to date, 1 behind, 2 cannot tell), on click and at most once a day per
  repo; the result is kept in `localStorage`. *Update…* opens a tab running that same `--check`,
  which shows the upgrade notes and the exact command (`bootstrap.sh <tag> --expect=<sha>`); the
  panel never runs an update. When the latest release is newer than the panel's own `VERSION`, a line
  asks to add the mod again.
- **A record without dimensions** (a run that never scanned) reads `no result (<command> exited <n>)`
  in `blocked`, never "clean".
- **Status dot:** the panel publishes `setShared("security-audit-kit.level", "error" | "warning" |
  "success" | null)` for an optional top-bar button (below).
- **Palette:** "Security: open panel" (`mod.open {name: "security-audit-kit"}`), "Security: scan
  fast", "Security: scan all", "Security: open results", "Security: refresh status", "Security: check
  for updates", "Security: send to agent for triage" (all but the first are this mod's commands and need a shown copy).

## Built from

- `mods/security-audit-kit/main.js`: one `View`. `herdr` functions: `spaces`, `panes`, `focused`,
  `agents`, `knownAgents`, `hc` (only `send` of the triage request), `exec` (only `git rev-parse`, `test -f`, `ls` of the record folder, `bash <kit>/bootstrap.sh --check`, and `open`/`xdg-open` on the report file), `readTextFile`, `watchFolder`, `run` (`tab.new`),
  `notify`, `nextCommand`, `setShared`, `home`, `theme`, `checking`.
- `mods/security-audit-kit/mod.json`: `place: "none"` (it never docks itself into a layout), size
  300, the palette entries above.
- `mods/security-audit-kit/shield.svg`: the icon for the optional button.
- **Optional, the top-right button** next to Herdr's Files and Changes (the person's choice: it needs
  their own copies of the layout and the tab bar, which then stop receiving Herdr's updates to them):
  1. `herdr-app do layout.clone '{"name":"main","as":"main-security"}'` and add
     `{"id": "security-audit-kit", "type": "block", "content": {"mod": "security-audit-kit"}}` to the
     children of the `panel-body` stack; set the `tabs` block's mod to `tabs-security`.
  2. `herdr-app do mod.clone '{"name":"tabs","as":"tabs-security"}'` and, after the Changes
     `panelButton`, add a `panelButton("security-audit-kit", "Security",
     "mods/security-audit-kit/shield.svg")` with a 6px dot: `blocked` for `error`, `working` for
     `warning`, `done` for `success`, none for null (read with `shared("security-audit-kit.level")`).
  3. `ctrl-shift-l` switches back to the original layout; the copies stay.

## Watch out

- The repo must already have the kit vendored (`tools/security-audit-kit/`). The panel never
  downloads, clones or installs it, and never runs a `scan.sh` from anywhere else.
- The live view needs kit 1.23 or later (`tools/security-audit-kit/lib/ui_server.py`). With an older
  pinned kit the panel never runs `scan.sh ui`; it opens the HTML report instead (remote spaces: no
  opener, the button does nothing).
- It passes no environment knobs: `SKIP_SECURITY` and the like are never set.
- Remote spaces: commands run on the space's machine (`on`); the folder watch is local only, so a
  remote repo refreshes on focus changes and "Security: refresh status".
- `summary.json` timestamps are local time without a zone; "ago" reads them as local.
- Keys are not bound: adding one makes `keys.json` the person's own file. Suggest
  `"cmd-shift-s": "mod.open:security-audit-kit"` and ask first.

## Done when

- `herdr-app check mods/security-audit-kit` passes.
- In a repo with the kit and a scan record, the panel shows the verdict, the run line and one row per
  dimension; in `~` it says the folder is not in a git repository; in a repo without the kit it says
  so and offers no buttons.
- *Scan fast* opens a tab in the repo running `bash tools/security-audit-kit/scan.sh fast`; when it
  writes the record, the panel updates and a notification appears.
- The palette lists the seven "Security:" entries.
- With findings and an idle agent in the space, *Triage* types the request into it; with no
  agent, it opens one with the request.
- *Check for updates* shows the pinned version and the latest; when behind, *Update…* opens a tab with
  the notes and the `--expect` command, and nothing in the repo changes.
