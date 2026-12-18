# Rules from Claude Code

Your global instructions are `~/.claude/CLAUDE.md`, written for Claude Code. Its table of rule files under `~/.claude/rules/` says each file loads when a file of that kind is touched; OpenCode does not do that. Only `coding.md` is loaded for you.

Before changing a file of a kind in that table (for example `.go`, `.rs`, `.ts`, `.vue`, `.py`, `.sh`), read the matching rule file in `~/.claude/rules/` with the read tool and follow it, together with `coding.md`. Read it again after the session is compacted.
