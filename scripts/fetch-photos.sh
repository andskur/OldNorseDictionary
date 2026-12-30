#!/usr/bin/env bash
set -euo pipefail

# Prepares Resources/Photos/ from the pinned wurda-inscriptions photo release
# using the shared script in wurda-dictionary-ui (pinned to 2.3.0). Photos are gitignored.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
PACKS_DIR="${WURDA_PACKS_DIR:-${REPO_ROOT}/Resources/Packs}"
OUT_DIR="${WURDA_PHOTOS_DIR:-${REPO_ROOT}/Resources/Photos}"
UI_TAG="2.3.0"
TOOL_DIR="${WURDA_UI_PACKAGE_DIR:-${REPO_ROOT}/.build/wurda-dictionary-ui-${UI_TAG}}"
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
  git clone --depth 1 --branch "${UI_TAG}" https://github.com/andskur/wurda-dictionary-ui.git "${TOOL_DIR}"
fi

if [[ ! -x "${VENV_DIR}/bin/python" ]]; then
  mkdir -p "$(dirname "${VENV_DIR}")"
  python3 -m venv "${VENV_DIR}"
fi
"${VENV_DIR}/bin/pip" install --quiet -r "${TOOL_DIR}/scripts/requirements-photos.txt"

TMP_IDS="$(mktemp)"
TMP_META="$(mktemp)"
trap 'rm -f "${TMP_IDS}" "${TMP_META}"' EXIT

swift run --disable-keychain --package-path "${TOOL_DIR}" WordIndexGenerator \
  --list-inscriptions-only \
  --lexicon "${LEX_NON}" \
  "${INS_ARGS[@]}" \
  --out "${TMP_IDS}" \
  --inscription-metadata-out "${TMP_META}"

ARCHIVE_ARGS=(--archive-cache "${ARCHIVE_CACHE}")
if [[ -n "${WURDA_PHOTOS_ARCHIVE_PATH:-}" ]]; then
  ARCHIVE_ARGS=(--archive-path "${WURDA_PHOTOS_ARCHIVE_PATH}")
fi

"${VENV_DIR}/bin/python" "${TOOL_DIR}/scripts/prepare-photos.py" \
  --mode avif \
  --max-dim 800 \
  --quality 45 \
  --inscription-ids "${TMP_IDS}" \
  --inscription-metadata "${TMP_META}" \
  --out "${OUT_DIR}" \
  --expected-photos 2536 \
  --expected-inscriptions-with-photos 2536 \
  --expected-links-only 3599 \
  --max-bytes 115000000 \
  "${ARCHIVE_ARGS[@]}"
