import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart' show Share;
import '../../../../core/l10n/s.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../domain/models/restaurant_analytics.dart';

String _field(String v) =>
    (v.contains(',') || v.contains('"') || v.contains('\n'))
        ? '"${v.replaceAll('"', '""')}"'
        : v;

/// Sales by day and best sellers of the last 30 days as text for a spreadsheet.
String salesCsv(List<DailySales> sales, RestaurantAnalyticsSummary? summary) {
  final out = StringBuffer('date,orders,revenue\n');
  for (final d in sales) {
    out.writeln(
        '${d.date.toIso8601String().split('T').first},${d.totalOrders},${d.totalRevenue}');
  }
  final foods = summary?.topFoods ?? const [];
  if (foods.isNotEmpty) {
    out
      ..writeln()
      ..writeln('top_food,quantity_sold,revenue');
    for (final f in foods) {
      out.writeln('${_field(f.name)},${f.quantitySold},${f.revenue}');
    }
  }
  return out.toString();
}

void shareSales(BuildContext context,
    {required String restaurantName,
    required List<DailySales>? sales,
    required RestaurantAnalyticsSummary? summary}) {
  final s = context.s.restaurant;
  if ((sales ?? const []).isEmpty && (summary?.topFoods ?? const []).isEmpty) {
    AppSnackbar.info(context, s.exportNothing);
    return;
  }
  Share.share(salesCsv(sales ?? const [], summary),
      subject: s.exportSubject(restaurantName));
}
