import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/store_formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/cart_bloc.dart';
import '../widgets/cart_summary_bar.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _poController = TextEditingController();

  @override
  void dispose() {
    _poController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final availableCredit = context.select(
      (AuthBloc auth) => auth.state.session?.availableCreditUsd ?? double.infinity,
    );

    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        final lines = state.cartById.values.toList();
        if (lines.isEmpty) {
          return const AppEmptyState(
            icon: Icons.shopping_cart_outlined,
            title: AppStrings.emptyCart,
            subtitle: AppStrings.emptyCartHint,
          );
        }

        final creditExceeded = state.summary.payableTotalUsd > availableCredit;

        return Padding(
          padding: const EdgeInsets.all(AppDimens.spaceLg),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: lines.length + 1,
                  itemBuilder: (context, index) {
                    if (index == lines.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: AppDimens.spaceSm),
                        child: AppTextField(
                          controller: _poController,
                          hintText: AppStrings.poNumberHint,
                          prefixIcon: Icons.receipt_long_outlined,
                        ),
                      );
                    }
                    final line = lines[index];
                    return AppCard(
                      margin: const EdgeInsets.only(bottom: AppDimens.spaceSm),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(line.product.title, style: Theme.of(context).textTheme.titleSmall),
                                Text(
                                  AppStrings.cartLineMeta(
                                    StoreFormatters.formatUsd(line.appliedUnitPriceUsd),
                                    StoreFormatters.formatUsd(line.lineTotalUsd),
                                  ),
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          AppButton(
                            label: AppStrings.decrementSymbol,
                            variant: AppButtonVariant.outlined,
                            onPressed: () => context.read<CartBloc>().add(
                                  UpdateCartLineQtyPressed(
                                    productId: line.product.id,
                                    delta: -line.product.moq,
                                  ),
                                ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppDimens.spaceSm),
                            child: Text('${line.quantity}'),
                          ),
                          AppButton(
                            label: AppStrings.incrementSymbol,
                            variant: AppButtonVariant.outlined,
                            onPressed: () => context.read<CartBloc>().add(
                                  UpdateCartLineQtyPressed(
                                    productId: line.product.id,
                                    delta: line.product.moq,
                                  ),
                                ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppDimens.spaceSm),
              CartSummaryBar(
                summary: state.summary,
                creditExceeded: creditExceeded,
                onSubmit: () {
                  context.read<CartBloc>().add(SubmitBulkOrderPressed(poReference: _poController.text));
                  _poController.clear();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
