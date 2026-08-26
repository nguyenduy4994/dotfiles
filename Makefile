# Dotfiles managed with GNU Stow (https://www.gnu.org/software/stow/)
# and Homebrew Bundle (Brewfile).
#
#   make            # show this help
#   make bootstrap  # install Brewfile packages, then symlink everything
#   make stow-nvim  # symlink a single package

SHELL := /bin/bash
.DEFAULT_GOAL := help

# Every top-level directory is a stow package.
PACKAGES := $(sort $(patsubst %/,%,$(wildcard */)))

# Where the symlinks are created.
TARGET ?= $(HOME)

# Directories that must already exist so stow links *into* them instead of
# replacing them with a symlink to a single package (stow tree folding).
KEEP_DIRS := $(TARGET)/.config

STOW ?= stow
STOW_FLAGS ?= --dir=$(CURDIR) --target=$(TARGET)
ifdef V
STOW_FLAGS += --verbose
endif

BREW ?= brew
BREW_BUNDLE_FLAGS ?= --file=$(CURDIR)/Brewfile

##@ General

help: ## Show this help
	@printf 'Usage: make <target>\n'
	@awk 'BEGIN {FS = ":.*##"} \
		/^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5); next } \
		/^[a-zA-Z0-9_%-]+:.*?##/ { printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)
	@printf '\nPackages: $(PACKAGES)\n\n'

list: ## List the stow packages found in this repo
	@printf '%s\n' $(PACKAGES)

##@ Setup

bootstrap: brew install ## Install Brewfile packages, then symlink all dotfiles

install: stow ## Alias for `make stow`

##@ Stow

stow: | $(KEEP_DIRS) ## Symlink every package into $HOME
	$(STOW) $(STOW_FLAGS) --stow $(PACKAGES)

restow: | $(KEEP_DIRS) ## Re-symlink every package (prunes stale links)
	$(STOW) $(STOW_FLAGS) --restow $(PACKAGES)

unstow: ## Remove every package's symlinks from $HOME
	$(STOW) $(STOW_FLAGS) --delete $(PACKAGES)

simulate: | $(KEEP_DIRS) ## Dry run: show what `make stow` would do
	$(STOW) $(STOW_FLAGS) --simulate --verbose --stow $(PACKAGES)

adopt: | $(KEEP_DIRS) ## Pull files already in $HOME into the repo, then link them
	@printf 'This overwrites repo files with the ones already in %s.\n' '$(TARGET)'
	@read -r -p 'Continue? [y/N] ' ans; [[ "$$ans" == [yY]* ]] || exit 1
	$(STOW) $(STOW_FLAGS) --adopt --stow $(PACKAGES)
	@git -C $(CURDIR) status --short

stow-%: | $(KEEP_DIRS) ## Symlink one package (e.g. make stow-nvim)
	$(STOW) $(STOW_FLAGS) --stow $*

restow-%: | $(KEEP_DIRS) ## Re-symlink one package
	$(STOW) $(STOW_FLAGS) --restow $*

unstow-%: ## Remove one package's symlinks
	$(STOW) $(STOW_FLAGS) --delete $*

$(KEEP_DIRS):
	mkdir -p $@

##@ Homebrew

brew: ## Install everything listed in the Brewfile
	$(BREW) bundle install $(BREW_BUNDLE_FLAGS)

brew-check: ## Report Brewfile entries that are not installed
	$(BREW) bundle check $(BREW_BUNDLE_FLAGS) --verbose

brew-dump: ## Overwrite the Brewfile from what is installed right now
	$(BREW) bundle dump $(BREW_BUNDLE_FLAGS) --force --describe

brew-cleanup: ## List installed packages that are missing from the Brewfile
	$(BREW) bundle cleanup $(BREW_BUNDLE_FLAGS)

brew-cleanup-force: ## Uninstall anything not listed in the Brewfile
	$(BREW) bundle cleanup $(BREW_BUNDLE_FLAGS) --force

brew-upgrade: ## Update Homebrew, upgrade everything, prune old versions
	$(BREW) update && $(BREW) upgrade && $(BREW) cleanup

##@ Maintenance

doctor: ## Check that the required tools are installed
	@for bin in stow brew git; do \
		if command -v $$bin >/dev/null 2>&1; then \
			printf '  ok      %-5s %s\n' "$$bin" "$$(command -v $$bin)"; \
		else \
			printf '  MISSING %-5s\n' "$$bin"; \
		fi; \
	done

links: ## Show symlinks in $HOME that point back into this repo
	@find $(TARGET) $(TARGET)/.config -maxdepth 1 -type l 2>/dev/null | while read -r link; do \
		dest=$$(readlink "$$link"); \
		case "$$dest" in $(CURDIR)*|*/dotfiles/*) printf '  %s -> %s\n' "$$link" "$$dest";; esac; \
	done

.PHONY: help list bootstrap install stow restow unstow simulate adopt \
	brew brew-check brew-dump brew-cleanup brew-cleanup-force brew-upgrade \
	doctor links
