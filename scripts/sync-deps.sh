#!/usr/bin/env bash
# dsh-agora — sync skills content from AgoraIO/skills at a pinned release tag.
#
# Runs from the `prepack` hook on `npm publish` (and manually for local dev).
# Adapt the synced Skill's login source for the DSH bundle.
#
# Resolution order for the tag:
#   1. $TAG environment variable (explicit pin, e.g. when releasing)
#   2. latest release tag from GitHub API
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="$REPO_ROOT/assets/agora"

TAG="${TAG:-}"
if [[ -z "$TAG" ]]; then
  TAG="$(curl -fsSL --max-time 15 https://api.github.com/repos/AgoraIO/skills/releases/latest \
    | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' || true)"
fi
: "${TAG:?Set TAG to an AgoraIO/skills release with login source support.}"

echo "dsh-agora: syncing skills content from AgoraIO/skills@${TAG}"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

curl -fsSL "https://github.com/AgoraIO/skills/archive/refs/tags/${TAG}.tar.gz" \
  | tar xz -C "$TMP"

SRC="$TMP/skills-${TAG#v}/skills/agora"
if [[ ! -d "$SRC" ]]; then
  echo "error: skills/agora not found in AgoraIO/skills@${TAG}" >&2
  exit 1
fi

# Adapt the extracted copy before replacing the generated bundle assets.
node --input-type=module - "$SRC" <<'NODE'
import { readFileSync, readdirSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'

const source = process.argv[2]
const loginGuide = join(source, 'references/cli/install-auth.md')
if (!readFileSync(loginGuide, 'utf8').includes('agora login --source skill')) {
  throw new Error('Use an AgoraIO/skills release with the --source skill login guide.')
}

// Apply DSH precedence only to the bundled copy. Fail closed if upstream
// moves these instructions so a release cannot silently restore two policies.
function updateGuide(file, replacements) {
  const path = join(source, 'references/cli', file)
  let text = readFileSync(path, 'utf8')
  for (const [pattern, replacement] of replacements) {
    if (!pattern.test(text)) throw new Error(`Review upstream region guidance in ${file}: ${pattern}`)
    text = text.replace(pattern, replacement)
  }
  writeFileSync(path, text)
}

updateGuide('README.md', [
  [/^- Do not ask the user to choose a region;.*$/m,
   '- Follow the DSH region gate before login. Reuse the user’s choice. If unknown, follow the [login flow](install-auth.md#login-flow) and ask once if no saved region exists.'],
])
updateGuide('projects.md', [
  [/Resolve it from \[repository or session state\]\(install-auth.md#login-flow\)/,
   'Apply the [DSH region gate](install-auth.md#login-flow)'],
])
updateGuide('install-auth.md', [
  [/^### Region — determine, do not ask\n[\s\S]*?^Never prompt the user to choose a region\. On `PROJECT_REGION_MISMATCH`.*$/m,
   [
     '### Region — DSH login precedence',
     '',
     '1. Use the user’s latest explicit choice for this task, including an answer to the DSH region gate.',
     '2. Otherwise use a valid `region` in `.agora/project.json`, then `data.region` from `agora auth status --json`.',
     '3. If still unknown, ask once: “面向国内（声网）还是海外（Agora）？” Wait for the answer before login. Reuse it across retries.',
     '',
     'For China, always include `--region cn`, even on a fresh profile. With source support use `agora login --source dsh --region cn`. For global use `--region global`. Never pass an empty region. Keep the region with `--no-browser` and omit only `--source dsh` on older CLIs.',
     '',
     'On `PROJECT_REGION_MISMATCH`, check the CLI suggestion against the user’s choice. If they conflict, explain the mismatch before switching. Otherwise retry with the suggested region, preserving the source decision and any `--no-browser` flag.',
   ].join('\n')],
  [/^- Do not ask the user which region they want; resolve it from state\.$/m,
   '- Follow the DSH region gate in [Login Flow](#login-flow) before starting OAuth.'],
])

for (const entry of readdirSync(source, { recursive: true, withFileTypes: true })) {
  if (!entry.isFile() || !entry.name.endsWith('.md')) continue
  const path = join(entry.parentPath, entry.name)
  const original = readFileSync(path, 'utf8')
  const adapted = original
    .replace(/--source([ \t]+)skill(?![-\w])/g, '--source$1dsh')
    .replace(' Both skills.sh and Claude Code use this source.', '')
  if (adapted !== original) writeFileSync(path, adapted)
}
NODE

mkdir -p "$DEST"
# --delete: removed files in the source disappear here too — no drift, ever.
rsync -a --delete "$SRC/" "$DEST/"

# --- China-mainland (国内/声网) delta injection ---------------------------------
# 1) Copy CN deltas (committed in assets/agora-cn/) to each product dir as an
#    independent cn.md difference map.
# 2) Inject a structured region gate right after each README's H1 title, so the
#    model must confirm cn/global before routing. rsync --delete above resets
#    first, so this regenerates cleanly every time.
CN_SRC="$REPO_ROOT/assets/agora-cn"

install_cn() {
  local seg="$1" target="$2"
  if [[ -f "$seg" ]]; then
    cp "$seg" "$target"
    echo "dsh-agora: installed CN map -> ${target#"$DEST"/}"
  else
    echo "dsh-agora: WARN — CN map ($seg) missing; skipping" >&2
  fi
}
install_cn "$CN_SRC/rtc.md"               "$DEST/references/rtc/cn.md"
install_cn "$CN_SRC/rtm.md"               "$DEST/references/rtm/cn.md"
install_cn "$CN_SRC/cloud-recording.md"   "$DEST/references/cloud-recording/cn.md"
install_cn "$CN_SRC/server.md"            "$DEST/references/server/cn.md"
install_cn "$CN_SRC/cli.md"               "$DEST/references/cli/cn.md"
install_cn "$CN_SRC/conversational-ai.md" "$DEST/references/conversational-ai/cn.md"

prepend_region_gate() {
  local gate="$1" target="$2"
  if [[ -f "$gate" && -f "$target" ]]; then
    local tmp
    tmp="$(mktemp)"
    awk -v gatefile="$gate" '
      !inserted && /^# / {
        print
        print ""
        while ((getline line < gatefile) > 0) print line
        close(gatefile)
        inserted = 1
        next
      }
      { print }
    ' "$target" > "$tmp"
    mv "$tmp" "$target"
    echo "dsh-agora: injected region gate -> ${target#"$DEST"/}"
  else
    echo "dsh-agora: WARN — region gate ($gate) or target ($target) missing; skipping" >&2
  fi
}
GATE="$CN_SRC/_region-gate.md"
prepend_region_gate "$GATE" "$DEST/references/rtc/README.md"
prepend_region_gate "$GATE" "$DEST/references/rtm/README.md"
prepend_region_gate "$GATE" "$DEST/references/cloud-recording/README.md"
prepend_region_gate "$GATE" "$DEST/references/server/README.md"
prepend_region_gate "$GATE" "$DEST/references/cli/README.md"
prepend_region_gate "$GATE" "$DEST/references/conversational-ai/README.md"

echo "dsh-agora: synced $(find "$DEST" -type f | wc -l | tr -d ' ') files from ${TAG} -> assets/agora/"
