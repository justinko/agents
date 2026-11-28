# Infrastructure

## Contents
- GitHub Actions
- Docker images
- Deploy accessories (Kamal, compose)
- Stateful services
- Tooling (Brewfile, mise, asdf)

## GitHub Actions

Find every `uses:` in `.github/workflows/*.yml` and `.github/actions/*/action.yml`:

```bash
git grep -hn 'uses:' .github | sed 's/.*uses: *//' | sort -u
gh api repos/<owner>/<action-repo>/releases/latest --jq .tag_name
```

Keep the repo's pinning style:
- **Major tag** (`actions/checkout@v6`): move to the newest major tag (`@v7`).
- **Exact tag** (`@v6.0.2`): move to the newest exact tag.
- **SHA with a version comment** (`@<sha> # v6.0.2`): resolve the new tag to its commit (`gh api repos/<owner>/<repo>/commits/<tag> --jq .sha`) and update the SHA and comment together.
- Local actions (`./.github/actions/setup-app`) aren't versioned. Check the `uses:` lines inside them.

Read the release notes for each major. Actions majors usually change the Node runtime the action runs on, and sometimes rename or remove inputs. Grep the workflows for inputs the release notes mention. Commit all Actions bumps together unless one needs code or workflow changes beyond the version number.

You can't run CI locally. Note in the PR's test plan that the workflows run on the PR itself.

## Docker images

For each `FROM` (and `image:` in compose and CI service containers):

```bash
git grep -n -E '^FROM|image:' -- '*Dockerfile*' '*.yml' '*.yaml'
```

- Tags tied to a runtime version (`ruby:$RUBY_VERSION-slim`) move with the runtime in step 6.
- Other images move to the newest tag of the same variant (`-slim`, `-alpine`, `-noble`). Don't switch variants.
- **Digest pins** (`image:v1.65.0-noble@sha256:...`) need the tag and digest updated together. Get the digest for the new tag:

  ```bash
  docker buildx imagetools inspect <image>:<new-tag> --format '{{json .Manifest.Digest}}'
  # or: docker manifest inspect -v <image>:<new-tag>   (use the index digest, not a per-platform one)
  ```

  If you can't resolve a digest, don't update the tag alone. A stale digest silently keeps the old image. Report it instead.
- An image that matches a package version (Playwright's image and the `playwright` npm package, for example) must move together with that package.

Build the image if Docker is available (`docker build .`). If it isn't, say so in the PR's test plan.

## Deploy accessories (Kamal, compose)

`config/deploy.yml` accessories and `compose.yml` services pin images the same way as Dockerfiles. Apply the rules above. Registry-local images (`localhost:5555/...`) and images the repo builds itself are versioned by the repo, so leave them alone.

## Stateful services

Postgres, MySQL, MariaDB, Redis/Valkey, MongoDB, and Elasticsearch/OpenSearch images hold data on the server. Patch and minor bumps are routine. A **major** needs a data upgrade (`pg_upgrade`, dump and restore, reindexing) that happens outside the repo. So:
- Bump within the current major (`postgres:18` already floats within 18, so it needs nothing; `postgres:18.1` → `18.3`).
- List a newer major under "Not included" with a one-line note about what the migration involves.

## Tooling (Brewfile, mise, asdf)

- `mise.toml` / `.tool-versions`: entries for runtimes are handled in step 6. Other tools (linters, CLIs) move to `mise latest <tool>`.
- `Brewfile`: entries without versions float already, so there's nothing to commit. Versioned formulae (`postgresql@17`) follow the stateful-service rule when they mirror a production service. Otherwise, move to the newest versioned formula and update scripts that reference the old one (`bin/setup`, README).
