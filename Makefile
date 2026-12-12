noop:
	@echo "Nothing to do, choose target to run"

VIM ?= vim
MINPAC_DIR = ./vim/pack/minpac/opt/minpac

SPELL_DIR = ./vim/spell
# Hunspell sources from LibreOffice, pinned to a commit for reproducible
# builds. Bump the ref (or set it to master) to pick up dictionary updates.
SPELL_REF = 79195b017e6d70151337856c59e7d13d311d6630
SPELL_URL = https://raw.githubusercontent.com/LibreOffice/dictionaries/$(SPELL_REF)
# <vim lang>:<path in the repo without .aff/.dic>. English ships with Vim.
SPELL_DICTS = \
	de:de/de_DE_frami \
	uk:uk_UA/uk_UA

LINKS = \
	vim \
	vimrc \
	gvimrc

link: $(addprefix ~/.,$(LINKS))
.PHONY: link

~/.%: ./%
	ln -sf $(abspath $<) $@

clean:
	rm -f $(addprefix ~/.,$(LINKS))
.PHONY: clean

# Install or update all plugins (minpac included) with :PackUpdate. The
# progress window is made the only window, so minpac's own `q` mapping (:q)
# quits Vim once you've reviewed the log. Plugins go into ./vim/pack even if
# `make link` hasn't run yet. vimrc is sourced with silent! because plugins it
# references (e.g. the colorscheme) may not exist until the update finishes.
update:
	@[ -d $(MINPAC_DIR) ] || { echo "==> minpac not found in $(MINPAC_DIR). Run 'make init'."; exit 1; }
	@echo "==> Installing plugins with :PackUpdate (press q in Vim to quit when done)"
	@$(VIM) -N -u NONE -i NONE \
		--cmd 'set packpath^=$(CURDIR)/vim' \
		-c 'silent! source $(CURDIR)/vimrc' \
		-c "autocmd FileType minpacprgs only | let &l:statusline = '%#WarningMsg# Installing plugins, please wait... %*'" \
		-c "call PackInit() | call minpac#update('', {'do': \"let &l:statusline = '%#MoreMsg# Done. Review the log above, then press q to quit Vim. %*'\"})"
	@echo "==> Done: $$(ls ./vim/pack/minpac/start 2>/dev/null | wc -l | tr -d ' ') plugins in start/," \
		"$$(ls ./vim/pack/minpac/opt 2>/dev/null | wc -l | tr -d ' ') in opt/ (./vim/pack/minpac)"
.PHONY: update

# Reinstall all plugins from scratch: wipe ./vim/pack, clone minpac, run
# `make update`, then warn if the home directory symlinks are missing.
init:
	@echo "==> Removing ./vim/pack"
	@rm -rf ./vim/pack
	@echo "==> Cloning minpac"
	@git clone --quiet https://github.com/k-takata/minpac.git $(MINPAC_DIR)
	@$(MAKE) --no-print-directory update
	@missing=""; \
	for f in $(LINKS); do \
		[ "$$HOME/.$$f" -ef "$(CURDIR)/$$f" ] || missing="$$missing ~/.$$f"; \
	done; \
	if [ -n "$$missing" ]; then \
		echo "==> Warning:$$missing not linked to $(CURDIR). Run 'make link'."; \
	fi
.PHONY: init

# Build UTF-8 spell files for $(SPELL_DICTS) into ./vim/spell, replacing
# existing ones. Downloads the Hunspell .aff/.dic from GitHub and compiles
# them with :mkspell in a temp dir, so a failure never leaves a broken .spl
# behind. vimrc enables de and uk only if their files exist.
spell:
	@mkdir -p $(SPELL_DIR)
	@tmp=$$(mktemp -d) && trap 'rm -rf "$$tmp"' EXIT; \
	for d in $(SPELL_DICTS); do \
		lang=$${d%%:*}; src=$${d#*:}; name=$${src##*/}; \
		echo "==> Downloading $$src.{aff,dic}"; \
		for ext in aff dic; do \
			curl --fail --location --silent --show-error \
				--output "$$tmp/$$name.$$ext" "$(SPELL_URL)/$$src.$$ext" \
				|| { echo "==> Failed to download $$src.$$ext"; exit 1; }; \
		done; \
		echo "==> Building $$lang.utf-8.spl"; \
		$(VIM) -N -u NONE -i NONE -es -c 'set encoding=utf-8' \
			-c "silent mkspell! $$tmp/$$lang $$tmp/$$name" -c 'qa!' </dev/null; \
		[ -s "$$tmp/$$lang.utf-8.spl" ] \
			|| { echo "==> Failed to build $$lang.utf-8.spl"; exit 1; }; \
		mv "$$tmp/$$lang.utf-8.spl" "$(SPELL_DIR)/"; \
	done
	@echo "==> Done. Restart Vim to load the new spell files"
.PHONY: spell
