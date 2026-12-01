#!/usr/bin/env bash
set -euo pipefail

scratch=$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/qvac-footprint.XXXXXX")
sampler_pid=
stop_sampling() {
  if [[ -n "$sampler_pid" ]]; then
    kill "$sampler_pid" 2>/dev/null || true
    wait "$sampler_pid" 2>/dev/null || true
    sampler_pid=
  fi
}
cleanup() {
  stop_sampling
  rm -rf -- "$scratch"
}
trap cleanup EXIT

cp package.json package-lock.json "$scratch/"
cd "$scratch"
mkdir npm-cache
available_kib() { df -Pk "$scratch" | awk 'NR == 2 {print $4}'; }
directory_kib() {
  if [[ -d "$1" ]]; then du -sk "$1" | awk '{print $1}'; else echo 0; fi
}
lockfile_digest() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum package-lock.json
  else
    shasum -a 256 package-lock.json
  fi
}

before=$(available_kib)
(
  while true; do
    available_kib
    sleep 2
  done
) > samples-kib.txt &
sampler_pid=$!

result=0
npm ci --cache "$scratch/npm-cache" --no-audit --no-fund || result=$?
after=$(available_kib)
stop_sampling
printf '%s\n' "$before" "$after" >> samples-kib.txt
minimum=$(sort -n samples-kib.txt | head -n 1)

{
  echo '### QVAC SDK installation baseline'
  echo
  printf '| Metric | Result |\n| --- | --- |\n'
  printf '| OS and architecture | %s %s |\n' "$(uname -s)" "$(uname -m)"
  printf '| Node and npm | %s / %s |\n' "$(node --version)" "$(npm --version)"
  printf '| Lockfile SHA-256 | %s |\n' "$(lockfile_digest | awk '{print $1}')"
  printf '| npm ci exit status | %s |\n' "$result"
  printf '| Available space before | %s KiB |\n' "$before"
  printf '| Lowest observed available space | %s KiB |\n' "$minimum"
  printf '| Largest sampled drop in available space | %s KiB |\n' "$((before - minimum))"
  printf '| Available space after | %s KiB |\n' "$after"
  printf '| Retained node_modules | %s KiB |\n' "$(directory_kib node_modules)"
  printf '| Retained npm cache | %s KiB |\n' "$(directory_kib npm-cache)"
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"

if [[ "$result" -eq 0 ]]; then npm ls @qvac/sdk --depth=0; fi
exit "$result"
