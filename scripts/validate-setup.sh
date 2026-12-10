#!/usr/bin/env bash
# validate-setup.sh: checks the tools this project needs
set -uo pipefail

tools=(
  "git|git --version"
  "python3|python3 --version"
  "pip|pip --version"
  "docker|docker --version"
  "compose|docker compose version"
  "terraform|terraform version"
  "kubectl|kubectl version --client"
  "kind|kind version"
  "psql|psql --version"
  "gh|gh --version"
)

missing=0
for t in "${tools[@]}"; do
  name="${t%%|*}"      # text before the | , for example "docker"
  cmd="${t#*|}"        # text after the |  , for example "docker --version"
  bin="${cmd%% *}"     # first word of cmd , for example "docker"
  if command -v "$bin" >/dev/null 2>&1; then
    printf '[OK]   %-10s %s\n' "$name" "$($cmd 2>&1 | head -n1)"
  else
    printf '[MISS] %-10s not installed\n' "$name"
    missing=$((missing + 1))
  fi
done

if docker info >/dev/null 2>&1; then
  echo "[OK]   docker daemon is running"
else
  echo "[MISS] docker daemon is not reachable"
  missing=$((missing + 1))
fi

echo
echo "Missing: $missing"
exit "$missing"
