import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/store_formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/product_entity.dart';

class ProductTileCard extends StatelessWidget {
  final ProductEntity product;
  final VoidCallback onTapDetails;
  final VoidCallback onAddMoq;

  const ProductTileCard({
    super.key,
    required this.product,
    required this.onTapDetails,
    required this.onAddMoq,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppDimens.spaceSm),
      onTap: onTapDetails,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        product.title,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(width: AppDimens.spaceSm),
                    AppStatusBadge(label: '${AppStrings.moqPrefix} ${product.moq}', tone: AppBadgeTone.info),
                  ],
                ),
                const SizedBox(height: AppDimens.spaceXs),
                Text(
                  '${product.category} · ${StoreFormatters.formatUsd(product.priceUsd)} · ${AppStrings.stockLabel} ${product.stock.toInt()}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimens.spaceSm),
          AppButton(
            label: '+${product.moq}',
            onPressed: onAddMoq,
          ),
        ],
      ),
    );
  }
}
