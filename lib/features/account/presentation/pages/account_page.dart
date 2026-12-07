import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/store_enums.dart';
import '../../../../core/utils/store_formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_filter_chip_strip.dart';
import '../../../../shared/widgets/app_metric_row.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../catalog/domain/repositories/catalog_repository.dart';

class AccountPage extends StatelessWidget {
  final CatalogRepository catalogRepository;

  const AccountPage({super.key, required this.catalogRepository});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final session = state.session;
        if (session == null) return const SizedBox.shrink();

        final ratio = (session.creditUsedUsd / session.creditLimitUsd).clamp(0.0, 1.0);
        return ListView(
          padding: const EdgeInsets.all(AppDimens.spaceLg),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(session.storeName, style: Theme.of(context).textTheme.titleMedium),
                      ),
                      const AppStatusBadge(
                        label: AppStrings.kycVerifiedBadge,
                        tone: AppBadgeTone.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.spaceSm),
                  AppMetricRow(label: AppStrings.gstinLabel, value: session.gstin),
                  AppMetricRow(label: AppStrings.buyerEmailLabel, value: session.email),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spaceMd),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.creditLineHeading, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: AppDimens.spaceSm),
                  LinearProgressIndicator(
                    value: ratio,
                    backgroundColor: AppColors.border,
                    color: ratio > 0.8 ? AppColors.warningAmber : AppColors.accentEmerald,
                  ),
                  const SizedBox(height: AppDimens.spaceSm),
                  AppMetricRow(
                    label: AppStrings.availableCreditLabel,
                    value: StoreFormatters.formatUsd(session.availableCreditUsd),
                    valueColor: AppColors.accentEmerald,
                  ),
                  AppMetricRow(
                    label: AppStrings.creditLimitLabel,
                    value: StoreFormatters.formatUsd(session.creditLimitUsd),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spaceMd),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.deliverySlotHeading, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: AppDimens.spaceSm),
                  AppFilterChipStrip<DeliverySlotWindow>(
                    items: DeliverySlotWindow.values,
                    selected: session.preferredSlot,
                    labelBuilder: (s) => switch (s) {
                      DeliverySlotWindow.morningSameDay => AppStrings.slotMorning,
                      DeliverySlotWindow.afternoonExpress => AppStrings.slotAfternoon,
                      DeliverySlotWindow.nextDayStandard => AppStrings.slotNextDay,
                    },
                    onSelected: (slot) =>
                        context.read<AuthBloc>().add(DeliverySlotUpdated(slot)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spaceLg),
            AppButton(
              label: AppStrings.clearCacheCta,
              variant: AppButtonVariant.outlined,
              fullWidth: true,
              onPressed: () async {
                await catalogRepository.clearCatalogCache();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text(AppStrings.cacheClearedToast)),
                );
              },
            ),
            const SizedBox(height: AppDimens.spaceSm),
            AppButton(
              label: AppStrings.signOutCta,
              variant: AppButtonVariant.danger,
              fullWidth: true,
              onPressed: () => context.read<AuthBloc>().add(const AuthSignedOut()),
            ),
          ],
        );
      },
    );
  }
}
