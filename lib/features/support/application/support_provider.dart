import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/utils/app_logger.dart';
import '../data/supabase/supabase_support_repository.dart';
import '../domain/models/ticket_model.dart';
import '../domain/models/ticket_reply_model.dart';
import '../domain/repositories/support_repository.dart';

part 'support_provider.g.dart';

final supportRepositoryProvider =
    Provider<SupportRepository>((ref) => SupabaseSupportRepository());

@Riverpod(keepAlive: true)
Future<List<TicketModel>> ownTickets(Ref ref, String userId) {
  return ref.watch(supportRepositoryProvider).ownTickets(userId);
}

/// Admin: every ticket on the platform, most recent first.
@Riverpod(keepAlive: true)
Future<List<TicketModel>> allTickets(Ref ref) {
  return ref.watch(supportRepositoryProvider).allTickets();
}

/// Replies for one ticket, oldest first (conversation order).
@Riverpod(keepAlive: true)
Future<List<TicketReplyModel>> ticketReplies(Ref ref, String ticketId) {
  return ref.watch(supportRepositoryProvider).ticketReplies(ticketId);
}

@Riverpod(keepAlive: true)
class SupportActions extends _$SupportActions {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  SupportRepository get _repo => ref.read(supportRepositoryProvider);

  Future<bool> createTicket({
    required String customerId,
    required String subject,
    required String message,
    String? orderId,
  }) =>
      _run(() => _repo.createTicket(
            customerId: customerId,
            subject: subject,
            message: message,
            orderId: orderId,
          ));

  Future<bool> reply({
    required String ticketId,
    required String actorId,
    required String message,
  }) =>
      _run(() => _repo.reply(
            ticketId: ticketId,
            actorId: actorId,
            message: message,
          ));

  Future<bool> updateStatus(String ticketId, TicketStatus status) =>
      _run(() => _repo.updateStatus(ticketId, status));

  Future<bool> _run(Future<void> Function() body) async {
    state = const AsyncValue.loading();
    try {
      await body();
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      AppLogger.warning('support', 'action failed: $e');
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}
