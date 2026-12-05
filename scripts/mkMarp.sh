#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
PRES_DIR="${REPO_ROOT}/presentation"

SLIDES="${PRES_DIR}/slides.md"
THEME="${PRES_DIR}/theme.css"
OUTPUT="${PRES_DIR}/slides.pdf"

die() { printf 'mkMarp: %s\n' "$*" >&2; exit 1; }

[[ -f "${SLIDES}" ]] || die "missing ${SLIDES}"
[[ -f "${THEME}"  ]] || die "missing ${THEME}"

command -v marp >/dev/null 2>&1 \
  || die "marp not on PATH, install it"

echo "mkMarp: ${SLIDES#"${REPO_ROOT}/"} -> ${OUTPUT#"${REPO_ROOT}/"}"
marp \
  --theme "${THEME}" \
  --allow-local-files \
  --pdf \
  --pdf-outlines \
  -o "${OUTPUT}" \
  "${SLIDES}"

echo "mkMarp: wrote ${OUTPUT}"
