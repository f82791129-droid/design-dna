#!/bin/bash
# SessionStart hook: installs the deterministic color-measurement toolchain
# (scripts/ → sharp) so measure-colors, verify, and the test suite run instantly
# in Claude Code cloud sessions.
set -euo pipefail

# Only run in Claude Code on the web; local machines manage their own deps.
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"

# Reinstall only when this script or the manifest changed since the last
# successful install. The hash file lives inside node_modules (gitignored),
# so it disappears together with the packages.
hashes=scripts/node_modules/.session-start.sha256
if ! sha256sum --check --status "$hashes" 2>/dev/null; then
  rm -f "$hashes"
  echo "design-dna: installing scripts/ dependencies (sharp)…" >&2
  npm install --prefix ./scripts --no-audit --no-fund --no-update-notifier --loglevel=error >&2
  sha256sum .claude/hooks/session-start.sh scripts/package.json > "$hashes"
  echo "design-dna: dependencies ready." >&2
else
  echo "design-dna: dependencies up to date, skipping install." >&2
fi
