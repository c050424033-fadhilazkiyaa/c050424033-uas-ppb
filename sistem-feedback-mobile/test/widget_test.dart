// Basic smoke test — updated setelah UI redesign
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sistem_feedback_mahasiswa/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: FeedbackApp()),
    );
    // Verifikasi app bisa dibuild tanpa error
    expect(find.byType(MaterialApp), findsNothing); // MaterialApp.router
    expect(find.byType(Router), findsOneWidget);
  });
}
