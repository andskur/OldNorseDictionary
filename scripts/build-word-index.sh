#!/usr/bin/env bash
set -euo pipefail

# Builds Resources/Packs/word-index.json from the signed Old Norse lexicon and
# inscription packs using WordIndexGenerator from wurda-dictionary-ui (pinned to 0.3.0).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
PACKS_DIR="${WURDA_PACKS_DIR:-${REPO_ROOT}/Resources/Packs}"
TOOL_TAG="1.0.0"
TOOL_DIR="${WURDA_UI_PACKAGE_DIR:-${REPO_ROOT}/.build/wurda-dictionary-ui-${TOOL_TAG}}"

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
  git clone --depth 1 --branch "${TOOL_TAG}" https://github.com/andskur/wurda-dictionary-ui.git "${TOOL_DIR}"
fi

OUT_PATH="${PACKS_DIR}/word-index.json"
swift run --disable-keychain --package-path "${TOOL_DIR}" WordIndexGenerator \
  --lexicon "${LEX_NON}" \
  "${INS_ARGS[@]}" \
  --primary-language non \
  --alphabet-mode data-driven \
  --out "${OUT_PATH}"
