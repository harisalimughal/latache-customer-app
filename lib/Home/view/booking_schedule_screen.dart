import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/tasker_availability.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view/cost_estimate_screen.dart';
import 'package:latache/Home/view/location_picker_sheet.dart';
import 'package:latache/Home/view_model/booking_view_model.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Home/widgets/home_skeletons.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Messages/widgets/tasker_chat_sheet.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/services/booking_api_service.dart';
import 'package:latache/services/payments_service.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

/// Step one of booking: when the job should happen, how urgent it is and
/// anything the tasker should know before arriving.
class BookingScheduleScreen extends StatelessWidget {
  const BookingScheduleScreen({
    super.key,
    required this.tasker,
    required this.serviceName,
    this.taskerApi,
    this.bookingApi,
    this.paymentsApi,
  });

  final Tasker tasker;
  final String serviceName;

  /// Injected by tests so the slot, quote and payment-method calls can be
  /// answered without a network. All null in the app, where the view model
  /// builds its own on `FlutterDio`.
  final TaskerApiService? taskerApi;
  final BookingApiService? bookingApi;
  final PaymentsService? paymentsApi;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    // Seeded from the app-wide service location, so the common case — booking
    // for the place you already told us about — needs no extra tap.
    create: (_) => BookingViewModel(
      tasker: tasker,
      serviceName: serviceName,
      initialLocation: context.read<HomeViewModel>().location,
      // Handed the app's wallet so the payment step offers the user's real
      // cards and charges the balance they can see on the Wallet tab.
      wallet: context.read<WalletViewModel>(),
      taskerApi: taskerApi,
      bookingApi: bookingApi,
      paymentsApi: paymentsApi,
    ),
    child: const _BookingScheduleView(),
  );
}

class _BookingScheduleView extends StatefulWidget {
  const _BookingScheduleView();

  @override
  State<_BookingScheduleView> createState() => _BookingScheduleViewState();
}

class _BookingScheduleViewState extends State<_BookingScheduleView>
    implements BookingView {
  late BookingViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.initSchedule(view: this);
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  /// The picker is themed here rather than app-wide: it is the only Material
  /// dialog in the flow, and it should wear the brand terracotta like
  /// everything around it.
  Future<void> _pickDate() async {
    // Same-day and emergency are already pinned to today, so opening a
    // calendar with every other day greyed out would only look broken.
    if (_provider.isDateFixedToToday) {
      showError(
        '${_provider.urgency.label} jobs are scheduled for today. '
        'Switch to Normal to pick another day.',
      );
      return;
    }
    final DateTime first = _provider.firstSelectableDate;
    final DateTime last = _provider.lastSelectableDate;
    // Both ends move with the wall clock, so a screen left open past midnight
    // can hold a date that now sits outside them — which trips showDatePicker's
    // range assertion instead of opening.
    DateTime initial = _provider.date ?? first;
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;

    // A day the tasker has published nothing on cannot be booked, so it is
    // greyed out rather than accepted and answered with an empty time strip.
    // Guarded on the calendar having loaded at all: while it is empty every
    // day would be disabled, and `showDatePicker` asserts on an initial date
    // its own predicate rejects.
    final bool restrictToPublished = _provider.availability.bookableDays.isNotEmpty;
    if (restrictToPublished && !_provider.isBookableDay(initial)) {
      final DateTime? firstFree = _provider.availability.firstBookableDate;
      if (firstFree != null && !firstFree.isBefore(first) && !firstFree.isAfter(last)) {
        initial = firstFree;
      }
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      selectableDayPredicate: restrictToPublished
          ? _provider.isBookableDay
          : null,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColor.primary,
            onPrimary: Colors.white,
            onSurface: AppColor.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) _provider.setDate(picked);
  }

  void _openChat() => TaskerChatSheet.show(context, tasker: _provider.tasker);

  /// Changes the address for this booking only — the saved default is left
  /// alone, since needing a tasker somewhere else once is the normal case.
  Future<void> _changeLocation() async {
    final UserLocation? picked = await LocationPickerSheet.show(context);
    if (picked == null) return;
    _provider.setLocation(picked);
  }

  /// Prices the booking before moving on: "Continue to Payment" calls
  /// `POST /api/bookings/quote`, and only a priced booking navigates. A user
  /// should never land on a Cost Estimate screen that cannot state a cost.
  Future<void> _continueToPayment() async {
    final BookingDraft? draft = await _provider.continueToPayment();
    if (draft == null || !mounted) return;
    // The estimate screen runs over this same view model, handed along rather
    // than rebuilt, so the two steps can never disagree about the booking.
    pushScreen(
      context,
      withNavBar: true,
      screen: CostEstimateScreen(model: _provider),
    );
  }

  @override
  Widget build(BuildContext context) {
    final BookingViewModel model = context.watch<BookingViewModel>();

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          const BrandTopBar(title: 'Select Date & Time'),
          Expanded(
            // The chat nudge floats over the form rather than sitting in it,
            // so it stays reachable however far down the user has scrolled.
            child: Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
                  children: [
                    MaxWidthBox(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TaskerSummaryCard(tasker: model.tasker),
                          const SizedBox(height: 22),
                          const _FieldLabel(
                            'Service Location',
                            icon: Icons.place_outlined,
                          ),
                          const SizedBox(height: 12),
                          _LocationCard(
                            address: model.address,
                            overridden: model.locationOverridden,
                            onChange: _changeLocation,
                          ),
                          const SizedBox(height: 22),
                          const _FieldLabel('Service Urgency'),
                          const SizedBox(height: 12),
                          _UrgencyPicker(
                            selected: model.urgency,
                            onSelect: model.setUrgency,
                          ),
                          const SizedBox(height: 22),
                          const _FieldLabel(
                            'Select Date',
                            icon: Icons.calendar_today_rounded,
                          ),
                          const SizedBox(height: 12),
                          _DateField(
                            label: model.formattedDate,
                            note: model.isDateFixedToToday
                                ? '${model.urgency.label} jobs are booked for '
                                      'today'
                                : null,
                            onTap: _pickDate,
                          ),
                          const SizedBox(height: 22),
                          const _FieldLabel(
                            'Select Time',
                            icon: Icons.schedule_rounded,
                          ),
                          const SizedBox(height: 12),
                          // The calendar is a real round trip per tasker, so
                          // the strip holds its shape while it lands.
                          if (model.loading)
                            const TimeSlotSkeleton()
                          else
                            _TimeStrip(
                              slots: model.slots,
                              selected: model.timeSlot,
                              onSelect: model.setTimeSlot,
                              emptyMessage: model.hasNoPublishedSlots
                                  ? '${model.tasker.name.split(' ').first} has '
                                        'not published any times yet. Send a '
                                        'message to arrange one.'
                                  : model.date == null
                                  ? 'Pick a date to see the times that are free.'
                                  : 'Nothing free on this day — try another '
                                        'date.',
                            ),
                          if (model.timezone.isNotEmpty && !model.loading) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Times shown in ${model.timezone}',
                              style: GoogleFonts.manrope(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColor.textSecondary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 22),
                          const _FieldLabel('Additional Notes (Optional)'),
                          const SizedBox(height: 12),
                          _NotesField(controller: model.notesController),
                          // Room for the floating nudge so it never covers the
                          // last line of the notes box.
                          const SizedBox(height: 74),
                        ],
                      ),
                    ),
                  ],
                ),
                Positioned(
                  right: 16,
                  bottom: 12,
                  child: ChatPromptBubble(
                    tasker: model.tasker,
                    onTap: _openChat,
                  ),
                ),
              ],
            ),
          ),
          _ContinueBar(
            enabled: model.canContinue,
            loading: model.quoting,
            onContinue: _continueToPayment,
          ),
        ],
      ),
    );
  }

  @override
  setViewModel(t) {
    _provider = t;
  }

  @override
  showError(String msg) {
    if (!mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.danger,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      text: msg,
    );
  }

  @override
  showSuccess(String msg) {
    if (!mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.toastSuccess,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label, {this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (icon != null) ...[
        Icon(icon, size: 17, color: AppColor.primary),
        const SizedBox(width: 8),
      ],
      Flexible(
        child: Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: AppColor.textPrimary,
          ),
        ),
      ),
    ],
  );
}

/// Where the tasker is being sent, with the escape hatch for booking somewhere
/// other than the saved default.
class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.address,
    required this.overridden,
    required this.onChange,
  });

  final String address;
  final bool overridden;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onChange,
    child: SoftCard(
      padding: const EdgeInsets.all(14),
      radius: 14,
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: softTint(AppColor.primary, radius: 12),
            child: const Icon(
              Icons.place_outlined,
              size: 19,
              color: AppColor.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  address.isEmpty ? 'Choose an address' : address,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 13.5,
                    height: 1.35,
                    fontWeight: address.isEmpty
                        ? FontWeight.w500
                        : FontWeight.w700,
                    color: address.isEmpty
                        ? AppColor.textSecondary
                        : AppColor.textPrimary,
                  ),
                ),
                if (overridden) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Just for this booking',
                    style: GoogleFonts.manrope(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColor.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Change',
            style: GoogleFonts.manrope(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppColor.primary,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Normal / Same Day / Emergency. Three equal columns on a phone; they wrap
/// into a stack only if the text scale leaves no room for three.
class _UrgencyPicker extends StatelessWidget {
  const _UrgencyPicker({required this.selected, required this.onSelect});

  final ServiceUrgency selected;
  final ValueChanged<ServiceUrgency> onSelect;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final bool stacked =
          constraints.maxWidth < 300 * clampedTextScale(context);
      final List<Widget> options = [
        for (final urgency in ServiceUrgency.values)
          _UrgencyOption(
            label: urgency.label,
            selected: urgency == selected,
            onTap: () => onSelect(urgency),
          ),
      ];

      if (stacked) {
        return Column(
          children: [
            for (final option in options)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: option,
              ),
          ],
        );
      }
      return Row(
        children: [
          for (int i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: options[i]),
          ],
        ],
      );
    },
  );
}

class _UrgencyOption extends StatelessWidget {
  const _UrgencyOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 52,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? AppColor.primary : AppColor.fieldBorder,
          width: selected ? 1.4 : 1,
        ),
        boxShadow: selected ? AppShadows.card : null,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          style: GoogleFonts.manrope(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: selected ? AppColor.primary : AppColor.textPrimary,
          ),
        ),
      ),
    ),
  );
}

/// Read-only field that opens the date picker. Empty until the user chooses,
/// which is what keeps the CTA honestly disabled.
class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.onTap, this.note});

  final String label;
  final VoidCallback onTap;

  /// Why the day cannot be changed, when it cannot. Shown under the field so
  /// the fixed date reads as a rule rather than a stuck control.
  final String? note;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      radius: 14,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.isEmpty ? 'Choose a day' : label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 14.5,
                    fontWeight: label.isEmpty
                        ? FontWeight.w500
                        : FontWeight.w700,
                    color: label.isEmpty
                        ? AppColor.textSecondary
                        : AppColor.textPrimary,
                  ),
                ),
                if (note != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    note!,
                    style: GoogleFonts.manrope(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColor.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            note == null
                ? Icons.calendar_month_rounded
                : Icons.lock_clock_rounded,
            size: 20,
            color: AppColor.primary,
          ),
        ],
      ),
    ),
  );
}

/// Horizontally scrolling slots — the list is long and a wrapping grid would
/// push the notes box off the first screenful.
class _TimeStrip extends StatelessWidget {
  const _TimeStrip({
    required this.slots,
    required this.selected,
    required this.onSelect,
    required this.emptyMessage,
  });

  final List<AvailabilitySlot> slots;

  /// The chosen slot's label — what the model stores, so the strip does not
  /// need the whole slot back to know which chip is lit.
  final String? selected;
  final ValueChanged<AvailabilitySlot> onSelect;

  /// Why the strip is empty. An empty strip with no explanation reads as a
  /// broken screen; there are three quite different reasons for one.
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColor.fieldFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColor.fieldBorder),
        ),
        child: Text(
          emptyMessage,
          style: GoogleFonts.manrope(
            fontSize: 12.5,
            height: 1.4,
            fontWeight: FontWeight.w600,
            color: AppColor.textSecondary,
          ),
        ),
      );
    }

    return SizedBox(
      height: 50 * clampedTextScale(context),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: slots.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final AvailabilitySlot slot = slots[index];
          final bool isSelected = slot.label == selected;
          return GestureDetector(
            onTap: () => onSelect(slot),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected ? AppColor.primary : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColor.primary : AppColor.fieldBorder,
                ),
                boxShadow: isSelected ? AppShadows.primary : AppShadows.card,
              ),
              child: Text(
                slot.label,
                style: GoogleFonts.manrope(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AppColor.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NotesField extends StatelessWidget {
  const _NotesField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    radius: 14,
    child: TextField(
      controller: controller,
      minLines: 4,
      maxLines: 6,
      textCapitalization: TextCapitalization.sentences,
      style: GoogleFonts.manrope(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: AppColor.textPrimary,
      ),
      decoration: InputDecoration(
        border: InputBorder.none,
        hintText: 'Add any special instructions or requirements...',
        hintStyle: GoogleFonts.manrope(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1.45,
          color: AppColor.textSecondary,
        ),
      ),
    ),
  );
}

class _ContinueBar extends StatelessWidget {
  const _ContinueBar({
    required this.enabled,
    required this.loading,
    required this.onContinue,
  });

  final bool enabled;

  /// True while the quote is being fetched. The button spins in place rather
  /// than the screen going blank, and taps are ignored until it answers.
  final bool loading;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => StickyActionBar(
    // Dimmed while the form is incomplete, but still tappable: tapping it is
    // how the user finds out *which* field is missing.
    child: AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: enabled ? 1 : 0.65,
      child: PrimaryButton(
        label: 'Continue to Payment',
        height: 52,
        color: AppColor.primary,
        loading: loading,
        onPressed: onContinue,
      ),
    ),
  );
}
