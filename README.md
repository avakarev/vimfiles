# avakarev's vim bundle

## Installation

Install minpac and all plugins from scratch. This wipes `./vim/pack` first,
then runs `:PackUpdate`. When it's done, review the log and press `q` to quit
Vim:

    make init

Install new plugins and update existing ones (minpac included), keeping
`./vim/pack` in place:

    make update

Make symlinks to home directory:

    make link

Build German and Ukrainian spell files into `./vim/spell` from the
LibreOffice dictionaries on GitHub (English ships with Vim). Spell checking
uses them only once they're there:

    make spell

Supported Vim versions and builds are described in
[docs/vim-compatibility.md](docs/vim-compatibility.md).
