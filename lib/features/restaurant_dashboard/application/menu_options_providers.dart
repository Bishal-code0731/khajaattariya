import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/backend/supabase/supabase_client.dart';
import '../../home/domain/models/menu_option.dart';
import '../data/supabase/supabase_menu_options_repository.dart';
import '../domain/repositories/menu_options_repository.dart';

part 'menu_options_providers.g.dart';

@riverpod
MenuOptionsRepository menuOptionsRepository(Ref ref) =>
    SupabaseMenuOptionsRepository(supabase);

@riverpod
Future<List<MenuOptionGroup>> ownerOptionGroups(Ref ref, String menuItemId) =>
    ref.watch(menuOptionsRepositoryProvider).groupsFor(menuItemId);
