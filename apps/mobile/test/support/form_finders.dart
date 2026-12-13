import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

/// Finds the original editable control beneath its visible external label.
Finder labeledControl(Type type, String label) => find.descendant(
      of: find.byWidgetPredicate(
          (widget) => widget is SbFieldLabel && widget.label == label),
      matching: find.byType(type),
    );
