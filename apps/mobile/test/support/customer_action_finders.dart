import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:supplybiz_mobile/core/widgets/customer_reference.dart';

/// Matches the existing action by its localized label, whether text or icon.
Finder customerAction(String label) =>
    find.byWidgetPredicate((w) => w is CustomerCardAction
        ? w.label == label
        : w is SbButton && w.label == label);
