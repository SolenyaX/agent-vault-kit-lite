#!/bin/bash
# Agent Vault Kit: connect Claude Code to this vault. Safe to run again (for example after moving the vault).
# - Backs up ~/.claude/settings.json and ~/.claude/CLAUDE.md
# - Fills in this vault's location in its notes
# - Copies any existing Claude Code memory into Memory/_Import (nothing is deleted)
# - Points Claude Code's auto memory at this vault; lets every project read/write it
# - Makes ~/.claude/CLAUDE.md import this vault's CLAUDE.md
# - Makes the vault a local git repo with a first commit (if git is available)

set -u
VAULT="$(cd "$(dirname "$0")/.." && pwd -P)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
STAMP="$(date +%Y%m%d-%H%M%S)"
TODAY="$(date +%Y-%m-%d)"
BACKUP="$CLAUDE_DIR/backup-before-vault-$STAMP"
PY=/usr/bin/python3; [ -x "$PY" ] || PY="$(command -v python3)"
OLD_VAULT="$(cat "$VAULT/Setup/.vault-path" 2>/dev/null)"
pause() { [ -t 0 ] && { echo; read -n 1 -s -r -p "Press any key to close."; }; exit "${1:-0}"; }

echo "== Connecting Claude Code to: $VAULT"
[ -f "$VAULT/CLAUDE.md" ] || { echo "!! Can't find CLAUDE.md next to the Setup folder. Keep this script inside the vault's Setup folder."; pause 1; }
[ -n "$PY" ] || { echo "!! python3 is needed. Install Apple's command line tools: xcode-select --install"; pause 1; }
mkdir -p "$CLAUDE_DIR" "$BACKUP"

# 1. Backups
for f in settings.json CLAUDE.md; do
  [ -f "$CLAUDE_DIR/$f" ] && cp -p "$CLAUDE_DIR/$f" "$BACKUP/$f" && echo "Backed up $f to $BACKUP"
done

# 2. Fill in the vault location (and fix it if the vault moved)
"$PY" - "$VAULT" "$TODAY" <<'PY'
import os, sys
vault, today = sys.argv[1], sys.argv[2]
marker = os.path.join(vault, "Setup", ".vault-path")
old = open(marker).read().strip() if os.path.exists(marker) else None
changed = 0
for root, dirs, files in os.walk(vault):
    dirs[:] = [d for d in dirs if not d.startswith(".") and d != "Templates"]
    for name in files:
        if not name.endswith(".md"):
            continue
        p = os.path.join(root, name)
        s = open(p, encoding="utf-8").read()
        t = s.replace("{{VAULT_PATH}}", vault).replace("{{TODAY}}", today)
        if old and old != vault:
            t = t.replace(old, vault)
        if t != s:
            open(p, "w", encoding="utf-8").write(t); changed += 1
open(marker, "w").write(vault + "\n")
print(f"Filled in the vault location in {changed} note(s)")
PY

# 3. Copy existing memory for merging (skip memory that already lives in this vault)
count=0
if [ -n "$OLD_VAULT" ]; then
  echo "Already connected before; skipping memory import"
else
mkdir -p "$VAULT/Memory/_Import"
for d in "$CLAUDE_DIR"/projects/*/memory; do
  [ -d "$d" ] || continue
  name="$(basename "$(dirname "$d")")"
  mkdir -p "$VAULT/Memory/_Import/$name"
  cp -Rp "$d"/. "$VAULT/Memory/_Import/$name/"
  count=$((count+1))
done
if [ -s "$CLAUDE_DIR/CLAUDE.md" ] && ! grep -q "Agent Vault Kit" "$CLAUDE_DIR/CLAUDE.md"; then
  cp -p "$CLAUDE_DIR/CLAUDE.md" "$VAULT/Memory/_Import/global-CLAUDE.md"; count=$((count+1))
fi
if [ "$count" -eq 0 ]; then rmdir "$VAULT/Memory/_Import" 2>/dev/null; echo "No older Claude Code memory to import"
else echo "Copied $count older memory source(s) into Memory/_Import (ask Claude to merge them)"; fi
fi

# 4. settings.json: auto memory -> vault, vault readable/writable from any project
"$PY" - "$CLAUDE_DIR/settings.json" "$VAULT" "$OLD_VAULT" <<'PY' || { echo "!! settings.json could not be updated (is it valid JSON?). Backup: $BACKUP"; pause 1; }
import json, os, sys
p, vault, old = sys.argv[1], sys.argv[2], sys.argv[3]
data = {}
if os.path.exists(p) and os.path.getsize(p) > 0:
    data = json.load(open(p))
data["autoMemoryDirectory"] = os.path.join(vault, "Memory")
dirs = data.setdefault("permissions", {}).setdefault("additionalDirectories", [])
if old and old != vault and old in dirs:
    dirs.remove(old)
if vault not in dirs:
    dirs.append(vault)
json.dump(data, open(p, "w"), indent=2); open(p, "a").write("\n")
print("Updated", p)
PY

# 5. Global CLAUDE.md imports this vault's rules (replaces an older kit import)
"$PY" - "$CLAUDE_DIR/CLAUDE.md" "$VAULT" <<'PY'
import os, sys
p, vault = sys.argv[1], sys.argv[2]
lines = open(p).read().splitlines() if os.path.exists(p) else []
out, skip = [], False
for line in lines:
    if line.startswith("# Agent Vault Kit"):
        skip = True; continue
    if skip:
        skip = False
        if line.startswith("@"): continue
    out.append(line)
while out and not out[-1].strip():
    out.pop()
imp = "@" + os.path.join(vault, "CLAUDE.md").replace(" ", "\\ ")
out += ["", "# Agent Vault Kit: vault rules (memory, jobs, daily notes)", imp]
open(p, "w").write("\n".join(out).lstrip("\n") + "\n")
print("Global CLAUDE.md now imports", os.path.join(vault, "CLAUDE.md"))
PY

# 6. Local git backup (only if Apple's developer tools are installed, to avoid a surprise install prompt)
if xcode-select -p >/dev/null 2>&1 || [ "$(uname)" != "Darwin" ]; then
  cd "$VAULT" || pause 1
  [ -d .git ] || { git init -q -b main && echo "Created a git repo in the vault"; }
  git config user.name >/dev/null || git config user.name "$(id -F 2>/dev/null || whoami)"
  git config user.email >/dev/null || git config user.email "$(whoami)@localhost"
  git add -A && git commit -q -m "Vault snapshot ($STAMP)" && echo "Committed a snapshot" || echo "Nothing new to commit"
else
  echo "Skipped git backup (install Apple's command line tools with: xcode-select --install)"
fi

echo
echo "== Done. Next: restart any open Claude Code sessions, then run '2 Test Claude Code'."
pause 0
