# agents

Skills shared by every agent that reads `~/.agents/skills/` (Codex, Cursor,
OpenCode and others), stowed like any other package. Stow skips this README.

## Adding a skill

1. Fetch it into a staging directory, outside the real home:

   ```sh
   byte4work-skill-fetch <owner/repo[@ref]> [skill...]
   ```

   It prints the files to review (`[exec]` marks executables) and fails when
   it finds hidden or bidi Unicode characters.

2. Read `SKILL.md` and every script before going on.

3. Copy it here, and link it for Claude Code, which reads `~/.claude/skills/`:

   ```sh
   cp -r <staging>/<name> modules/agents/.agents/skills/
   ln -s ../../../agents/.agents/skills/<name> modules/claude/.claude/skills/<name>
   ```

   The link target is relative to the link's place in this repo, not to
   `~/.claude/skills/`: stow links `~/.claude/skills/<name>` to the repo link,
   which then resolves inside the repo.

4. Restow both packages and commit; the pre-commit hook checks the files again.

Skills that use Claude-only frontmatter (`hooks`, `disable-model-invocation`)
go straight into `modules/claude/.claude/skills/` instead.

Updating is the same as adding: fetch again, compare with `diff -r`, copy.
