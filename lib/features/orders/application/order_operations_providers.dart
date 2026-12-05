import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/supabase/supabase_order_operations_repository.dart';
import '../domain/entities/order_contacts.dart';
import '../domain/repositories/order_operations_repository.dart';

part 'order_operations_providers.g.dart';

@riverpod
OrderOperationsRepository orderOperationsRepository(Ref ref) =>
    SupabaseOrderOperationsRepository();

@riverpod
Future<OrderContacts> orderContacts(Ref ref, String orderId, String? riderId) {
  return ref.watch(orderOperationsRepositoryProvider).fetchContacts(orderId);
}
