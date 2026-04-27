#!/usr/bin/env bash
# Refresh neuron-ai skill references from upstream lib.
# Pulls neuron-core/neuron-ai's skills/ dir, copies into references/.
# Idempotent. Updates SOURCE_VERSION at the bottom of SKILL.md.

set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP="$(mktemp -d)"
REPO="https://github.com/neuron-core/neuron-ai.git"

trap 'rm -rf "$TMP"' EXIT

echo "Cloning $REPO ..."
git clone --depth 1 "$REPO" "$TMP/lib" >/dev/null 2>&1

SHA=$(cd "$TMP/lib" && git log -1 --format='%H')
DATE=$(cd "$TMP/lib" && git log -1 --format='%cI')

echo "Upstream: $SHA ($DATE)"

declare -A MAP=(
    [neuron-agent-builder]=agent-builder
    [neuron-tool-creator]=tool-creator
    [neuron-workflow-architect]=workflow-architect
    [neuron-rag-specialist]=rag-specialist
    [neuron-structured-output]=structured-output
    [neuron-evaluation-engineer]=evaluation-engineer
    [neuron-test-engineer]=test-engineer
    [neuron-debugger]=debugger
)

for src in "${!MAP[@]}"; do
    dst="${MAP[$src]}"
    if [[ -f "$TMP/lib/skills/$src/SKILL.md" ]]; then
        cp "$TMP/lib/skills/$src/SKILL.md" "$SKILL_DIR/references/$dst.md"
        echo "  updated references/$dst.md"
    else
        echo "  WARN: upstream skills/$src/SKILL.md missing — kept existing"
    fi
done

# Update version stamp at bottom of SKILL.md (replace block between markers)
STAMP_BEGIN="<!-- SOURCE_VERSION_BEGIN -->"
STAMP_END="<!-- SOURCE_VERSION_END -->"
STAMP_BODY="$STAMP_BEGIN
_References synced from [neuron-core/neuron-ai](https://github.com/neuron-core/neuron-ai) @ \`${SHA:0:12}\` ($DATE). Refresh: \`bash ~/.claude/skills/neuron-ai/refresh.sh\`._
$STAMP_END"

if grep -q "$STAMP_BEGIN" "$SKILL_DIR/SKILL.md"; then
    # Replace existing block (portable sed across BSD/GNU)
    python3 - "$SKILL_DIR/SKILL.md" "$STAMP_BODY" <<'PY'
import sys, re
path, body = sys.argv[1], sys.argv[2]
text = open(path).read()
text = re.sub(
    r'<!-- SOURCE_VERSION_BEGIN -->.*?<!-- SOURCE_VERSION_END -->',
    body,
    text,
    flags=re.DOTALL,
)
open(path, 'w').write(text)
PY
else
    printf '\n%s\n' "$STAMP_BODY" >> "$SKILL_DIR/SKILL.md"
fi

echo "Done. Stamp updated in SKILL.md."
