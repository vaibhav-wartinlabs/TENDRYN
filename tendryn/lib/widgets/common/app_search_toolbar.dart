import 'package:flutter/material.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/theme/app_icons.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/widgets/common/app_search_field.dart';

/// Standard search + optional filter toolbar matching Tendryn DS / 01.
class AppSearchToolbar extends StatelessWidget {
  const AppSearchToolbar({
    super.key,
    this.controller,
    this.focusNode,
    this.hint = 'Search',
    this.onChanged,
    this.onSubmitted,
    this.suffixIcon,
    this.hintStyle,
    this.showFilter = false,
    this.isFilterActive = false,
    this.onFilterTap,
    this.filterWidget,
    this.filterTooltip = 'Filter',
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffixIcon;
  final TextStyle? hintStyle;
  final bool showFilter;
  final bool isFilterActive;
  final VoidCallback? onFilterTap;

  /// Replaces the default [AppFilterButton] when a [PopupMenuButton] is needed.
  final Widget? filterWidget;
  final String filterTooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      spacing: Dimensions.componentGap,
      children: [
        Expanded(
          child: AppSearchField(
            controller: controller,
            focusNode: focusNode,
            hint: hint,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            suffixIcon: suffixIcon,
            hintStyle: hintStyle ??
                AppTextStyles.label.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        if (filterWidget != null)
          filterWidget!
        else if (showFilter)
          AppFilterButton(
            isActive: isFilterActive,
            onTap: onFilterTap,
            tooltip: filterTooltip,
          ),
      ],
    );
  }
}

/// Standard 48x48 boxed filter trigger matching [AppSearchField] height and border.
class AppFilterButton extends StatefulWidget {
  const AppFilterButton({
    super.key,
    this.isActive = false,
    this.onTap,
    this.tooltip = 'Filter',
    this.icon = AppIcons.filter,
  });

  final bool isActive;
  final VoidCallback? onTap;
  final String tooltip;
  final IconData icon;

  @override
  State<AppFilterButton> createState() => _AppFilterButtonState();
}

class _AppFilterButtonState extends State<AppFilterButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(Dimensions.radiusControl);
    final highlighted = widget.isActive || _hovered;

    final box = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: Dimensions.buttonMinHeight,
        height: Dimensions.buttonMinHeight,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: highlighted ? scheme.primaryContainer : scheme.surface,
          borderRadius: radius,
          border: Border.all(
            color: highlighted ? scheme.primary : scheme.outline,
            width: Dimensions.strokeDivider,
          ),
        ),
        child: Icon(
          widget.icon,
          size: Dimensions.iconSize,
          color: highlighted ? scheme.primary : scheme.onSurfaceVariant,
        ),
      ),
    );

    final wrapped = widget.onTap == null
        ? box
        : Material(
            type: MaterialType.transparency,
            borderRadius: radius,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: radius,
              child: box,
            ),
          );

    return Tooltip(message: widget.tooltip, child: wrapped);
  }
}
