import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_campus_app/theme/app_theme.dart';
import 'package:smart_campus_app/widgets/error_banner.dart';
import 'package:smart_campus_app/widgets/user_avatar.dart';

void main() {
  testWidgets('UserAvatar renders initials fallback when photoUrl is empty',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Center(
            child: UserAvatar(
              photoUrl: '',
              initials: 'SA',
            ),
          ),
        ),
      ),
    );

    expect(find.text('SA'), findsOneWidget);
  });

  testWidgets('ErrorBanner renders error message and dismiss button',
      (WidgetTester tester) async {
    var dismissed = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: ErrorBanner(
            message: 'No internet connection.',
            onDismiss: () => dismissed = true,
          ),
        ),
      ),
    );

    expect(find.text('No internet connection.'), findsOneWidget);
    await tester.tap(find.byTooltip('Dismiss error'));
    expect(dismissed, isTrue);
  });
}
