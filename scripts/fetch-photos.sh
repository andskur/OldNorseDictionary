#!/usr/bin/env bash
set -euo pipefail

# Prepares Resources/Photos/ from the pinned wurda-inscriptions photo release
# using the shared script in wurda-dictionary-ui. Photos are gitignored.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
PACKS_DIR="${WURDA_PACKS_DIR:-${REPO_ROOT}/Resources/Packs}"
OUT_DIR="${WURDA_PHOTOS_DIR:-${REPO_ROOT}/Resources/Photos}"
UI_REV="17bde03373af3d899d54ee397f27f6d34137b9d3"
TOOL_DIR="${WURDA_UI_PACKAGE_DIR:-${REPO_ROOT}/.build/wurda-dictionary-ui-${UI_REV:0:12}}"
VENV_DIR="${WURDA_PHOTOS_VENV:-${REPO_ROOT}/.build/photos-venv}"
ARCHIVE_CACHE="${WURDA_PHOTOS_ARCHIVE_CACHE:-${REPO_ROOT}/.build/photos-archive}"

if [[ ! -d "${PACKS_DIR}" ]]; then
  echo "error: packs directory missing at ${PACKS_DIR}; run ./scripts/fetch-packs.sh first." >&2
  exit 1
fi

LEX_NON="$(find "${PACKS_DIR}" -maxdepth 1 -name 'wurda-lexicon-non-*.wpk' -type f | sort | head -n 1)"
if [[ -z "${LEX_NON}" ]]; then
  echo "error: no wurda-lexicon-non-*.wpk found in ${PACKS_DIR}" >&2
  exit 1
fi

INS_ARGS=()
while IFS= read -r wpk; do
  INS_ARGS+=(--inscriptions "${wpk}")
done < <(find "${PACKS_DIR}" -maxdepth 1 -name 'wurda-inscriptions-*.wpk' -type f | sort)

if [[ ${#INS_ARGS[@]} -eq 0 ]]; then
  echo "error: no wurda-inscriptions-*.wpk found in ${PACKS_DIR}" >&2
  exit 1
fi

if [[ ! -d "${TOOL_DIR}" ]]; then
  mkdir -p "$(dirname "${TOOL_DIR}")"
  git init "${TOOL_DIR}" >/dev/null
  git -C "${TOOL_DIR}" remote add origin https://github.com/andskur/wurda-dictionary-ui.git
  git -C "${TOOL_DIR}" fetch --depth 1 origin "${UI_REV}"
  git -C "${TOOL_DIR}" checkout --detach "${UI_REV}"
fi

if [[ ! -x "${VENV_DIR}/bin/python" ]]; then
  mkdir -p "$(dirname "${VENV_DIR}")"
  python3 -m venv "${VENV_DIR}"
fi
"${VENV_DIR}/bin/pip" install --quiet -r "${TOOL_DIR}/scripts/requirements-photos.txt"

TMP_IDS="$(mktemp)"
trap 'rm -f "${TMP_IDS}"' EXIT

swift run --disable-keychain --package-path "${TOOL_DIR}" WordIndexGenerator \
  --list-inscriptions-only \
  --lexicon "${LEX_NON}" \
  "${INS_ARGS[@]}" \
  --out "${TMP_IDS}"

ARCHIVE_ARGS=(--archive-cache "${ARCHIVE_CACHE}")
if [[ -n "${WURDA_PHOTOS_ARCHIVE_PATH:-}" ]]; then
  ARCHIVE_ARGS=(--archive-path "${WURDA_PHOTOS_ARCHIVE_PATH}")
fi

"${VENV_DIR}/bin/python" "${TOOL_DIR}/scripts/prepare-photos.py" \
  --mode avif \
  --max-dim 800 \
  --quality 45 \
  --inscription-ids "${TMP_IDS}" \
  --out "${OUT_DIR}" \
  --expected-photos 1731 \
  --expected-inscriptions-with-photos 1731 \
  --expected-links-only 1648 \
  --max-bytes 80000000 \
  "${ARCHIVE_ARGS[@]}"
