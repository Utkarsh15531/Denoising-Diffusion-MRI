#!/usr/bin/env bash
#
# convert_field_strength.sh
# --------------------------------
# Uses only mrconvert + mrtransform to down‐ & up‐sample, without overwriting originals.
#
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <dwi_folder>"
  exit 1
fi

DWI_DIR="$1"
BASE="$(realpath "$DWI_DIR")"
DATA_IN="$BASE/data.nii.gz"
BVEC_IN="$BASE/bvecs"
BVAL_IN="$BASE/bvals"

# verify inputs
for f in "$DATA_IN" "$BVEC_IN" "$BVAL_IN"; do
  [ -f "$f" ] || { echo "Error: missing $f"; exit 2; }
done

TS=$(date +%Y%m%d_%H%M%S)
OUT="$BASE/converted_1.5T_to_3T_$TS"
mkdir -p "$OUT"

echo "➡ Originals in: $BASE"
echo "➡ Writing to:   $OUT"
echo

# 1) Import into .mif with gradients embedded
echo "1) mrconvert → data_3T.mif"
mrconvert "$DATA_IN" "$OUT/data_3T.mif" -fslgrad "$BVEC_IN" "$BVAL_IN"
cp "$DATA_IN" "$OUT/data_3T.nii.gz"

# 2) Create two header‐only templates by changing only the voxel size
echo "2) Creating 1.5T (4 mm) & 3T (2 mm) templates"
mrconvert "$OUT/data_3T.mif" \
  -vox 4,4,4 -datatype bit \
  "$OUT/template_1.5T.mif"
mrconvert "$OUT/data_3T.mif" \
  -vox 2,2,2 -datatype bit \
  "$OUT/template_3T.mif"

# 3) Down-sample onto 1.5 T grid
echo "3) Down‐sampling to 1.5T grid"
mrtransform "$OUT/data_3T.mif" \
  -template "$OUT/template_1.5T.mif" \
  "$OUT/data_1.5T.mif"
mrconvert "$OUT/data_1.5T.mif" "$OUT/data_1.5T.nii.gz"

# 4) Up-sample back to 3 T grid
echo "4) Up‐sampling back to 3T grid"
mrtransform "$OUT/data_1.5T.mif" \
  -template "$OUT/template_3T.mif" \
  "$OUT/data_3T_restored.mif"
mrconvert "$OUT/data_3T_restored.mif" "$OUT/data_3T_restored.nii.gz"

echo "5) Copying gradient files"
cp "$BVEC_IN" "$OUT/data_1.5T.bvecs"
cp "$BVEC_IN" "$OUT/data_3T_restored.bvecs"
cp "$BVAL_IN" "$OUT/data_1.5T.bvals"
cp "$BVAL_IN" "$OUT/data_3T_restored.bvals"

echo
echo "✅ All done. Results in $OUT:"
ls -1 "$OUT" | sed 's/^/   • /'
echo
echo "Originals remain untouched in $BASE"
