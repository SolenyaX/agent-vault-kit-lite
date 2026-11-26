---
tags: [setup]
up: "[[Home]]"
---
# Start Here

This vault turns Obsidian into long-term memory for Claude Code. Claude reads your rules ([[CLAUDE]]), remembers you ([[MEMORY]]), follows step-by-step jobs ([[Jobs]]), knows your projects ([[Projects]]) and writes a daily log, in every project folder on your Mac.

## What you need
- A Mac with **Obsidian** and **Claude Code** installed and signed in (a paid Claude plan or API access).
- To install Claude Code, follow the official instructions at code.claude.com/docs.

## Setup (about 5 minutes)
1. **Put the vault where it'll live** (for example your Desktop or Documents). You can rename the folder.
2. **Open it in Obsidian:** Open folder as vault → choose this folder.
3. **Double-click `Setup/1 Connect Claude Code.command`.** If macOS says it can't check the script for malware, open **System Settings → Privacy & Security**, scroll down and click **Open Anyway** (only needed once per script). It:
   - backs up your existing Claude Code settings first,
   - fills in this vault's location in the notes,
   - copies any memories Claude Code already saved into `Memory/_Import/`,
   - points Claude Code's memory at this vault and lets every project read and write it,
   - makes your global `~/.claude/CLAUDE.md` load this vault's rules,
   - turns the vault into a local git repository (a backup).
4. **Double-click `Setup/2 Test Claude Code.command`.** It asks Claude Code which rules and memory it loaded, and saves the answer to `Setup/test-result.txt`.

## First things to ask Claude
- "Interview me and fill in About Me."
- "Add my <name> project to the vault." (repeat for each project)
- "Merge the memories in Memory/_Import into the vault memory." (only if the setup found any)
- "Turn what we just did into a job." (after any task you'll repeat)

## How it works day to day
- Start Claude Code in any project folder and give it a job in plain words: "ship a code change: add dark mode".
- Claude reads the job, the project note and recent daily notes, does the work, and logs it in `Daily/`.
- Everything it learns about you goes into `Memory/`. Everything about a project goes into its note in `Projects/`.

## Undo
- The connect script saves your old settings in `~/.claude/backup-before-vault-<date>/`. Copy them back to undo.
- Remove the vault line from `~/.claude/CLAUDE.md` to stop loading its rules.

## Troubleshooting
- **"Apple could not verify… is free of malware":** that's macOS being careful with downloaded scripts. System Settings → Privacy & Security → **Open Anyway**. You can read every script first; they're plain text.
- **"claude isn't installed or isn't on PATH":** install Claude Code, open a new Terminal window, run the script again.
- **"Not logged in":** run `claude` once in Terminal and sign in, then rerun the test.
- **The rules don't load:** in Claude Code, run `/memory` and check the vault's `CLAUDE.md` is listed. Paths with spaces need a backslash before each space in the import line; the script does this for you.
