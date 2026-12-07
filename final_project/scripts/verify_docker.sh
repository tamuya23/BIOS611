#!/usr/bin/env bash
# Validate a committed project in a separate clone using a real Docker engine.
# Compatible with Bash 3.2+ (macOS Terminal) and Bash in Linux/WSL2.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: bash scripts/verify_docker.sh [options]

Build the supplied Dockerfile and reproduce both reports in an isolated clone.
The original working tree and its generated results are not cleaned.

Options:
  --platform PLATFORM  linux/amd64 (default), linux/arm64, or native
  --log-dir DIRECTORY  Save logs and the regenerated report here
                       (default: validation/docker-<UTC timestamp>-<PID>)
  --keep-workdir       Keep the isolated clone after a successful check
  -h, --help           Show this help

Requires Git, Docker with a running local engine, and an internet connection.
Commit source changes first: this script verifies the current Git commit.
Docker Desktop users on Windows should run this in a WSL2 terminal.
USAGE
}

fail() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 2
}

platform=linux/amd64
log_dir=
keep_workdir=false
while [ "$#" -gt 0 ]; do
  case "$1" in
    --platform)
      [ "$#" -ge 2 ] || fail '--platform needs a value'
      platform=$2
      shift 2
      ;;
    --log-dir)
      [ "$#" -ge 2 ] || fail '--log-dir needs a directory'
      log_dir=$2
      shift 2
      ;;
    --keep-workdir)
      keep_workdir=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *) fail "Unknown option: $1 (use --help)" ;;
  esac
done
case "$platform" in
  linux/amd64|linux/arm64|native) ;;
  *) fail 'Supported --platform values are linux/amd64, linux/arm64, and native' ;;
esac

for command_name in git docker tee cmp mktemp; do
  command -v "$command_name" >/dev/null 2>&1 ||
    fail "Required command '$command_name' is unavailable. Install/start Docker Desktop or Docker Engine before verification."
done
script_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo_root=$(git -C "$script_dir/.." rev-parse --show-toplevel) ||
  fail 'Run this from the supplied Git repository (including its .git directory).'
if [ -n "$(git -C "$repo_root" status --porcelain --untracked-files=normal)" ]; then
  fail 'The repository has uncommitted source changes or untracked files. Commit or preserve those changes first so the checked commit matches the intended project.'
fi

stamp=$(date -u '+%Y%m%dT%H%M%SZ')-$$
if [ -z "$log_dir" ]; then
  log_dir="$repo_root/validation/docker-$stamp"
fi
[ ! -e "$log_dir/status.txt" ] || fail 'The selected log directory already contains a verification record. Choose a new directory.'
mkdir -p -- "$log_dir"
log_dir=$(CDPATH= cd -- "$log_dir" && pwd -P)
printf 'RUNNING\n' > "$log_dir/status.txt"
work_dir=
image_tag="moa-final-project:verify-$stamp"

finish() {
  result=$?
  trap - EXIT
  if [ "$result" -eq 0 ]; then
    printf 'PASS\n' > "$log_dir/status.txt"
    if [ "$keep_workdir" = false ] && [ -n "$work_dir" ] &&
       [ -f "$work_dir/.moa-verification-workdir" ]; then
      rm -rf -- "$work_dir"
    fi
  else
    printf 'FAIL (exit %s)\n' "$result" > "$log_dir/status.txt"
    printf '\nVerification did not pass. Read the logs in:\n%s\n' "$log_dir" >&2
    if [ -n "$work_dir" ]; then
      printf 'The isolated clone was retained for diagnosis:\n%s\n' "$work_dir" >&2
    fi
  fi
  exit "$result"
}
trap finish EXIT

if ! docker info > "$log_dir/docker-info.txt" 2>&1; then
  fail "Docker is installed but its engine is unavailable. Start Docker Desktop/Engine and inspect $log_dir/docker-info.txt."
fi
docker version > "$log_dir/docker-version.txt" 2>&1
security_options=$(docker info --format '{{json .SecurityOptions}}')
# Rootless Docker maps container root to the caller on the host. For ordinary
# Docker/Desktop, match the host UID/GID to keep bind-mounted files writable.
case "$security_options" in
  *rootless*) container_user=0:0 ;;
  *) container_user="$(id -u):$(id -g)" ;;
esac
work_dir=$(mktemp -d "${TMPDIR:-/tmp}/moa-docker-check.XXXXXXXX")
touch "$work_dir/.moa-verification-workdir"
clone_root="$work_dir/project"
commit=$(git -C "$repo_root" rev-parse HEAD)
git clone --quiet --no-hardlinks "$repo_root" "$clone_root"
git -C "$clone_root" checkout --quiet --detach "$commit"
# A Git clone must not inherit any ignored input or generated artifacts.
for name in train_features.csv train_drug.csv train_targets_scored.csv; do
  [ ! -e "$clone_root/source_data/$name" ] || fail 'Fresh clone unexpectedly contains raw data.'
done
[ ! -d "$clone_root/derived" ] || fail 'Fresh clone unexpectedly contains derived artifacts.'
[ ! -e "$clone_root/report.html" ] || fail 'Fresh clone unexpectedly contains a generated report.'
[ ! -e "$clone_root/report.pdf" ] || fail 'Fresh clone unexpectedly contains a generated PDF report.'
[ ! -d "$clone_root/figures" ] || fail 'Fresh clone unexpectedly contains generated figures.'

{
  printf 'Commit: %s\n' "$commit"
  printf 'Platform: %s\n' "$platform"
  printf 'Container user: %s\n' "$container_user"
  printf 'Image tag: %s\n' "$image_tag"
  printf 'Clone: %s\n' "$clone_root"
} > "$log_dir/run-details.txt"

run_logged() {
  name=$1
  shift
  printf '\n%s\n' "$name"
  "$@" 2>&1 | tee "$log_dir/$name.log"
}
run_container() {
  # Keep command arrays nonempty for Bash 3.2 with set -u.
  local container_command=(docker run --rm)
  if [ "$platform" != native ]; then
    container_command+=(--platform "$platform")
  fi
  "${container_command[@]}" --user "$container_user" \
    --mount "type=bind,source=$clone_root,target=/project" \
    --workdir /project "$image_tag" "$@"
}

build_command=(docker build)
if [ "$platform" != native ]; then
  build_command+=(--platform "$platform")
fi
run_logged 01-build-image "${build_command[@]}" --tag "$image_tag" "$clone_root"
docker image inspect --format '{{.Id}}' "$image_tag" > "$log_dir/image-id.txt"
run_logged 02-first-build run_container make -j2 check
# A successful report build should require no work on the second invocation.
run_logged 03-incremental-check run_container make -q report.html report.pdf

summary_files=(audit.csv design_counts.csv data_dictionary.csv model_metrics.csv
  cohort_summary.csv dose_effects.csv association_correlations.csv
  model_uncertainty.csv prediction_gain.csv)
mkdir -p "$log_dir/first-build-tables"
for name in "${summary_files[@]}"; do
  cp "$clone_root/derived/$name" "$log_dir/first-build-tables/$name"
done

# Rebuild intermediate artifacts in the SAME image, reusing verified raw data.
# This clean command runs only in the temporary clone, not the user's project.
run_logged 04-clean run_container make clean
run_logged 05-second-build run_container make -j2 check
: > "$log_dir/table-comparison.txt"
for name in "${summary_files[@]}"; do
  if ! cmp -s "$log_dir/first-build-tables/$name" "$clone_root/derived/$name"; then
    fail "Numeric output changed between builds: $name"
  fi
  printf 'IDENTICAL %s\n' "$name" | tee -a "$log_dir/table-comparison.txt"
done
cp "$clone_root/report.html" "$log_dir/report.html"
cp "$clone_root/report.pdf" "$log_dir/report.pdf"
mkdir -p "$log_dir/figures"
cp "$clone_root"/figures/*.png "$clone_root"/figures/*.pdf "$log_dir/figures/"

printf '\nDocker verification passed for commit %s.\n' "$commit"
printf 'Regenerated report, figures, numeric comparisons, and logs:\n%s\n' "$log_dir"
printf 'Local image retained: %s\n' "$image_tag"
printf 'Optional image cleanup: docker image rm %s\n' "$image_tag"
if [ "$keep_workdir" = true ]; then
  printf 'Isolated clone retained: %s\n' "$clone_root"
fi
