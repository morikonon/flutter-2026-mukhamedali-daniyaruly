import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/core/routes.dart';
import 'package:travel_planner/core/widgets/error_view.dart';

void main() {
  testWidgets('401 → "Sign in" clears the token and opens login', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({'token': 'tok_1'});
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(error: const UnauthorizedException(), onRetry: () {}),
        ),
        routes: {Routes.login: (_) => const Text('login screen')},
      ),
    );
    expect(find.text('Retry'), findsNothing);
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('login screen'), findsOneWidget);
    expect(await const FlutterSecureStorage().read(key: 'token'), isNull);
  });

  testWidgets('500 → Retry with the status', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(
            error: const ServerException(503),
            onRetry: () => retried = true,
          ),
        ),
      ),
    );
    expect(find.textContaining('503'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);
  });
}
