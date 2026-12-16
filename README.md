# Clona CLI

Command-line interface for [Clona](https://clonahq.com): isolated Linux sandboxes, multi-service
`clona.toml` stacks, Git worktrees, live snapshots, instant forks, SSH and VNC access, and MCP tools.

- Website: https://clonahq.com
- CLI reference: https://clonahq.com/docs/cli-reference
- Releases: https://github.com/clonahq/clona-cli/releases

## Install

Prebuilt binaries are published on the [Releases](https://github.com/clonahq/clona-cli/releases) page
for macOS and Linux (`arm64` and `amd64`).

Homebrew:

```bash
brew install clonahq/tap/clona
```

Or with the install script of the latest release (SHA-256 checksums verified):

```bash
curl -fsSL https://github.com/clonahq/clona-cli/releases/latest/download/install.sh | sh
curl -fsSL https://github.com/clonahq/clona-cli/releases/latest/download/install.sh | sh -s -- --version v0.1.0 --prefix "$HOME/.local/bin"
```

The macOS binaries are signed with an Apple Developer ID certificate and notarized by Apple. Each
release lists the SHA-256 of every archive in `checksums.txt`.

## Quick start

```bash
export CLONA_API_KEY="your_api_key"

clona doctor
clona create ubuntu24 --size s --name dev
clona exec sbx_01... "uname -a"
clona snapshot sbx_01... --label warm
clona fork sbx_01... --count 4
```

## Agent skill

The [Clona agent skill](https://github.com/clonahq/skill) teaches coding agents (Claude Code, Codex,
Cursor, Gemini CLI, and others) to use `clona`; install it from that repository. `clona mcp` exposes
the MCP server for the same agents.

## GitHub Action

[clonahq/clona-github-action](https://github.com/clonahq/clona-github-action) installs `clona` on a
runner and runs a CI job inside a Clona sandbox restored from a warm snapshot:

```yaml
- uses: clonahq/clona-github-action@v1
  with:
    api-key: ${{ secrets.CLONA_API_KEY }}
    run: pytest -q
```

## License

The `install.sh` script is licensed under [MIT](LICENSE). The prebuilt `clona` CLI binaries attached
to the releases are proprietary software copyright Joam Intelligence, LLC, all rights reserved, and are
provided under the [Clona Terms of Service](https://clonahq.com/terms-of-service).
