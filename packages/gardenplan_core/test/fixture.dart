import 'package:gardenplan_core/gardenplan_core.dart';

/// Made-up crops; not gardening advice.
CropCatalog fixture() => CropCatalog(
      zones: const [ClimateZone(id: 'mild', name: 'Mild')],
      crops: [
        Crop(
          id: 'alpha',
          name: 'Alpha',
          spacingCm: 10,
          family: 'red',
          companions: {'beta'},
          calendar: {
            'mild': CropCalendar(
              sow: [MonthRange(3, 4)],
              harvest: [MonthRange(11, 2)],
            ),
          },
        ),
        Crop(id: 'beta', name: 'Beta', spacingCm: 30, family: 'red'),
        Crop(
          id: 'gamma',
          name: 'Gamma',
          spacingCm: 45,
          family: 'blue',
          antagonists: {'alpha'},
          calendar: {
            'mild': CropCalendar(
              sow: [MonthRange(4, 4)],
              transplant: [MonthRange(5, 6)],
            ),
          },
        ),
      ],
    );
