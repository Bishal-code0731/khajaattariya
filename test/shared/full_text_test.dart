import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:khaja_attariya/core/network/connectivity_provider.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/address/domain/models/address_model.dart';
import 'package:khaja_attariya/features/address/presentation/widgets/address_card.dart';
import 'package:khaja_attariya/features/auth/application/auth_provider.dart';
import 'package:khaja_attariya/features/auth/domain/models/user_model.dart';
import 'package:khaja_attariya/features/favorites/domain/models/favorite_model.dart';
import 'package:khaja_attariya/features/favorites/presentation/widgets/favorite_restaurant_card.dart';
import 'package:khaja_attariya/features/cart/application/cart_notifier.dart';
import 'package:khaja_attariya/features/home/application/offers_provider.dart';
import 'package:khaja_attariya/features/home/application/restaurant_provider.dart';
import 'package:khaja_attariya/features/home/domain/models/category_model.dart';
import 'package:khaja_attariya/features/home/domain/models/day_part.dart';
import 'package:khaja_attariya/features/home/domain/models/food_item_model.dart';
import 'package:khaja_attariya/features/home/domain/models/restaurant_model.dart';
import 'package:khaja_attariya/features/home/domain/repositories/restaurant_repository.dart';
import 'package:khaja_attariya/features/home/presentation/widgets/category_rail.dart';
import 'package:khaja_attariya/features/home/presentation/widgets/dish_panels.dart';
import 'package:khaja_attariya/features/home/presentation/widgets/home_offers.dart';
import 'package:khaja_attariya/features/home/presentation/widgets/offers_carousel.dart';
import 'package:khaja_attariya/features/home/presentation/widgets/popular_panel.dart';
import 'package:khaja_attariya/features/notifications/domain/models/notification_model.dart';
import 'package:khaja_attariya/features/notifications/presentation/widgets/notification_tile.dart';
import 'package:khaja_attariya/features/payments/domain/models/coupon_model.dart';
import 'package:khaja_attariya/features/support/application/support_provider.dart';
import 'package:khaja_attariya/features/support/domain/models/ticket_model.dart';
import 'package:khaja_attariya/features/support/domain/models/ticket_reply_model.dart';
import 'package:khaja_attariya/features/support/presentation/support_screen.dart';
import 'package:khaja_attariya/features/support/presentation/ticket_detail_screen.dart';
import 'package:khaja_attariya/shared/widgets/app_top_bar.dart';
import 'package:khaja_attariya/shared/widgets/sliver_row_grid.dart';
import 'package:khaja_attariya/shared/widgets/work_scaffold.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 80 letters, the longest name the app accepts.
const _name =
    'Shree Khaptad Baba Bishal Momo and Sweets House of Attariya Bazaar, Kailali East';
const _nameNe =
    'श्री खप्तड बाबा बिशाल मःम तथा मिठाई भण्डार, अत्तरिया बजार, गोदावरी नगरपालिका';
final _message = List.filled(40, 'My order is late').join(' ');
final _day = DateTime(2026, 12, 25, 10);

final _ticket = TicketModel(
  id: 't1',
  customerId: 'c1',
  subject: '$_name and it never came to my door even after I called two times',
  message: _message,
  status: TicketStatus.open,
  priority: 'normal',
  createdAt: _day,
);

RestaurantModel _place(String name) => RestaurantModel(
    id: name,
    name: name,
    imageUrl: '',
    cuisineType: 'Momo, Nepali',
    rating: 4.8,
    reviewCount: 120,
    deliveryTimeMin: 125,
    deliveryFee: 30,
    isOpen: true,
    // The longest offer a restaurant can write.
    offer: name.substring(0, 60));

class _LongNames implements RestaurantRepository {
  _LongNames(this.name);
  final String name;

  List<FoodItemModel> get _dishes => [
        for (final n in [name, 'Momo', 'Refreshments', name, 'चाउमिन'])
          FoodItemModel(
              id: '$n 1',
              name: n,
              imageUrl: '',
              price: 1499.5,
              restaurantName: name,
              restaurantId: n,
              rating: 4,
              deliveryTimeMin: 30,
              isVeg: true),
      ];

  @override
  Future<List<RestaurantModel>> getRestaurants(
          {int page = 0, int pageSize = 20}) async =>
      [_place(name), _place('$name.')];
  @override
  Future<List<FoodItemModel>> getDishesUpTo(int price) async => _dishes;
  @override
  Future<List<FoodItemModel>> getDishesFor(DayPart part) async => _dishes;
  @override
  Future<List<Map<String, dynamic>>> getActiveBanners() async => [
        {'id': 'b1', 'title': name, 'subtitle': name, 'restaurant_id': 'r1'},
      ];
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

Widget _panels(String name) => Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [
          PopularPanel(
              restaurants: [_place(name), _place('Momo $name'.trim())],
              side: 20,
              wide: false,
              onOpen: (_) {}),
          const DayPartPanel(part: DayPart.tea, side: 20, wide: false),
          const MoneyPanel(side: 20, wide: false),
        ]),
      ),
    );

/// Every text that is cut off, runs out of its box or bar, or has a word split
/// over two lines.
List<String> _notInFull(WidgetTester tester) {
  final bad = <String>[];
  for (final e in find.byType(RichText).evaluate()) {
    final p = e.renderObject! as RenderParagraph;
    final text = p.text.toPlainText();
    bool split(RegExpMatch word) {
      final boxes = p.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end));
      return boxes.any((b) => b.top >= boxes.first.bottom - 1);
    }

    final bar = find.ancestor(
        of: find.byWidget(e.widget), matching: find.byType(AppBar));
    final box = p.localToGlobal(Offset.zero) & p.size;
    final outside = bar.evaluate().isNotEmpty &&
        (box.top < tester.getRect(bar.first).top ||
            box.bottom > tester.getRect(bar.first).bottom);

    if (outside ||
        p.didExceedMaxLines ||
        p.textSize.width > p.size.width + 1 ||
        p.textSize.height > p.size.height + 1 ||
        RegExp(r'[^\s\uFFFC\-/·,.]{2,}').allMatches(text).any(split)) {
      bad.add(text);
    }
  }
  return bad;
}

void main() {
  setUpAll(() async {
    final mukta = FontLoader('Mukta');
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
      mukta.addFont(rootBundle.load('assets/fonts/Mukta-$w.ttf'));
    }
    await mukta.load();
    await initializeDateFormatting('ne');
    await initializeDateFormatting('en');
  });

  test('no text in the app is set to be cut off', () {
    final fields = RegExp('TextField\\(|FittedText\\(|PromptDialog\\(|'
        'TextPainter\\(|class AppTextField');
    final found = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart'))
          for (final (i, line) in f.readAsLinesSync().indexed)
            if (RegExp(r'TextOverflow\.(ellipsis|fade|clip)').hasMatch(line) ||
                RegExp(r'maxLines: \d').hasMatch(line) &&
                    !f.path.endsWith('day_bars.dart') &&
                    !fields.hasMatch(f.readAsStringSync()))
              '${f.path}:${i + 1}',
    ];
    expect(found, isEmpty,
        reason: 'Let the text wrap, or use FittedText where the height is '
            'fixed.');
  });

  final pages = <String, Widget Function(String name)>{
    'page bar': (name) => Scaffold(
        appBar: AppTopBar(title: name, subtitle: '12 saved restaurants')),
    'page bar, name below': (name) =>
        Scaffold(appBar: AppTopBar(title: 'Menu', subtitle: name)),
    'work page': (name) => WorkScaffold(
          title: name,
          status: const Text('Open'),
          tabs: const [
            WorkTab(icon: Icons.receipt_long, label: 'Orders'),
            WorkTab(icon: Icons.menu, label: 'Menu'),
          ],
          index: 0,
          onTab: (_) {},
          body: const SizedBox(),
        ),
    'offers': (name) => Scaffold(
          body: ListView(children: [
            OffersCarousel(onTap: (_) {}, banners: [
              {
                'title': name,
                'subtitle': '$name, $name',
                'restaurant_id': 'r1'
              },
              const {'title': 'Dashain', 'subtitle': ''},
            ]),
          ]),
        ),
    'home offers': (_) =>
        Scaffold(body: ListView(children: const [HomeOffers(side: 20)])),
    'home panels': _panels,
    'home panels, 24 of each in the cart': _panels,
    'food kinds': (name) => Scaffold(
          body: ListView(children: [
            CategoryRail(
              categories: [
                for (final n in ['Sandwiches', name, 'Refreshments', 'चाउमिन'])
                  CategoryModel(id: n, name: n, isActive: true, sortOrder: 0),
              ],
              selectedId: null,
              onSelected: (_) {},
            ),
          ]),
        ),
    'favourites': (name) => Scaffold(
          body: CustomScrollView(slivers: [
            SliverRowGrid(columns: 1, gap: 12, children: [
              FavoriteRestaurantCard(
                favorite: FavoriteModel(
                  id: 'f1',
                  userId: 'c1',
                  restaurantId: 'r1',
                  restaurantName: name,
                  restaurantImageUrl: '',
                  cuisineType: 'Nepali, Newari, Indian, Chinese, Fast food',
                  rating: 4.5,
                  deliveryTimeMin: 35,
                  createdAt: _day,
                ),
                isRemoving: false,
                onOpen: () {},
                onRemove: () {},
              ),
            ]),
          ]),
        ),
    'address': (name) => Scaffold(
          body: ListView(children: [
            AddressCard(
              address: AddressModel(
                id: 'a1',
                userId: 'c1',
                label: 'Home',
                fullAddress: '$name, $name, $name',
                landmark: name,
                isDefault: false,
                createdAt: _day,
              ),
              isBusy: false,
              onSetDefault: () {},
              onEdit: () {},
              onDelete: () {},
            ),
          ]),
        ),
    'notification': (name) => Scaffold(
          body: ListView(children: [
            NotificationTile(
              notification: NotificationModel(
                id: 'n1',
                userId: 'c1',
                title: name,
                body: _message,
                type: 'system',
                isRead: false,
                createdAt: _day,
              ),
              onTap: () {},
              onDismissed: () {},
            ),
          ]),
        ),
    'help': (_) => const SupportScreen(),
    'one help request': (_) => const TicketDetailScreen(ticketId: 't1'),
  };

  for (final (size, ne, scale) in [
    (const Size(320, 640), false, 1.25),
    (const Size(320, 640), true, 1.25),
    (const Size(360, 740), false, 1.0),
    (const Size(1366, 768), true, 1.0),
  ]) {
    for (final MapEntry(key: name, value: page) in pages.entries) {
      testWidgets(
          '$name: long texts show in full at ${size.width.round()} px'
          '${ne ? ', Nepali' : ''}, text x$scale', (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await tester.pumpWidget(ProviderScope(
          overrides: [
            isOnlineProvider.overrideWithValue(true),
            restaurantRepositoryProvider
                .overrideWith((_) => _LongNames(ne ? _nameNe : _name)),
            availableCouponsProvider.overrideWith((_) async => [
                  CouponModel(
                      id: 'c1',
                      code: 'ATTARIYADASHAIN2026',
                      discountType: 'percent',
                      discountValue: 12.5,
                      maxDiscount: 1500,
                      minOrderAmount: 12000,
                      usesCount: 0,
                      isActive: true,
                      createdAt: _day),
                ]),
            authStateProvider.overrideWith((ref) => Stream.value(UserModel(
                id: 'c1',
                email: 'c@example.com',
                fullName: 'Sita',
                phone: '',
                role: 'customer',
                isActive: true,
                createdAt: _day))),
            ownTicketsProvider('c1').overrideWith((ref) async => [_ticket]),
            ticketRepliesProvider('t1')
                .overrideWith((ref) async => <TicketReplyModel>[]),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            locale: Locale(ne ? 'ne' : 'en'),
            supportedLocales: const [Locale('en'), Locale('ne')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: page(ne ? _nameNe : _name),
          ),
        ));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 600));
        if (name.endsWith('in the cart')) {
          final cart =
              ProviderScope.containerOf(tester.element(find.byType(MoneyPanel)))
                  .read(cartNotifierProvider.notifier)
                ..clearCart();
          for (final dish in _LongNames(ne ? _nameNe : _name)._dishes) {
            for (var i = 0; i < 24; i++) {
              cart.addItem(dish);
            }
          }
          await tester.pump();
          expect(find.text('24'), findsWidgets);
        }
        expect(tester.takeException(), isNull);
        if (name.startsWith('home')) {
          // A row that stayed empty would prove nothing.
          final long = ne ? _nameNe : _name;
          expect(find.textContaining(long, findRichText: true), findsWidgets);
        }
        expect(_notInFull(tester), isEmpty);
      });
    }
  }
}
