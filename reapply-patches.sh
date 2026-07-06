#!/bin/bash
# Reapply broadcom-sta kernel 6.17 fixes
# Run after broadcom-sta-dkms package is updated/reinstalled
# Usage: sudo ./reapply-patches.sh

set -e

SRC_DIR=/usr/src/broadcom-sta-6.30.223.271
PATCH_DIR="$(dirname "$0")"

if [ ! -d "$SRC_DIR" ]; then
    echo "Error: $SRC_DIR not found. Is broadcom-sta-dkms installed?"
    exit 1
fi

echo "Applying patches to $SRC_DIR ..."

for patch in "$PATCH_DIR"/000[1-3]-*.patch; do
    echo "  Applying $(basename "$patch")"
    patch -N -p0 -d "$SRC_DIR" < "$patch" 2>/dev/null || echo "  (may already be applied, skipping)"
done

echo ""
echo "Rebuilding for all kernels..."
dkms build -m broadcom-sta -v 6.30.223.271 --all 2>&1 | tail -5
dkms install -m broadcom-sta -v 6.30.223.271 --all 2>&1 | tail -5

echo ""
echo "Done. Module status:"
dkms status -m broadcom-sta -v 6.30.223.271
