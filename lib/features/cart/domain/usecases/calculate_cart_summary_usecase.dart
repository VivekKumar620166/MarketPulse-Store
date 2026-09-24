import '../../../../core/constants/app_strings.dart';
import '../entities/cart_line_entity.dart';

class CalculateCartSummaryUseCase {
  const CalculateCartSummaryUseCase();

  CartInvoiceSummaryEntity call(List<CartLineEntity> lines) {
    if (lines.isEmpty) {
      return const CartInvoiceSummaryEntity(
        subtotalUsd: 0,
        slabSavingsUsd: 0,
        gstUsd: 0,
        freightUsd: 0,
        payableTotalUsd: 0,
      );
    }

    var subtotal = 0.0;
    var savings = 0.0;
    for (final line in lines) {
      subtotal += line.lineTotalUsd;
      savings += line.slabSavingsUsd;
    }

    final gst = subtotal * AppStrings.gstRate;
    final freight = subtotal >= AppStrings.freightWaiverThresholdUsd
        ? 0.0
        : AppStrings.standardFreightUsd;
    final total = subtotal + gst + freight;

    return CartInvoiceSummaryEntity(
      subtotalUsd: subtotal,
      slabSavingsUsd: savings,
      gstUsd: gst,
      freightUsd: freight,
      payableTotalUsd: total,
    );
  }
}
