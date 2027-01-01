#!/usr/bin/env bash
set -euo pipefail

# Downloads the pinned offline map files (outline.json, points.json, facets.json),
# verifies exact byte sizes and SHA-256 digests, trims points.json and facets.json
# to only the inscriptions present in Old Norse Dictionary, and writes them to
# Resources/Map/. Generated map files are gitignored and never committed.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
PACKS_DIR="${WURDA_PACKS_DIR:-${REPO_ROOT}/Resources/Packs}"
OUT_DIR="${WURDA_MAP_DIR:-${REPO_ROOT}/Resources/Map}"
CACHE_DIR="${WURDA_MAP_CACHE:-${REPO_ROOT}/.build/map-cache}"
UI_TAG="2.3.0"
TOOL_DIR="${WURDA_UI_PACKAGE_DIR:-${REPO_ROOT}/.build/wurda-dictionary-ui-${UI_TAG}}"
EXPECTED_INSCRIPTIONS=6164

POINTS_TAG="points-2026.12.30-1"
POINTS_URL="https://github.com/andskur/wurda-inscriptions/releases/download/${POINTS_TAG}/points.json"
POINTS_SIZE=191756
POINTS_SHA256="f4af07e9817c8f71b074f5fb89e1540a1f59a89287fcd6b16b8987eb6843072f"

FACETS_TAG="facets-2026.12.31-1"
FACETS_URL="https://github.com/andskur/wurda-inscriptions/releases/download/${FACETS_TAG}/facets.json"
FACETS_SIZE=152386
FACETS_SHA256="fdb53665930cd5a6d1e04271ed99983f489145a63a2767aa68f61fddce94a7c5"

OUTLINE_REF="e5aaad7"
OUTLINE_URL="https://raw.githubusercontent.com/andskur/wurda-web/${OUTLINE_REF}/public/map/outline.json"
OUTLINE_SIZE=449571
OUTLINE_SHA256="e94beb61f0b9819a7f89b6dc13912ff5c7441a0fc70c83415fa5b2b346029f46"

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

mkdir -p "${CACHE_DIR}" "${OUT_DIR}"

verify_file() {
  local path="$1"
  local expected_size="$2"
  local expected_sha="$3"
  local label="$4"

  local actual_size
  actual_size="$(wc -c < "${path}" | tr -d '[:space:]')"
  if [[ "${actual_size}" != "${expected_size}" ]]; then
    echo "error: ${label} size mismatch: expected ${expected_size}, got ${actual_size}" >&2
    return 1
  fi
  local actual_sha
  actual_sha="$(shasum -a 256 "${path}" | awk '{print $1}')"
  if [[ "${actual_sha}" != "${expected_sha}" ]]; then
    echo "error: ${label} SHA-256 mismatch: expected ${expected_sha}, got ${actual_sha}" >&2
    return 1
  fi
}

fetch_and_verify() {
  local url="$1"
  local name="$2"
  local expected_size="$3"
  local expected_sha="$4"
  local dest="${CACHE_DIR}/${name}"

  if [[ -f "${dest}" ]] && verify_file "${dest}" "${expected_size}" "${expected_sha}" "${name}" 2>/dev/null; then
    echo "ok (cached): ${name}"
    return 0
  fi

  echo "downloading: ${name}"
  rm -f "${dest}.tmp"
  curl --fail --location --silent --show-error --output "${dest}.tmp" "${url}"
  verify_file "${dest}.tmp" "${expected_size}" "${expected_sha}" "${name}"
  mv "${dest}.tmp" "${dest}"
}

fetch_and_verify "${POINTS_URL}" "points-${POINTS_TAG}.json" "${POINTS_SIZE}" "${POINTS_SHA256}"
fetch_and_verify "${FACETS_URL}" "facets-${FACETS_TAG}.json" "${FACETS_SIZE}" "${FACETS_SHA256}"
fetch_and_verify "${OUTLINE_URL}" "outline-${OUTLINE_REF}.json" "${OUTLINE_SIZE}" "${OUTLINE_SHA256}"

if [[ ! -d "${TOOL_DIR}" ]]; then
  mkdir -p "$(dirname "${TOOL_DIR}")"
  git clone --depth 1 --branch "${UI_TAG}" https://github.com/andskur/wurda-dictionary-ui.git "${TOOL_DIR}"
fi

TMP_IDS="$(mktemp)"
trap 'rm -f "${TMP_IDS}"' EXIT

swift run --disable-keychain --package-path "${TOOL_DIR}" WordIndexGenerator \
  --list-inscriptions-only \
  --lexicon "${LEX_NON}" \
  "${INS_ARGS[@]}" \
  --out "${TMP_IDS}"

cp -f "${CACHE_DIR}/outline-${OUTLINE_REF}.json" "${OUT_DIR}/outline.json"

python3 - "${TMP_IDS}" \
  "${CACHE_DIR}/points-${POINTS_TAG}.json" "${OUT_DIR}/points.json" \
  "${CACHE_DIR}/facets-${FACETS_TAG}.json" "${OUT_DIR}/facets.json" \
  "${EXPECTED_INSCRIPTIONS}" <<'PY'
import json
import sys

ids_path, points_in, points_out, facets_in, facets_out, expected_raw = sys.argv[1:7]
expected = int(expected_raw)

with open(ids_path, "r", encoding="utf-8") as fh:
    ids = {line.strip() for line in fh if line.strip()}

if len(ids) != expected:
    sys.exit(f"error: expected {expected} inscription ids, got {len(ids)}")

with open(points_in, "r", encoding="utf-8") as fh:
    points_doc = json.load(fh)
trimmed_points = {k: v for k, v in points_doc["points"].items() if k in ids}
out_points_doc = dict(points_doc)
out_points_doc["points"] = trimmed_points
with open(points_out, "w", encoding="utf-8") as fh:
    json.dump(out_points_doc, fh, separators=(",", ":"), ensure_ascii=False)

with open(facets_in, "r", encoding="utf-8") as fh:
    facets_doc = json.load(fh)
trimmed_entries = {k: v for k, v in facets_doc["entries"].items() if k in ids}
missing_facets = ids - set(trimmed_entries.keys())
if missing_facets:
    sample = ", ".join(sorted(missing_facets)[:5])
    sys.exit(f"error: {len(missing_facets)} inscription ids missing from facets.json (e.g. {sample})")
out_facets_doc = dict(facets_doc)
out_facets_doc["entries"] = trimmed_entries
with open(facets_out, "w", encoding="utf-8") as fh:
    json.dump(out_facets_doc, fh, separators=(",", ":"), ensure_ascii=False)

print(f"Verified map files written: {len(ids)} inscriptions, {len(trimmed_points)} points entries, {len(trimmed_entries)} facets entries")
PY

ls -lh "${OUT_DIR}"
