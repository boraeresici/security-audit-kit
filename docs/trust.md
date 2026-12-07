# Trust: how the kit was reviewed

The README keeps the short version: the measured triage accuracy and what the kit does and does not
do. This page holds the review history behind it. The ids (F54b, R07a…) point to cards in the
[backlog](reviews/application-backlog-2026-09-08.md), which hold each finding, its fix and its test.

## Triage accuracy

`/sec-triage` is measured on labelled cases, real or false positive, with a held-out split it was
not tuned on. The table in the [README](../README.md#trust-measured-reviewed-and-what-it-does-not-do)
is generated from [tests/eval/results/triage.json](../tests/eval/results/triage.json) by
`scripts/trust_table.py` and is never edited by hand. Method and cases:
[tests/eval/README.md](../tests/eval/README.md).

## Independent reviews

- **Design and code review of every gate change (Claude Fable, 2026-12-01 onwards).** Every change
  to the gate, the hooks and the release chain is reviewed before it merges, by a model that reads
  the code, not the author's summary of it. Each review found something; each finding was fixed and
  turned into a test (for example F54b, F60, F61 and R07a).
- **Adversarial review of the whole project (Claude Mythos, 2026-12-02).** Five findings, two High.
  Four are fixed (v1.27.0–v1.28.0). The fifth is partly fixed in v1.28.1 (attested releases,
  protected tags); hash-pinned tools (R06) and pinned semgrep packs are still open.
  [Summary](reviews/mythos-review-2026-12-02.md).
- **User acceptance (2026-12-03).** v1.27.1 end to end as a user: Homebrew, Herdr, Claude Code, a
  tampered-kit branch and an upgrade. The boundary held. One High finding was fixed in v1.27.2 and
  seven smaller ones in v1.28.0.
- **Security review of the kit as a target (2026-11-20).** Every finding was reproduced and fixed in
  1.22 with a regression test: [security-review-2026-11-20.md](reviews/security-review-2026-11-20.md).

## Where else to look

- [What leaves the machine](data-flow.md), per command.
- [Threat model](threat-model.md): what the kit reads, writes and runs, and with which privileges.
- [SECURITY.md](../SECURITY.md): trust model, release provenance, reporting a vulnerability.
- [Evidence matrix](evidence-matrix.md): what each dimension leaves behind.
