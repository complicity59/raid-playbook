# Raid Playbook build. Every target works from a plain shell: outside `nix develop` each command is run
# through the flake's dev shell automatically, so the only prerequisite is nix itself.
#
#   make help        list targets

ifndef IN_NIX_SHELL
NIX := nix develop --command
endif

DIST       ?= dist
# Shown in the title bar of the addon and the site. A tag on the current commit is the version (v1.2.3);
# otherwise the short commit hash. "-dirty" marks uncommitted changes. See "Versioning" in README.md.
VERSION    ?= $(shell git describe --tags --exact-match --dirty 2>/dev/null \
                || git describe --always --dirty --exclude '*' 2>/dev/null || echo dev)
# TOC interface number of the target client (WoW Forever 1.60.x = 16001).
# Verify in game before a release: /dump select(4, GetBuildInfo())
INTERFACE  ?= 16001
# 1 = also publish content/_* directories (the example raid). `make preview` sets it.
EXAMPLES   ?= 0
# Path to the client's AddOns folder for `make install`, e.g.
#   make install WOW_ADDONS="/path/to/World of Warcraft/_forever_/Interface/AddOns"
WOW_ADDONS ?=

LUA_DIRS := src tools spec content

BUILD_FLAGS := --content content --out $(DIST) --version $(VERSION) --interface $(INTERFACE) \
               $(if $(filter 1,$(EXAMPLES)),--examples)

.PHONY: help build preview addon web test golden lint fmt fmt-check check package install clean

help:            ## Show this help
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-11s %s\n", $$1, $$2}'

build:           ## Validate content/ and generate dist/RaidPlaybook (addon) and dist/web (site)
	rm -rf $(DIST)/RaidPlaybook $(DIST)/web
	$(NIX) lua tools/build.lua $(BUILD_FLAGS)

preview:         ## Build including the example raid, for trying the UIs before real content exists
	$(MAKE) build EXAMPLES=1
	@echo "Site:  file://$(abspath $(DIST))/web/index.html"
	@echo "Addon: $(abspath $(DIST))/RaidPlaybook  (make install WOW_ADDONS=...)"

addon web: build ## Aliases for build (both outputs come from one pass)

test:            ## Run unit, golden-file and smoke tests
	$(NIX) busted

golden:          ## Regenerate spec/fixtures/expected after an intended output change (review the diff!)
	UPDATE_GOLDEN=1 $(NIX) busted spec/build_spec.lua
	git status --short spec/fixtures/expected

lint:            ## Static analysis
	$(NIX) luacheck .

fmt:             ## Format Lua sources
	$(NIX) stylua $(LUA_DIRS)

fmt-check:       ## Fail if Lua sources are not formatted
	$(NIX) stylua --check $(LUA_DIRS)

check: fmt-check lint test build ## Everything CI runs; must pass before committing

package: build   ## Zip the addon and the site for distribution
	cd $(DIST) && rm -f *.zip && $(NIX) sh -c 'zip -qr RaidPlaybook-$(VERSION).zip RaidPlaybook && zip -qr raid-playbook-web-$(VERSION).zip web'
	@ls -1 $(DIST)/*.zip

install: build   ## Symlink dist/RaidPlaybook into WOW_ADDONS, then /reload in game
	@test -n "$(WOW_ADDONS)" || { echo "set WOW_ADDONS=<.../_forever_/Interface/AddOns>"; exit 1; }
	@test -d "$(WOW_ADDONS)" || { echo "not a directory: $(WOW_ADDONS)"; exit 1; }
	ln -sfn "$(abspath $(DIST))/RaidPlaybook" "$(WOW_ADDONS)/RaidPlaybook"

clean:           ## Remove build output
	rm -rf $(DIST)
