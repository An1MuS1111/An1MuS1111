DOTFILES := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
CONFIG   := $(or $(XDG_CONFIG_HOME),$(HOME)/.config)

.PHONY: link link-nvim link-alacritty link-tmux unlink-nvim

## Link everything
link: link-nvim link-alacritty link-tmux

# Alacritty and tmux link single files, since programs write other files into
# those config folders. Backs up any existing config.
link-alacritty: file := alacritty/alacritty.toml
link-tmux: file := tmux/tmux.conf
link-alacritty link-tmux:
	@mkdir -p "$(dir $(CONFIG)/$(file))"
	@if [ -L "$(CONFIG)/$(file)" ] && [ "$$(readlink "$(CONFIG)/$(file)")" = "$(DOTFILES)/$(file)" ]; then \
		echo "already linked: $(CONFIG)/$(file) -> $(DOTFILES)/$(file)"; \
	else \
		if [ -e "$(CONFIG)/$(file)" ] || [ -L "$(CONFIG)/$(file)" ]; then \
			bak="$(CONFIG)/$(file).bak-$$(date +%Y%m%d-%H%M%S)"; \
			mv "$(CONFIG)/$(file)" "$$bak" && echo "backed up old config to $$bak"; \
		fi; \
		ln -s "$(DOTFILES)/$(file)" "$(CONFIG)/$(file)" && \
		echo "linked: $(CONFIG)/$(file) -> $(DOTFILES)/$(file)"; \
	fi

## Symlink $(CONFIG)/nvim -> this repo's nvim/ (backs up any existing config)
link-nvim:
	@mkdir -p "$(CONFIG)"
	@if [ -L "$(CONFIG)/nvim" ] && [ "$$(readlink "$(CONFIG)/nvim")" = "$(DOTFILES)/nvim" ]; then \
		echo "already linked: $(CONFIG)/nvim -> $(DOTFILES)/nvim"; \
	else \
		if [ -e "$(CONFIG)/nvim" ] || [ -L "$(CONFIG)/nvim" ]; then \
			bak="$(CONFIG)/nvim.bak-$$(date +%Y%m%d-%H%M%S)"; \
			mv "$(CONFIG)/nvim" "$$bak" && echo "backed up old config to $$bak"; \
		fi; \
		ln -s "$(DOTFILES)/nvim" "$(CONFIG)/nvim" && \
		echo "linked: $(CONFIG)/nvim -> $(DOTFILES)/nvim"; \
	fi

## Remove the symlink (only if it is one)
unlink-nvim:
	@if [ -L "$(CONFIG)/nvim" ]; then rm "$(CONFIG)/nvim" && echo "removed $(CONFIG)/nvim"; \
	else echo "$(CONFIG)/nvim is not a symlink; leaving it alone"; fi
