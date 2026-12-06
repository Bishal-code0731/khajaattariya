import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/application/menu_management_provider.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/application/restaurant_media_upload.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/domain/repositories/menu_item_repository.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/domain/repositories/restaurant_media_repository.dart';

const _base =
    'https://x.supabase.co/storage/v1/object/public/restaurant-media/';

String _dish(String name) => '${_base}menu-items/r1/$name.jpg?v=123';

class _FakeMenu implements MenuItemRepository {
  bool failDelete = false;

  @override
  Future<void> delete(String itemId) async {
    if (failDelete) throw const MenuItemInUseException();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeMedia implements RestaurantMediaRepository {
  final removed = <String>[];
  bool fail = false;

  @override
  Future<void> remove(List<String> paths) async {
    if (fail) throw StateError('storage down');
    removed.addAll(paths);
  }

  @override
  Future<String?> pickAndUpload(String path) async => null;
}

void main() {
  group('menuItemFromUrl', () {
    test('turns a public dish photo link into its file path', () {
      expect(RestaurantMediaPaths.menuItemFromUrl(_dish('111')),
          'menu-items/r1/111.jpg');
    });

    test('ignores logos, other sites and empty values', () {
      expect(RestaurantMediaPaths.menuItemFromUrl('${_base}logos/u1/logo.jpg'),
          isNull);
      expect(RestaurantMediaPaths.menuItemFromUrl('https://example.com/a.jpg'),
          isNull);
      expect(RestaurantMediaPaths.menuItemFromUrl(null), isNull);
    });
  });

  group('MenuItemActions photo clean-up', () {
    late _FakeMenu menu;
    late _FakeMedia media;
    late MenuItemActions actions;

    setUp(() {
      menu = _FakeMenu();
      media = _FakeMedia();
      actions = MenuItemActions(menu, media);
    });

    test('keeps the photo the dish now uses and removes the rest', () async {
      await actions.discardPhotos(
          [_dish('old'), _dish('first-try'), _dish('final')],
          keep: _dish('final'));
      expect(
          media.removed,
          unorderedEquals(
              ['menu-items/r1/old.jpg', 'menu-items/r1/first-try.jpg']));
    });

    test('deleting a dish removes its photo', () async {
      await actions.delete('d1', imageUrl: _dish('d1'));
      expect(media.removed, ['menu-items/r1/d1.jpg']);
    });

    test('a dish that cannot be deleted keeps its photo', () async {
      menu.failDelete = true;
      await expectLater(actions.delete('d1', imageUrl: _dish('d1')),
          throwsA(isA<MenuItemInUseException>()));
      expect(media.removed, isEmpty);
    });

    test('a storage error never breaks saving or deleting', () async {
      media.fail = true;
      await actions.delete('d1', imageUrl: _dish('d1'));
      await actions.discardPhotos([_dish('a')]);
    });

    test('nothing to remove means no storage call', () async {
      await actions
          .discardPhotos([null, '${_base}logos/u1/logo.jpg'], keep: null);
      expect(media.removed, isEmpty);
    });
  });
}
