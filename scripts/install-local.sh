#!/usr/bin/env bash
# Install antigravity-kit from a local checkout.
#
#   scripts/install-local.sh [--no-status] [install.sh options...]
#
# Run from anywhere; the script locates the repository through its own path.
# All unrecognized options are forwarded directly to ./install.sh.
set -euo pipefail

NO_STATUS=0
RUN_POST_STATUS=1
FORWARD_ARGS=()

usage() {
	cat <<'EOF'
Install antigravity-kit from this local repository.

Usage: scripts/install-local.sh [--no-status] [install.sh options...]

Wrapper options:
  --no-status     Skip running `./install.sh --status` after installation
  -h, --help      Show this help

All other options are forwarded to ./install.sh:
  --status        Check installed scripts, hooks, rules, caveman, scheduler, and T3 sync
  --dry-run       Print planned actions without changing files
  --standalone    Install standalone Antigravity backend (agy-idle-compact, no T3)
  --with-t3       Force T3 Code backend (t3-antigravity-idle-compact + instance sync)
  --no-scheduler  Skip systemd (Linux) / launchd (macOS) timer setup (alias: --no-systemd)
  --no-hooks      Skip merging entries into ~/.gemini/config/hooks.json
  --no-rules      Skip appending the Work Efficiently block to ~/.gemini/config/GEMINI.md
  --uninstall     Remove installed scripts, scheduler units, and hook entries
EOF
}

for arg in "$@"; do
	case "$arg" in
		-h | --help)
			usage
			exit 0
			;;
		--no-status)
			NO_STATUS=1
			;;
		--dry-run | --uninstall | --status | --check)
			RUN_POST_STATUS=0
			FORWARD_ARGS+=("$arg")
			;;
		*)
			FORWARD_ARGS+=("$arg")
			;;
	esac
done

SCRIPT_PATH="${BASH_SOURCE[0]}"
while [ -L "$SCRIPT_PATH" ]; do
	LINK_TARGET=$(readlink "$SCRIPT_PATH")
	case "$LINK_TARGET" in
		/*) SCRIPT_PATH="$LINK_TARGET" ;;
		*) SCRIPT_PATH="$(dirname -- "$SCRIPT_PATH")/$LINK_TARGET" ;;
	esac
done
REPO_ROOT=$(CDPATH='' cd -- "$(dirname -- "$SCRIPT_PATH")/.." && pwd -P)

step() { printf '\n▶ %s\n' "$1"; }
done_step() { printf '✓ %s\n' "$1"; }

step "install antigravity-kit from $REPO_ROOT"
"$REPO_ROOT/install.sh" ${FORWARD_ARGS[@]+"${FORWARD_ARGS[@]}"}

if [ "$NO_STATUS" -eq 0 ] && [ "$RUN_POST_STATUS" -eq 1 ]; then
	step "verify installation status"
	"$REPO_ROOT/install.sh" --status
fi

done_step "antigravity-kit local install finished"
