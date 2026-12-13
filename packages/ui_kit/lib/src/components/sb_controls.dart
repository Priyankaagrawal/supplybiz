import 'sb_form_fields.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../sb_localizations.dart';
import '../tokens/sb_tokens.dart';

enum SbButtonVariant { primary, secondary, tertiary, destructive }

enum SbButtonSize { large, medium, small }

/// Scalable button with a minimum 48dp hit area and a busy state.
class SbButton extends StatelessWidget {
  const SbButton({
    required this.label,
    required this.onPressed,
    this.variant = SbButtonVariant.primary,
    this.size = SbButtonSize.large,
    this.loading = false,
    this.icon,
    this.tile = false,
    this.tileHorizontal = false,
    this.tint = SbColors.primaryContainer,
    super.key,
  }) : assert(size != SbButtonSize.small || variant != SbButtonVariant.primary);
  final String label;
  final VoidCallback? onPressed;
  final SbButtonVariant variant;
  final SbButtonSize size;
  final bool loading;
  final IconData? icon;
  final bool tile;
  final bool tileHorizontal;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    if (tile) {
      return TextButton(
          onPressed: loading ? null : onPressed,
          style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              foregroundColor: SbColors.onSurface),
          child: tileHorizontal
              ? Row(children: [
                  ExcludeSemantics(
                      child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                              color: tint,
                              borderRadius: BorderRadius.circular(15)),
                          child: Icon(icon,
                              color: onPressed == null
                                  ? SbColors.onSurfaceVariant
                                  : SbColors.onSurface))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text(label,
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: onPressed == null
                                      ? SbColors.onSurfaceVariant
                                      : SbColors.onSurface))),
                ])
              : Column(mainAxisSize: MainAxisSize.min, children: [
                  ExcludeSemantics(
                      child: Container(
                          width: 64,
                          height: 64,
                          margin: const EdgeInsets.only(bottom: 9),
                          decoration: BoxDecoration(
                              gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    tint,
                                    Color.lerp(tint, SbColors.surface, .42)!
                                  ]),
                              border:
                                  Border.all(color: SbColors.surface, width: 2),
                              borderRadius: BorderRadius.circular(20)),
                          child: Icon(icon,
                              size: 30,
                              color: onPressed == null
                                  ? SbColors.onSurfaceVariant
                                  : SbColors.onSurface))),
                  Text(label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: onPressed == null
                              ? SbColors.onSurfaceVariant
                              : SbColors.onSurface)),
                ]));
    }
    final group = _SbActionScope.maybeOf(context);
    final minimum = group != null
        ? 48.0
        : switch (size) {
            SbButtonSize.large => 52.0,
            SbButtonSize.medium => 44.0,
            SbButtonSize.small => 36.0,
          };
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(48, minimum)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(
            horizontal: group != null ? 12 : 16,
            vertical: group != null || size == SbButtonSize.small ? 8 : 12),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SbRadius.button),
        ),
      ),
    );
    final child = Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        if (loading)
          const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        if (icon != null) Icon(icon, size: 20),
        Text(label, textAlign: TextAlign.center),
      ],
    );
    final action = loading ? null : onPressed;
    final button = switch (variant) {
      SbButtonVariant.primary => FilledButton(
          style: style.copyWith(
            backgroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.disabled)
                  ? null
                  : Colors.transparent,
            ),
            foregroundColor: WidgetStateProperty.resolveWith((states) =>
                states.contains(WidgetState.disabled)
                    ? null
                    : const Color(0xFF17232D)),
            textStyle: WidgetStatePropertyAll(Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(fontSize: 14, fontWeight: FontWeight.w800)),
          ),
          onPressed: action,
          child: child,
        ),
      SbButtonVariant.destructive => FilledButton(
          style: style.copyWith(
            backgroundColor: WidgetStateProperty.resolveWith(
              (states) =>
                  states.contains(WidgetState.disabled) ? null : SbColors.error,
            ),
          ),
          onPressed: action,
          child: child,
        ),
      SbButtonVariant.secondary => OutlinedButton(
          style: style.copyWith(
            side: WidgetStateProperty.resolveWith((states) => BorderSide(
                color: states.contains(WidgetState.disabled)
                    ? SbColors.outline
                    : SbColors.primaryStrong)),
            backgroundColor:
                WidgetStateProperty.resolveWith((states) => SbColors.surface),
          ),
          onPressed: action,
          child: child,
        ),
      SbButtonVariant.tertiary => TextButton(
          style: style,
          onPressed: action,
          child: child,
        ),
    };
    return Semantics(
      liveRegion: loading,
      value: loading ? SbLocalizations.of(context).text('loading') : null,
      child: SizedBox(
        width: group != null
            ? (group.stacked ? double.infinity : null)
            : size == SbButtonSize.large
                ? double.infinity
                : null,
        child: variant == SbButtonVariant.primary && action != null
            ? DecoratedBox(
                decoration: BoxDecoration(
                    gradient: SbColors.buttonGradient,
                    borderRadius: BorderRadius.circular(SbRadius.button),
                    boxShadow: [
                      BoxShadow(
                          color: SbColors.primary.withValues(alpha: .22),
                          blurRadius: 16,
                          offset: const Offset(0, 6))
                    ]),
                child: button)
            : button,
      ),
    );
  }
}

/// Related actions share a row when readable, retaining their exact callbacks,
/// disabled/busy states and at least 48dp targets. Large text stacks naturally.
class SbActionGroup extends StatelessWidget {
  const SbActionGroup({required this.children, super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final stacked = box.maxWidth < 280 ||
            MediaQuery.textScalerOf(context).scale(14) > 21;
        return _SbActionScope(
            stacked: stacked,
            child: stacked
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 6,
                    children: children)
                : Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                        for (final child in children)
                          ConstrainedBox(
                              constraints:
                                  BoxConstraints(maxWidth: box.maxWidth),
                              child: child)
                      ]));
      });
}

class _SbActionScope extends InheritedWidget {
  const _SbActionScope({required this.stacked, required super.child});
  final bool stacked;
  static _SbActionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SbActionScope>();
  @override
  bool updateShouldNotify(_SbActionScope oldWidget) =>
      stacked != oldWidget.stacked;
}

/// Icon action with a required localized tooltip and 48dp target.
class SbIconButton extends StatelessWidget {
  const SbIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
  });
  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: semanticLabel,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        onPressed: onPressed,
        icon: Icon(icon),
      );
}

enum SbTextFieldKind { text, numeric, amount }

/// Form field retaining native focus, helper, counter and error semantics.
class SbTextField extends StatelessWidget {
  const SbTextField({
    required this.label,
    this.controller,
    this.helper,
    this.error,
    this.prefix,
    this.maxLength,
    this.onChanged,
    this.validator,
    this.kind = SbTextFieldKind.text,
    super.key,
  });
  final String label;
  final TextEditingController? controller;
  final String? helper, error, prefix;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final SbTextFieldKind kind;
  @override
  Widget build(BuildContext context) => SbFieldLabel(
      label: label,
      controller: controller,
      maxLength: maxLength,
      child: TextFormField(
        controller: controller,
        onChanged: onChanged,
        validator: validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        maxLength: maxLength,
        keyboardType: kind == SbTextFieldKind.text
            ? TextInputType.text
            : TextInputType.numberWithOptions(
                decimal: kind == SbTextFieldKind.amount,
              ),
        inputFormatters: kind == SbTextFieldKind.numeric
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        decoration: InputDecoration(
          counterText: SbFieldLabel.counterText(controller),
          helperText: helper,
          errorText: error,
          prefixText: prefix ?? (kind == SbTextFieldKind.amount ? '₹ ' : null),
        ),
      ));
}

/// The mockups' single six-digit numeric field; autofill and validation are retained.
class SbOtpField extends StatefulWidget {
  const SbOtpField(
      {required this.onChanged,
      this.error,
      this.controller,
      this.enabled = true,
      super.key});
  final ValueChanged<String> onChanged;
  final String? error;
  final TextEditingController? controller;
  final bool enabled;
  @override
  State<SbOtpField> createState() => _SbOtpFieldState();
}

class _SbOtpFieldState extends State<SbOtpField> {
  static const _blank = '\u200b';
  final _digits = List.generate(6, (_) => TextEditingController(text: _blank));
  final _empty = List.filled(6, true);
  final _focus = List.generate(6, (_) => FocusNode());
  bool _writing = false;
  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_sync);
    _sync();
  }

  @override
  void didUpdateWidget(SbOtpField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_sync);
      widget.controller?.addListener(_sync);
      _sync();
    }
  }

  void _sync() {
    if (_writing) return;
    final value = widget.controller?.text ?? '';
    for (var i = 0; i < 6; i++) {
      _digits[i].text = i < value.length ? value[i] : _blank;
      _empty[i] = i >= value.length;
    }
  }

  void _select(int index) {
    _focus[index].requestFocus();
    _digits[index].selection =
        TextSelection(baseOffset: 0, extentOffset: _digits[index].text.length);
  }

  void _changed(int index, String value) {
    value = value.replaceAll(_blank, '');
    if (value.length > 6) value = value.substring(0, 6);
    if (value.length > 1) {
      final start = value.length == 6 ? 0 : index;
      for (var i = start; i < 6; i++) {
        final offset = i - start;
        _digits[i].text = offset < value.length ? value[offset] : _blank;
      }
      _select((start + value.length).clamp(0, 5));
    } else if (value.isNotEmpty && index < 5) {
      _select(index + 1);
    } else if (value.isEmpty) {
      _digits[index].text = _blank;
      if (index > 0) {
        if (_empty[index]) _digits[index - 1].text = _blank;
        _select(index - 1);
      }
    }
    for (var i = 0; i < 6; i++) {
      _empty[i] = _digits[i].text == _blank;
    }
    final code = _digits.map((c) => c.text.replaceAll(_blank, '')).join();
    _writing = true;
    widget.controller?.text = code;
    _writing = false;
    widget.onChanged(code);
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_sync);
    for (final c in _digits) {
      c.dispose();
    }
    for (final f in _focus) {
      f.dispose();
    }
    super.dispose();
  }

  Widget _box(BuildContext context, int i) => SizedBox(
      width: 48,
      child: Focus(
          onKeyEvent: (_, event) {
            if (widget.enabled &&
                event is KeyDownEvent &&
                event.logicalKey == LogicalKeyboardKey.backspace &&
                _digits[i].text == _blank &&
                i > 0) {
              _digits[i - 1].text = _blank;
              _empty[i - 1] = false;
              _changed(i - 1, '');
              _select(i - 1);
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: Semantics(
              label: SbLocalizations.of(context)
                  .text('otpDigit')
                  .replaceAll('{digit}', '${i + 1}'),
              child: TextField(
                key: ValueKey('otp-digit-$i'),
                controller: _digits[i],
                focusNode: _focus[i],
                enabled: widget.enabled,
                onTap: () => _select(i),
                onChanged: (value) => _changed(i, value),
                autofillHints:
                    i == 0 ? const [AutofillHints.oneTimeCode] : null,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                autocorrect: false,
                enableSuggestions: false,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[0-9\\u200b]')),
                  LengthLimitingTextInputFormatter(7)
                ],
                style: Theme.of(context).textTheme.bodyLarge,
                decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                    counterText: ''),
              ))));

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(SbLocalizations.of(context).text('otp'),
            style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        LayoutBuilder(builder: (context, box) {
          final columns = box.maxWidth < 318 ? 3 : 6;
          return Column(spacing: 6, children: [
            for (var start = 0; start < 6; start += columns)
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = start; i < start + columns; i++) ...[
                  if (i > start) const SizedBox(width: 6),
                  _box(context, i),
                ],
              ]),
          ]);
        }),
        if (widget.error != null)
          Semantics(
              liveRegion: true,
              child: Text(widget.error!,
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.error))),
      ]);
}

/// Controlled integer pack stepper; bounded long-press repeat and live value.
class SbQuantityStepper extends StatefulWidget {
  const SbQuantityStepper({
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 999,
    super.key,
  })  : assert(min <= max),
        assert(value >= min && value <= max);
  final int value, min, max;
  final ValueChanged<int>? onChanged;
  @override
  State<SbQuantityStepper> createState() => _SbQuantityStepperState();
}

class _SbQuantityStepperState extends State<SbQuantityStepper> {
  Timer? _repeat;
  int? _heldValue;
  void _change(int delta) {
    final value = ((_heldValue ?? widget.value) + delta).clamp(
      widget.min,
      widget.max,
    );
    if (value == (_heldValue ?? widget.value) || widget.onChanged == null)
      return;
    if (_repeat != null) _heldValue = value;
    widget.onChanged!(value);
  }

  void _stop() {
    _repeat?.cancel();
    _repeat = null;
    _heldValue = null;
  }

  Widget _action(BuildContext context, int delta) {
    final enabled = widget.onChanged != null &&
        (delta < 0 ? widget.value > widget.min : widget.value < widget.max);
    return GestureDetector(
      // The labelled native icon button owns accessibility actions.
      excludeFromSemantics: true,
      onLongPressStart: enabled
          ? (_) {
              _heldValue = widget.value;
              _repeat = Timer.periodic(
                const Duration(milliseconds: 150),
                (_) => _change(delta),
              );
            }
          : null,
      onLongPressEnd: (_) => _stop(),
      onLongPressCancel: _stop,
      child: SbIconButton(
        icon: delta < 0 ? Icons.remove_rounded : Icons.add_rounded,
        semanticLabel: SbLocalizations.of(
          context,
        ).text(delta < 0 ? 'decrease' : 'increase'),
        onPressed: enabled ? () => _change(delta) : null,
      ),
    );
  }

  @override
  void didUpdateWidget(SbQuantityStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onChanged == null) _stop();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _action(context, -1),
          Semantics(
            liveRegion: true,
            label: SbLocalizations.of(context).text('quantity'),
            value: '${widget.value}',
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text('${widget.value}'),
              ),
            ),
          ),
          _action(context, 1),
        ],
      );
}
