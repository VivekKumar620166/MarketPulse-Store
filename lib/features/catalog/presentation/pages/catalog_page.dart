import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/store_enums.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_filter_chip_strip.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../bloc/catalog_bloc.dart';
import '../widgets/product_detail_sheet.dart';
import '../widgets/product_tile_card.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, state) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.spaceLg,
                AppDimens.spaceMd,
                AppDimens.spaceLg,
                AppDimens.spaceSm,
              ),
              child: AppTextField(
                hintText: AppStrings.searchHint,
                prefixIcon: Icons.search,
                onChanged: (q) => context.read<CatalogBloc>().add(CatalogSearchChanged(q)),
              ),
            ),
            AppFilterChipStrip<String>(
              items: state.availableCategories,
              selected: state.selectedCategory,
              labelBuilder: (c) => c,
              onSelected: (cat) => context.read<CatalogBloc>().add(CatalogCategorySelected(cat)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.spaceLg,
                vertical: AppDimens.spaceSm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppStatusBadge(
                    label: state.isStaleCache ? AppStrings.cacheStaleTag : AppStrings.cacheFreshTag,
                    tone: state.isStaleCache ? AppBadgeTone.warning : AppBadgeTone.success,
                  ),
                  DropdownButton<ProductSortOrder>(
                    value: state.sortOrder,
                    underline: const SizedBox.shrink(),
                    onChanged: (order) {
                      if (order != null) {
                        context.read<CatalogBloc>().add(CatalogSortChanged(order));
                      }
                    },
                    items: const [
                      DropdownMenuItem(value: ProductSortOrder.relevance, child: Text(AppStrings.sortDefault)),
                      DropdownMenuItem(value: ProductSortOrder.priceAsc, child: Text(AppStrings.sortPriceLow)),
                      DropdownMenuItem(value: ProductSortOrder.priceDesc, child: Text(AppStrings.sortPriceHigh)),
                      DropdownMenuItem(value: ProductSortOrder.highestStock, child: Text(AppStrings.sortStockHigh)),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: state.products.isEmpty
                  ? AppEmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: AppStrings.emptyCatalog,
                      actionLabel: AppStrings.clearFilters,
                      onAction: () => context.read<CatalogBloc>().add(const CatalogFiltersReset()),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: AppDimens.spaceLg),
                      itemCount: state.products.length,
                      itemBuilder: (context, index) {
                        final product = state.products[index];
                        return ProductTileCard(
                          product: product,
                          onTapDetails: () => showModalBottomSheet<void>(
                            context: context,
                            builder: (_) => ProductDetailSheet(
                              product: product,
                              onAddMoq: () =>
                                  context.read<CartBloc>().add(AddToCartPressed(product, qty: product.moq)),
                            ),
                          ),
                          onAddMoq: () =>
                              context.read<CartBloc>().add(AddToCartPressed(product, qty: product.moq)),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
