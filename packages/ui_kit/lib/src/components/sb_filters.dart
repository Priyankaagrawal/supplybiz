import 'sb_form_fields.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../sb_localizations.dart';

/// A localized choice for a single-selection list filter.
class SbFilterOption<T extends Object> {
  const SbFilterOption(this.value, this.label);
  final T value;
  final String label;
}

/// Compact current-selection controls; wrap only when width or text scale needs it.
class SbFilterBar extends StatelessWidget {
  const SbFilterBar({required this.filters, super.key});
  final List<Widget> filters;
  @override
  Widget build(BuildContext context) => Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: filters);
}

/// Full filter choices live in a menu instead of occupying multiple chip rows.
class SbFilterMenu<T extends Object> extends StatelessWidget {
  const SbFilterMenu(
      {required this.label,
      required this.value,
      required this.options,
      required this.onChanged,
      super.key});
  final String label;
  final T value;
  final List<SbFilterOption<T>> options;
  final ValueChanged<T>? onChanged;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected =
        options.where((option) => option.value == value).firstOrNull;
    final enabled = onChanged != null && options.isNotEmpty;
    return Semantics(
      label: selected == null ? label : '$label: ${selected.label}',
      button: true,
      enabled: enabled,
      child: PopupMenuButton<T>(
        tooltip: label,
        enabled: enabled,
        initialValue: value,
        onSelected: onChanged,
        color: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.colorScheme.outlineVariant)),
        itemBuilder: (_) => [
          for (final option in options)
            CheckedPopupMenuItem<T>(
                value: option.value,
                checked: option.value == value,
                height: 48,
                child: Text(option.label))
        ],
        child: ExcludeSemantics(
            child: Container(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                    color: theme.chipTheme.selectedColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.fromBorderSide(
                        theme.chipTheme.side ?? BorderSide.none)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Flexible(
                      child: Text(selected?.label ?? label,
                          style: theme.chipTheme.labelStyle?.copyWith(
                              color: !enabled ? theme.disabledColor : null))),
                  const SizedBox(width: 6),
                  Icon(Icons.expand_more,
                      size: 18,
                      color: !enabled
                          ? theme.disabledColor
                          : theme.colorScheme.onSurface),
                ]))),
      ),
    );
  }
}

/// Wrapping filter chip with optional result count.
class SbChip extends StatelessWidget {
  const SbChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.count,
    super.key,
  });
  final String label;
  final int? count;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  @override
  Widget build(BuildContext context) => FilterChip(
        label: Text(count == null ? label : '$label ($count)'),
        selected: selected,
        onSelected: onSelected,
        materialTapTargetSize: MaterialTapTargetSize.padded,
      );
}

/// Wrapping filters; callers own selection and localized labels.
class SbFilterChips extends StatelessWidget {
  const SbFilterChips({
    required this.labels,
    required this.selected,
    required this.onSelected,
    this.counts,
    super.key,
  });
  final List<String> labels;
  final int selected;
  final List<int>? counts;
  final ValueChanged<int> onSelected;
  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        children: [
          for (var i = 0; i < labels.length; i++)
            SbChip(
              label: labels[i],
              count: counts?[i],
              selected: selected == i,
              onSelected: (_) => onSelected(i),
            ),
        ],
      );
}

/// Search input that cancels pending callbacks on disposal.
class SbSearchBar extends StatefulWidget {
  const SbSearchBar({required this.onChanged, super.key});
  final ValueChanged<String> onChanged;
  @override
  State<SbSearchBar> createState() => _SbSearchBarState();
}

class _SbSearchBarState extends State<SbSearchBar> {
  Timer? _debounce;
  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SbFieldLabel(
      label: SbLocalizations.of(context).text('search'),
      showLabel: false,
      child: TextField(
        decoration: InputDecoration(
          hintText: SbLocalizations.of(context).text('search'),
          prefixIcon: const Icon(Icons.search_rounded),
        ),
        onChanged: (value) {
          _debounce?.cancel();
          _debounce = Timer(
            const Duration(milliseconds: 300),
            () => widget.onChanged(value),
          );
        },
      ));
}
