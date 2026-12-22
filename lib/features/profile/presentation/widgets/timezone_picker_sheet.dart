import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_typography.dart';

const List<String> profileTimezoneOptions = <String>[
  'UTC',
  'Asia/Jakarta',
  'Asia/Makassar',
  'Asia/Jayapura',
  'Asia/Singapore',
  'Asia/Kuala_Lumpur',
  'Asia/Bangkok',
  'Asia/Tokyo',
  'Asia/Kolkata',
  'Australia/Sydney',
  'Europe/London',
  'Europe/Berlin',
  'America/New_York',
  'America/Chicago',
  'America/Los_Angeles',
];

Future<String?> showTimezonePickerSheet(
  BuildContext context, {
  required String current,
}) {
  final List<String> zones = <String>[
    ...profileTimezoneOptions,
    if (current.isNotEmpty && !profileTimezoneOptions.contains(current))
      current,
  ];

  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (BuildContext sheetContext) {
      final ThemeData theme = Theme.of(sheetContext);
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.65,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text(
                  'Pilih Zona Waktu',
                  style: sheetContext.typography.sectionTitle,
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: zones.length,
                  itemBuilder: (BuildContext itemContext, int index) {
                    final String zone = zones[index];
                    final bool active = zone == current;
                    return ListTile(
                      leading: Icon(
                        active
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: active
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      title: Text(
                        zone,
                        style: sheetContext.typography.cardTitle.copyWith(
                          fontSize: 14,
                          fontWeight: active
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: active
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                      onTap: () => Navigator.of(sheetContext).pop(zone),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
