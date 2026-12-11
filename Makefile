.PHONY: help setup install-rules check all

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*##' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*##"}; {printf "  %-16s %s\n", $$1, $$2}'

setup: ## Symlink skills/agents into agent dirs and link bin/* onto PATH
	bash tools/setup.sh

install-rules: ## Copy rules/*.md and rules/*.mdc into agent rule dirs
	bash tools/install-rules.sh

check: ## Show what is linked/installed; flag broken links and rule drift
	bash tools/check.sh

all: setup install-rules check ## Setup links, install rules, and run checks
