# Runtime environments

Senna and VAD require separate runtimes.

## Senna

The Senna inference environment uses Python 3.10, PyTorch 2.0.1 with CUDA 11.8,
torchvision 0.15.2, and transformers 4.31.0. The selected inference profile is
derived from the pinned upstream requirements; training-only packages are not
installed.

```bash
bash scripts/environments/setup_senna.sh
```

If a reviewed partial prefix already exists, set `RESUME_SENNA_ENV=1`. The
installer validates Python and PyTorch versions before reusing it.

## VAD

VAD uses a persistent Conda prefix with Python 3.8, PyTorch 1.9.1 with CUDA
11.1, MMCV-full 1.4.0, MMDetection 2.14.0, and MMDetection3D 0.17.1. The legacy
CUDA extensions are compiled in an unmodified CUDA 11.1 development image;
the resulting environment runs directly under SLURM.

```bash
srun --partition=cpuqs --account="$SLURM_ACCOUNT" --qos="$SLURM_QOS" \
  --nodes=1 --ntasks=1 --cpus-per-task=4 --mem=16G --time=01:30:00 \
  --chdir="$PWD" bash scripts/environments/setup_vad.sh

sbatch scripts/hpc/setup_vad.sbatch  # one-GPU runtime validation
```

The installer stores packages, source checkouts, and caches under
`EXPERIMENT_ROOT`. It must run inside a CPU SLURM allocation. Load the cluster's
Conda module before invoking it, and keep any required HTTP proxy exports in
the submitting shell or ignored `.env` file. Do not build on the login node.

The C3 installer was reconstructed from the documented package pins and the
container recipe because the original installation script was not included in
the handoff repository. It is a candidate reconstruction, not evidence that
Parth's environment has been reproduced exactly. It uses an unmodified CUDA
development image to build the pinned MMDetection3D source, then installs the
wheel into the private native Conda prefix. It does not create a custom runtime
container or modify the pinned upstream source in place.

Preserve a failed prefix and its installation logs. After inspection, pass
`RESUME_VAD_ENV=1` inside the CPU allocation to resume a partial installation;
do not delete the environment or start concurrent installers.

The CPU installation's package check does not establish GPU compatibility.
The existing GPU validation job must still pass actual CUDA execution, MMCV
ops, the VAD plugin, pinned package versions, and dependency consistency with
`VAD_IMPORTS_OK` before preparing any adapter configuration. The shared Senna
audit file is needed for configuration preparation, not environment setup.
