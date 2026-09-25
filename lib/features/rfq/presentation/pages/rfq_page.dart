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
import '../../../../shared/widgets/app_text_field.dart';
import '../bloc/rfq_bloc.dart';

class RfqPage extends StatefulWidget {
  const RfqPage({super.key});

  @override
  State<RfqPage> createState() => _RfqPageState();
}

class _RfqPageState extends State<RfqPage> {
  final _rfqController = TextEditingController();
  final _rateController = TextEditingController();

  @override
  void dispose() {
    _rfqController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RfqBloc, RfqState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.all(AppDimens.spaceLg),
          child: Column(
            children: [
              Expanded(
                child: state.messages.isEmpty
                    ? const AppEmptyState(
                        icon: Icons.request_quote_outlined,
                        title: AppStrings.rfqEmptyPrompt,
                      )
                    : ListView.builder(
                        itemCount: state.messages.length,
                        itemBuilder: (context, index) {
                          final msg = state.messages[index];
                          return Align(
                            alignment: msg.isFromBuyer ? Alignment.centerRight : Alignment.centerLeft,
                            child: AppCard(
                              margin: const EdgeInsets.only(bottom: AppDimens.spaceSm),
                              color: msg.isFromBuyer
                                  ? AppColors.primaryIndigo
                                  : AppColors.surfaceCard,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(child: Text(msg.text)),
                                      if (!msg.isFromBuyer) ...[
                                        const SizedBox(width: AppDimens.spaceSm),
                                        AppStatusBadge(
                                          label: msg.status.name.toUpperCase(),
                                          tone: msg.status == RfqThreadStatus.accepted
                                              ? AppBadgeTone.success
                                              : AppBadgeTone.info,
                                        ),
                                      ],
                                    ],
                                  ),
                                  if (!msg.isFromBuyer && msg.quotedUnitRateUsd != null) ...[
                                    const SizedBox(height: AppDimens.spaceXs),
                                    Text(
                                      '${AppStrings.slabRatePrefix}${StoreFormatters.formatUsd(msg.quotedUnitRateUsd!)}',
                                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                    ),
                                  ],
                                  if (!msg.isFromBuyer && msg.status == RfqThreadStatus.quoted) ...[
                                    const SizedBox(height: AppDimens.spaceSm),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AppButton(
                                          label: AppStrings.counterOfferCta,
                                          variant: AppButtonVariant.outlined,
                                          onPressed: () => context
                                              .read<RfqBloc>()
                                              .add(QuoteCounterPressed(msg.id)),
                                        ),
                                        const SizedBox(width: AppDimens.spaceSm),
                                        AppButton(
                                          label: AppStrings.acceptQuoteCta,
                                          onPressed: () => context
                                              .read<RfqBloc>()
                                              .add(QuoteAcceptedPressed(msg.id)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: AppTextField(
                      controller: _rfqController,
                      hintText: AppStrings.rfqHint,
                    ),
                  ),
                  const SizedBox(width: AppDimens.spaceSm),
                  Expanded(
                    child: AppTextField(
                      controller: _rateController,
                      hintText: AppStrings.rfqTargetPriceHint,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: AppDimens.spaceSm),
                  AppButton(
                    label: AppStrings.sendRfq,
                    onPressed: () {
                      final rate = double.tryParse(_rateController.text.trim());
                      context.read<RfqBloc>().add(
                            SendRfqPressed(_rfqController.text, targetRateUsd: rate),
                          );
                      _rfqController.clear();
                      _rateController.clear();
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
