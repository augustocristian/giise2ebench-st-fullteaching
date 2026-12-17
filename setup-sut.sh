#!/usr/bin/env bash
# setup-sut.sh - Fetch the SUT and the Selenium test suite for this benchmark.
#
# Clones https://github.com/giis-uniovi/retorch-st-fullteaching and splits it into:
#   ./sut            - the FullTeaching application (System Under Test)
#   ./testselenium-java   - everything else (Selenium/Java E2E test suite, RETORCH
#                        config, pom.xml, docker-compose files, etc.)
#
# Both folders are gitignored: they are fetched on demand, never committed.
# The upstream commit is pinned, so every run fetches the same version of both folders.
# Set FULLTEACHING_REF=<commit or branch> to fetch another one (e.g. FULLTEACHING_REF=main).
#
# Usage: ./setup-sut.sh

set -euo pipefail

REPO_URL="https://github.com/giis-uniovi/retorch-st-fullteaching.git"
REF="${FULLTEACHING_REF:-86bb66e9bf93e5e3cd440933aac18017d4e6b6b1}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SUT_DIR="$ROOT_DIR/sut"
TEST_DIR="$ROOT_DIR/testselenium-java"

TMP_DIR="$(mktemp -d)"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

echo "==> Fetching $REPO_URL at $REF"
git init -q "$TMP_DIR/repo"
git -C "$TMP_DIR/repo" config core.longpaths true
git -C "$TMP_DIR/repo" fetch -q --depth 1 "$REPO_URL" "$REF"
git -C "$TMP_DIR/repo" checkout -q FETCH_HEAD

if [ ! -d "$TMP_DIR/repo/sut" ]; then
    echo "ERROR: expected 'sut' folder not found in cloned repo." >&2
    exit 1
fi

echo "==> Refreshing $SUT_DIR"
rm -rf "$SUT_DIR"
mv "$TMP_DIR/repo/sut" "$SUT_DIR"

echo "==> Refreshing $TEST_DIR"
rm -rf "$TEST_DIR"
rm -rf "$TMP_DIR/repo/.git"
mkdir -p "$TEST_DIR"
# shopt -s dotglob so hidden files (.retorch, .gitignore, .github, ...) move too
shopt -s dotglob
mv "$TMP_DIR/repo"/* "$TEST_DIR"/
shopt -u dotglob

# Upstream builds the SUT from ./sut relative to testselenium-java/, but here sut/ lives at the repo
# root (testselenium-java/sut must not exist). Point the compose build context at ../sut instead.
COMPOSE_FILE="$TEST_DIR/docker-compose.yml"
if [ -f "$COMPOSE_FILE" ]; then
    sed -i.bak 's#^\([[:space:]]*context:[[:space:]]*\)\./sut[[:space:]]*$#\1../sut#' "$COMPOSE_FILE"
    rm -f "$COMPOSE_FILE.bak"
    if ! grep -qE '^[[:space:]]*context:[[:space:]]*\.\./sut[[:space:]]*$' "$COMPOSE_FILE"; then
        echo "ERROR: could not point the build context of $COMPOSE_FILE at ../sut (upstream layout changed?)." >&2
        exit 1
    fi
fi

echo "==> Done"
echo "    sut/           -> $SUT_DIR"
echo "    testselenium-java/ -> $TEST_DIR"
