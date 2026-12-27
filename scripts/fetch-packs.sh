#!/usr/bin/env bash
set -euo pipefail

# Downloads the 5 signed Old Norse and Old Gutnish lexicon and inscriptions packs
# with their detached .minisig signatures into Resources/Packs/ and verifies every
# SHA-256 digest from wurda-swift 0.10.0 packs.json. Packs are gitignored.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
OUT_DIR="${WURDA_PACKS_DIR:-${REPO_ROOT}/Resources/Packs}"

mkdir -p "${OUT_DIR}"
EXPECTED_FILES=()

download_and_verify() {
  local url="$1"
  local file="$2"
  local expected_sha="$3"
  local dest="${OUT_DIR}/${file}"
  EXPECTED_FILES+=("${file}")

  if [[ -f "${dest}" ]]; then
    local existing_sha
    existing_sha="$(shasum -a 256 "${dest}" | awk '{print $1}')"
    if [[ "${existing_sha}" == "${expected_sha}" ]]; then
      echo "ok (cached): ${file}"
      return 0
    fi
  fi

  echo "downloading: ${file}"
  curl --fail --location --silent --show-error --output "${dest}.tmp" "${url}"
  echo "${expected_sha}  ${dest}.tmp" | shasum -a 256 -c -
  mv "${dest}.tmp" "${dest}"
}

download_pack() {
  local repo="$1"
  local tag="$2"
  local wpk="$3"
  local wpk_sha="$4"
  local sig="$5"
  local sig_sha="$6"
  local base="https://github.com/${repo}/releases/download/${tag}"
  download_and_verify "${base}/${wpk}" "${wpk}" "${wpk_sha}"
  download_and_verify "${base}/${sig}" "${sig}" "${sig_sha}"
}

# Lexicon packs (wurda-swift 0.10.0 packs.json)
download_pack "andskur/wurda-lexicon-data" "non-2026.12.25-4" \
  "wurda-lexicon-non-2026.12.25-4.wpk" "0d7d8b9046f40b0cece7599d86fd523925d25d41cf927aea564eb183ca245a64" \
  "wurda-lexicon-non-2026.12.25-4.wpk.minisig" "a635412ba6ae02118b7f5a4f016555d666d23080e2b0bdd3bfbb3c100896ed77"

download_pack "andskur/wurda-lexicon-data" "gmq-ogt-2026.12.25-4" \
  "wurda-lexicon-gmq-ogt-2026.12.25-4.wpk" "5a057c0e826dd998024508b45889b9d12a8788f72978df1f18f5c997a7b4c262" \
  "wurda-lexicon-gmq-ogt-2026.12.25-4.wpk.minisig" "72fcb2cf7a6ea45c8f5b4cd3be90b00ac689e314b2afad04fc5be8bc35e0cbd2"

# Inscription packs (wurda-swift 0.10.0 packs.json)
download_pack "andskur/wurda-inscriptions" "viking-age-2026.12.25-4" \
  "wurda-inscriptions-viking-age-2026.12.25-4.wpk" "8c60cfcde0e633cab8e75afb1ad0ac4910e09224ad95a978d9d64b4d0a11fe09" \
  "wurda-inscriptions-viking-age-2026.12.25-4.wpk.minisig" "4eff317f55223bdf4748ad27d84a7f438df9d9daf7bfda9d8c62e82dba4cf2b7"

download_pack "andskur/wurda-inscriptions" "medieval-2026.12.25-4" \
  "wurda-inscriptions-medieval-2026.12.25-4.wpk" "7fa0a02d6dc8eb174c8c8fe180922e97da0696fdda07da7bb9ac2a3526cac02b" \
  "wurda-inscriptions-medieval-2026.12.25-4.wpk.minisig" "c87f0a20214e34280c158a53555a6b8adba77fff0ac0431985e6a4ca38b9e68d"

download_pack "andskur/wurda-inscriptions" "gotland-medieval-2026.12.25-4" \
  "wurda-inscriptions-gotland-medieval-2026.12.25-4.wpk" "e0b69a7427c958a843d6b952f1bdf53c0ab7853249c29901e5ed9a28e558cced" \
  "wurda-inscriptions-gotland-medieval-2026.12.25-4.wpk.minisig" "83e078efc43bb4b9dd3d604d072f28609111c93e104f3af07edf214f2a5ae8fc"

# Remove stale packs or signatures not in the pinned list
for f in "${OUT_DIR}"/*.wpk "${OUT_DIR}"/*.wpk.minisig; do
  [[ -e "${f}" ]] || continue
  base="$(basename "${f}")"
  keep=0
  for expected in "${EXPECTED_FILES[@]}"; do
    if [[ "${base}" == "${expected}" ]]; then
      keep=1
      break
    fi
  done
  if [[ "${keep}" -eq 0 ]]; then
    echo "removing stale file: ${base}"
    rm -f "${f}"
  fi
done

echo "Verified packs ready in ${OUT_DIR}"
