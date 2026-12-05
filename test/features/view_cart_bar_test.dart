import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/cart/application/cart_notifier.dart';
import 'package:khaja_attariya/features/cart/presentation/widgets/view_cart_bar.dart';
import 'package:khaja_attariya/features/home/domain/models/food_item_model.dart';

void main() {
  testWidgets('view cart bar stays a short bar on a wide screen',
      (tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(cartNotifierProvider.notifier).addItem(const FoodItemModel(
          id: 'momo',
          name: 'Momo',
          imageUrl: '',
          price: 150,
          restaurantName: 'Momo Ghar',
          restaurantId: 'r1',
          rating: 4,
          deliveryTimeMin: 30,
          isVeg: false,
          isAvailable: true,
        ));

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: Text('menu'),
          bottomNavigationBar: ViewCartBar(),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(ViewCartBar)).height, lessThan(200));
    expect(find.text('menu'), findsOneWidget);
  });
}
