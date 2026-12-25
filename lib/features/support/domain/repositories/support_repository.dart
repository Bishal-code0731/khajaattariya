import '../models/ticket_model.dart';
import '../models/ticket_reply_model.dart';

abstract interface class SupportRepository {
  Future<List<TicketModel>> ownTickets(String userId);

  Future<List<TicketModel>> allTickets();

  Future<List<TicketReplyModel>> ticketReplies(String ticketId);

  Future<void> createTicket({
    required String customerId,
    required String subject,
    required String message,
    String? orderId,
  });

  Future<void> reply({
    required String ticketId,
    required String actorId,
    required String message,
  });

  Future<void> updateStatus(String ticketId, TicketStatus status);
}
