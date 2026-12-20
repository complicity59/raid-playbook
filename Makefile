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
# TEMPORARY: `make deploy` pushes to a test server for validation until the site moves to official infra.
# Web server for `make deploy`: IP or DNS name, the Ubuntu server's ssh username and the private key file to
# log in with. Each is asked for when not set. DEPLOY_PATH is the nginx document root.
HOST        ?=
DEPLOY_USER ?=
DEPLOY_KEY  ?=
DEPLOY_PATH ?= /var/www/html
# Where the versioned addon zips go on the server; nginx serves it at /downloads/. Old zips are kept, so links
# to a specific version keep working.
DOWNLOAD_PATH ?= /var/www/downloads
# 1 = show what `make deploy` would change without changing anything.
DRY_RUN     ?= 0

LUA_DIRS := src tools spec content

BUILD_FLAGS := --content content --out $(DIST) --version $(VERSION) --interface $(INTERFACE) \
               $(if $(filter 1,$(EXAMPLES)),--examples)

.PHONY: help build preview addon web test golden lint fmt fmt-check check package install deploy clean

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

deploy: package  ## Upload dist/web and the addon zip to the web server with rsync (DRY_RUN=1 to preview)
	@host="$(HOST)"; user="$(DEPLOY_USER)"; key="$(DEPLOY_KEY)"; \
	if [ -z "$$host" ]; then printf 'Server IP or DNS name: '; read host; fi; \
	test -n "$$host" || { echo "no host given"; exit 1; }; \
	if [ -z "$$user" ]; then printf 'Server username: '; read user; fi; \
	test -n "$$user" || { echo "no username given"; exit 1; }; \
	if [ -z "$$key" ]; then printf 'SSH private key path (e.g. ~/.ssh/id_ed25519): '; read key; fi; \
	case "$$key" in "~/"*) key="$$HOME/$${key#"~/"}";; esac; \
	test -f "$$key" || { echo "no such key file: $$key"; exit 1; }; \
	target="$$user@$$host:$(DEPLOY_PATH)/"; \
	echo "Deploying $(DIST)/web/ ($(VERSION)) to $$target with key $$key"; \
	$(NIX) rsync -rlvz --delete --chmod=D755,F644 $(if $(filter 1,$(DRY_RUN)),--dry-run) \
	  -e "ssh -i '$$key'" "$(DIST)/web/" "$$target" && \
	echo "Uploading $(DIST)/RaidPlaybook-$(VERSION).zip to $$user@$$host:$(DOWNLOAD_PATH)/" && \
	$(NIX) rsync -lvz --chmod=F644 $(if $(filter 1,$(DRY_RUN)),--dry-run) \
	  -e "ssh -i '$$key'" "$(DIST)/RaidPlaybook-$(VERSION).zip" "$$user@$$host:$(DOWNLOAD_PATH)/"

clean:           ## Remove build output
	rm -rf $(DIST)
