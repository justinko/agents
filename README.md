# Agent skills

Personal agent skills.

## Install

```bash
git clone git@github.com:justinko/agents.git ~/.agents
~/.agents/install.sh
```

`install.sh` symlinks every skill in `skills/` into `~/.claude/skills/`, where Claude Code looks for personal skills. Because each entry points back at the clone, `git pull` is all it takes to update, and edits to a `SKILL.md` are live in the current session.

The script is idempotent and refuses to overwrite anything it did not create, so an unrelated skill already sitting in `~/.claude/skills/` is left alone. Set `CLAUDE_SKILLS_DIR` to install somewhere else, such as a project's `.claude/skills/`.

The first install creates `~/.claude/skills/`; restart Claude Code so it starts watching the new directory.

## Skills

### pr-comment-triage

Triages review feedback on a pull request — human comments, bot findings, and failing CI raised in the discussion — verifies each claim against the actual code, and produces an ordered plan of the changes worth making. Replies on GitHub to every item it accepts, defers, or dismisses.

Invoke with `/pr-comment-triage`. It sets `disable-model-invocation: true`, so it only runs when you ask for it by name.

### update-dependencies

Updates every updateable dependency in a repository: language packages (gems, npm/yarn/pnpm/bun, importmap pins, Go modules, Python, Cargo), language runtimes, GitHub Actions, Docker images, deploy accessories, and tool versions. It reads each changelog and adapts the app's code instead of only bumping versions. Patch/minor updates go in bulk and each major gets its own commit. Rails upgrades include `app:update` and flipping `load_defaults`. It respects cooldowns, skips directories the repo deliberately freezes, keeps the test suite green, then pushes a branch and opens a PR that explains every change and everything held back.

Invoke with `/update-dependencies`. It sets `disable-model-invocation: true`, so it only runs when you ask for it by name.
