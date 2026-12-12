#!/usr/bin/env bash
set -euo pipefail

device_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
top=$(cd -- "$device_dir/../../.." && pwd)
patch_dir="$device_dir/patches"

if [[ ${TARGET_PRODUCT:-} != lineage_m11q ]]; then
    echo 'Выбери lineage_m11q через lunch перед применением патчей.' >&2
    exit 1
fi

export LC_ALL=C
shopt -s globstar nullglob
for patch in "$patch_dir"/**/*.patch; do
    relative=${patch#"$patch_dir"/}
    project="$top/${relative%/*}"

    if git -C "$project" apply --reverse --check "$patch" 2>/dev/null; then
        printf 'Уже применён: %s\n' "$relative"
        continue
    fi

    git -C "$project" apply --check "$patch"
    git -C "$project" apply "$patch"
    printf 'Применён: %s\n' "$relative"
done
