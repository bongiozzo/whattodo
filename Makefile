# Makefile for the Text workplace.
#
# This repository is the Text itself plus mkdocs.yml.
# mkdocs.yml describes the Text structure that drives the site and the EPUB.
# All build machinery lives in the text-forge plugin.
#
# Running `make` with no target shows this help (see `help` target below).

.PHONY: all epub site serve clean help install publish obsidian ingest ingest-scope mental-models compass-update shared-goals-profile grammar books
.DEFAULT_GOAL := help

#--- Machinery location -----------------------------------------------------------
#
# Sibling repositories are looked up next to this directory: the workplace
# lives independently of the machinery, and an absolute path here would mean
# the Makefile knows someone else's directory layout.
#
#   make -e TEXT_FORGE_DIR=/path/to/text-forge ...   — override from the shell
#   make install                                      — verify everything is in place
#
# Target logic lives elsewhere: job assembly, ref resolution, and combination
# validation belong to the text-forge and shared-goals skill scripts. What
# stays here is make-argument parsing and workplace policy only.
TEXT_FORGE_DIR           ?= ../text-forge
SHARED_GOALS_SKILL_DIR ?= ../shared-goals-skill
COMPASS_SCRIPTS        ?= $(SHARED_GOALS_SKILL_DIR)/shared-goals/scripts
SETUP_SCRIPT           ?= $(COMPASS_SCRIPTS)/setup_shared_goals.py

HINDSIGHT_WRAPPER     ?= $(TEXT_FORGE_DIR)/scripts/hindsight-wtd-ingest-wrapper.py
MENTAL_MODELS_SCRIPT  ?= $(TEXT_FORGE_DIR)/scripts/hindsight-mental-models.py
GRAMMAR_RUN_SCRIPT    ?= $(TEXT_FORGE_DIR)/scripts/grammar-run.py
MENTAL_MODELS_FILE    ?= $(CURDIR)/MentalModels.yaml
SHARED_GOALS_ENV_FILE ?= $(CURDIR)/.env

#--- Workplace policy (what only the owner may choose) ---------------------------
# Writes to the platform/bank are off by default: preview first, APPLY=yes writes.
APPLY                ?= no
HINDSIGHT_API_URL    ?= http://localhost:8889
HINDSIGHT_BANK       ?= hermes
HINDSIGHT_STRATEGY   ?= wtd-primary
HINDSIGHT_BATCH_SIZE ?= 25

# Prompt-job runner: `stub` builds the job file without calling a model, so the
# recipe stays testable. Choosing the runner is workplace policy; assembling the
# job and checking the report are text-forge mechanics. Diff scope: wtd | all.
GRAMMAR_RUNNER        ?= pi
GRAMMAR_SCOPE         ?= wtd

# Profile name in the private vault's Terminal plugin: kept as a variable named
# after the target so `make help` does not repeat what the target already reads.
SHARED_GOALS_PROFILE ?= Shared Goals

# Ingest scope — the variables of one target (see `make ingest`); flag
# compatibility is validated by the wrapper, which also prints it on `make ingest-scope`.
CHAPTER ?=
SECTION   ?=
COMMIT    ?=
SINCE     ?=
AFTER     ?=
LIMIT     ?=
# With no scope variables the wrapper picks the range after the last ingest
# (auto-scope from the bank); HEADS=<n> overrides that with HEAD~N..HEAD.
HEADS     ?=
FULL      ?= no

# Variables filled by parsing the `make grammar <arg>` argument.
GRAMMAR_FILE  ?=
GRAMMAR_SINCE ?=

# `make grammar <arg>`: an existing path is a file, anything else is a ref.
# An explicit VAR=value on the command line still takes precedence.
ifeq (grammar,$(firstword $(MAKECMDGOALS)))
  GRAMMAR_ARG := $(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
  ifneq ($(GRAMMAR_ARG),)
    $(eval $(GRAMMAR_ARG):;@:)
    $(eval .PHONY: $(GRAMMAR_ARG))
    # The argument is a path or a ref: an existing path goes as --only (the whole
    # file), anything else as --since (a range from a commit). Telling them apart
    # is the only logic left here: the git ref check belongs to the runner, and
    # so does the message about a ref that does not resolve.
    ifeq ($(wildcard $(GRAMMAR_ARG)),)
      GRAMMAR_MODE := ref
      GRAMMAR_SINCE := $(GRAMMAR_ARG)
    else
      GRAMMAR_MODE := file
      GRAMMAR_FILE := $(GRAMMAR_ARG)
    endif
  else
    GRAMMAR_MODE := working
  endif
endif


help: ## Show available make targets
	@awk 'BEGIN {FS = ":.*?## "}; \
		/^##@/ { printf "\n%s\n", substr($$0, 5); next } \
		/^[a-zA-Z0-9_-]+:.*?##/ { \
			n = split($$2, parts, " \\| "); \
			printf "  make %-12s %s\n", $$1, parts[1]; \
			for (i = 2; i <= n; i++) printf "%20s%s\n", "", parts[i]; \
		}' $(MAKEFILE_LIST)

##@ Environment

install: ## Bootstrap: uv, pandoc, text-forge + shared-goals/skill, uv sync
	@# --- uv ---
	@if command -v uv >/dev/null 2>&1; then \
		echo "  ok    uv $$(uv --version)"; \
	else \
		echo "==> Installing uv..."; \
		curl -LsSf https://astral.sh/uv/install.sh | sh; \
		echo "  warn  Restart your shell or run: source $$HOME/.local/bin/env"; \
	fi
	@# --- pandoc ---
	@if command -v pandoc >/dev/null 2>&1; then \
		echo "  ok    $$(pandoc --version | head -n1)"; \
	elif [ "$$(uname -s)" = "Darwin" ]; then \
		echo "==> Installing pandoc via Homebrew..."; \
		brew install pandoc; \
	elif command -v apt-get >/dev/null 2>&1; then \
		echo "==> Installing pandoc via apt-get..."; \
		sudo apt-get update && sudo apt-get install -y pandoc; \
	elif command -v dnf >/dev/null 2>&1; then \
		echo "==> Installing pandoc via dnf..."; \
		sudo dnf install -y pandoc; \
	elif command -v pacman >/dev/null 2>&1; then \
		echo "==> Installing pandoc via pacman..."; \
		sudo pacman -S --noconfirm pandoc; \
	else \
		echo "  warn  pandoc not found. Install from https://pandoc.org/installing.html"; \
	fi
	@# --- text-forge (sibling repo) ---
	@if [ -d "$(TEXT_FORGE_DIR)/.git" ]; then \
		echo "==> Updating text-forge ($(TEXT_FORGE_DIR))..."; \
		git -C "$(TEXT_FORGE_DIR)" pull --ff-only; \
	elif [ -d "$(TEXT_FORGE_DIR)" ]; then \
		echo "  warn  $(TEXT_FORGE_DIR) exists but is not a git repo; skipping update"; \
	else \
		echo "==> Cloning text-forge into $(TEXT_FORGE_DIR)..."; \
		git clone https://github.com/shared-goals/text-forge.git "$(TEXT_FORGE_DIR)"; \
	fi
	@# --- shared-goals/skill (sibling repo) ---
	@if [ -d "$(SHARED_GOALS_SKILL_DIR)/.git" ]; then \
		echo "==> Updating shared-goals/skill ($(SHARED_GOALS_SKILL_DIR))..."; \
		git -C "$(SHARED_GOALS_SKILL_DIR)" pull --ff-only; \
	elif [ -d "$(SHARED_GOALS_SKILL_DIR)" ]; then \
		echo "  warn  $(SHARED_GOALS_SKILL_DIR) exists but is not a git repo; skipping update"; \
	else \
		echo "==> Cloning shared-goals/skill into $(SHARED_GOALS_SKILL_DIR)..."; \
		if git clone https://github.com/shared-goals/skill.git "$(SHARED_GOALS_SKILL_DIR)" 2>/dev/null; then :; \
		else echo "  warn  cannot clone into $(SHARED_GOALS_SKILL_DIR) — point SHARED_GOALS_SKILL_DIR"; \
		     echo "        at an existing skill checkout, or run where the path is writable"; fi; \
	fi
	@# --- Python deps ---
	uv sync --upgrade
	@# --- Shared Goals integration (asks only when .env is incomplete) ---
	@$(MAKE) --no-print-directory shared-goals-profile

obsidian: install ## Set up Obsidian: Templater plugin, scripts, hotkeys
	@mkdir -p .obsidian/plugins/templater-obsidian
	@if [ -f .obsidian/plugins/templater-obsidian/main.js ]; then \
		echo "  skip  Templater plugin already installed (.obsidian/plugins/templater-obsidian/main.js exists)"; \
	else \
		echo "==> Downloading Templater plugin (latest release)..."; \
		curl -fsSL https://api.github.com/repos/SilentVoid13/Templater/releases/latest \
			| python3 -c "\
import sys, json, urllib.request; \
assets = {a['name']: a['browser_download_url'] for a in json.load(sys.stdin)['assets']}; \
[(open('.obsidian/plugins/templater-obsidian/' + n, 'wb').write(urllib.request.urlopen(assets[n]).read()), print('  Downloaded', n)) \
  for n in ('main.js', 'manifest.json', 'styles.css') if n in assets]"; \
	fi
	@if [ -f .obsidian/community-plugins.json ]; then \
		if python3 -c "import sys,json; p=json.load(open('.obsidian/community-plugins.json')); sys.exit(0 if 'templater-obsidian' in p else 1)" 2>/dev/null; then \
			echo "  skip  Templater already listed in .obsidian/community-plugins.json"; \
		else \
			echo "==> Adding Templater to community plugins..."; \
			python3 -c "import json; f='.obsidian/community-plugins.json'; p=json.load(open(f)); p.append('templater-obsidian'); open(f,'w').write(json.dumps(p, indent=2))"; \
		fi \
	else \
		echo "==> Creating .obsidian/community-plugins.json..."; \
		echo '["templater-obsidian"]' > .obsidian/community-plugins.json; \
	fi
	@uv run text-forge obsidian install
	@echo "==> Force-updating Templater scripts from text-forge package..."
	@uv run python3 -c "\
import importlib.resources, shutil; \
src = importlib.resources.files('text_forge.obsidian') / 'scripts'; \
[(shutil.copy2(str(src / n), f'obsidian/scripts/{n}'), print(f'  updated obsidian/scripts/{n}')) \
  for n in ('insert_block.js', 'insert_image.js', 'insert_link.js')]"

##@ Build

serve: ## Run local preview server (fast, no EPUB)
	@if [ -f $(TEXT_FORGE_DIR)/text_forge/plugin.py ]; then \
		echo "==> text-forge source detected, reinstalling to pick up local changes..."; \
		uv pip install -e $(TEXT_FORGE_DIR) --force-reinstall --no-deps --quiet; \
	fi
	@echo "==> Checking for existing mkdocs process..."
	@pkill -f "mkdocs serve" || true
	@sleep 0.5
	cd $(CURDIR) && MKDOCS_GIT_COMMITTERS_ENABLED=false uv run python -m mkdocs serve --config-file=$(CURDIR)/mkdocs.yml

epub: ## Build EPUB only
	uv run text-forge epub --config mkdocs.yml

books: ## Regenerate text/books/*.md from livelib (fresh export + curation)
	uv run --project $(TEXT_FORGE_DIR) python -m text_forge.wtd_books_build $(CURDIR)

clean-cache: ## Drop livelib crawl caches (editions/works) — next build re-reads pages from livelib
	rm -f livelib-export/editions-cache.json livelib-export/works-cache.json
	@echo "caches dropped — next make books re-reads edition cards/contents"

site: ## Build MkDocs site + EPUB
	MKDOCS_GIT_COMMITTERS_ENABLED=false uv run text-forge build --config mkdocs.yml

all: ## Build everything (EPUB + site)
	MKDOCS_GIT_COMMITTERS_ENABLED=false uv run text-forge build --config mkdocs.yml

clean: ## Remove build artifacts
	rm -rf build/ public/

##@ Content workflows

summary: ## Prepare summary source (then run summarize prompt)
	@mkdir -p build
	uv run python $(TEXT_FORGE_DIR)/scripts/mkdocs-combine.py mkdocs.yml \
		--mode summary \
		--exclude p3-summary.md \
		--index-output build/heading_index.json \
		> build/summary_source.md
	@echo "✓ Source prepared: build/summary_source.md + build/heading_index.json"
	@echo "→ Then: env -u VIRTUAL_ENV uv run --project $(TEXT_FORGE_DIR) python $(TEXT_FORGE_DIR)/scripts/job.py --prompt summarize --input build/summary_source.md --out build/summary-job.md"

grammar: ## Grammar check: <file.md> — that file whole, <sha> — since that commit inclusive, no argument — working tree | vars: GRAMMAR_SCOPE=wtd|all, GRAMMAR_RUNNER=pi|stub
	@# Three scopes through one target: working tree, ref, file. Parsing `<arg>`
	@# is the only logic that stays here: only the side standing in the working
	@# directory can tell an existing path from a ref name.
	@# Values are passed unquoted: the shell strips one level of quoting, so a
	@# quote inside the string would reach git as part of the value ("not a ref
	@# or commit: 'HEAD~3'"). Chapter slugs and ref names contain no spaces;
	@# the file path is made absolute by make (abspath), not by the shell.
	@if [ ! -f "$(GRAMMAR_RUN_SCRIPT)" ]; then \
		echo "Error: grammar runner not found: $(GRAMMAR_RUN_SCRIPT)"; \
		echo "Run: make install"; \
		exit 1; \
	fi
	@ARGS=""; \
	if [ -n "$(GRAMMAR_FILE)" ];  then ARGS="$$ARGS --only $(abspath $(GRAMMAR_FILE))"; fi; \
	if [ -n "$(GRAMMAR_SINCE)" ]; then ARGS="$$ARGS --since $(GRAMMAR_SINCE)"; fi; \
	env -u VIRTUAL_ENV uv run --project "$(TEXT_FORGE_DIR)" python "$(GRAMMAR_RUN_SCRIPT)" \
		--root $(CURDIR) --scope $(GRAMMAR_SCOPE) $$ARGS \
		--runner $(GRAMMAR_RUNNER)
	@# A file outside the working directory: the wtd scope does not find it, and
	@# the runner says so in its own words — not paraphrased here.

##@ Publishing

# Manual bank wipe (also via a text-forge script, preview without --yes):
#   env -u VIRTUAL_ENV uv run --project $(TEXT_FORGE_DIR) python \
#     $(TEXT_FORGE_DIR)/scripts/hindsight-wipe-documents-by-tag.py \
#     --api-url $(HINDSIGHT_API_URL) --bank $(HINDSIGHT_BANK) --tag wtd --tag current \
#     [--tag chapter:<slug>] [--yes]
ingest: ## Hindsight: scope — after the last ingest by default | vars: AFTER=ref, HEADS=n, COMMIT=ref, CHAPTER=slug SECTION=anchor, FULL=yes, APPLY=yes | flag compatibility: make ingest-scope
	@if [ ! -f "$(HINDSIGHT_WRAPPER)" ]; then \
		echo "Error: Hindsight wrapper not found: $(HINDSIGHT_WRAPPER)"; \
		echo "Run: make install"; \
		exit 1; \
	fi
	@ARGS="--root $(CURDIR) --api-url $(HINDSIGHT_API_URL) --bank $(HINDSIGHT_BANK) --strategy $(HINDSIGHT_STRATEGY) --batch-size $(HINDSIGHT_BATCH_SIZE)"; \
	if [ "$(FULL)" = "yes" ];    then ARGS="$$ARGS --all"; fi; \
	if [ -n "$(CHAPTER)" ];      then ARGS="$$ARGS --chapter $(CHAPTER)"; fi; \
	if [ -n "$(SECTION)" ];      then ARGS="$$ARGS --section $(SECTION)"; fi; \
	if [ -n "$(COMMIT)" ];       then ARGS="$$ARGS --commit $(COMMIT)"; fi; \
	if [ -n "$(SINCE)" ];        then ARGS="$$ARGS --since $(SINCE)"; fi; \
	if [ -n "$(AFTER)" ];        then ARGS="$$ARGS --after $(AFTER)"; fi; \
	if [ -n "$(HEADS)" ] && [ -z "$(AFTER)$(SINCE)$(COMMIT)$(CHAPTER)" ] && [ "$(FULL)" != "yes" ]; then \
	  ARGS="$$ARGS --after HEAD~$(HEADS)"; \
	fi; \
	if [ -n "$(LIMIT)" ];        then ARGS="$$ARGS --limit $(LIMIT)"; fi; \
	if [ "$(APPLY)" = "yes" ];   then ARGS="$$ARGS --yes"; fi; \
	echo "==> Hindsight"; \
	env -u VIRTUAL_ENV uv run --project "$(TEXT_FORGE_DIR)" python "$(HINDSIGHT_WRAPPER)" $$ARGS
	@echo "   (flag compatibility: make ingest-scope)"

ingest-scope: ## Print the Hindsight scope grammar (which flags combine)
	@if [ ! -f "$(HINDSIGHT_WRAPPER)" ]; then \
		echo "Error: Hindsight wrapper not found: $(HINDSIGHT_WRAPPER)"; \
		echo "Run: make install"; \
		exit 1; \
	fi
	@env -u VIRTUAL_ENV uv run --project "$(TEXT_FORGE_DIR)" python "$(HINDSIGHT_WRAPPER)" \
		--root "$(CURDIR)" --scope
	@# The grammar lives in the wrapper — the source of truth about scopes; the
	@# target only relays it to the terminal instead of restating someone else's
	@# rules here.

mental-models: ## MentalModels.yaml -> Hindsight mental models | vars: APPLY=yes to write (default: preview)
	@if [ ! -f "$(MENTAL_MODELS_SCRIPT)" ]; then \
		echo "Error: script not found: $(MENTAL_MODELS_SCRIPT)"; \
		exit 1; \
	fi
	@if [ ! -f "$(MENTAL_MODELS_FILE)" ]; then \
		echo "Error: models file not found: $(MENTAL_MODELS_FILE)"; \
		exit 1; \
	fi
	@if [ "$(APPLY)" = "yes" ]; then MODE="live"; ARGS="--yes"; else MODE="preview"; ARGS=""; fi; \
	echo "==> Mental models $$MODE"; \
	env -u VIRTUAL_ENV uv run python "$(MENTAL_MODELS_SCRIPT)" \
		--api-url $(HINDSIGHT_API_URL) --bank $(HINDSIGHT_BANK) \
		--models "$(MENTAL_MODELS_FILE)" $$ARGS

compass-update: ## Compass.md -> Shared Goals status/update | reads .env: API base URL, agent key, vault path
	@if [ ! -f "$(COMPASS_SCRIPTS)/compass-update.py" ]; then \
		echo "Error: Shared Goals skill script not found: $(COMPASS_SCRIPTS)/compass-update.py"; \
		echo "Run: make install"; \
		exit 1; \
	fi
	@# The Compass note path: vault from .env, home directory otherwise. The .env
	@# is not sourced or exported here — it is read by the same parser as every
	@# other .env (env_file.load_env_file, stdlib) and reaches the script as one
	@# environment variable. It is computed here because the home directory of
	@# the process running make is not necessarily where the vault lives.
	@# The runner: the skill's uv project is its scripts/ directory (the
	@# pyproject with pyyaml/rich lives there, not at the repo root). PATH
	@# initialization for non-interactive shells (the vault's Terminal profile)
	@# is owned by the profile command itself — generated by the skill's
	@# setup script — so here a plain `command -v uv` is enough.
	@SHARED_GOALS_PYTHON="python3"; \
	if command -v uv >/dev/null 2>&1 && [ -f "$(COMPASS_SCRIPTS)/pyproject.toml" ]; then \
		SHARED_GOALS_PYTHON="uv --project $(COMPASS_SCRIPTS) run python"; \
	else \
		echo "  warn  uv not found (or the skill scripts are not a uv project) — falling back to python3; platform deps may be missing (run: make install)"; \
	fi; \
	COMPASS_MD="$$(python3 -c \
		'import sys, pathlib; sys.path.insert(0, "$(COMPASS_SCRIPTS)"); import env_file; \
vault = env_file.load_env_file("$(SHARED_GOALS_ENV_FILE)").get("OBSIDIAN_VAULT_PATH", "") or str(pathlib.Path.home()); \
print(pathlib.Path(vault).expanduser() / "Compass.md")')"; \
	echo "==> Compass: $$COMPASS_MD"; \
	$$SHARED_GOALS_PYTHON "$(COMPASS_SCRIPTS)/compass-update.py" --env-file "$(SHARED_GOALS_ENV_FILE)" --compass-path "$$COMPASS_MD"

shared-goals-profile: ## Shared Goals onboarding: asks only the .env values still missing, installs the vault terminal profile
	@# The profile name is the SHARED_GOALS_PROFILE variable (default "Shared Goals").
	@# All onboarding logic lives in the skill's script: which values are still
	@# missing, what counts as an existing vault, what the Terminal plugin's
	@# profile must look like (the plugin validates its shape strictly). What
	@# stays here is the script path and the profile name: two workplace policies,
	@# nothing more.
	@if [ ! -f "$(SETUP_SCRIPT)" ]; then \
		echo "Error: Shared Goals setup script not found: $(SETUP_SCRIPT)"; \
		echo "Run: make install  (or set SHARED_GOALS_SKILL_DIR / SETUP_SCRIPT to a skill checkout)"; \
		exit 1; \
	fi
	@python3 "$(SETUP_SCRIPT)" --env-file "$(SHARED_GOALS_ENV_FILE)" --workplace "$(CURDIR)" --profile-name "$(SHARED_GOALS_PROFILE)"

publish: ## Interactive publish: optional commit, tag, push
	@printf 'Check grammar of the working tree before publishing? [y/N] '; \
	read -r DO_GRAMMAR; \
	echo; \
	case "$$DO_GRAMMAR" in \
		y|Y|yes|YES) \
			echo "==> grammar: working tree..."; \
			$(MAKE) --no-print-directory grammar || exit 1; \
			echo; \
			echo "report: build/grammar-report.md"; \
			echo "publish stopped: fix the findings and run make publish again."; \
			exit 1;; \
	esac
	@TAG_CREATED="no"; \
	NEW_TAG=""; \
	BRANCH=$$(git rev-parse --abbrev-ref HEAD); \
	if ! git diff --quiet --ignore-submodules=all || ! git diff --cached --quiet --ignore-submodules=all; then \
		echo "Last 5 commits — for the message style:"; \
		git --no-pager log -5 --pretty='  %h  %ad  %s' --date=short; \
		echo; \
		echo "Working tree is dirty:"; \
		git status --short --ignore-submodules=all; \
		echo "Enter commit message draft (type 'no' to abort publish):"; \
		read -r COMMIT_MSG; \
		if [ "$$COMMIT_MSG" = "no" ] || [ "$$COMMIT_MSG" = "NO" ] || [ "$$COMMIT_MSG" = "No" ]; then \
			echo "Publish aborted."; \
			exit 1; \
		fi; \
		if [ -z "$$COMMIT_MSG" ]; then \
			echo "Error: commit message cannot be empty"; \
			exit 1; \
		fi; \
		git add -A; \
		git commit -e -m "$$COMMIT_MSG" || exit 1; \
	fi; \
	echo "Create and push a version tag? [y/N]"; \
	read -r DO_TAG; \
	case "$$DO_TAG" in \
		y|Y|yes|YES) \
			LATEST=$$(git tag --sort=-version:refname | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$$' | head -1); \
			if [ -z "$$LATEST" ]; then \
				LATEST="v0.0.0"; \
			fi; \
			echo "Current: $$LATEST"; \
			MAJOR=$$(echo "$$LATEST" | sed 's/^v\([0-9]*\)\..*/\1/'); \
			MINOR=$$(echo "$$LATEST" | sed 's/^v[0-9]*\.\([0-9]*\)\..*/\1/'); \
			PATCH=$$(echo "$$LATEST" | sed 's/^v[0-9]*\.[0-9]*\.\([0-9]*\)$$/\1/'); \
			echo "Version bump [major/minor/patch] (default: patch):"; \
			read -r BUMP; \
			BUMP=$${BUMP:-patch}; \
			case "$$BUMP" in \
				patch) NEW_TAG="v$$MAJOR.$$MINOR.$$((PATCH + 1))" ;; \
				minor) NEW_TAG="v$$MAJOR.$$((MINOR + 1)).0" ;; \
				major) NEW_TAG="v$$((MAJOR + 1)).0.0" ;; \
				*) echo "Error: use major, minor, or patch"; exit 1 ;; \
			esac; \
			echo "New tag: $$NEW_TAG"; \
			if git rev-parse -q --verify "refs/tags/$$NEW_TAG" >/dev/null; then \
				echo "Error: tag $$NEW_TAG already exists"; \
				exit 1; \
			fi; \
			sed -i.bak -E "s/^version = \"[^\"]*\"/version = \"$${NEW_TAG#v}\"/" pyproject.toml && rm -f pyproject.toml.bak; \
			git add pyproject.toml; \
			git diff --cached --quiet || git commit -q -m "chore: version $${NEW_TAG#v}" -- pyproject.toml; \
			git tag -a "$$NEW_TAG" -m "Release $$NEW_TAG"; \
			TAG_CREATED="yes"; \
			;; \
		*) \
			echo "Skipping tag creation."; \
			;; \
	esac; \
	echo "Push branch $$BRANCH to origin? [y/N]"; \
	read -r DO_PUSH; \
	case "$$DO_PUSH" in \
		y|Y|yes|YES) \
			if [ "$$TAG_CREATED" = "yes" ]; then \
				git push origin "$$BRANCH" "$$NEW_TAG"; \
				echo "Tag pushed: $$NEW_TAG"; \
				if command -v gh >/dev/null 2>&1; then \
					gh release create "$$NEW_TAG" --title "$$NEW_TAG" --generate-notes; \
					echo "GitHub release created: https://github.com/bongiozzo/whattodo/releases/tag/$$NEW_TAG"; \
				else \
					echo "gh CLI not found; skipped GitHub release creation"; \
				fi; \
			else \
				git push origin "$$BRANCH"; \
			fi; \
			echo "Publish completed."; \
			;; \
		*) \
			echo "Push skipped."; \
			;; \
	esac
