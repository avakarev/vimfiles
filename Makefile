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
	rm -rf ./vim/pack
	git clone https://github.com/k-takata/minpac.git ./vim/pack/minpac/opt/minpac
	$(VIM) -N -u NONE -i NONE \
		--cmd 'set packpath^=$(CURDIR)/vim' \
		-c 'silent! source $(CURDIR)/vimrc' \
		-c "call PackInit() | call minpac#update('', {'do': 'qall'})"
.PHONY: init
