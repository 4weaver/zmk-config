#!/bin/bash
set -e

REPO="4weaver/zmk-config"
ARTIFACTS_DIR="./artifacts"
FIRMWARE_DIR="./firmware"

# Optional: BRANCH=12-tmux-s ./fetch-firmware.sh to fetch a specific branch's
# latest successful build instead of the repo-wide latest.
BRANCH_ARGS=()
if [ -n "${BRANCH:-}" ]; then
    BRANCH_ARGS=(--branch "$BRANCH")
fi

echo "Fetching latest successful workflow run${BRANCH:+ on $BRANCH}..."
read -r RUN_ID RUN_BRANCH RUN_SHA <<<"$(gh run list --repo "$REPO" --workflow=build.yml --status=success --limit=1 "${BRANCH_ARGS[@]}" \
    --json databaseId,headBranch,headSha \
    --jq '.[0] | "\(.databaseId) \(.headBranch) \(.headSha)"')" || true

if [ -z "$RUN_ID" ]; then
    echo "No successful workflow runs found"
    exit 1
fi

echo "Latest successful run: $RUN_ID ($RUN_BRANCH @ ${RUN_SHA:0:7})"

rm -rf "$ARTIFACTS_DIR"
mkdir -p "$ARTIFACTS_DIR"

echo "Downloading artifacts..."
gh run download "$RUN_ID" --repo "$REPO" --dir "$ARTIFACTS_DIR"

rm -rf "$FIRMWARE_DIR"
mkdir -p "$FIRMWARE_DIR"

echo "Extracting UF2 files..."
find "$ARTIFACTS_DIR" -name "*.uf2" -exec cp {} "$FIRMWARE_DIR/" \;

echo ""
echo "Firmware files copied to $FIRMWARE_DIR/:"
ls -lh "$FIRMWARE_DIR"

echo ""
echo "Done! Flash with:"
echo "  Left:  cp $FIRMWARE_DIR/eyelash_sofle_left.uf2 /Volumes/NICENANO/"
echo "  Right: cp $FIRMWARE_DIR/eyelash_sofle_right.uf2 /Volumes/NICENANO/"
