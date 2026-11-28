# Ruby and Rails

## Contents
- Bundler basics
- Cooldown
- Pins
- Reading changelogs
- Patch/minor update
- Majors
- Git-sourced and private gems
- Rails upgrade
- load_defaults

## Bundler basics

```bash
bundle outdated                 # everything, including transitive gems
bundle outdated --only-explicit # just what the Gemfile names
bundle update --bundler         # Bundler itself; commit with the gem update
```

`bundle outdated` shows `Current`, `Latest`, and `Requested`. When `Requested` is a pin like `~> 6.0.1`, the Gemfile is what holds the gem back. When it's `>= 0` but the gem still won't move, another gem caps it. Find out which with `bundle exec gem dependency <gem> --reverse-dependencies` or by reading `Gemfile.lock`. Report capped gems; don't fight them.

## Cooldown

`source "https://rubygems.org", cooldown: 3` in the Gemfile tells Bundler to ignore releases younger than 3 days. `bundle outdated` reports these as `3.3.2 (cooldown 3d, 3.3.1 out of cooldown)`. Bundler applies the cooldown automatically. Don't pass flags or edit the Gemfile to get around it. List the held-back releases in the PR's "Not included".

Tools that check "is this the latest version?" (for example `brakeman --ensure-latest`) can fail during a cooldown. Report that conflict instead of bypassing the cooldown.

## Pins

```bash
git log -S '"~> 6.0.1"' --format='%h %ad %s' --date=short -- Gemfile
```

Read the commit and any linked issue. If the bug or incompatibility the pin guarded against is fixed in a released version, loosen the pin to the conventional form (`~> 6.1`) and cite the fix in the PR. If the reason still applies, keep the pin and say why.

For a major beyond a pessimistic pin, edit the Gemfile requirement first, then `bundle update <gem>`.

## Reading changelogs

After a gem is installed, its changelog is usually on disk:

```bash
ls "$(bundle info <gem> --path)"   # CHANGELOG.md, CHANGES.md, History.md, NEWS.md
```

If it's not there, use the RubyGems metadata:

```bash
curl -s https://rubygems.org/api/v1/gems/<gem>.json | ruby -rjson -e 'j=JSON.parse(STDIN.read); puts j.values_at("changelog_uri","source_code_uri","homepage_uri").compact'
gh release list -R <owner>/<repo> --limit 30
gh release view <tag> -R <owner>/<repo>
gh api repos/<owner>/<repo>/contents/CHANGELOG.md --jq .content | base64 -d
```

Read every entry between the old and new versions. For majors, also look for an `UPGRADING.md`, a migration guide in the docs, or a pinned GitHub issue or discussion about the release.

`scripts/lockfile_diff.rb <old-rev> <new-rev>` lists every gem that moved, with its bump type and changelog URL. Run it after the update to make sure nothing escaped your reading.

## Patch/minor update

```bash
bundle update --minor --strict   # nothing crosses a major, including transitive gems
```

Check `bundle update --help` if your Bundler version wants `--all` with no gem names. Then `bundle outdated` again: what remains are majors, cooldown holds, and capped gems.

## Majors

```bash
bundle update <gem>             # after loosening the Gemfile requirement, if needed
bundle update <gem> --conservative  # move only this gem, not its shared dependencies
```

Grep for the gem's constants, methods, config options, and `require` paths, including in `config/initializers`, `lib/`, `test/` or `spec/` stubs, and `config/*.yml`. Check for monkey patches (`prepend`, `class_eval`, reopened classes) and remove them if upstream fixed the underlying issue.

A gem that wraps an HTTP API often changes endpoints or response shapes in a major. WebMock/VCR stubs then keep tests green while production breaks. Update the stubs to the new wire format the gem actually sends.

## Git-sourced and private gems

For `gem "x", github: "owner/repo"` (optionally with `branch:`, `tag:`, or `ref:`):
- With `branch:` or no ref, `bundle update x` moves to the branch head. Read the commits between the locked revision and the new one (`gh api repos/owner/repo/compare/<old>...<new>`).
- With `tag:` or `ref:`, check for newer tags (`git ls-remote --tags https://github.com/owner/repo`) and update the Gemfile if one exists.

For private gem servers, use the configured credentials. If `bundle outdated` can't reach the source, report it and continue with the rest.

## Rails upgrade

Do this when a newer Rails minor or major is available, after other gems are current.

1. Read the upgrade guide section for every version you cross: https://guides.rubyonrails.org/upgrading_ruby_on_rails.html. Also read the release notes for each version.
2. Update the requirement in the Gemfile (`gem "rails", "~> 8.2.0"`) and run `bundle update rails`. Other Rails-family gems may need to move with it.
3. Run the updater, accept every overwrite, then reconcile:

   ```bash
   yes a | bin/rails app:update   # 'a' = overwrite all
   git status
   git diff
   ```

   Go file by file. The generator's version shows what a new app would have. The repo's old version holds customizations that matter. Keep the new framework structure and re-apply the app's customizations (custom middleware, CSP rules, logging, hosts, credentials usage). Restore files that the app deliberately diverges on (`git checkout -- <file>`), and delete generated files the app doesn't need. If unsure about a file, keep the app's version and mention it in the PR.
4. `app:update` creates `config/initializers/new_framework_defaults_X_Y.rb` with every new default commented out. Leave it for the next commit.
5. Run the suite with deprecations visible. Fix every deprecation the app triggers. Grep the test log for `DEPRECATION WARNING` and fix each source location:

   ```bash
   bin/rails test 2>&1 | grep -A2 'DEPRECATION' | sort | uniq -c | sort -rn
   ```

6. Commit: "Upgrade Rails to X.Y".

## load_defaults

Do this whenever `config.load_defaults` in `config/application.rb` is behind the Rails major.minor. It applies even if Rails itself didn't move in this run. If `new_framework_defaults_X_Y.rb` doesn't exist, generate it with `bin/rails app:update` (keep only that file) or write it from the upgrade guide's list of defaults for that version.

1. Uncomment one setting at a time in `new_framework_defaults_X_Y.rb` and run the suite. Read what each setting changes in the configuring guide (https://guides.rubyonrails.org/configuring.html). Some settings (cookie formats, message serializers, cache formats) affect data already in production. The file's comments say when a setting needs a two-step rollout. Leave those for a follow-up and note them in the PR.
2. When every setting is enabled (or deliberately held), set `config.load_defaults X.Y`, delete `new_framework_defaults_X_Y.rb`, and move any held setting into `config/application.rb` as an explicit override with a comment explaining why:

   ```ruby
   config.load_defaults 8.1
   # Kept at the 8.0 behavior until existing cookies have rotated; see PR #123.
   config.action_dispatch.cookies_serializer = :json
   ```

3. Run the full suite again, then commit: "Load Rails X.Y defaults".

If several versions are behind (`load_defaults 7.1` on Rails 8.1), go one version at a time (7.2, then 8.0, then 8.1), each its own commit.
