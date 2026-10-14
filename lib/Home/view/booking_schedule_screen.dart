import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/core/locale/status_labels.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/tasker_availability.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view/booking_details_screen.dart';
import 'package:latache/Home/view/location_picker_sheet.dart';
import 'package:latache/Home/view_model/booking_view_model.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/booking_widgets.dart';
import 'package:latache/Home/widgets/home_skeletons.dart';
import 'package:latache/Messages/widgets/tasker_chat_sheet.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/services/booking_api_service.dart';
import 'package:latache/services/conversations_service.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'package:latache/services/uploads_service.dart';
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
    this.uploads,
    this.conversations,
    this.pickPhotos = pickTaskPhotos,
  });

  final Tasker tasker;
  final String serviceName;

  /// Where photos of the job come from — the camera or library by default. A
  /// test hands in its own.
  final PhotosPicker pickPhotos;

  /// Injected by tests so the slot and quote calls can be
  /// answered without a network. All null in the app, where the view model
  /// builds its own on `FlutterDio`.
  final TaskerApiService? taskerApi;
  final BookingApiService? bookingApi;
  final UploadsService? uploads;
  final ConversationsService? conversations;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    // Seeded from the app-wide service location, so the common case — booking
    // for the place you already told us about — needs no extra tap.
    create: (_) => BookingViewModel(
      tasker: tasker,
      serviceName: serviceName,
      initialLocation: context.read<HomeViewModel>().location,
      taskerApi: taskerApi,
      bookingApi: bookingApi,
      uploads: uploads,
      conversations: conversations,
    ),
    child: _BookingScheduleView(pickPhotos: pickPhotos),
  );
}

class _BookingScheduleView extends StatefulWidget {
  const _BookingScheduleView({required this.pickPhotos});

  final PhotosPicker pickPhotos;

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
        AppLocalizations.of(context)
            .uiUrgencyScheduledToday(_provider.urgency.localizedLabel(context)),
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

    // Any day can be picked, including ones the tasker has published nothing
    // on: the customer can ask for a time of their own there (see
    // [_pickCustomTime]), which the tasker then accepts or declines.
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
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

  /// Asks for a time that is not one of the tasker's listed slots.
  Future<void> _pickCustomTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      builder: (BuildContext context, Widget? child) => Theme(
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
    if (picked != null) _provider.setCustomTime(picked);
  }

  void _openChat() => TaskerChatSheet.show(context, tasker: _provider.tasker);

  /// Changes the address for this booking only — the saved default is left
  /// alone, since needing a tasker somewhere else once is the normal case.
  Future<void> _changeLocation() async {
    final UserLocation? picked = await LocationPickerSheet.show(context);
    if (picked == null) return;
    _provider.setLocation(picked);
  }

  /// Moves on to the job's details — once there is somewhere, a day and a time
  /// to send the tasker to. The details are optional, but those three are not,
  /// so a missing one is named here rather than on the next screen.
  void _next() {
    final AppLocalizations text = AppLocalizations.of(context);
    if (_provider.location == null) {
      showError(text.errChooseLocationFirst);
      return;
    }
    if (!_provider.canContinue) {
      showError(text.errPickDateTimeFirst);
      return;
    }
    // The next step runs over this same view model, handed along rather than
    // rebuilt, so the steps can never disagree about the booking.
    pushScreen(
      context,
      withNavBar: true,
      screen: BookingDetailsScreen(
        model: _provider,
        pickPhotos: widget.pickPhotos,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final BookingViewModel model = context.watch<BookingViewModel>();

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BookingHero(
            title: AppLocalizations.of(context).homeSelectDateTime,
            step: 1,
            child: BookingTaskerStrip(tasker: model.tasker),
          ),
          Expanded(
            // The chat nudge floats over the form rather than sitting in it,
            // so it stays reachable however far down the user has scrolled.
            child: Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 26),
                  children: [
                    MaxWidthBox(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel(
                            AppLocalizations.of(context).uiServiceLocationTitle,
                            icon: Icons.place_outlined,
                          ),
                          const SizedBox(height: 12),
                          _LocationCard(
                            address: model.address,
                            overridden: model.locationOverridden,
                            onChange: _changeLocation,
                          ),
                          const SizedBox(height: 22),
                          _FieldLabel(
                            AppLocalizations.of(context).uiServiceUrgency,
                            icon: Icons.bolt_rounded,
                          ),
                          const SizedBox(height: 12),
                          _UrgencyPicker(
                            selected: model.urgency,
                            onSelect: model.setUrgency,
                          ),
                          const SizedBox(height: 22),
                          _FieldLabel(
                            AppLocalizations.of(context).uiSelectDate,
                            icon: Icons.calendar_today_rounded,
                          ),
                          const SizedBox(height: 12),
                          _DateField(
                            label: model.formattedDate,
                            note: model.isDateFixedToToday
                                ? AppLocalizations.of(context)
                                      .uiUrgencyBookedToday(
                                        model.urgency.localizedLabel(context),
                                      )
                                : null,
                            onTap: _pickDate,
                          ),
                          const SizedBox(height: 22),
                          _FieldLabel(
                            AppLocalizations.of(context).uiSelectTime,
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
                                  ? AppLocalizations.of(context)
                                        .uiNoPublishedTimes(
                                          model.tasker.name.split(' ').first,
                                        )
                                  : model.date == null
                                  ? AppLocalizations.of(context)
                                        .uiPickDateToSeeTimes
                                  : AppLocalizations.of(context)
                                        .uiNoSlotsThatDay,
                            ),
                          if (!model.loading && model.date != null) ...[
                            const SizedBox(height: 10),
                            _CustomTimeRow(
                              requested: model.isCustomTime
                                  ? model.timeSlot
                                  : null,
                              taskerName: model.tasker.name.split(' ').first,
                              onPick: _pickCustomTime,
                            ),
                          ],
                          if (model.timezone.isNotEmpty && !model.loading) ...[
                            const SizedBox(height: 8),
                            Text(
                              AppLocalizations.of(context)
                                  .uiTimesShownIn(model.timezone),
                              style: AppFonts.body(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColor.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                // Positioned(
                //   right: 16,
                //   bottom: 12,
                //   child: ChatPromptBubble(
                //     tasker: model.tasker,
                //     onTap: _openChat,
                //   ),
                // ),
              ],
            ),
          ),
          _ContinueBar(enabled: model.canContinue, onContinue: _next),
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
  Widget build(BuildContext context) => BookingSectionTitle(label, icon: icon);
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
      radius: 22,
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColor.primaryGradient,
            ),
            child: const Icon(
              Icons.place_rounded,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  address.isEmpty
                      ? AppLocalizations.of(context).uiChooseAnAddress
                      : address,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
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
                    AppLocalizations.of(context).uiJustThisBooking,
                    style: AppFonts.body(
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
            AppLocalizations.of(context).uiChange,
            style: AppFonts.body(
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
        gradient: selected ? AppColor.primaryGradient : null,
        color: selected ? null : Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: selected ? Colors.transparent : kCardBorder),
        boxShadow: selected ? AppShadows.primary : AppShadows.card,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          style: AppFonts.body(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : AppColor.textPrimary,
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
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      radius: 22,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.isEmpty
                      ? AppLocalizations.of(context).uiChooseADay
                      : label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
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
                    style: AppFonts.body(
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

/// "Need a different time?" — the way to ask for one that is not listed.
///
/// With nothing asked for it is a quiet link. Once a time has been asked for it
/// becomes a card that says so, and says the tasker has to agree to it, which
/// is the one thing that differs from booking a listed slot.
class _CustomTimeRow extends StatelessWidget {
  const _CustomTimeRow({
    required this.requested,
    required this.taskerName,
    required this.onPick,
  });

  /// The time asked for ("7:30 PM"), or null when a listed slot is in use.
  final String? requested;
  final String taskerName;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final String? time = requested;
    if (time == null) {
      return GestureDetector(
        onTap: onPick,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              const Icon(
                Icons.more_time_rounded,
                size: 17,
                color: AppColor.primary,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  text.customTimeAsk,
                  style: AppFonts.body(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColor.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return GestureDetector(
      onTap: onPick,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColor.primary.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColor.primary, width: 1.4),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.schedule_send_rounded,
              size: 22,
              color: AppColor.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text.customTimeRequested(time),
                    style: AppFonts.body(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColor.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    text.customTimeNeedsAccept(taskerName),
                    style: AppFonts.body(
                      fontSize: 12,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              text.customTimeChange,
              style: AppFonts.body(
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
          style: AppFonts.body(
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
                gradient: isSelected ? AppColor.primaryGradient : null,
                color: isSelected ? null : Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: isSelected ? Colors.transparent : kCardBorder,
                ),
                boxShadow: isSelected ? AppShadows.primary : AppShadows.card,
              ),
              child: Text(
                slot.label,
                style: AppFonts.body(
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

class _ContinueBar extends StatelessWidget {
  const _ContinueBar({required this.enabled, required this.onContinue});

  final bool enabled;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => StickyActionBar(
    // Dimmed while the form is incomplete, but still tappable: tapping it is
    // how the user finds out *which* field is missing.
    child: AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: enabled ? 1 : 0.65,
      child: PrimaryButton(
        label: AppLocalizations.of(context).actionContinue,
        icon: Icons.arrow_forward_rounded,
        height: 54,
        borderRadius: 27,
        onPressed: onContinue,
      ),
    ),
  );
}
