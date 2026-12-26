# Agent skills

Personal agent skills.

## Install

```bash
git clone git@github.com:justinko/agents.git
cd agents
./install.sh
```

`install.sh` links each skill directory into `~/.agents/skills/` for Codex and `~/.claude/skills/` for Claude Code. Each link includes the skill’s scripts and references. Run `git pull --ff-only` to update your checkout, then rerun `./install.sh` to link any new skills.

If you already cloned this repo into `~/.agents`, run the update and install commands from that checkout. Codex reads its `skills/` directory directly.

Set `CODEX_SKILLS_DIR` or `CLAUDE_SKILLS_DIR` to choose a different destination for either agent. Rerunning the installer recognizes existing links and reports paths that conflict with another installation. If the installer creates the Claude Code skills directory, restart Claude Code so it picks it up.

## Skills

### marketing-copy

Research and improve a product's marketing copy. It checks what the product does, finds firsthand accounts from the intended audience, and compares alternatives. By default it recommends a headline, supporting copy, calls to action, and a rewrite plan with sources. Ask it to implement the rewrite to apply the changes and verify the rendered pages.

Invoke with `$marketing-copy` in Codex or `/marketing-copy` in Claude Code. It also applies automatically to requests for stronger marketing copy or positioning.

### pr-comment-triage

Triages review feedback on a pull request — human comments, bot findings, and failing CI raised in the discussion — verifies each claim against the actual code, and produces an ordered plan of the changes worth making. Replies on GitHub to every item it accepts, defers, or dismisses.

Invoke with `$pr-comment-triage` in Codex or `/pr-comment-triage` in Claude Code.

### pr-media

Capture annotated screenshots and short interaction videos for a UI pull request. The skill reads the application's `docs/pr-media.md` when present, uses the [shared capture CLI](https://github.com/justinko/pr-media), and checks the result before attaching it to an authorized PR. Local-only requests return files and captions.

Invoke with `$pr-media` in Codex or `/pr-media` in Claude Code. It also applies automatically when preparing or updating UI pull requests.

### ui-polish

Inspect and refine an existing app's visual hierarchy, spacing, and surfaces while preserving its brand. By default it audits the running app across screen sizes and supported themes, applies targeted changes, then checks the result with tests, linters, and screenshots. Name a screen to narrow the pass or ask for an audit only to get recommendations before editing.

Invoke with `$ui-polish` in Codex or `/ui-polish` in Claude Code. It also applies automatically to requests for UI audits and visual polish.

### update-dependencies

Updates every updateable dependency in a repository: language packages (gems, npm/yarn/pnpm/bun, importmap pins, Go modules, Python, Cargo), language runtimes, GitHub Actions, Docker images, deploy accessories, and tool versions. It reads each changelog and adapts the app's code instead of only bumping versions. Patch/minor updates go in bulk and each major gets its own commit. Rails upgrades include `app:update` and flipping `load_defaults`. It respects cooldowns, skips directories the repo deliberately freezes, keeps the test suite green, then pushes a branch and opens a PR that explains every change and everything held back.

Invoke with `$update-dependencies` in Codex or `/update-dependencies` in Claude Code.
