# dotfiles

## Prerequisites

1. Install [Homebrew — The Missing Package Manager for macOS (or Linux)](https://brew.sh/)

## Setup

```sh
brew install chezmoi
chezmoi init --apply raiota
```

`chezmoi init` asks what the machine is for (`personal` or `work`) and detects WSL by itself. The answers live in `~/.config/chezmoi/chezmoi.toml` and decide which apps and settings the machine gets. On a machine set up before this question existed, run `chezmoi init` once; until then it counts as `personal`.

On Windows, run all of this inside WSL. Only the terminal app and its settings live on the Windows side.

## Update

Run `mise run dotup` (a global mise task) on one machine. It updates the mise tools while skipping releases younger than 3 days, locks them for every platform, then commits and pushes `mise.lock` together with any uncommitted edits to the mise config. Other machines install the same versions with `chezmoi update`.

Keep mise up to date on every machine: a mise older than the lockfile format refuses to read `mise.lock`.

Homebrew and uv tools are not locked; update them on each machine:

```sh
brew upgrade
brew bundle cleanup --global --force  # uninstall what ~/.Brewfile no longer lists
uv tool install platformio            # once per machine; later `uv tool upgrade --all`
```

When an advisory hits a library that many tools bundle (e.g. Brotli, CVE-2026-111497), updating one runtime is not enough. Check the mise tools, `brew upgrade`, apps that ship their own copy (Claude Code, Electron apps), and restart long-running processes that still run the old binary.

Neovim plugins are not pinned here. lazy.nvim checks for updates every 30 days and lists them in a notification; run `:Lazy sync` on that machine when it does.

## herdr

Coding agents run in [herdr](https://herdr.dev) inside Ghostty: start or reattach with `herdr`, pick a repository with `Ctrl+A f`, and lay out editor, agent and shell with `hdl`.

On each machine, install herdr's Claude Code hook once so agent sessions resume after a herdr restart, and again after upgrading herdr:

```sh
herdr integration install claude
```

`chezmoi apply` keeps the hook entry this adds to Claude Code's `settings.json`.

## Rex (macOS)

[Rex](https://www.superlogical.com/rex) is on trial as a replacement for herdr in Ghostty. `~/.config/rex/init.lua` gives it the same keys: `Ctrl+A` is the prefix, and `Ctrl+A f` opens a repository as a session.

On each Mac, start Rex once, open the command palette (`Cmd+Shift+P`) and run `Apply Dotfiles Settings`. The font, theme and notifications live in the app, not in `init.lua`.

`chezmoi apply` installs the Rex skill and hook for Claude Code (`rex skill setup`), so agents know how to use Rex and sessions resume after a restart.

Rex does not watch its config: after `chezmoi apply`, reload it with `Ctrl+A Shift+R`.

## Claude Code

Browser work goes through `agent-browser`. The `chrome-devtools-mcp` plugin is off by default; turn it on only in a repository that needs performance traces or heap snapshots:

```sh
claude plugin install chrome-devtools-mcp@claude-plugins-official --scope local
```

Skills written by others are listed in `.chezmoiexternal.toml`, pinned to a commit. To update one, read the upstream diff, then change the commit (and the checksum, if the entry has one).

## Git Configuration

Firstly, applying this project will generate git configuration directories like below.

```plaintext
.
├── .gitconfig
├── .gitconfig.ghq
└── repos/
    ├── mine/
    ├── ref/
    └── work/
        └── .gitconfig
```

Make sure to

- Set up work-related ghq roots in `~/.gitconfig.ghq`
- Define git settings for work repositories in `~/repos/work/.gitconfig`
