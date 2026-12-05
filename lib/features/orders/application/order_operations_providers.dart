import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/backend/supabase/supabase_client.dart';
import '../data/supabase/supabase_order_operations_repository.dart';
import '../domain/entities/order_contacts.dart';
import '../domain/repositories/order_operations_repository.dart';

part 'order_operations_providers.g.dart';

@riverpod
OrderOperationsRepository orderOperationsRepository(Ref ref) =>
    SupabaseOrderOperationsRepository(supabase);

@riverpod
Future<OrderContacts> orderContacts(Ref ref, String orderId, String? riderId) {
  return ref.watch(orderOperationsRepositoryProvider).fetchContacts(orderId);
}
