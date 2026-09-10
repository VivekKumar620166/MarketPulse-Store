import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/store_formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_metric_row.dart';
import '../../domain/entities/cart_line_entity.dart';

class CartSummaryBar extends StatelessWidget {
  final CartInvoiceSummaryEntity summary;
  final bool creditExceeded;
  final VoidCallback onSubmit;

  const CartSummaryBar({
    super.key,
    required this.summary,
    this.creditExceeded = false,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (summary.slabSavingsUsd > 0)
            AppMetricRow(
              label: AppStrings.bulkSavingsTag,
              value: '-${StoreFormatters.formatUsd(summary.slabSavingsUsd)}',
              valueColor: AppColors.accentEmerald,
            ),
          AppMetricRow(
            label: AppStrings.subtotalLabel,
            value: StoreFormatters.formatUsd(summary.subtotalUsd),
          ),
          AppMetricRow(
            label: AppStrings.gstLabel,
            value: StoreFormatters.formatUsd(summary.gstUsd),
          ),
          AppMetricRow(
            label: AppStrings.freightLabel,
            value: summary.freightUsd == 0
                ? AppStrings.freightFreeTag
                : StoreFormatters.formatUsd(summary.freightUsd),
            valueColor: summary.freightUsd == 0 ? AppColors.accentEmerald : null,
          ),
          const Divider(color: AppColors.border),
          AppMetricRow(
            label: AppStrings.payableTotalLabel,
            value: StoreFormatters.formatUsd(summary.payableTotalUsd),
            emphasize: true,
          ),
          if (creditExceeded)
            const Text(
              AppStrings.creditWarning,
              style: TextStyle(color: AppColors.dangerRed, fontSize: 12),
            ),
          const SizedBox(height: 8),
          AppButton(
            label: AppStrings.submitBulkPo,
            fullWidth: true,
            onPressed: creditExceeded ? null : onSubmit,
          ),
        ],
      ),
    );
  }
}
