#!/bin/bash -l
#SBATCH --job-name=c3-vad-install
#SBATCH --partition=cpuqs
#SBATCH --account=coe
#SBATCH --qos=normal
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=32G
#SBATCH --time=02:00:00
#SBATCH --export=ALL
#SBATCH --chdir=/data/cmpe249-fa26/students/018189938/cmpe249-project
#SBATCH --output=/data/cmpe249-fa26/students/018189938/cmpe249-senna/logs/vad-install-%j.out
#SBATCH --error=/data/cmpe249-fa26/students/018189938/cmpe249-senna/logs/vad-install-%j.err

# Shloak's Phase 4 CPU installation only. Does not submit GPU or training jobs.
set -euo pipefail
: "${SLURM_JOB_ID:?Submit this launcher through sbatch}"
cd /data/cmpe249-fa26/students/018189938/cmpe249-project
set -a
source .env
set +a
[[ "$EXPERIMENT_ROOT" == /data/cmpe249-fa26/students/018189938/cmpe249-senna ]]
printf '%s\n' "$SLURM_JOB_ID" > "$EXPERIMENT_ROOT/logs/vad-install-$SLURM_JOB_ID.jobid"
printf 'INSTALL_JOB=%s\n' "$SLURM_JOB_ID"
module load miniconda3/3
exec bash scripts/environments/setup_vad.sh
