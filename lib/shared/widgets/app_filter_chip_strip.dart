import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimens.dart';

class AppFilterChipStrip<T> extends StatelessWidget {
  final List<T> items;
  final T selected;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onSelected;

  const AppFilterChipStrip({
    super.key,
    required this.items,
    required this.selected,
    required this.labelBuilder,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.spaceLg),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppDimens.spaceSm),
        itemBuilder: (context, index) {
          final item = items[index];
          return ChoiceChip(
            label: Text(labelBuilder(item)),
            selected: item == selected,
            selectedColor: AppColors.primaryIndigo.withValues(alpha: 0.25),
            onSelected: (_) => onSelected(item),
          );
        },
      ),
    );
  }
}
