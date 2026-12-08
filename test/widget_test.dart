import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pawpedia_1009/main.dart';

void main() {
  testWidgets('Halaman login PawPedia 1009 tampil dan bisa validasi form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PawPediaApp());

    expect(find.text('PawPedia 1009'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
  });

  testWidgets('Navigasi dari login ke daftar ras dan detail berhasil', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PawPediaApp());

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'balqis@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Affenpinscher'), findsOneWidget);

    await tester.tap(find.text('Affenpinscher'));
    await tester.pumpAndSettle();

    expect(find.text('Tentang Ras'), findsOneWidget);
    expect(find.text('Germany'), findsOneWidget);
  });
}
