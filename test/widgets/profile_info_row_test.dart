import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/views/shared/widgets/app_info_row.dart';

void main() {
  testWidgets('AppInfoRow renders long email without overflow', (tester) async {
    const longEmail = 'very.long.email.address.for.a.parent.user@example-masjid-domain.com';
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: AppInfoRow(label: 'البريد الإلكتروني', value: longEmail),
            ),
          ),
        ),
      ),
    );

    expect(find.text(longEmail), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
