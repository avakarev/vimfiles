# Vim compatibility

These configs target the Vim builds that ship with the distributions below.
The baseline is whatever all of them have in common, not what plugins happen
to require. Plugins and settings must fit the baseline, not the other way round.

## Target distributions

| Distribution | Vim | Included patches | Build | `vim --version` |
|---|---|---|---|---|
| macOS 27+ | 9.1 | 1-1752 | Apple, Normal, no GUI | [macos-27.txt](vim-versions/macos-27.txt) |
| Ubuntu 26.10+ | 9.2 | 1-858 | Debian, Huge, GTK3 GUI (`vim-gtk3`) | [ubuntu-26.10.txt](vim-versions/ubuntu-26.10.txt) |
| Ubuntu 26.04+ | 9.1 | 1-948, 950-2141 | Debian, Huge, no GUI (`vim`) | [ubuntu-26.04.txt](vim-versions/ubuntu-26.04.txt) |
| Debian 13+ | 9.1 | 1-948, 950-1230, 1242, 1244 | Debian, Huge, no GUI (`vim`) | [debian-13.txt](vim-versions/debian-13.txt) |

Later releases ship newer Vim, so the oldest entry in this table sets the
baseline.

The full `vim --version` output for each target lives in
[`vim-versions/`](vim-versions/), one file per distribution, named
`<distro>-<release>.txt`. These files are the source of truth for the table
above and for the build features below. Always create them with the script in
[Adding or refreshing a target](#adding-or-refreshing-a-target).

On Debian and Ubuntu the target is the `vim` package (or `vim-nox` /
`vim-gtk3`). The `vim-tiny` package, installed by default on minimal systems,
is not supported.

## Baseline

**Vim 9.1.1230, without patch 9.1.0949.**

- Unguarded code may only use features available in Vim 9.1.1230.
- Do not rely on 9.1.0949. Debian-built Vim excludes it on every target.
- Debian 13 also lacks 9.1.1231–1241 and 9.1.1243, but has 1242 and 1244.
  Don't assume that having a later patch means having the earlier ones.

### Using newer features

Guard anything newer than the baseline with the exact patch that introduced it:

```vim
if has('patch-9.1.1500')
  " only on macOS 27+, Ubuntu 26.04+, Ubuntu 26.10+
endif

if has('patch-9.2.0100')
  " only on Ubuntu 26.10+
endif
```

`has('patch-X.Y.Z')` checks whether that exact patch is included, so it
handles Debian's gaps correctly. Never compare `v:version` alone for
patch-level features.

## Required build features

All targets must provide these. The config depends on them without guards.
All four target builds in `vim-versions/` include every one of them.

- `+eval`, `+autocmd`, `+packages`
- `+job`, `+channel`, `+timers`, `+lambda` (minpac, ALE, vim-go)
- `+syntax`, `+folding`, `+spell`, `+statusline`, `+reltime`
- `+menu` (`amenu` / `emenu` in `vimrc`)
- `+multi_byte` with `encoding=utf-8`

Optional. The config works without these but loses the related behavior:

- `+clipboard`: `clipboard=unnamed,unnamedplus` has no effect without it.
  Available on macOS 27 and Ubuntu 26.10 (`vim-gtk3`). Missing on Ubuntu
  26.04 and Debian 13 (`vim`); install `vim-gtk3` there if you need the
  system clipboard.
- `+termguicolors`, `+title`, `+linebreak`: guarded in `vimrc`.
- `+textprop`, `+popupwin`: ALE virtual text.

## Plugins

Every plugin must run on the baseline. Current plugins and their own minimum:

| Plugin | Requires | Fits baseline |
|---|---|---|
| ervandew/supertab | Vim 9.0 | yes |
| github/copilot.vim (disabled) | Vim 9.0.0185 + Node.js | yes |
| fatih/vim-go | Vim 8.2.5072 | yes |
| dense-analysis/ale | Vim 8.0 + `+timers +job +channel` | yes |
| k-takata/minpac | Vim 8.0.0050 + `+job +channel +lambda` | yes |
| tpope/vim-fugitive, bufexplorer, vim-matchup | Vim 7.4 | yes |
| Other plugins | Vim 7.0–7.3 | yes |

Each plugin's minimum comes from its `plugin/*.vim` version check or README.

## Not targeted

These may work but are not guaranteed:

- Neovim. It currently loads this config through `~/.config/nvim/init.vim`,
  which is not in this repo.
- GUI Vim: MacVim and Linux gvim. `gvimrc` is kept but not tested.
- Windows.
- Vim builds older than the baseline, and `vim-tiny` or other small builds.

## External tools

Not version-gated, but some features need these on `PATH`:

- `git`: minpac, fugitive
- `curl`: `make spell` (downloads dictionaries from GitHub)
- `rg`: `grepprg` and `<leader>ff`
- `sudo`: `:W`
- `python3`: `FormatText.json` menu
- Go toolchain: vim-go
- `jsonlint`, `eslint`, `pycodestyle`, `autopep8`: ALE linters/fixers

## Verifying

Check the version, patches and features on a target:

```sh
vim --version | head -4
vim --version | grep -oE '[+-](packages|job|channel|timers|lambda|menu|clipboard)\b'
```

Smoke-test startup without a UI. Any errors show up in the output file:

```sh
vim -N -u ~/.vimrc -i NONE -n -es \
  -c 'redir! > /tmp/vim-startup.txt | silent messages | redir END | qa!' </dev/null
cat /tmp/vim-startup.txt
```

## Adding or refreshing a target

Every file in `vim-versions/` must come from this script. Don't write or
rename these files by hand. The script picks the file name, so names stay
consistent across targets.

1. On the target machine, install the Vim package you intend to support
   (`vim` or `vim-gtk3` on Debian/Ubuntu, nothing on macOS).
2. From your home directory, run:

   ```sh
   (
     if [ "$(uname)" = Darwin ]; then
       f="macos-$(sw_vers -productVersion | cut -d. -f1)"
     else
       . /etc/os-release && f="${ID}-${VERSION_ID:-$VERSION_CODENAME}"
     fi
     vim --version > "$f.txt" &&
     echo "wrote $PWD/$f.txt" &&
     { grep -qE '^(Huge|Normal) version' "$f.txt" ||
       echo "warning: not a huge/normal build (vim-tiny?)"; }
   )
   ```

   It writes `~/<distro>-<release>.txt`, e.g. `macos-27.txt`,
   `ubuntu-26.04.txt` or `debian-13.txt`. If it prints the warning, `vim` is
   a tiny or small build. Install a full package and run it again.
3. Copy the file into `docs/vim-versions/` in this repo, replacing the old one
   if you're refreshing a target.
4. Check that it has every feature in
   [Required build features](#required-build-features).
5. Update the [Target distributions](#target-distributions) table. If the new
   target has an older Vim or is missing patches, recompute the
   [Baseline](#baseline).
6. Run the startup smoke test from [Verifying](#verifying) on the target.

## Rules for changes

- Any setting, mapping or function that needs something newer than the
  baseline must be guarded with `has('patch-X.Y.Z')` or `exists('+option')`.
- Before adding or updating a plugin, check its minimum Vim version. Reject it,
  or keep it disabled, if it needs more than the baseline.
- When a target is added, dropped or upgraded, follow
  [Adding or refreshing a target](#adding-or-refreshing-a-target) and update
  the distribution table and baseline in the same commit.
