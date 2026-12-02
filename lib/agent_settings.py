"""security-audit-kit / lib/agent_settings.py: add, remove or look for the kit's agent hooks in a
Claude Code settings file (.claude/settings.local.json by default, .claude/settings.json when the
team shares them).

install.sh copies this file into the git dir (security-audit-agent/), next to the agent hook
dispatcher, so the post-checkout repair never runs a file of the checked-out tree (F54b).
Run it with `python3 -I`: standard library only, no import from the repo.

  agent_settings.py add    <file> <event> <matcher> <command> <timeout>
  agent_settings.py remove <file> [--delete-if-empty] <command>...
  agent_settings.py has    <file> <command>
  agent_settings.py find   <file> <substring>      # print commands that contain <substring>

Exit codes: 0 done (for `has`: present), 1 `has`: absent, 2 usage, 3 the file is not valid JSON,
or it or its directory is a link (it is never rewritten then).
"""
import json
import os
import stat
import sys
import tempfile


def refuse_links(path):
    """A settings file or .claude dir reached through a link belongs to whoever made the link (a branch
    can commit one): writing through it would change a file elsewhere, maybe outside the repo."""
    for p in (path, os.path.dirname(path)):
        if p and os.path.islink(p):
            sys.stderr.write("%s is a link; refusing to write through it\n" % p)
            sys.exit(3)


def load(path):
    if not os.path.exists(path):
        return {}
    try:
        with open(path, encoding="utf-8") as f:
            text = f.read()
        doc = json.loads(text or "{}")
    except (ValueError, OSError):
        sys.stderr.write("%s is not valid JSON; refusing to rewrite it\n" % path)
        sys.exit(3)
    if not isinstance(doc, dict):
        sys.stderr.write("%s is not a JSON object; refusing to rewrite it\n" % path)
        sys.exit(3)
    return doc


def save(path, doc):
    refuse_links(path)
    d = os.path.dirname(path) or "."
    os.makedirs(d, exist_ok=True)
    # Keep the file's mode (mkstemp makes 0600); a new file gets the usual 0666 minus the umask.
    if os.path.exists(path):
        mode = stat.S_IMODE(os.stat(path).st_mode)
    else:
        um = os.umask(0)
        os.umask(um)
        mode = 0o666 & ~um
    fd, tmp = tempfile.mkstemp(dir=d, prefix=".settings.", suffix=".tmp")
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(json.dumps(doc, indent=2) + "\n")
    os.chmod(tmp, mode)
    os.replace(tmp, path)


def commands(doc):
    hooks = doc.get("hooks")
    if not isinstance(hooks, dict):
        return
    for groups in hooks.values():
        if not isinstance(groups, list):
            continue
        for g in groups:
            if not isinstance(g, dict):
                continue
            for h in g.get("hooks") or []:
                if isinstance(h, dict) and isinstance(h.get("command"), str):
                    yield h["command"]


def add(path, event, matcher, cmd, timeout):
    doc = load(path)
    hooks = doc.setdefault("hooks", {})
    if not isinstance(hooks, dict):
        sys.stderr.write("%s: \"hooks\" is not an object; refusing to rewrite it\n" % path)
        sys.exit(3)
    groups = hooks.setdefault(event, [])
    entry = {"type": "command", "command": cmd, "timeout": int(timeout)}
    for g in groups:
        if isinstance(g, dict) and g.get("matcher") == matcher:
            inner = g.setdefault("hooks", [])
            if any(isinstance(h, dict) and h.get("command") == cmd for h in inner):
                return                                   # already wired
            inner.append(entry)
            break
    else:
        groups.append({"matcher": matcher, "hooks": [entry]})
    save(path, doc)


def remove(path, cmds, delete_if_empty):
    if not os.path.exists(path):
        return
    doc = load(path)
    hooks = doc.get("hooks")
    if not isinstance(hooks, dict):
        return
    changed = False
    for event in list(hooks):
        groups = hooks[event]
        if not isinstance(groups, list):
            continue
        for g in groups:
            if isinstance(g, dict) and isinstance(g.get("hooks"), list):
                keep = [h for h in g["hooks"] if not (isinstance(h, dict) and h.get("command") in cmds)]
                if len(keep) != len(g["hooks"]):
                    g["hooks"] = keep
                    changed = True
        groups[:] = [g for g in groups if not (isinstance(g, dict) and g.get("hooks") == [])]
        if not groups:
            del hooks[event]
    if not hooks:
        doc.pop("hooks", None)
    if not changed:
        return
    if delete_if_empty and not doc:
        refuse_links(path)
        os.remove(path)
    else:
        save(path, doc)


def main(argv):
    if len(argv) < 3:
        sys.exit(2)
    action, path = argv[1], argv[2]
    rest = argv[3:]
    if action == "add" and len(rest) == 4:
        add(path, *rest)
    elif action == "remove" and rest:
        delete = "--delete-if-empty" in rest
        remove(path, [c for c in rest if c != "--delete-if-empty"], delete)
    elif action == "has" and len(rest) == 1:
        sys.exit(0 if rest[0] in set(commands(load(path))) else 1)
    elif action == "find" and len(rest) == 1:
        for c in commands(load(path)):
            if rest[0] in c:
                print(c)
    else:
        sys.exit(2)


if __name__ == "__main__":
    main(sys.argv)
