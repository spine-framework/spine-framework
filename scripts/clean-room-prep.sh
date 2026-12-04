#!/usr/bin/env bash
# clean-room-prep.sh — repo-only helper for the clean-room walkthrough
# (docs/audit/clean-room-walkthrough.md). NOT shipped in the npm package.
#
# What it does:
#   a) `npm pack` the framework in the repo root (runs the prepack/postpack
#      staging hooks — safe, they clean up after themselves)
#   b) create a fresh temp dir (default: $TMPDIR/spine-clean-room, override
#      with CLEAN_ROOM_DIR=/path)
#   c) `npm init -y` + `npm install <tgz>` — mimics a real consumer install
#   d) `npx spine-framework init` — scaffolds the project. As of this writing
#      init is FULLY NON-INTERACTIVE: it takes an optional [dir] positional,
#      prints progress, and exits — no prompts. If that changes, the prompts
#      to expect are: none for paths (defaults to cwd); it hard-fails
#      (exit 1, no prompt) if .framework/ already exists.
#   e) print the .env vars the user must fill before anything runs
#   f) print the next-step commands
#
# Idempotent: each run re-packs and recreates the clean-room dir from scratch.
# Re-running never touches the repo except leaving a fresh *.tgz in root.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="${CLEAN_ROOM_DIR:-${TMPDIR:-/tmp}/spine-clean-room}"

log()  { printf '\033[1;34m[clean-room]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[clean-room]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[clean-room]\033[0m %s\n' "$*" >&2; exit 1; }

cd "$REPO_ROOT"
[ -f package.json ] || die "package.json not found in $REPO_ROOT"

PKG_NAME="$(node -p "require('./package.json').name")"
PKG_VERSION="$(node -p "require('./package.json').version")"
# npm tarball naming: scoped @scope/name -> scope-name-<v>.tgz
TGZ_BASENAME="$(node -e "const n='$PKG_NAME'.replace(/^@/,'').replace(/\//,'-'); console.log(n+'-$PKG_VERSION.tgz')")"

# ── (a) pack ────────────────────────────────────────────────────────────────
log "Packing $PKG_NAME@$PKG_VERSION (prepack hook stages lockfile + gitignore)…"
rm -f "$REPO_ROOT/$TGZ_BASENAME"
npm pack --silent
[ -f "$REPO_ROOT/$TGZ_BASENAME" ] || die "expected $TGZ_BASENAME after npm pack"
log "Packed: $REPO_ROOT/$TGZ_BASENAME"

# ── (b) fresh temp dir ──────────────────────────────────────────────────────
log "Creating clean-room dir: $WORK_DIR"
rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR"
cd "$WORK_DIR"

# ── (c) consumer install ────────────────────────────────────────────────────
log "npm init -y && npm install $TGZ_BASENAME …"
npm init -y >/dev/null
npm install "$REPO_ROOT/$TGZ_BASENAME"

# ── (d) scaffold ────────────────────────────────────────────────────────────
log "Running npx spine-framework init (non-interactive — no prompts)…"
npx spine-framework init

# ── (e)/(f) hand-off ────────────────────────────────────────────────────────
cat <<EOF

$(log "Clean-room project ready: $WORK_DIR")

Fill these in $WORK_DIR/.env before continuing
(cp .env.example .env first — init does not write .env):

  REQUIRED
    VITE_SUPABASE_URL            Supabase project URL (browser)
    VITE_SUPABASE_ANON_KEY       Supabase anon key (browser)
    SUPABASE_URL                 Supabase project URL (functions + CLI)
    SUPABASE_ANON_KEY            anon key (user-scoped function clients)
    SUPABASE_SERVICE_ROLE_KEY    service-role key (server-only)
    SUPABASE_DB_PASSWORD         Postgres password — required by migrate
    APP_BASE_URL                 http://localhost:8888 for local dev

  NEEDED FOR LATER TASKS
    INTERNAL_INVOKE_SECRET       trigger-dispatched pipelines (openssl rand -hex 32)
    OPENAI_API_KEY               AI agents / ai_prompt stages (T6)

Next steps (run inside $WORK_DIR):

  cd $WORK_DIR
  cp .env.example .env        # fill values above
  npm install
  npm run verify
  npx spine-framework migrate
  npm run dev:netlify         # http://localhost:8888

Then open http://localhost:8888/register — the first registrant becomes
system_admin and lands on /spine-framework/admin.

Walkthrough protocol + task script: docs/audit/clean-room-walkthrough.md
Open the project in Devin pointing ONLY at $WORK_DIR (no repo docs, no CIL).

Tarball left at: $REPO_ROOT/$TGZ_BASENAME
EOF
