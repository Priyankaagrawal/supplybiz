import 'package:supplybiz_api_client/supplybiz_api_client.dart';

/// Server-computed same-day eligibility; future dates retain all configured slots.
List<String> deliverySlotsForDate(CheckoutOptions? options, String? date) {
  if (options == null) return const [];
  if (date == options.businessDate && options.sameDayTimeSlots != null) {
    return options.sameDayTimeSlots!;
  }
  return options.timeSlots;
}

String? deliverySlotCutoff(CheckoutOptions options, String? slot) =>
    options.slotCutoffs
        ?.where((entry) => entry.timeSlot == slot)
        .firstOrNull
        ?.cutoff ??
    options.sameDayCutoff;
