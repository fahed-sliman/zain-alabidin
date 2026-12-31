import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/core/errors/failure.dart';
import 'package:my_masjid/views/shared/widgets/app_error_state.dart';

void main() {
  testWidgets('AppErrorState shows no-internet UI for network failures', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppErrorState(
            failure: const Failure(AppStrings.errorNetwork, isNetwork: true),
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text(AppStrings.noInternetTitle), findsOneWidget);
    expect(find.text(AppStrings.noInternetMessage), findsOneWidget);
    expect(find.text(AppStrings.retry), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);

    await tester.tap(find.text(AppStrings.retry));
    await tester.pump();
    expect(retried, isTrue);
  });
}
