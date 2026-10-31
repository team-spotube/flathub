APP_ID      := org.spotube.spotube
MANIFEST    := $(APP_ID).yml
BUILD_DIR   := build
REPO_DIR    := repo
STATE_DIR   := .flatpak-builder
BUNDLE      := $(APP_ID).flatpak
ARCH        ?= $(shell flatpak --default-arch)

# Distro flatpak-builder if present, else the one inside org.flatpak.Builder
FLATPAK_BUILDER ?= $(if $(shell command -v flatpak-builder 2>/dev/null),flatpak-builder,flatpak run --env=FLATPAK_USER_DIR=$(HOME)/.local/share/flatpak --command=flatpak-builder org.flatpak.Builder)
# Linter shipped as a Flatpak: flatpak install flathub org.flatpak.Builder
LINTER ?= flatpak run --command=flatpak-builder-lint org.flatpak.Builder
# External data checker: flatpak install flathub org.flathub.flatpak-external-data-checker
EXTERNAL_DATA_CHECKER ?= flatpak run --command=flatpak-external-data-checker org.flathub.flatpak-external-data-checker

.DEFAULT_GOAL := help
.PHONY: help deps build install run run-shell lint lint-manifest lint-repo lint-appstream \
        repo bundle update-sources check-updates clean distclean

help: ## Show this help
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z_-]+:.*## / {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

deps: ## Install flatpak-builder, the linter, the data checker and the GNOME runtime/SDK
	flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo
	flatpak install --user -y flathub org.flatpak.Builder org.flathub.flatpak-external-data-checker
	flatpak install --user -y flathub org.gnome.Platform//51 org.gnome.Sdk//51

build: ## Build the app into ./build (no install)
	$(FLATPAK_BUILDER) --arch=$(ARCH) --force-clean --user --install-deps-from=flathub \
		--state-dir=$(STATE_DIR) $(BUILD_DIR) $(MANIFEST)

install: ## Build and install the app for the current user
	$(FLATPAK_BUILDER) --arch=$(ARCH) --force-clean --user --install --install-deps-from=flathub \
		--state-dir=$(STATE_DIR) $(BUILD_DIR) $(MANIFEST)

run: ## Run the installed app
	flatpak run --user $(APP_ID)

run-shell: ## Open a shell inside the built sandbox (needs `make build`)
	$(FLATPAK_BUILDER) --run $(BUILD_DIR) $(MANIFEST) sh

lint: lint-manifest lint-repo ## Run every Flathub lint (manifest, then built repo + appstream)

lint-manifest: ## Lint the manifest
	$(LINTER) manifest $(MANIFEST)

repo: ## Build and export an OSTree repo to ./repo (needed for lint-repo)
	$(FLATPAK_BUILDER) --arch=$(ARCH) --force-clean --user --install-deps-from=flathub \
		--state-dir=$(STATE_DIR) --repo=$(REPO_DIR) $(BUILD_DIR) $(MANIFEST)

lint-repo: repo ## Lint the exported OSTree repo (metadata, permissions, appstream, icons)
	$(LINTER) repo $(REPO_DIR)

lint-appstream: build ## Validate the metainfo the app ships
	$(LINTER) appstream $(BUILD_DIR)/files/share/metainfo/$(APP_ID).metainfo.xml

bundle: repo ## Create a single-file .flatpak bundle from ./repo
	flatpak build-bundle --arch=$(ARCH) $(REPO_DIR) $(BUNDLE) $(APP_ID)

check-updates: ## Check x-checker-data sources for newer upstream releases (read-only)
	$(EXTERNAL_DATA_CHECKER) $(MANIFEST)

update-sources: ## Check for updates and apply them to the manifest in place
	$(EXTERNAL_DATA_CHECKER) --edit-only $(MANIFEST)

clean: ## Remove build output, repo and bundle
	rm -rf $(BUILD_DIR) $(REPO_DIR) $(BUNDLE)

distclean: clean ## Also remove the flatpak-builder cache
	rm -rf $(STATE_DIR)
