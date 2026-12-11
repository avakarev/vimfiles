noop:
	@echo "Nothing to do, choose target to run"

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

# Reinstall all plugins from scratch: wipe ./vim/pack, clone minpac, then run
# :PackUpdate and quit when it's done. Plugins go into ./vim/pack even if
# `make link` hasn't run yet. vimrc is sourced with silent! because plugins
# it references (e.g. the colorscheme) don't exist until the update finishes.
VIM ?= vim
init:
	@echo "==> Removing ./vim/pack"
	@rm -rf ./vim/pack
	@echo "==> Cloning minpac"
	@git clone --quiet https://github.com/k-takata/minpac.git ./vim/pack/minpac/opt/minpac
	@echo "==> Installing plugins with :PackUpdate (Vim quits when done)"
	@$(VIM) -N -u NONE -i NONE \
		--cmd 'set packpath^=$(CURDIR)/vim' \
		-c 'silent! source $(CURDIR)/vimrc' \
		-c "call PackInit() | call minpac#update('', {'do': 'qall'})"
	@echo "==> Done: $$(ls ./vim/pack/minpac/start 2>/dev/null | wc -l | tr -d ' ') plugins in start/," \
		"$$(ls ./vim/pack/minpac/opt 2>/dev/null | wc -l | tr -d ' ') in opt/ (./vim/pack/minpac)"
	@missing=""; \
	for f in $(LINKS); do \
		[ "$$HOME/.$$f" -ef "$(CURDIR)/$$f" ] || missing="$$missing ~/.$$f"; \
	done; \
	if [ -n "$$missing" ]; then \
		echo "==> Warning:$$missing not linked to $(CURDIR). Run 'make link'."; \
	fi
.PHONY: init
