import 'rider_earning_model.dart';

/// A rider's earnings split into today, the last seven days and before today.
class RiderWeek {
  RiderWeek(List<RiderEarningModel> earnings, DateTime now)
      : days = [
          for (var i = 6; i >= 0; i--)
            DateTime(now.year, now.month, now.day - i)
        ] {
    for (final e in earnings) {
      final at = e.createdAt.toLocal();
      final i = days.indexOf(DateTime(at.year, at.month, at.day));
      if (i >= 0) amounts[i] += e.amount;
      (i == 6 ? today : before).add(e);
    }
  }

  /// Oldest first, today last.
  final List<DateTime> days;
  final amounts = List<double>.filled(7, 0);
  final today = <RiderEarningModel>[];
  final before = <RiderEarningModel>[];

  double get earnedToday => amounts.last;
  double get earnedInWeek => amounts.fold(0, (sum, a) => sum + a);
}
