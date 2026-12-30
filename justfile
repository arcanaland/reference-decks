alias reuse := lint-reuse

cartomancer_version := "0.3.1"

default:
    @just --list

check: lint-reuse validate

# REUSE compliance of every file in the repo
lint-reuse:
    uvx reuse lint

# Validate decks against the libarcana
validate *decks:
    #!/usr/bin/env bash
    set -euo pipefail
    decks=({{decks}})
    if [ ${#decks[@]} -eq 0 ]; then
        for toml in */deck.toml; do decks+=("${toml%/deck.toml}"); done
    fi
    status=0
    for deck in "${decks[@]}"; do
        echo "== $deck"
        uvx --python '>=3.14' --from 'arcana-cartomancer=={{cartomancer_version}}' cartomancer validate "./$deck" || status=1
    done
    exit $status

# Render a deck's release notes (add --apply to splice into the live release)
release-notes deck *args:
    ./tools/release_notes.py {{deck}} {{args}}

# Fail if any live release body has drifted from the generated notes
check-release-notes:
    ./tools/release_notes.py --all --check

# Render index.json to stdout (pass --apply or --check)
index *args:
    ./tools/gen_index.py {{args}}

# Fail if index.json has drifted from the live releases (needs gh)
check-index:
    ./tools/gen_index.py --check

# Unit tests for the tools
test-tools:
    uv run --with pytest pytest tools/
