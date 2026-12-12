# Vim compatibility

These configs target the Vim builds that ship with the distributions below,
plus MacVim as the GUI on macOS. The baseline is whatever all of them have in
common, not what plugins happen to require. Plugins and settings must fit the
baseline, not the other way round.

## Target distributions

### Terminal

`vimrc` runs on all of these.

| Distribution | Vim | Included patches | Build | `vim --version` |
|---|---|---|---|---|
| macOS 27+ | 9.1 | 1-1752 | Apple, Normal, no GUI | [macos-27.txt](vim-versions/macos-27.txt) |
| Ubuntu 26.10+ | 9.2 | 1-858 | Debian, Huge, GTK3 GUI (`vim-gtk3`) | [ubuntu-26.10.txt](vim-versions/ubuntu-26.10.txt) |
| Ubuntu 26.04+ | 9.1 | 1-948, 950-2141 | Debian, Huge, no GUI (`vim`) | [ubuntu-26.04.txt](vim-versions/ubuntu-26.04.txt) |
| Debian 13+ | 9.1 | 1-948, 950-1230, 1242, 1244 | Debian, Huge, no GUI (`vim`) | [debian-13.txt](vim-versions/debian-13.txt) |

Later releases ship newer Vim, so the oldest entry in this table sets the
[baseline](#baseline).

### GUI

`gvimrc` runs on these, after `vimrc`.

| Target | Vim | Included patches | Build | `vim --version` |
|---|---|---|---|---|
| MacVim r184+ on macOS 27+ (Homebrew cask `macvim-app`) | 9.2 | 1-1252 | MacVim, Huge, MacVim GUI | [macvim-r184.txt](vim-versions/macvim-r184.txt) |
| Ubuntu 26.10+ gvim (`vim-gtk3`) | 9.2 | 1-858 | Debian, Huge, GTK3 GUI | [ubuntu-26.10.txt](vim-versions/ubuntu-26.10.txt) |

- On Ubuntu 26.10, `vim` and `gvim` are the same `vim-gtk3` binary, and
  `gvim --version` prints exactly what `vim --version` does. That's why
  `ubuntu-26.10.txt` appears in both tables.
- MacVim doesn't ship with macOS. r184 is the oldest release supported;
  Homebrew and MacVim's own updater only move it forward.

The oldest entry in this table sets the [GUI baseline](#gui-baseline).

### MacVim and the terminal `vim` on macOS

The macOS terminal target is Apple's `/usr/bin/vim`. The `macvim-app` cask
also links `vi`, `view`, `vim`, `vimdiff` and `vimex` into
`/opt/homebrew/bin` (along with `mvim`, `gvim` and friends). Since
`/opt/homebrew/bin` comes before `/usr/bin` in `PATH`, plain `vim` then runs
MacVim 9.2 instead of Apple's 9.1. Remove those five links and keep the GUI
ones:

```sh
for f in vi view vim vimdiff vimex; do
  l=/opt/homebrew/bin/$f
  [ "$(readlink "$l")" = /Applications/MacVim.app/Contents/bin/mvim ] && rm "$l"
done
hash -r; command -v vim   # should print /usr/bin/vim
```

Homebrew re-creates the links whenever it installs the cask again (for
example `brew reinstall --cask macvim-app`), so run this again after that.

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

### GUI baseline

**Vim 9.2.0858.**

- Applies to `gvimrc` and to code in `vimrc` inside `if has('gui_running')`.
  Everything else in `vimrc` also runs in the terminal and stays on the
  [baseline](#baseline) above.
- The Debian rule about 9.1.0949 holds here too, since Ubuntu 26.10 gvim is a
  Debian build.
- Guard anything newer with its patch, as above:

  ```vim
  if has('patch-9.2.1000')
    " only on MacVim r184+
  endif
  ```

- Guard platform-specific GUI code with the GUI feature, not the OS:
  `has('gui_macvim')` for MacVim-only options such as `fullscreen`,
  `has('gui_gtk3')` for GTK. Font names differ between the two as well.

## Required build features

All targets must provide these. The config depends on them without guards.
Every build in `vim-versions/`, terminal and GUI, includes all of them.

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

### GUI targets

Both GUI builds have everything above plus these, so `gvimrc` may use them
without guards:

- `+clipboard` (the system clipboard always works in the GUI)
- `+menu`, `+mouse`, `+mouseshape`, `+toolbar`, `+browse`, `+dialog_con_gui`,
  `+balloon_eval`

Only on one of them, so guard by GUI (see [GUI baseline](#gui-baseline)):

- MacVim: `+fullscreen`, `+transparency`, `+odbeditor`
- Ubuntu 26.10 gvim: `+X11`, `+wayland`, `+wayland_clipboard`,
  `+xterm_clipboard`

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
- GUI builds other than the [GUI targets](#gui): gvim on Ubuntu 26.04 or
  Debian 13, MacVim older than r184, and Neovim GUIs such as VimR (they don't
  read `gvimrc`).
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

On macOS, check first that `command -v vim` prints `/usr/bin/vim` (see
[MacVim and the terminal `vim`](#macvim-and-the-terminal-vim-on-macos)),
otherwise this tests MacVim instead of Apple's build.

On a GUI target, smoke-test the GUI too. It opens a window for a moment:

```sh
gvim -f -N -u ~/.vimrc -U ~/.gvimrc -i NONE -n \
  -c 'redir! > /tmp/gvim-startup.txt | silent messages | redir END | qa!'
cat /tmp/gvim-startup.txt
```

## Adding or refreshing a target

Every file in `vim-versions/` must come from this script. Don't write or
rename these files by hand. The script picks the file name, so names stay
consistent across targets.

1. On the target machine, install the Vim package you intend to support:
   `vim` or `vim-gtk3` on Debian/Ubuntu. On macOS, nothing for the terminal
   target, plus the `macvim-app` cask for the GUI target.
2. From your home directory, run:

   ```sh
   (
     if [ "$(uname)" = Darwin ]; then
       f="macos-$(sw_vers -productVersion | cut -d. -f1)"
       vim=/usr/bin/vim # Apple's build, even if MacVim's vim is first on PATH
     else
       . /etc/os-release && f="${ID}-${VERSION_ID:-$VERSION_CODENAME}"
       vim=vim
     fi
     "$vim" --version > "$f.txt" &&
     echo "wrote $PWD/$f.txt" &&
     { grep -qE '^(Huge|Normal) version' "$f.txt" ||
       echo "warning: not a huge/normal build (vim-tiny?)"; }
     app=/Applications/MacVim.app
     if [ -d "$app" ]; then
       f="macvim-r$(defaults read "$app/Contents/Info.plist" CFBundleVersion)"
       "$app/Contents/bin/vim" --version > "$f.txt" &&
       echo "wrote $PWD/$f.txt"
     fi
   )
   ```

   It writes `~/<distro>-<release>.txt`, e.g. `macos-27.txt`,
   `ubuntu-26.04.txt` or `debian-13.txt`. If it prints the warning, `vim` is
   a tiny or small build. Install a full package and run it again.

   On macOS with MacVim installed, it also writes `~/macvim-r<release>.txt`,
   e.g. `macvim-r184.txt`. With `vim-gtk3` on Linux there's no second file:
   `gvim --version` matches `vim --version`.
3. Copy the files into `docs/vim-versions/` in this repo, replacing the old
   ones if you're refreshing a target. When MacVim moves to a new minimum
   release, delete the old `macvim-r*.txt`.
4. Check that they have every feature in
   [Required build features](#required-build-features), including the
   [GUI targets](#gui-targets) list for GUI builds.
5. Update the [Target distributions](#target-distributions) tables. If the new
   target has an older Vim or is missing patches, recompute the
   [Baseline](#baseline) or [GUI baseline](#gui-baseline).
6. Run the startup smoke tests from [Verifying](#verifying) on the target, the
   GUI one too for GUI targets.

## Rules for changes

- Any setting, mapping or function that needs something newer than the
  baseline must be guarded with `has('patch-X.Y.Z')` or `exists('+option')`.
  In `gvimrc`, the same applies against the [GUI baseline](#gui-baseline).
- Before adding or updating a plugin, check its minimum Vim version. Reject it,
  or keep it disabled, if it needs more than the baseline.
- When a target is added, dropped or upgraded, follow
  [Adding or refreshing a target](#adding-or-refreshing-a-target) and update
  the distribution table and baseline in the same commit.
