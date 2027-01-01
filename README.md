# Old Norse Dictionary

An offline dictionary of Old Norse and Old Gutnish with Younger Futhark and medieval runes, paradigm tables, and 6,164 runic inscriptions for iPhone, iPad, Mac, and Apple Watch.

- **30,737 Old Norse headwords** from English Wiktionary and Zoëga (1910), plus **1,512 Old Gutnish words** from Pipping (1905-1907).
- **6,164 runic inscriptions** from the Viking Age (3,400), Medieval Scandinavia and North Atlantic (2,462), and medieval Gotland (302).
- **Younger Futhark and medieval runes**: long-branch, short-twig, staveless (Hälsinge runes), and medieval runes, with a rune keyboard for reading.
- **No account, no tracking, no ads, completely offline.** Saved words stay on your device (and sync between your iPhone and Apple Watch).
- Built on the shared `wurda-dictionary-ui` Swift package, `wurda-design`, and `wurda-swift` (`0.15.0`).

## Building

Requires Xcode 27 or later. Data packs and the generated `word-index.json` are gitignored and downloaded from signed releases.

```bash
./scripts/fetch-packs.sh
./scripts/build-word-index.sh
./scripts/fetch-photos.sh
./scripts/fetch-map-data.sh
open OldNorseDictionary.xcodeproj
```

Schemes:
- `OldNorseDictionary` (iOS 17+, iPadOS 17+, embeds Watch app)
- `OldNorseDictionaryMac` (macOS 14+, Apple silicon and Intel, App Sandbox, offline)
- `OldNorseDictionaryWatch` (watchOS 27+)

## Credits and licences

- **English Wiktionary** contributors via kaikki.org (wiktextract; Tatu Ylonen, LREC 2022), CC BY-SA 4.0.
- **Geir T. Zoëga**, *A Concise Dictionary of Old Icelandic* (Oxford, 1910), public domain book; scans by Sean Crist for the Germanic Lexicon Project; digital text via Northvegr, Tim Stridmann and old-icelandic-zoega 1.2.5; no licence is stated for the digital text.
- **Hugo Pipping**, *Guta lag och Guta saga jämte ordbok* (Copenhagen, 1905-1907), public domain; English meanings translated from Pipping's Swedish by Wurda contributors, CC BY-SA 4.0.
- **Inscriptions**: Based on the Scandinavian Runic-text Database, Uppsala University (ODbL).
- **Inscription photos**: 2,536 openly licensed AVIF photos and drawings (resized to at most 800 px, quality 45) of 2,536 Viking Age, medieval, and Gotland inscriptions (with 2,536 square AVIF thumbnails for inscription lists) bundled offline for iPhone, iPad, and Mac (not included in the Apple Watch app), from [`wurda-inscriptions` (`photos-2026.12.28-2`)](https://github.com/andskur/wurda-inscriptions/releases/tag/photos-2026.12.28-2). Licences: Public domain, Public Domain Mark 1.0, CC0 1.0, CC BY 2.0/2.5/3.0/4.0, CC BY-SA 2.0/2.5/3.0/4.0. Sources: Swedish National Heritage Board, National Museum of Denmark, Swedish History Museum, and Wikimedia Commons.
- **Map**: Map outline: Natural Earth (public domain). Find places: Rundata (ODbL 1.0 / DbCL 1.0); towns and sites: Wikidata (CC0). Filter data: derived from Rundata (ODbL 1.0 / DbCL 1.0) and RuneS (CC BY-SA 4.0). Bundled offline for iPhone, iPad, and Mac only (not included in the Apple Watch app).
- **Code**: Old Norse Dictionary, `wurda-dictionary-ui`, and `wurda-design` are licensed under the MIT License. `wurda-swift` is licensed under the Mozilla Public License 2.0 (MPL-2.0).
- **Fonts**: Wurda Runes (MIT License); Inter v4.1, Source Serif 4 (4.005R), Noto Sans Runic v2.002, Noto Sans Gothic v2.001, and BabelStone Runic Staveless v3.002 (SIL OFL 1.1).

## Privacy

Old Norse Dictionary collects no data, uses no analytics or third-party services, and makes no network requests at runtime. See [PrivacyPolicy.md](PrivacyPolicy.md).
