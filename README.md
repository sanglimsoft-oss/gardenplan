# Garden Bed Plan

Open-source app by SanglimSoft for iOS and Android. 한국어 이름: 텃밭 설계 & 파종표

| Beds | Planting | Calendar |
|---|---|---|
| <img src="docs/home.png" width="240" alt="Saved vegetable beds"> | <img src="docs/bed.png" width="240" alt="Crops placed on the grid of one bed"> | <img src="docs/calendar.png" width="240" alt="Sowing and harvest months"> |

## Features

- Several vegetable beds on a grid (up to 30 × 30 cells of 30 cm), resizable,
  with a warning before crops are cut off
- Good (+) and bad (×) neighbor marks between adjacent cells
- Season history: finishing a season keeps the last two layouts and marks cells
  that get the same plant family again
- 77 crops with spacing, sun, sowing, transplanting and harvest months
- Your own crops
- Monthly calendar for a chosen climate zone (Korea central, south, Jeju;
  USDA 3–10 in pairs), for all crops or one bed
- PNG export through the system share sheet
- cm or inch; English and Korean; light and dark
- Everything stays on the device: no account, no server, no ads, no analytics

Crop dates and neighbor relations are rough reference values and have not been
verified crop by crop; see `copyright/crops.md`.

## Layout

- `lib/` — the Flutter app
- `packages/gardenplan_core/` — the logic, in pure Dart
- `tool/gen_crops.py` — source of `assets/crops.json`

## Build

```sh
flutter pub get
flutter run
```

## License

Apache-2.0. The SanglimSoft name, the app name and the icons are not included; see `NOTICE`.
