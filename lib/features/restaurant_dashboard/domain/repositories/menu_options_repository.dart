import '../../../home/domain/models/menu_option.dart';

abstract class MenuOptionsRepository {
  Future<List<MenuOptionGroup>> groupsFor(String menuItemId);

  Future<void> addGroup(String menuItemId,
      {required String name, required int minSelect, required int maxSelect});

  Future<void> deleteGroup(String groupId);

  Future<void> addOption(String groupId,
      {required String name, required double priceDelta});

  Future<void> setOptionAvailable(String optionId, bool available);

  Future<void> deleteOption(String optionId);
}
