# Runtimes

A runtime version is usually pinned in several places at once. A bump is only complete when every place agrees. Otherwise development, CI, and production quietly run different versions.

## Contents
- Where runtimes are pinned
- Finding the latest version
- Doing the bump
- Majors

## Where runtimes are pinned

Search the whole repo for the current version string. That finds pins this list misses:

```bash
git grep -n -F '4.0.5'            # the current version, e.g. Ruby
```

| Runtime | Common locations |
|---|---|
| Ruby | `.ruby-version`, Gemfile `ruby "x"` or `ruby file: ".ruby-version"`, `Gemfile.lock` `RUBY VERSION`, `.tool-versions`, `mise.toml`, Dockerfile `ARG RUBY_VERSION` / `FROM ruby:`, `config/deploy.yml` (Kamal builder args), CI `ruby-version:`, README setup instructions |
| Node | `.node-version`, `.nvmrc`, `package.json` `engines.node` and `volta`, `.tool-versions`, `mise.toml`, Dockerfile `ARG NODE_VERSION` / `FROM node:`, CI `node-version:` |
| Go | `go.mod` `go` and `toolchain` directives, `mise.toml`, `.tool-versions`, Dockerfile `FROM golang:`, CI `go-version:` |
| Python | `.python-version`, `pyproject.toml` `requires-python`, `mise.toml`, `.tool-versions`, Dockerfile `FROM python:`, CI `python-version:` |

`engines` and `requires-python` are minimums for consumers, not pins. Raise them only when the code starts depending on the newer version. Exact pins (`.node-version`, Dockerfile, CI) move to the new version.

CI that reads a version file (`node-version-file: .node-version`, `ruby/setup-ruby` reading `.ruby-version`) needs no change of its own.

## Finding the latest version

```bash
mise latest ruby && mise latest node && mise latest go && mise latest python
```

Without mise, use the official source: https://www.ruby-lang.org/en/downloads/releases/, https://nodejs.org/dist/index.json (prefer the newest LTS for apps unless the repo already tracks Current), https://go.dev/dl/?mode=json, and https://www.python.org/downloads/.

Check that the Docker image for the new version exists before bumping a Dockerfile:

```bash
docker manifest inspect docker.io/library/ruby:4.0.10-slim >/dev/null && echo ok
```

If you can't confirm it, check the tag list on Docker Hub (`https://hub.docker.com/v2/repositories/library/ruby/tags?name=4.0.10`).

## Doing the bump

1. Install the new version with the repo's version manager (`mise install`, `asdf install`, `rbenv install`). If none is available and you can't install it, stop and report. Don't bump a version you can't test.
2. Update every location in one commit.
3. Reinstall dependencies on the new runtime (`bundle install`, `npm ci`). Native extensions must be rebuilt.
4. Run the full suite. Check for new runtime deprecation warnings (Ruby prints them with `RUBYOPT=-W:deprecated`).
5. Commit: "Update Ruby to 4.0.10".

## Majors

A runtime major (Ruby 4 → 5, Node 24 → 26, Python 3.13 → 3.14) follows the same steps, with the release notes read for breaking changes. Stop and ask before bumping if:
- The deploy target provisions the runtime outside the repo (a managed platform, a shared base image another team owns), since the PR can't make production match.
- A dependency doesn't support the new version yet. Report what blocks it instead.
