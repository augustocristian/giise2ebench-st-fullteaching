#!/usr/bin/env bash
# Deploys the FullTeaching SUT with Docker Compose. All GIISE2EBench demonstrators share this interface.
# Documentation: https://github.com/augustocristian/giise2ebench#deployment-of-the-suts
#
# Usage: ./deploy.sh [up|down|logs|build|images|fetch] [--no-build]
#   up       fetch the SUT if needed, build, start and wait until it answers (default)
#   down     stop the SUT and delete its data
#   logs     print the logs of the SUT
#   build    build the images of the SUT
#   images   list the images built by "build"
#   fetch    download the SUT again (only for SUTs that are not committed)

set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

# ── SUT configuration (the only block that differs between demonstrators) ────
PROJECT="fullteaching"
URL="https://localhost:5000"
COMPOSE_ARGS=(-f sut/docker-compose.yml -f docker-compose.sut-openvidu.yml)
SERVICES=()
IMAGES=(fullteaching-full-teaching)
is_ready() {
    compose logs full-teaching 2>&1 | grep "Started Application" >/dev/null && curl -ksf -o /dev/null "$URL"
}
REPO_URL="https://github.com/giis-uniovi/retorch-st-fullteaching.git"
REF="${FULLTEACHING_REF:-86bb66e9bf93e5e3cd440933aac18017d4e6b6b1}"   # pinned commit; override it with FULLTEACHING_REF=<commit or branch>
sut_present() { [ -f sut/docker-compose.yml ] && [ -d testselenium-java ]; }
fetch_sut() {
    if [ "${1:-}" != "--force" ] && sut_present; then return 0; fi
    local tmp
    tmp="$(mktemp -d)"
    echo "==> Fetching $REPO_URL at $REF"
    git init -q "$tmp/repo"
    git -C "$tmp/repo" config core.longpaths true
    git -C "$tmp/repo" fetch -q --depth 1 "$REPO_URL" "$REF"
    git -C "$tmp/repo" checkout -q FETCH_HEAD
    rm -rf "$tmp/repo/.git" sut testselenium-java
    mv "$tmp/repo/sut" sut
    mv "$tmp/repo" testselenium-java
    # Upstream builds the SUT from ./sut relative to the suite, but here sut/ lives at the repository root.
    sed -i.bak 's#^\([[:space:]]*context:[[:space:]]*\)\./sut[[:space:]]*$#\1../sut#' testselenium-java/docker-compose.yml
    rm -f testselenium-java/docker-compose.yml.bak
    rm -rf "$tmp"
}
after_up() { :; }

# ── Common to every demonstrator ─────────────────────────────────────────────
compose() { docker compose -p "$PROJECT" "${COMPOSE_ARGS[@]}" "$@"; }

COMMAND="up"
BUILD_FLAG="--build"
for arg in "$@"; do
    case "$arg" in
        up|down|logs|build|images|fetch) COMMAND="$arg" ;;
        --no-build) BUILD_FLAG="--no-build" ;;
        -h|--help) sed -n '2,11p' "deploy.sh" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "Unknown argument: $arg (see ./deploy.sh --help)" >&2; exit 1 ;;
    esac
done

case "$COMMAND" in
    images) printf '%s\n' "${IMAGES[@]}" ;;
    fetch)  fetch_sut --force ;;
    build)  fetch_sut; compose build ;;
    logs)   if sut_present; then compose logs --no-color; fi ;;
    down)   if sut_present; then compose down -v --remove-orphans; fi ;;
    up)
        fetch_sut
        compose up -d "$BUILD_FLAG" ${SERVICES[@]+"${SERVICES[@]}"}
        echo "==> Waiting for the SUT ($URL)"
        SECONDS=0
        until is_ready; do
            if [ "$SECONDS" -ge 300 ]; then
                echo "ERROR: the SUT did not become ready within 5 minutes." >&2
                compose ps -a >&2
                compose logs --no-color --tail 100 >&2
                exit 1
            fi
            sleep 5
        done
        after_up
        echo "==> SUT ready after ${SECONDS}s: $URL"
        ;;
esac
