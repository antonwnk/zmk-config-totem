#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p firmware

docker run --rm -i \
  -v totem-zmk-workspace:/work \
  -v "$PWD/config:/work/config:ro" \
  -v "$PWD/firmware:/out" \
  -w /work \
  zmkfirmware/zmk-build-arm:stable bash -euo pipefail <<'CONTAINER'
[ -d .west ] || west init -l config
west update --narrow --fetch-opt=--depth=1
west zephyr-export
for side in left right; do
  west build -p -s zmk/app -d "build/$side" -b seeeduino_xiao_ble -- \
    -DSHIELD="totem_$side" -DZMK_CONFIG=/work/config
  cp "build/$side/zephyr/zmk.uf2" "/out/totem_$side.uf2"
done
CONTAINER
