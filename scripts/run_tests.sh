#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
for src in rtl/*.sv; do
    name="$(basename "$src" .sv)"
    echo "=== $name ==="
    iverilog -g2012 -s tb -o "build/$name.vvp" "$src" "tb/tb_$name.sv"
    vvp "build/$name.vvp"
done
