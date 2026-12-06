import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/features/error/error_page.dart';
import 'package:snap_cards/src/features/explorer/explorer_page.dart';
import 'package:spring_boot_starter_flutter_navigation/spring_boot_starter_flutter_navigation.dart';
import 'package:spring_boot_starter_test/spring_boot_starter_test.dart';

void main() {
  final app = springBootTest(springApplication, profiles: ['test']);

  testWidgets('the explorer, the not-found screen and back to the menu', (
    tester,
  ) async {
    await tester.pumpWidget(
      SpringScope(applicationContext: app.context, child: const SpringApp()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorerPage), findsOneWidget);
    expect(find.text('Upload content for splitting'), findsOneWidget);
    expect(find.text('PDF'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);

    await app.getBean<RouteTemplate>().go('/nope');
    await tester.pumpAndSettle();
    expect(find.byType(ErrorPage), findsOneWidget);

    await tester.tap(find.text('Main Menu'));
    await tester.pumpAndSettle();
    expect(find.byType(ExplorerPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
