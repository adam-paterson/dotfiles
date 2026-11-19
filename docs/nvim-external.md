# Deploying the standalone Neovim configuration with Chezmoi

The private [adam-paterson/nvim](https://github.com/adam-paterson/nvim/tree/7876429eb8157702734bd724ec0d87b15358b828) repository contains the former `src/dot_config/nvim/` payload, including the staged `devicetree` parser addition. Generated npm and Roslyn tools stay local. Nothing in this note has been applied to the live Chezmoi checkout or home directory.

## Recommendation: a Git external over SSH

Use the existing Git credentials on each machine. Append this to **`src/.chezmoiexternal.toml`** (the source root is `src/`) and remove the vendored **`src/dot_config/nvim/`** in the same integration change. Do not add a `.chezmoiremove` entry for `~/.config/nvim`.

```toml
[".config/nvim"]
  type = "git-repo"
  url = "git@github.com:adam-paterson/nvim.git"
  refreshPeriod = "1ns"
  clone.args = ["--branch", "main"]
  pull.args = ["--no-rebase", "--ff-only"]
```

Chezmoi v2.70.2 clones a missing external or runs `git pull` in an existing directory. Plain `chezmoi update` pulls dotfiles and applies the result. A zero refresh period skips an already-applied Git external; the short, positive `1ns` period makes it eligible on every normal update without forcing refreshes of unrelated externals. `chezmoi apply -R` forces refreshes independently. Use `git -C ~/.config/nvim` to inspect or edit individual files; Chezmoi only manages the checkout as a whole. Keep deployed copies on `main`, and make changes in a development clone. Fast-forward-only pulls won't merge diverged history or overwrite conflicting local edits (for example, edits to `nvim-pack-lock.json`); resolve those in Git before retrying.

An archive external would preserve per-file management but needs authenticated HTTPS that the generic external downloader does not configure for private GitHub archives. An exact archive can also remove untracked tool output. SSH avoids introducing another credential or archive-generation step.

## Preserve the current profiles and tool installs

- Keep the `.headless` exclusion for `.chezmoiscripts/92-install-roslyn.sh` in `src/.chezmoiignore`. The ignore for `.config/nvim/plugin/41_dotnet.lua` no longer filters a Git checkout; replace it with sparse checkout. The old ignores for `.git`, `tools/node_modules` and `tools/roslyn` are no longer needed to filter external contents; retain them if desired as guards against accidentally re-adding runtime files with Chezmoi.
- Replace `src/.chezmoiscripts/run_onchange_after_91-install-nvim-tools.sh.tmpl` with `run_after_91-install-nvim-tools.sh.tmpl`. Hash the **deployed** manifests inside the shell script after the checkout is applied. The old `include` hashes files under the Chezmoi source, and trying to read the checkout during template evaluation is too early on a first install.
- Keep `run_onchange_after_92-install-roslyn.sh.tmpl` and its pinned version unchanged. If migrating on a desktop where it already ran, preserve `tools/roslyn/` from the backup (if the new clone does not already have it); the script's recorded run state does not move with the directory.

Proposed after-script:

```sh
#!/bin/sh
set -eu
cd {{ joinPath .chezmoi.destDir ".config/nvim" | quote }}
{{ if .headless -}}
git sparse-checkout set --no-cone '/*' '!/plugin/41_dotnet.lua'
{{ else -}}
if [ "$(git config --bool --get core.sparseCheckout || :)" = true ]; then
    git sparse-checkout disable
fi
{{ end -}}
export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH"
cd tools
hashes=$(git hash-object --no-filters package.json package-lock.json)
stamp=node_modules/.chezmoi-tool-manifests
if [ -f "$stamp" ] && [ "$(cat "$stamp")" = "$hashes" ]; then
    exit 0
fi
npm ci --ignore-scripts --no-audit --no-fund
printf '%s\n' "$hashes" > "$stamp"
```

This reruns `npm ci` on a fresh install, after a manifest changes, or after `node_modules/` is removed. A failed install never records new hashes. Headless hosts still do not load `41_dotnet.lua`; switching back to the desktop profile restores it. Leave Git and the `90-install-mise-tools` setup available to the after-script.

## First update on an existing machine

1. Check SSH access: `git ls-remote git@github.com:adam-paterson/nvim.git refs/heads/main`. Finish any ongoing Neovim edits and save anything you want to carry forward.
2. **Move the entire `~/.config/nvim` directory aside** to a unique backup outside that target before the first apply of the integration. Even a non-Git directory is treated as a pull target if it exists. On this Mac the directory also has a legacy Git index with staged entries; do not overwrite its `.git` or convert the directory in place.
3. Run `chezmoi update` once the integration is published. It should clone into the now-absent path. Review the backup and recover only wanted local edits and missing Roslyn files; let the hook reinstall npm dependencies. For rollback, move the new checkout out of the way, restore the old directory, and reapply the pre-integration dotfiles revision.
4. Update the tests before landing the integration. `tests/test_platforms.py` should use a local Git fixture and assert profile behavior after apply, not per-file source management. Move Neovim-only tests to `nvim` or point them and the editor workflow tests at an explicit Neovim checkout; they currently assume `src/dot_config/nvim` exists. Include cases for first install, a second unchanged update, an upstream-only manifest change, and both profiles.

## What was verified

- Chezmoi cloned the private GitHub repo over SSH into a temporary destination at the published commit.
- With both remotes local, plain `chezmoi update` cloned the config, then pulled a Neovim-only commit even though the dotfiles repo was unchanged. A stub `npm` verified one install on first use, no repeat on unchanged manifests, and another install after the lockfile changed. The fixture also verified the profile switch, the moved-aside legacy Git index, and preservation of a restored Roslyn directory.
- This was an isolated integration test, not a full Neovim session or Roslyn reinstall.

## Sources (v2.70.2)

- [External syntax and SSH for private repos](https://github.com/twpayne/chezmoi/blob/v2.70.2/assets/chezmoi.io/docs/reference/special-files/chezmoiexternal-format.md#L183-L193), [private repo example](https://github.com/twpayne/chezmoi/blob/v2.70.2/assets/chezmoi.io/docs/reference/special-files/chezmoiexternal-format.md#L263-L275), and [Git-external limitations](https://github.com/twpayne/chezmoi/blob/v2.70.2/assets/chezmoi.io/docs/user-guide/include-files-from-elsewhere.md#L233-L258).
- [Clone vs. pull selection](https://github.com/twpayne/chezmoi/blob/v2.70.2/internal/chezmoi/sourcestate.go#L1272-L1342), [refresh gating](https://github.com/twpayne/chezmoi/blob/v2.70.2/internal/chezmoi/targetstateentry.go#L127-L148), and [`update` applying the source](https://github.com/twpayne/chezmoi/blob/v2.70.2/internal/cmd/updatecmd.go#L82-L103).
- [Application order and after scripts](https://github.com/twpayne/chezmoi/blob/v2.70.2/assets/chezmoi.io/docs/reference/application-order.md#L3-L36), [HTTP external requests](https://github.com/twpayne/chezmoi/blob/v2.70.2/internal/chezmoi/sourcestate.go#L1688-L1748), and [the generic HTTP transport](https://github.com/twpayne/chezmoi/blob/v2.70.2/internal/cmd/config.go#L1629-L1651).
