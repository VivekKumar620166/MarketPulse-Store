import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/store_formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_metric_row.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/product_entity.dart';

class ProductDetailSheet extends StatelessWidget {
  final ProductEntity product;
  final VoidCallback onAddMoq;

  const ProductDetailSheet({
    super.key,
    required this.product,
    required this.onAddMoq,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimens.spaceLg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(product.title, style: Theme.of(context).textTheme.titleMedium),
              ),
              AppStatusBadge(label: product.skuCode, tone: AppBadgeTone.info),
            ],
          ),
          const SizedBox(height: AppDimens.spaceSm),
          AppMetricRow(label: AppStrings.mrpPrefix, value: StoreFormatters.formatUsd(product.mrpUsd)),
          AppMetricRow(
            label: AppStrings.moqLabel(product.moq),
            value: StoreFormatters.formatUsd(product.priceUsd),
            valueColor: AppColors.accentEmerald,
          ),
          AppMetricRow(label: AppStrings.batchExpiryLabel, value: product.batchExpiry),
          if (product.slabs.isNotEmpty) ...[
            const SizedBox(height: AppDimens.spaceSm),
            Text(AppStrings.bulkTiersHeading, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppDimens.spaceXs),
            ...product.slabs.map(
              (slab) => AppCard(
                margin: const EdgeInsets.only(bottom: AppDimens.spaceXs),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.spaceMd,
                  vertical: AppDimens.spaceSm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppStrings.slabMinUnits(slab.minQty)),
                    Text(
                      '${StoreFormatters.formatUsd(slab.unitPriceUsd)} (${StoreFormatters.formatPercentSaved(product.mrpUsd, slab.unitPriceUsd)})',
                      style: const TextStyle(color: AppColors.accentEmerald),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: AppDimens.spaceMd),
          AppButton(
            label: AppStrings.addMoqButtonLabel(product.moq),
            fullWidth: true,
            onPressed: () {
              onAddMoq();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
