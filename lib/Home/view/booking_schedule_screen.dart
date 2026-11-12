import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/Home/widgets/schedule_pickers.dart';
import 'package:intl/intl.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Authentications/base/contract.dart';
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
import 'package:latache/Home/model/saved_booking_draft.dart';
import 'package:latache/core/booking_draft_store.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

/// Step one of booking: when the job should happen and anything the tasker
/// should know before arriving.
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
    this.resume,
    this.drafts,
  });

  /// Reopens a booking the customer left unfinished: [tasker] and
  /// [serviceName] come from it, and its choices are filled back in.
  BookingScheduleScreen.resume(
    SavedBookingDraft draft, {
    super.key,
    this.taskerApi,
    this.bookingApi,
    this.uploads,
    this.conversations,
    this.pickPhotos = pickTaskPhotos,
    this.drafts,
  }) : tasker = draft.tasker,
       serviceName = draft.serviceName,
       resume = draft;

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

  /// The unfinished booking being picked up again, if any.
  final SavedBookingDraft? resume;

  /// Where an unfinished booking is kept. The shared store in the app.
  final BookingDraftStore? drafts;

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
      resume: resume,
      drafts: drafts,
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

  /// The pickers are themed here rather than app-wide: they are the only Material
  /// dialogs in the flow, and they should wear the brand terracotta like
  /// everything around it.
  ThemeData _pickerTheme(BuildContext context) => Theme.of(context).copyWith(
    colorScheme: ColorScheme.light(
      // The clock's AM/PM toggle is painted with tertiaryContainer, which would
      // otherwise be Material's teal.
      tertiary: AppColor.primary,
      tertiaryContainer: AppColor.primary.withValues(alpha: 0.16),
      onTertiaryContainer: AppColor.primary,
      primary: AppColor.primary,
      onPrimary: Colors.white,
      onSurface: AppColor.textPrimary,
    ),
  );

  /// The calendar, for any day in range, including ones the tasker has published
  /// nothing on: the customer can ask for a time of their own there (see
  /// [_pickCustomTime]), which the tasker then accepts or declines.
  Future<DateTime?> _showCalendar(
    DateTime initial,
    DateTime first,
    DateTime last, {
    bool Function(DateTime day)? selectable,
  }) {
    // Both ends move with the wall clock, so a screen left open past midnight
    // can hold a date that now sits outside them — which trips showDatePicker's
    // range assertion instead of opening.
    DateTime start = initial;
    if (start.isBefore(first)) start = first;
    if (start.isAfter(last)) start = last;
    // The picker will not open on a day it would grey out.
    if (selectable != null && !selectable(start)) {
      start = _provider.nearestBookableDay(start) ?? start;
    }
    return showDatePicker(
      context: context,
      initialDate: start,
      firstDate: first,
      lastDate: last,
      selectableDayPredicate: selectable,
      builder: (context, child) => Theme(data: _pickerTheme(context), child: child!),
    );
  }

  Future<TimeOfDay?> _showClock(TimeOfDay initial) => showTimePicker(
    context: context,
    initialTime: initial,
    builder: (BuildContext context, Widget? child) => Theme(data: _pickerTheme(context), child: child!),
  );

  /// "More dates": the calendar of the days the tasker has time on, the rest
  /// greyed out. A day with nothing published is for a custom time, which has a
  /// calendar of its own (see [_pickCustomTime]).
  Future<void> _pickDate() async {
    final DateTime first = _provider.firstSelectableDate;
    // With nothing published at all there is nothing to grey out.
    final bool anyPublished = _provider.availableDays.isNotEmpty;
    final DateTime? picked = await _showCalendar(
      _provider.date ?? first,
      first,
      _provider.lastSelectableDate,
      selectable: anyPublished ? _provider.isBookableDay : null,
    );
    if (picked != null) _provider.setDate(picked);
  }

  /// Asks for a time that is not one of the tasker's listed slots, on any day:
  /// the day and the time are chosen together, in one sheet.
  Future<void> _pickCustomTime() async {
    final DateTime first = _provider.firstSelectableDate;
    final CustomTimeChoice? choice = await CustomTimeSheet.show(
      context,
      taskerName: _provider.tasker.name.split(' ').first,
      firstDay: first,
      lastDay: _provider.lastSelectableDate,
      initialDay: _provider.date ?? first,
      // Any day: this calendar is for a time the tasker has not published.
      pickDay: (initial, first, last) => _showCalendar(initial, first, last),
      pickTime: _showClock,
    );
    if (choice == null) return;
    // The day first: the time is checked against it.
    _provider.setDate(choice.day);
    _provider.setCustomTime(choice.time);
  }

  void _openChat() => TaskerChatSheet.show(context, tasker: _provider.tasker);

  /// The booking goes to the app's service location, picked on Home. With
  /// none set yet, the picker is asked for one rather than erroring, since
  /// this screen no longer has its own location field.
  Future<bool> _pickLocation() async {
    final UserLocation? picked = await LocationPickerSheet.show(context);
    if (picked == null || !mounted) return false;
    _provider.setLocation(picked);
    return true;
  }

  /// Moves on to the job's details — once there is somewhere, a day and a time
  /// to send the tasker to. The details are optional, but those three are not,
  /// so a missing one is named here rather than on the next screen.
  Future<void> _next() async {
    final AppLocalizations text = AppLocalizations.of(context);
    if (_provider.location == null && !await _pickLocation()) {
      if (mounted) showError(text.errChooseLocationFirst);
      return;
    }
    if (!mounted) return;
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
      backgroundColor: AppColor.page,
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
                            AppLocalizations.of(context).uiSelectDate,
                            icon: Icons.calendar_today_rounded,
                          ),
                          const SizedBox(height: 12),
                          // Every day the tasker has published, side by side.
                          if (model.loading)
                            const TimeSlotSkeleton()
                          else if (model.availableDays.isNotEmpty ||
                              model.date != null) ...[
                            AvailableDatesStrip(
                              days: model.availableDays,
                              selected: model.date,
                              onSelect: model.setDate,
                              onMore: _pickDate,
                            ),
                            if (model.date != null) ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Icon(
                                    Icons.event_rounded,
                                    size: 16,
                                    color: AppColor.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                    DateFormat.yMMMMEEEEd(
                                      Localizations.localeOf(context)
                                          .toString(),
                                    ).format(model.date!),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppFonts.body(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColor.textSecondary,
                                    ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ] else
                            _DateField(
                              label: model.formattedDate,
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
                          // On any day, not only the one chosen: the sheet has its
                          // own calendar.
                          if (!model.loading) ...[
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

/// Read-only field that opens the date picker. Empty until the user chooses,
/// which is what keeps the CTA honestly disabled.
class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      radius: 22,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label.isEmpty ? AppLocalizations.of(context).uiChooseADay : label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.body(
                fontSize: 14.5,
                fontWeight: label.isEmpty ? FontWeight.w500 : FontWeight.w700,
                color: label.isEmpty
                    ? AppColor.textSecondary
                    : AppColor.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.calendar_month_rounded,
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
      // Centred under the times: a question, and the way out of it.
      return GestureDetector(
        onTap: onPick,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.help_outline_rounded,
                      size: 17,
                      color: AppColor.textSecondary,
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        text.customTimeCantFind,
                        textAlign: TextAlign.center,
                        style: AppFonts.body(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  text.customTimeRequest,
                  textAlign: TextAlign.center,
                  style: AppFonts.body(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColor.primary,
                  ).copyWith(
                    decoration: TextDecoration.underline,
                    decorationColor: AppColor.primary,
                  ),
                ),
              ],
            ),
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
            Icon(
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
                color: isSelected ? null : AppColor.surface,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: isSelected ? Colors.transparent : kCardBorder,
                ),
                boxShadow: isSelected ? AppShadows.primary : AppShadows.card,
              ),
              child: Text(
                // The whole window the tasker set (9:00 AM – 11:00 AM), not just
                // when it starts.
                slot.rangeLabel,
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
