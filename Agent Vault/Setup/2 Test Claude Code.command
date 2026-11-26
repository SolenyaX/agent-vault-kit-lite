#!/bin/bash
# Agent Vault Kit: check that Claude Code loads this vault's rules and memory from another folder.
set -u
VAULT="$(cd "$(dirname "$0")/.." && pwd -P)"
OUT="$VAULT/Setup/test-result.txt"
export PATH="$HOME/.local/bin:$HOME/.claude/local:/opt/homebrew/bin:/usr/local/bin:$PATH"
pause() { [ -t 0 ] && { echo; read -n 1 -s -r -p "Press any key to close."; }; exit "${1:-0}"; }

if ! command -v claude >/dev/null; then
  echo "!! Claude Code isn't installed (or isn't on PATH). Install it from code.claude.com/docs, then run this again." | tee "$OUT"
  pause 1
fi
if claude auth status 2>&1 | grep -qE '"loggedIn": *false'; then
  echo "== Sign in to Claude Code: your browser opens. Sign in and click Authorize."
  claude auth login
fi

cd "$HOME"
echo "== Asking Claude Code (from $HOME, outside the vault) what it loaded..."
claude -p "Answer briefly as a numbered list, using only what is loaded in your context and files you read: 1) Which CLAUDE.md files are loaded (paths)? 2) What is your auto memory directory? 3) Read the vault's Jobs/Jobs.md and list the job names. Do not change any files." \
  --allowedTools "Read" 2>&1 | tee "$OUT"
echo
echo "== Saved to Setup/test-result.txt. You should see the vault's CLAUDE.md, its Memory folder and the job list."
pause 0
