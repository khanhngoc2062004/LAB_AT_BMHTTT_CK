#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for f in logs/input_sha256.txt logs/qualitative_baseline_sha256.txt logs/phase07_final_sha256.txt; do sha256sum -c "$f"; done
for f in scripts/*.rb; do ruby -c "$f"; done
for f in scripts/*.sh; do bash -n "$f"; done
out=$(mktemp -d "$PWD/results/demo_XXXXXX")
ruby scripts/aggregate_qualitative.rb . "$out/combined"
ruby scripts/analyze_phase07.rb . "$out/phase07"
for f in "$out/phase07/"*.csv; do cmp "$f" "results/qualitative/phase07_final/$(basename "$f")"; done
ruby scripts/generate_charts.rb . "$out/charts"
# Chart generator reads verified saved phase07 results, matched above.
[[ $(find "$out/charts" -name '*.svg' | wc -l) -eq 12 ]]
sha256sum -c logs/input_sha256.txt
sha256sum -c logs/qualitative_baseline_sha256.txt
printf '=== FINAL DEMO COMPLETED ===\nOutput: %s\n' "$out"
