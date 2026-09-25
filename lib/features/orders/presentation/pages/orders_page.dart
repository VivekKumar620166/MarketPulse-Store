import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/store_enums.dart';
import '../../../../core/utils/store_formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../bloc/orders_bloc.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrdersBloc, OrdersState>(
      builder: (context, state) {
        if (state.orders.isEmpty) {
          return const AppEmptyState(
            icon: Icons.local_shipping_outlined,
            title: AppStrings.ordersEmpty,
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(AppDimens.spaceLg),
          itemCount: state.orders.length,
          itemBuilder: (context, index) {
            final po = state.orders[index];
            final badgeTone = po.status == PoOrderStatus.delivered
                ? AppBadgeTone.success
                : AppBadgeTone.info;
            return AppCard(
              margin: const EdgeInsets.only(bottom: AppDimens.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(po.poReference, style: Theme.of(context).textTheme.titleMedium),
                      AppStatusBadge(label: po.status.name.toUpperCase(), tone: badgeTone),
                    ],
                  ),
                  const SizedBox(height: AppDimens.spaceXs),
                  Text(
                    AppStrings.orderMetaLine(
                      po.lines.length,
                      StoreFormatters.formatUsd(po.payableTotalUsd),
                      StoreFormatters.formatTimestamp(po.createdAt),
                    ),
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: AppDimens.spaceSm),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: AppStrings.advanceStageCta,
                          variant: AppButtonVariant.outlined,
                          onPressed: po.status == PoOrderStatus.delivered
                              ? null
                              : () => context.read<OrdersBloc>().add(OrderStageAdvanced(po.poReference)),
                        ),
                      ),
                      const SizedBox(width: AppDimens.spaceSm),
                      AppButton(
                        label: AppStrings.reorderCta,
                        onPressed: () =>
                            context.read<CartBloc>().add(ReorderLinesLoaded(po.lines)),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
