import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/models/ticket_model.dart';
import '../../domain/models/ticket_reply_model.dart';
import '../../domain/repositories/support_repository.dart';

class SupabaseSupportRepository implements SupportRepository {
  @override
  Future<List<TicketModel>> ownTickets(String userId) async {
    final data = await supabase
        .from('support_tickets')
        .select()
        .eq('customer_id', userId)
        .order('updated_at', ascending: false);
    return (data as List)
        .map((m) => TicketModel.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<TicketModel>> allTickets() async {
    final data = await supabase
        .from('support_tickets')
        .select('*, profiles!customer_id(full_name)')
        .order('created_at', ascending: false);
    return (data as List)
        .map((m) => TicketModel.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<TicketReplyModel>> ticketReplies(String ticketId) async {
    final data = await supabase
        .from('support_replies')
        .select('*, profiles!actor_id(full_name)')
        .eq('ticket_id', ticketId)
        .order('created_at', ascending: true);
    return (data as List)
        .map((m) => TicketReplyModel.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> createTicket({
    required String customerId,
    required String subject,
    required String message,
    String? orderId,
  }) async {
    await supabase.from('support_tickets').insert({
      'customer_id': customerId,
      'subject': subject,
      'message': message,
      'order_id': orderId,
    });
  }

  @override
  Future<void> reply({
    required String ticketId,
    required String actorId,
    required String message,
  }) async {
    await supabase.from('support_replies').insert({
      'ticket_id': ticketId,
      'actor_id': actorId,
      'message': message,
    });
  }

  @override
  Future<void> updateStatus(String ticketId, TicketStatus status) async {
    await supabase.from('support_tickets').update({
      'status': status.dbValue,
      if (status == TicketStatus.resolved || status == TicketStatus.closed)
        'resolved_at': DateTime.now().toIso8601String(),
    }).eq('id', ticketId);
  }
}
