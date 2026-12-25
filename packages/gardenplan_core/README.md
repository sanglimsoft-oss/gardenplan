# gardenplan_core

Core logic of the SanglimSoft Garden Bed Plan app, in pure Dart with no dependencies.

- A square-cell bed: place crops, preview what a resize would remove, plants per cell
- Companion and conflict checks between neighbors, with or without diagonals
- A monthly sow, transplant and harvest list by climate zone, including periods that cross the new year and a six-month shift for the southern hemisphere
- A parser and validator for `crops.json`, plus user-defined crops
- Crop rotation warnings when a plant family returns to the same cell

```dart
import 'package:gardenplan_core/gardenplan_core.dart';

void plan(String cropsJson) {
  final catalog = CropCatalog.parse(cropsJson);
  final bed = GardenBed(columns: 4, rows: 3, cellSizeCm: 30)
      .place((column: 0, row: 0), 'tomato')
      .place((column: 1, row: 0), 'basil');

  final bad = conflicts(bed, catalog, diagonal: true);
  final march = tasksFor(catalog, zoneId: 'temperate', month: 3);
  print('${bad.length} conflicts, ${march.length} tasks in March');
}
```

## Crop data

No crop data is included. Supply a document like this:

```json
{
  "version": 1,
  "zones": [{"id": "temperate", "name": "Temperate"}],
  "crops": [
    {
      "id": "tomato",
      "name": "Tomato",
      "family": "nightshade",
      "spacingCm": 45,
      "companions": ["basil"],
      "antagonists": [],
      "calendar": {
        "temperate": {
          "sow": [{"from": 3, "to": 4}],
          "transplant": [{"from": 5, "to": 5}],
          "harvest": [{"from": 7, "to": 9}]
        }
      }
    },
    {"id": "basil", "name": "Basil", "spacingCm": 20}
  ]
}
```

Calendar months are written for the northern hemisphere.

## Limits

- A crop occupies the cells you put it in. Crops wider than a cell are not spread over neighbors; use `cellsPerPlant` to tell the user.
- The calendar works in whole months and does not know about weather or frost dates.
- Results are only as good as your crop data.

## License

Apache-2.0. The SanglimSoft name, app names and icons are not included; see `NOTICE`.
