---
name: update-dependencies
description: Updates every updateable dependency in a repository, including language packages (gems, npm/yarn/pnpm/bun, importmap pins, Go modules, Python, Cargo), language runtimes (Ruby, Node, Go, Python), and infrastructure versions (GitHub Actions, Docker base images, Kamal accessories, mise/asdf tools, Brewfile). Reads each changelog and adapts application code to match instead of only bumping versions. Handles patch/minor updates in bulk and each major on its own, does full Rails upgrades including load_defaults, keeps the test suite green, then pushes a branch and opens a PR that explains every change. Use when the user asks to update, upgrade, or bump dependencies, gems, packages, or runtimes.
disable-model-invocation: true
---

# Update Dependencies

Bring every dependency in the repo current, and leave the code working the way the new versions expect. Bumping a version is the easy part. The real work is reading what changed between the old version and the new one, then finding the places in this codebase that the change touches.

The finished PR should let a reviewer see, for each dependency that mattered, what changed upstream and what the app did about it. Dependencies that were held back should be listed with the reason.

## Scope

- **Do** update everything you find: language packages, runtimes, CI actions, container images, deploy accessories, and tool versions. See the ecosystem references below.
- **Do** change application code wherever a new version calls for it. That includes fixing breakages, replacing deprecated APIs, removing workarounds that upstream has fixed, and loosening pins whose reason no longer applies.
- **Do not** edit directories the repo deliberately freezes (versioned templates, vendored snapshots, fixtures). Report them instead (see step 2).
- **Do not** make behavior-changing refactors just because a new version makes them possible. List them under "Not included" as follow-ups.
- **Do not** override a cooldown. If the repo delays new releases (Bundler `cooldown:`, npm `min-release-age`, pnpm `minimumReleaseAge`, Renovate/Dependabot settings), it chose to.

## Workflow

Copy this checklist and track progress:

```
- [ ] 1. Preflight: clean tree, read conventions, baseline green, create branch
- [ ] 2. Inventory every manifest; decide what's frozen
- [ ] 3. Patch/minor updates, one commit per ecosystem
- [ ] 4. Majors, one commit each
- [ ] 5. Framework upgrade (Rails: app:update, then load_defaults)
- [ ] 6. Runtimes, one commit each
- [ ] 7. Infrastructure (Actions, images, deploy, tooling)
- [ ] 8. Final verification
- [ ] 9. Push and open the PR
```

### 1. Preflight

```bash
git status --porcelain
git fetch origin
git rev-parse --abbrev-ref HEAD
gh repo view --json defaultBranchRef --jq .defaultBranchRef.name
```

Stop and tell the user if the working tree is dirty, if you aren't on the default branch, or if the default branch is behind its remote. A dependency PR mixed with unrelated work is hard to review and hard to revert. Don't stash, reset, or pull on the user's behalf.

Read the repo's conventions before changing anything: `AGENTS.md`, `CLAUDE.md`, `README.md`, `CONTRIBUTING.md`, and any docs that describe how dependencies or templates are maintained. Code adaptations should follow the repo's style, not yours.

Find the verification commands. Look at `bin/ci`, `config/ci.rb`, `.github/workflows/*`, `Makefile`, `package.json` scripts, and `bin/`. Typical ones are the test suite, the linter (`bin/rubocop`), security scanners (`bin/brakeman`, `bin/bundler-audit`, `bin/importmap audit`, `npm audit`), and the tests of any sub-projects (`go test ./...` in a Go module, `npm test` in a JS package).

Run them all once and record the results. Then sort any failures:

- **Staleness failures are expected; keep going.** These are checks that fail only because dependencies are out of date: security advisories from `bundler-audit`, `npm audit`, or `bin/importmap audit`; a runtime CVE flagged by Brakeman; or a "not the latest version" check like `brakeman --ensure-latest`. This update is what fixes them. Note each one, and make sure it passes by step 8. If a cooldown keeps one from passing (the latest release is too new to install), explain that in the PR instead of bypassing the cooldown.
- **Test, lint, or build failures: stop and report.** If the suite is already red, every later failure would be ambiguous, and fixing pre-existing breakage doesn't belong in a dependency PR.
- **Environmental failures: ask.** If a failure is clearly about this machine (a system test needing a browser that isn't installed, a missing service, a connection limit), say so and get the user's go-ahead to proceed without that check.

Create the branch: `git checkout -b update-dependencies-$(date +%Y-%m-%d)`.

### 2. Inventory

```bash
bash <skill-dir>/scripts/find_manifests.sh
```

This lists every manifest and version pin in the repo by ecosystem, and flags paths that look intentionally frozen. For each flagged path, look for documentation that settles it. For example, a README that says "starter revisions are immutable; generate v2 instead", or fixtures used as test input. Frozen means you don't touch it. List it under "Not included" with the doc that says so. If a flagged path has no documentation either way and is plainly part of the running app, it's not frozen.

Then, per ecosystem, list what's outdated and why anything is held back. Read the matching reference before running its commands:

| Found | Read |
|---|---|
| `Gemfile`, `*.gemspec`, Rails | [references/ruby.md](references/ruby.md) |
| `package.json`, `config/importmap.rb` | [references/javascript.md](references/javascript.md) |
| `go.mod`, `pyproject.toml`, `requirements*.txt`, `Cargo.toml`, others | [references/other-languages.md](references/other-languages.md) |
| `.ruby-version`, `.node-version`, `.tool-versions`, `mise.toml`, runtime `ARG`s | [references/runtimes.md](references/runtimes.md) |
| `.github/workflows`, `Dockerfile`, `config/deploy.yml`, compose, `Brewfile` | [references/infra.md](references/infra.md) |

For every pin that holds something back (`~> 6.0.1`, `"<3"`, an exact version), find out why it exists before you change it. Check for an inline comment, `git log -S '<pin text>' -- <manifest>`, and a linked issue. Loosen it if the reason is gone, and say so in the PR. Keep it if the reason still applies, and report that too.

### 3. Patch/minor updates, one commit per ecosystem

Update everything within its current major. Then, before committing, **read the changelog for every package that moved**, not just the ones you expect to matter. Patch and minor releases regularly deprecate APIs, change defaults, and fix bugs the app was working around. For each entry that could touch this app:

1. Grep the codebase for the affected API, option, or behavior.
2. If the app uses it, adapt the code: swap a deprecated call for its replacement, or remove a workaround for a now-fixed bug (look for comments citing upstream issues, monkey patches in `config/initializers` or `lib/`, and `rescue`s for errors upstream no longer raises).
3. Update test doubles and stubs that model the dependency's old behavior. A stub that still returns the old shape hides the very breakage you're looking for.

Run the relevant tests and fix what fails. Watch for new deprecation warnings in the test output; they're the changelog's way of telling you what to change next. Commit each ecosystem separately (gems, JS packages, Go modules, and so on) so a reviewer or a `git revert` can treat them independently.

### 4. Majors, one commit each

Take majors one at a time, lowest risk first. Leave the app framework (Rails, Next.js) for step 5. For each one:

1. Read the changelog **and** the upgrade or migration guide for every major you cross (5 → 7 means reading both 6 and 7).
2. List each breaking change, then grep for every usage it touches. Be thorough. The bug a major update ships is usually the call site nobody grepped for, like a `rescue NoMethodError` that silently swallows a changed return type.
3. Make the adaptations, update test doubles, and run the full suite (not just the obviously related tests).
4. Commit with a message that names the major and summarizes the adaptations.

If you can't get a major green with a change that belongs in a dependency PR, revert it (`git checkout <last-good-commit> -- <manifest> <lockfile>` and any code you touched), reinstall, and confirm green again. Then record what blocked it for the PR. Shipping red to get a version number is never the right trade.

### 5. Framework upgrade

For Rails, follow the "Rails upgrade" section of [references/ruby.md](references/ruby.md). It covers moving the version, `bin/rails app:update` and reconciling its diffs, fixing deprecations, and then flipping `config.load_defaults` one setting at a time. The version bump with `app:update` and the `load_defaults` flip are two separate commits.

For other frameworks, the same shape applies: official upgrade guide, generator or codemod if there is one, then reconcile the output by hand.

### 6. Runtimes, one commit each

Do runtimes after packages are current, because the newest package versions have the best support for the newest runtime. Follow [references/runtimes.md](references/runtimes.md). Runtimes are pinned in many places at once (version files, Dockerfiles, CI, deploy config, Gemfile `ruby`, `engines`). A runtime bump that misses one of them leaves CI or production on a different version than development, which is worse than not bumping at all. Install the new version locally and run the full suite on it before committing.

### 7. Infrastructure

Follow [references/infra.md](references/infra.md) for GitHub Actions, Docker base images, deploy accessories, and tooling (Brewfile, mise tools). Stateful services (Postgres, MySQL, Redis, Elasticsearch images) get patch/minor bumps only. A major needs a data migration on the server that a PR can't perform, so report it instead.

### 8. Final verification

Re-run every command from the baseline, on the final commit. Every one must pass (or match an environmental exception the user accepted in step 1). Then diff the lockfiles against the default branch to build the PR summary. For gems:

```bash
ruby <skill-dir>/scripts/lockfile_diff.rb origin/<default-branch> HEAD
```

### 9. Push and open the PR

Confirm you're on the update branch, then `git push -u origin HEAD`. Use no flags beyond that. Open the PR with `gh pr create`, using this body structure (modeled on a real dependency PR that reviewers found easy to follow):

```markdown
## Summary
- Runtime and framework moves first (Ruby 4.0.5 → 4.0.10, Rails 8.1.3 → 8.1.4.1), then "every other gem/package updated as far as <cooldown> allows".
- Major bumps, listed by name and new version.
- Pins loosened or tightened, with the reason (link the upstream issue).

## Code changes
**<dependency> <new major>**
- What changed upstream, in one line, and what the app now does about it.
- Call out any change that fixed a latent bug (e.g. a rescue that would have swallowed the new error).

<dependency> and <dependency> needed no code changes.

## Not included
- Releases still inside the cooldown: <names>.
- Capped by a dependent: <name> (held by <dependent>).
- Reverted: <name> <version>, with what blocked it.
- Frozen: <path>, per <doc>.
- Follow-ups that change behavior: <idea>, and why it belongs in its own PR.

## Test plan
- [x] <each verification command> (with counts, e.g. "604 runs, 0 failures")
- [ ] <anything that needs a human after deploy, e.g. smoke-test third-party API calls>
```

Group "Code changes" by dependency, and say *why* each change was needed, not just what the diff does. The reviewer can already see the diff. If nothing needed code changes, say so in one line.

End commit messages and the PR body with whatever attribution lines your session's instructions specify. Report the PR URL when done.

## Commits

- Stage only the paths you changed (`git add <path>`), never `git add -A`.
- Suggested order: patch/minor per ecosystem → each major → framework → `load_defaults` → each runtime → infrastructure. Each commit should leave the suite green, so any one can be reverted on its own.
- Subjects name what moved and what was adapted: "Update ruby_llm to 2.2 and read structured output from .parsed".

## Guardrails

- Never force-push, push to the default branch, merge, or close the PR.
- Never override a cooldown or edit a frozen path.
- Never leave the suite red. Revert the dependency and report it instead.
- If something needs the user's call (a major that would require a product decision, a runtime major that infra must provision first, or a red baseline), stop and ask rather than guessing.
- If nothing is outdated, say so in one line and don't open a PR.
