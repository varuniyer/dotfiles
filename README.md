# dotfiles

Configuration for `nushell`, `helix`, and `tmux`, with a few other utilities.

## Install
Clone into the home directory:

```bash
cd ~
git init -b main
git remote add origin https://github.com/varuniyer/dotfiles.git
git pull origin main
```

Register the hooks. The `link-skills` hook links each tracked skill into `~/.codex/skills` and `~/.agents/skills` after every checkout and merge, and skips any name that already exists there. The `skills-review` hook has `pi` check each commit against the code and prose skills with `radius/kimi-k3.1-pro`.

```bash
git config --global hook.link-skills.command ~/.claude/hooks/link-skills.nu
git config --global --add hook.link-skills.event post-checkout
git config --global --add hook.link-skills.event post-merge
git config --global hook.skills-review.command ~/.claude/hooks/skills-review.nu
git config --global hook.skills-review.event commit-msg
```

Link the skills once now:

```bash
git hook run post-checkout
```

## File tree
```
~
├─ .claude/
│  ├─ hooks/
│  │  ├─ link-skills.nu: post-checkout and post-merge hook that links the tracked skills into ~/.codex/skills and ~/.agents/skills.
│  │  └─ skills-review.nu: commit-msg hook that has pi review the staged diff and message against the code and prose skills.
│  └─ skills/
│     ├─ code/SKILL.md — How code is written and changed: naming, duplication, comments, change scope, verification.
│     ├─ impl/SKILL.md — Fan out subagents to verify a list of code findings against a repo.
│     ├─ paper/SKILL.md — Fan out subagents to fact-check reviewer assertions against a paper.
│     └─ prose/SKILL.md — Writing rules for every prose surface.
│
├─ .config/
│  ├─ nushell/
│  │  ├─ config.nu — Nushell config: auto-start tmux, vi mode and keybindings, aliases, venv auto-activation, starship init, helpers (yank, restic, regex replace).
│  │  └─ kube.nu — kubectl wrappers and pod/YAML completions.
│  ├─ helix/
│  │  ├─ config.toml — helix editor settings and keymaps.
│  │  ├─ languages.toml — Language setup for cpp, python, and rust, with LSPs (clangd, ruff, basedpyright) and formatting.
│  │  └─ themes/
│  │     └─ catppuccin_mocha_transparent.toml — Transparent Catppuccin theme override.
│  ├─ io.datasette.llm/
│  │  └─ extra-openai-models.yaml — Extra model definitions for the `llm` CLI.
│  └─ starship.toml — starship prompt with Catppuccin palette and segmented modules.
│
├─ .tmux.conf — tmux settings and key bindings.
├─ .restic-excludes.txt — Exclude patterns for restic backups.
├─ .gitignore — Ignore all except whitelisted configs.
├─ .gitattributes — Language overrides for GitHub Linguist.
├─ LICENSE
└─ README.md
```

## Helpers
Defined in `config.nu`:

- `r b|s|p|f [extra]` — restic backup / snapshots / prune / forget.
- `yf <files>` / `yg` — Concatenate files (or all git-tracked files) and copy to the tmux clipboard.
- `yi` — Copy stdin to the tmux clipboard.
- `rp <pattern> <repl>` — Interactive regex replace across git-tracked files.
- `u` — Upgrade brew packages and uv tools.
- `hxn` / `hxs` / `hxk` — Edit `config.nu` / `secrets.nu` / `kube.nu`, then reload the shell.

## Notes
- `config.nu` sources `~/.config/nushell/secrets.nu` for machine-specific environment (`RESTIC_REPOSITORY`, `KUBE_NS`, `NET_ID`). That file is gitignored.
- Set the kube namespace once per context with `kns`, and the wrappers inherit it.
- Common tools referenced: `kubectl`, `restic`, `uv`, `starship`, `tmux`.
