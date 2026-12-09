import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_uin/main.dart';

void main() {
  test('saved books without cover fields remain compatible', () {
    final book = Book.fromJson({
      'id': 1,
      'title': 'Basis Data',
      'author': 'Abdul Kadir',
      'category': 'Teknologi',
      'year': 2021,
      'stock': 4,
      'description': 'Konsep basis data relasional.',
    });

    expect(book.imagePath, isNull);
    expect(book.isAsset, isTrue);
  });

  testWidgets('fallback cover identifies the book', (tester) async {
    final book = Book(
      id: 1,
      title: 'Basis Data',
      author: 'Abdul Kadir',
      category: 'Teknologi',
      year: 2021,
      stock: 4,
      description: 'Konsep basis data relasional.',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: BookCover(book: book, width: 76, height: 100)),
      ),
    );

    expect(find.text('Basis Data'), findsOneWidget);
    expect(find.text('Abdul Kadir'), findsOneWidget);
  });
}
