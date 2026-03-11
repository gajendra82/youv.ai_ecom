// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:youvai_ecom/app.dart';
import 'package:youvai_ecom/features/shop/data/models/product_model.dart';
import 'package:youvai_ecom/features/shop/data/repositories/product_repository.dart';

void main() {
  testWidgets('Renders app with dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(YouvAiApp(repository: _FakeProductRepository()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Shop'), findsOneWidget);
    expect(find.text('Cart'), findsOneWidget);
  });
}

class _FakeProductRepository implements ProductRepository {
  @override
  Future<List<ProductModel>> fetchProducts() async {
    return const [
      ProductModel(
        id: 1,
        title: 'Fixderma Salyzap Body Acne Spray AZ',
        description: 'A simple non-irritating body spray.',
        category: 'acne',
        image: 'https://example.com/product.png',
        price: 844.88,
      ),
      ProductModel(
        id: 2,
        title: 'Dermatica Aze PROACTIVE Lotion',
        description: 'Acne care lotion',
        category: 'acne',
        image: 'https://example.com/product2.png',
        price: 1079.70,
      ),
    ];
  }
}
