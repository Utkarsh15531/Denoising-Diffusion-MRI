import os
import numpy as np
import nibabel as nib
from dipy.data import get_fnames
from dipy.io import read_bvals_bvecs   # or use your preferred reader

# load the data (example using dipy helper)
hardi_fname, hardi_bval_fname, hardi_bvec_fname = get_fnames('stanford_hardi')
img = nib.load(hardi_fname)         # Nifti1Image
data = img.get_fdata()              # numpy array (X,Y,Z,vols) -- uses memory
affine = img.affine
header = img.header                 # preserve header if you want

# read gradients
bvals, bvecs = read_bvals_bvecs(hardi_bval_fname, hardi_bvec_fname)
bvals = np.asarray(bvals)
bvecs = np.asarray(bvecs)           # shape might be (N,3) or (3,N) depending on source

# create output directory
out_dir = "saved_data"
os.makedirs(out_dir, exist_ok=True)

# 1) Save NIfTI (preserve header if desired). Use compressed .nii.gz
out_nifti = os.path.join(out_dir, "hardi.nii.gz")
nib.save(nib.Nifti1Image(data, affine, header=header), out_nifti)
print("Saved NIfTI ->", out_nifti)

# 2) Save bvals (1-row or 1-column text). Most tools expect a single row of values.
out_bval = os.path.join(out_dir, "hardi.bval")
np.savetxt(out_bval, bvals.reshape(1, -1), fmt='%g')   # writes a single row
print("Saved bvals ->", out_bval)

# 3) Save bvecs. bvecs files are typically 3 rows (x,y,z) or N x 3.
# We'll try to save as 3 rows if possible (common format: 3 rows).
out_bvec = os.path.join(out_dir, "hardi.bvec")
bvecs_arr = np.asarray(bvecs)
if bvecs_arr.ndim == 2:
    # if shape is (N,3) -> transpose to (3,N)
    if bvecs_arr.shape[1] == 3 and bvecs_arr.shape[0] != 3:
        np.savetxt(out_bvec, bvecs_arr.T, fmt='%.6f')   # 3 rows
    elif bvecs_arr.shape[0] == 3:
        np.savetxt(out_bvec, bvecs_arr, fmt='%.6f')     # already (3,N)
    else:
        # fallback: save as N x 3
        np.savetxt(out_bvec, bvecs_arr, fmt='%.6f')
else:
    # 1D? unlikely, but save it as a row
    np.savetxt(out_bvec, bvecs_arr.reshape(1, -1), fmt='%.6f')

print("Saved bvecs ->", out_bvec)

# 4) Optional: save the raw arrays in a single compressed .npz for fast reload
out_npz = os.path.join(out_dir, "hardi_arrays.npz")
np.savez_compressed(out_npz, data=data, affine=affine, bvals=bvals, bvecs=bvecs)
print("Saved .npz ->", out_npz)

# quick verify
print("Files in", out_dir, ":", os.listdir(out_dir))
