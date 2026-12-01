#!/usr/bin/env bash
# Per-step check: unsafe confinement, format, clippy and tests of the host
# crates that own $DEVTEAM_CHANGED, plus their dependents. Unknown paths
# (root manifests, scripts, hal, firmware) fall back to the whole workspace.
set -euo pipefail
export RUSTFLAGS="${RUSTFLAGS:--D warnings}"
scripts/check-unsafe.sh
cargo fmt --all --check

declare -A dependents=(
  [dt-core]="dt-core dt-config dt-ui dt-sim"
  [dt-config]="dt-config dt-sim"
  [dt-ui]="dt-ui dt-sim"
  [dt-sim]="dt-sim"
)
pkgs=" "; full=0
while IFS= read -r p; do
  [ -z "$p" ] && continue
  case "$p" in
    crates/*/*) c="${p#crates/}"; c="${c%%/*}"; pkgs+="${dependents[$c]:-} " ;;
    docs/*|ReferenceDocs/*|*.md|.devteam/*|.github/*|firmware/*|hal/*) ;;
    *) full=1 ;;
  esac
done <<< "${DEVTEAM_CHANGED:-}"
[ -z "${DEVTEAM_CHANGED:-}" ] && full=1

if [ "$full" = 1 ]; then sel=(--workspace)
else
  sel=(); for k in $(printf '%s\n' $pkgs | sort -u); do sel+=(-p "$k"); done
  [ ${#sel[@]} -eq 0 ] && { echo "t0: no host crate affected"; exit 0; }
fi
cargo clippy "${sel[@]}" --all-targets --all-features -- -D warnings
cargo test "${sel[@]}"
