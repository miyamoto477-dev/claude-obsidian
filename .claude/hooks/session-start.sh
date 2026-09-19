#!/bin/bash
# Project-scope SessionStart hook (NOT the plugin hook in hooks/hooks.json).
#
# Installs the third-party Agent Skills that .gitignore keeps out of the tree,
# so cloud sessions — which clone fresh into a throwaway container — have them.
# Scope is deliberately narrow:
#   * cloud only; a local clone never downloads 33MB it did not ask for
#   * skipped once .agents/skills/ is populated
#   * never fatal; a failed install must not block the session
#   * touches nothing under skills/, hooks/, or the release allowlist
#
# Restore by hand with: npx skills add alirezarezvani/claude-skills
set -euo pipefail

# The source is hardcoded because skills-lock.json is gitignored here and so is
# absent from a fresh clone. Change both together if the source ever moves.
SKILLS_SOURCE="alirezarezvani/claude-skills"

# Local clones manage their own environment.
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel)}"

log() { echo "[session-start] $*"; }

if [ -n "$(ls -A .agents/skills 2>/dev/null || true)" ]; then
  exit 0
fi

if ! command -v npx >/dev/null 2>&1; then
  log "WARNING: npx not found -> skipping skill install"
  exit 0
fi

log "installing Agent Skills from $SKILLS_SOURCE"
if npx --yes skills add "$SKILLS_SOURCE" </dev/null >/dev/null 2>&1; then
  # pipefail turns a missing directory into a failed pipeline; absorb it.
  log "skills ready ($(ls .agents/skills 2>/dev/null | wc -l || true) installed)"
else
  log "WARNING: failed to install skills from $SKILLS_SOURCE; continuing without them"
fi
