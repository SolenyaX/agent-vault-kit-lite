# CLAUDE.md: how we operate

This Obsidian vault is my agent's long-term memory and the single source of truth for what it knows about me, my projects and how to do my recurring work. It lives at `{{VAULT_PATH}}`. The setup script imports this file from `~/.claude/CLAUDE.md`, so these rules apply in every Claude Code session, in any project folder.

## Start of every session
1. Read [[MEMORY]] (`Memory/MEMORY.md`), the index of what you remember about me.
2. Skim the **Index** at the top of the last 2 daily notes in `Daily/` to see recent work (by you or another session/agent).
3. If the task belongs to a project, read its master note in `Projects/` first and follow its links.
4. If the task matches a job in [[Jobs]] (`Jobs/Jobs.md`), read that job note and follow its steps in order.

## How the vault is organized
- `Home.md`: master note for the whole vault. Links every folder's master note.
- **Master notes:** every folder has one note that is the overview of that folder and wiki-links every other note in it (`Projects/Projects.md`, `Jobs/Jobs.md`, `Memory/MEMORY.md`, and `<Topic>/<Topic>.md` for topic folders). Reading a master note and following its links is how you load full context.
- `Projects/`: one master note per active project (status, where it lives, decisions, links to every related note).
- `Jobs/`: one step-by-step procedure (SOP) per recurring job.
- `Daily/`: daily logs, written by you. One file per day: `Daily/YYYY-MM-DD.md`.
- `Memory/`: your auto memory (see below).
- `Templates/`: Obsidian templates. Don't put notes here.
- `Setup/`: setup scripts and the start guide. Don't edit unless asked.

## Memory lives in the vault
- Your auto memory directory is set to `{{VAULT_PATH}}/Memory` (`autoMemoryDirectory` in `~/.claude/settings.json`). All projects share it.
- `MEMORY.md` is the index: **one line per memory**, each a wiki link plus a few words, grouped under headers. Keep it under 150 lines.
- Memory topic files get plain Title Case names that say what they hold (`Coding Preferences.md`, not `feedback_testing.md`). Each starts with frontmatter (`tags: [memory]`, `updated:`).
- Project facts go in the project's master note in `Projects/`, not in a memory file. Memory is for things about me and how I like to work that apply across projects.

## Anti-bloat rules (most important)
- **Only create a new note if it's absolutely necessary.** First search the vault for a note on the topic (`grep -ril "<keyword>" "{{VAULT_PATH}}" --include=*.md`); if one exists, **append to it or edit it**.
- One note per topic. Never make "v2", "notes 2" or "(copy)" notes. If you find two notes on the same thing, tell me and offer to merge them.
- Update facts in place (with "(previously X)" when history matters) instead of adding lines that contradict each other.
- Don't paste long raw output, transcripts or logs into notes. Summarize, and link to the file on disk.
- Keep this file under 200 lines.

## Writing notes
- Use Obsidian wiki links (`[[Note Name]]`); keep note names unique across the vault. Link every new note from its folder's master note.
- Frontmatter: `tags`, `created: YYYY-MM-DD`, and `up:` pointing to the master note as a wiki link.
- Plain, clear English. Short sections, tables for comparisons, a `## Sources` list for anything researched, and a "researched YYYY-MM-DD" line for facts that go stale.
- Research I ask for always gets saved to the vault, without asking each time.

## Daily notes (log as you go)
- At the end of every session, and right after anything big (a feature shipped, a decision, a fix), append to today's daily note. Create it from `Templates/Daily Note.md` if it's missing.
- **Index at the top:** one bullet per item, `HH:MM [project/job] what happened` with links. Then a `## Details` section with one `### HH:MM title` block per item (what, why, files touched, decisions, follow-ups).
- Always say which session or project the entry came from, so other sessions and agents can see who did what.
- To find past work, scan the indexes of daily notes first, then open the matching note.

## Several agents and sessions
- More than one session (and other agents) may work at once. Before changing a project, check today's daily note for work in progress on it, and log what you're doing.
- Never overwrite a note another session changed; re-read it, then edit.

## Safety
- Never put passwords, API keys or tokens in the vault. Note *where* they're stored instead (e.g. "in macOS Keychain as X").
- Ask before deleting notes or moving folders.
- If the vault is a git repo, commit at the end of a session (`git add -A && git commit -m "..."`, then `git push` if a remote is set).
