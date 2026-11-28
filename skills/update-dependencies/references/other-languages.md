# Other languages

Each section follows the same pattern as Ruby and JS: list outdated, update within the major, read changelogs, adapt, test, commit; then majors one at a time. Run the commands from the directory that holds the manifest.

## Contents
- Go
- Python
- Rust
- Elixir, Java/Kotlin, .NET, PHP

## Go

```bash
go list -m -u all                 # modules with updates, in [brackets]
go get -u ./...                   # minor/patch for direct and indirect deps
go get -u=patch ./...             # patch only
go mod tidy
go test -race ./... && go vet ./...
```

A Go major is a different import path (`example.com/mod/v2`). Moving to it means `go get example.com/mod/v2@latest` and rewriting every import, so treat it as a major with a full read of the release notes.

`go.mod`'s `go` directive (minimum language version) and optional `toolchain` line are runtime pins. Update them in step 6 with the other Go pins (`mise.toml`, `.tool-versions`, Dockerfile `golang:` images, CI `go-version`). See runtimes.md. A module with no `require` lines has nothing to update except that directive.

## Python

| Files | Tool | Outdated | Update within constraints | Raise constraints |
|---|---|---|---|---|
| `uv.lock` | uv | `uv tree --outdated --depth 1` | `uv lock --upgrade` | edit `pyproject.toml`, then `uv lock` |
| `poetry.lock` | Poetry | `poetry show --outdated --top-level` | `poetry update` | `poetry add <pkg>@latest` |
| `requirements*.txt` | pip | `pip list --outdated` (in the project venv) | edit pins | edit pins |
| `requirements.in` + `.txt` | pip-tools | — | `pip-compile --upgrade` | edit `.in` |

Use the tool's own sync command (`uv sync`, `poetry install`) before running tests (`pytest`, or what CI runs). `requires-python` in `pyproject.toml` and `.python-version` are runtime pins (see runtimes.md).

## Rust

```bash
cargo update                      # within Cargo.toml requirements
cargo install cargo-edit          # if not present, for:
cargo upgrade --incompatible      # raise requirements across majors
cargo test && cargo clippy
```

`rust-toolchain.toml` and `rust-version` in Cargo.toml are runtime pins.

## Elixir, Java/Kotlin, .NET, PHP

- Elixir: `mix hex.outdated`, `mix deps.update --all`, `mix test`.
- Gradle: the `gradle-versions-plugin` if configured (`./gradlew dependencyUpdates`), otherwise read `libs.versions.toml` / build files and check Maven Central. Update the wrapper with `./gradlew wrapper --gradle-version <v>`.
- Maven: `mvn versions:display-dependency-updates`.
- .NET: `dotnet list package --outdated`, then `dotnet add package <name>` per package.
- PHP: `composer outdated --direct`, `composer update`, `composer require <pkg>:^<major>`.

If the toolchain for an ecosystem isn't installed and isn't available through the repo's version manager, report the manifest as not updated rather than guessing at versions by hand.
