# JavaScript

## Contents
- Package manager detection
- Cooldown
- Patch/minor update
- Majors
- Git and tarball dependencies
- Workspaces and nested packages
- Importmap pins
- Reading changelogs

## Package manager detection

Use the lockfile next to each `package.json`, and the `packageManager` field if present:

| Lockfile | Manager | Outdated | Install |
|---|---|---|---|
| `package-lock.json` | npm | `npm outdated` | `npm install` |
| `yarn.lock` + `.yarnrc.yml` | Yarn 2+ | `npx npm-check-updates` (Yarn 2+ has no non-interactive outdated) | `yarn install` |
| `yarn.lock` alone | Yarn 1 | `yarn outdated` | `yarn install` |
| `pnpm-lock.yaml` | pnpm | `pnpm outdated` | `pnpm install` |
| `bun.lock` / `bun.lockb` | Bun | `bun outdated` | `bun install` |

Never switch managers or regenerate a lockfile from scratch. Deleting the lockfile silently moves every transitive dependency.

## Cooldown

Look for a minimum-release-age setting: pnpm `minimumReleaseAge` (`pnpm-workspace.yaml`), Yarn `npmMinimalAgeGate` (`.yarnrc.yml`), Bun `minimumReleaseAge` (`bunfig.toml`), npm `min-release-age` (`.npmrc`), or Renovate's `minimumReleaseAge`. Respect it.

If the repo has a cooldown for one ecosystem (for example Bundler's `cooldown: 3`) but none for JS, apply the same window to JS updates with `npm-check-updates --cooldown <days>`. If your ncu version lacks that flag, check publish dates with `npm view <pkg> time --json` and hold back anything younger than the window. Mention this in the PR. The repo is clearly guarding against freshly published packages, and that risk is at least as high on npm.

## Patch/minor update

`npm-check-updates` works for every manager and updates `package.json` ranges as well as the lockfile:

```bash
npx npm-check-updates --target minor -u   # add --cooldown N if applicable
<manager> install
npx npm-check-updates --target latest     # what's left: majors to do one at a time
```

Then run the package's `test` script, the app's JS tests, and the Rails system tests if the package is used in the browser. Run the build (`npm run build`) if there is one.

## Majors

```bash
npx npm-check-updates --target latest -u --filter <pkg>
<manager> install
```

Read the release notes for every major crossed. Grep `app/javascript`, `app/frontend`, `src`, and config files (`vite.config.*`, `esbuild`, `tailwind.config.*`, `postcss.config.*`, `tsconfig.json`, `.eslintrc*`, `eslint.config.*`) for the APIs and options that changed. Config-file format changes (ESLint flat config, Tailwind 4's CSS config) are majors where the code change matters more than the bump.

Packages that ship types (`@types/*`) should move with the package they describe.

## Git and tarball dependencies

`"pr-media": "github:owner/repo#v0.1.0"` pins a tag, and `npm outdated` won't report a newer one. Check by hand:

```bash
git ls-remote --tags https://github.com/owner/repo | awk -F/ '{print $3}' | grep -v '\^{}' | sort -V | tail -5
```

If a newer tag exists, update the ref, run `<manager> install`, and read the commits between the tags (`gh api repos/owner/repo/compare/v0.1.0...v0.2.0 --jq '.commits[].commit.message'`). A branch ref (`#main`) moves with `<manager> update <pkg>`.

## Workspaces and nested packages

Run updates in each package directory the inventory found, unless it's frozen. In a workspace (`workspaces` in package.json, `pnpm-workspace.yaml`), update from the root so the single lockfile stays consistent.

## Importmap pins

`config/importmap.rb` pins vendored files in `vendor/javascript/`. The version lives in a trailing comment:

```ruby
pin "local-time" # @3.0.3
pin "@appsignal/browser", to: "@appsignal--browser.js" # @1.0.0-beta.9
```

```bash
bin/importmap outdated                  # pins with a newer release
bin/importmap update                    # re-pins and re-downloads every outdated package
bin/importmap pin <pkg>@<version>       # one package, e.g. to cross a major deliberately
bin/importmap audit
```

`bin/importmap update` replaces the file in `vendor/javascript/` and rewrites the `# @version` comment. After running it, confirm that the comment, the vendored file, and any `to:` path all agree. Then check that the app's `import` statements still match the package's exports. Pins without a version comment are local files (`pin "application"`, `pin_all_from`), so leave them alone.

A pin on a prerelease (`1.0.0-beta.9`) should move to the stable release once one exists. `outdated` may not suggest that, so check `npm view <pkg> versions --json`.

Gem-provided pins (turbo-rails, stimulus-rails) update with their gem, not with importmap.

## Reading changelogs

```bash
npm view <pkg> repository.url homepage
gh release list -R <owner>/<repo> --limit 30
gh release view <tag> -R <owner>/<repo>
```

Installed packages often include `CHANGELOG.md` in `node_modules/<pkg>/`. For monorepo packages (`@scope/pkg`), releases are usually tagged `@scope/pkg@x.y.z`.
