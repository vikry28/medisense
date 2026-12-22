import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medisense_app/core/ui/widgets/floating_bottom_bar.dart';

void main() {
  testWidgets(
    'FloatingBottomBar renders all items and highlights selected item',
    (WidgetTester tester) async {
      int selected = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return FloatingBottomBar(
                  selectedIndex: selected,
                  onTap: (int index) {
                    setState(() => selected = index);
                  },
                  items: const <FloatingBottomBarItem>[
                    FloatingBottomBarItem(
                      icon: Icons.home_outlined,
                      selectedIcon: Icons.home_rounded,
                      tooltip: 'Live',
                    ),
                    FloatingBottomBarItem(
                      icon: Icons.calendar_month_outlined,
                      selectedIcon: Icons.calendar_month,
                      tooltip: 'History',
                    ),
                    FloatingBottomBarItem(
                      icon: Icons.chat_bubble_outline_rounded,
                      selectedIcon: Icons.chat_bubble_rounded,
                      tooltip: 'Alerts',
                      badgeVisible: true,
                    ),
                    FloatingBottomBarItem(
                      icon: Icons.person_outline_rounded,
                      selectedIcon: Icons.person_rounded,
                      tooltip: 'Profile',
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );

      // Initial state: index 0 selected (home_rounded)
      expect(find.byIcon(Icons.home_rounded), findsOneWidget);
      expect(find.byIcon(Icons.calendar_month_outlined), findsOneWidget);
      expect(find.byIcon(Icons.chat_bubble_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);

      // Tap on Calendar (index 1)
      await tester.tap(find.byIcon(Icons.calendar_month_outlined));
      await tester.pumpAndSettle();

      expect(selected, 1);
      expect(find.byIcon(Icons.calendar_month), findsOneWidget);
      expect(find.byIcon(Icons.home_outlined), findsOneWidget);

      // Tap on Profile (index 3)
      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();

      expect(selected, 3);
      expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    },
  );
}
