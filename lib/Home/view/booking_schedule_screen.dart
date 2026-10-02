import 'package:flutter/material.dart';
import 'package:latache/core/locale/status_labels.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/task_photo.dart';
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

  /// Camera or library. Each photo starts uploading the moment it is added,
  /// so they are usually already up by the time the customer pays.
  Future<void> _addPhotos() async {
    final int room = _provider.taskPhotoSlotsLeft;
    if (room <= 0) {
      showError(
        AppLocalizations.of(
          context,
        ).uiUpToPhotosPerRequest(BookingViewModel.maxTaskPhotos),
      );
      return;
    }
    final String name = _provider.tasker.name.split(' ').first;
    final ImageSource? source = await PhotoSourceSheet.show(
      context,
      title: AppLocalizations.of(context).homePhotosOfJob,
      subtitle: AppLocalizations.of(context).uiShowWhatNeedsDoing(name, room),
      libraryLabel: AppLocalizations.of(context).uiChoosePhotos,
    );
    if (source == null || !mounted) return;
    try {
      _provider.addTaskPhotos(await widget.pickPhotos(source, room));
    } catch (e) {
      // Refused camera or library access is the usual reason; the system has
      // already asked, so this just says why nothing happened.
      final AppLocalizations text = AppLocalizations.of(context);
      final String what = source == ImageSource.camera
          ? text.uiWordCamera
          : text.uiWordPhotos;
      showError(text.uiCouldNotOpenWhat(what));
    }
  }

  /// The picker is themed here rather than app-wide: it is the only Material
  /// dialog in the flow, and it should wear the brand terracotta like
  /// everything around it.
  Future<void> _pickDate() async {
    // Same-day and emergency are already pinned to today, so opening a
    // calendar with every other day greyed out would only look broken.
    if (_provider.isDateFixedToToday) {
      showError(
        AppLocalizations.of(
          context,
        ).uiUrgencyScheduledToday(_provider.urgency.localizedLabel(context)),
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
          BrandTopBar(title: AppLocalizations.of(context).homeSelectDateTime),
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
                          _FieldLabel(AppLocalizations.of(context).uiServiceUrgency),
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
                                ? AppLocalizations.of(context).uiUrgencyBookedToday(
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
                                  ? AppLocalizations.of(context).uiNoPublishedTimes(
                                      model.tasker.name.split(' ').first,
                                    )
                                  : model.date == null
                                  ? AppLocalizations.of(context).uiPickDateToSeeTimes
                                  : AppLocalizations.of(context).uiNoSlotsThatDay,
                            ),
                          if (!model.loading && model.date != null) ...[
                            const SizedBox(height: 10),
                            _CustomTimeRow(
                              requested: model.isCustomTime ? model.timeSlot : null,
                              taskerName: model.tasker.name.split(' ').first,
                              onPick: _pickCustomTime,
                            ),
                          ],
                          if (model.timezone.isNotEmpty && !model.loading) ...[
                            const SizedBox(height: 8),
                            Text(
                              AppLocalizations.of(
                                context,
                              ).uiTimesShownIn(model.timezone),
                              style: GoogleFonts.manrope(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColor.textSecondary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 22),
                          _FieldLabel(
                            AppLocalizations.of(context).uiTaskDetailsLabel,
                            icon: Icons.assignment_outlined,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppLocalizations.of(context).uiTellWhatJobInvolves(
                              model.tasker.name.split(' ').first,
                            ),
                            style: GoogleFonts.manrope(
                              fontSize: 12.5,
                              height: 1.4,
                              fontWeight: FontWeight.w600,
                              color: AppColor.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _TaskDetailsCard(
                            controller: model.notesController,
                            photos: model.taskPhotos,
                            maxPhotos: BookingViewModel.maxTaskPhotos,
                            onAddPhotos: _addPhotos,
                            onRemovePhoto: model.removeTaskPhoto,
                            onRetryPhoto: model.retryTaskPhoto,
                          ),
                          // Room for the floating nudge so it never covers the
                          // bottom of the task details card.
                          const SizedBox(height: 74),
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
                  address.isEmpty
                      ? AppLocalizations.of(context).uiChooseAnAddress
                      : address,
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
                    AppLocalizations.of(context).uiJustThisBooking,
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
            AppLocalizations.of(context).uiChange,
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
                  label.isEmpty
                      ? AppLocalizations.of(context).uiChooseADay
                      : label,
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
              const Icon(Icons.more_time_rounded, size: 17, color: AppColor.primary),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  text.customTimeAsk,
                  style: GoogleFonts.manrope(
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
            const Icon(Icons.schedule_send_rounded, size: 22, color: AppColor.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text.customTimeRequested(time),
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColor.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    text.customTimeNeedsAccept(taskerName),
                    style: GoogleFonts.manrope(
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

/// What the job is and what it looks like: the description, and up to five
/// photos, in one card — they are one thing to the tasker reading the request.
class _TaskDetailsCard extends StatelessWidget {
  const _TaskDetailsCard({
    required this.controller,
    required this.photos,
    required this.maxPhotos,
    required this.onAddPhotos,
    required this.onRemovePhoto,
    required this.onRetryPhoto,
  });

  final TextEditingController controller;
  final List<TaskPhoto> photos;
  final int maxPhotos;
  final VoidCallback onAddPhotos;
  final ValueChanged<int> onRemovePhoto;
  final ValueChanged<int> onRetryPhoto;

  /// The endpoint's own limit on `bookingDetails.description`.
  static const int _maxLength = 5000;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
    radius: 14,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          minLines: 4,
          maxLines: 8,
          maxLength: _maxLength,
          // The count only appears near the limit; below it, it is noise.
          buildCounter:
              (context, {required currentLength, required isFocused, maxLength}) =>
                  currentLength > _maxLength - 500
                  ? Text(
                      '$currentLength / $_maxLength',
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textSecondary,
                      ),
                    )
                  : null,
          textCapitalization: TextCapitalization.sentences,
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 1.45,
            color: AppColor.textPrimary,
          ),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText:
                AppLocalizations.of(context).uiJobDescriptionHint,
            hintMaxLines: 3,
            hintStyle: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.45,
              color: AppColor.textSecondary,
            ),
          ),
        ),
        const Divider(height: 18, color: kCardBorder),
        Row(
          children: [
            const Icon(
              Icons.photo_library_outlined,
              size: 16,
              color: AppColor.primary,
            ),
            const SizedBox(width: 6),
            Text(
              AppLocalizations.of(context).disputePhotos,
              style: GoogleFonts.manrope(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: AppColor.textPrimary,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                photos.isEmpty
                    ? 'Optional · up to $maxPhotos'
                    : '${photos.length} of $maxPhotos',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColor.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: _TaskPhotoTile.size + 6,
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              for (final TaskPhoto photo in photos) ...[
                _TaskPhotoTile(
                  photo: photo,
                  onRemove: () => onRemovePhoto(photo.id),
                  onRetry: () => onRetryPhoto(photo.id),
                ),
                const SizedBox(width: 10),
              ],
              if (photos.length < maxPhotos)
                _AddPhotoTile(wide: photos.isEmpty, onTap: onAddPhotos),
            ],
          ),
        ),
      ],
    ),
  );
}

/// One photo of the job, with where its upload has got to: a spinner while it
/// goes up, a tick once it is there, and — if it failed — a retry on the tile
/// itself.
class _TaskPhotoTile extends StatelessWidget {
  const _TaskPhotoTile({
    required this.photo,
    required this.onRemove,
    required this.onRetry,
  });

  final TaskPhoto photo;
  final VoidCallback onRemove;
  final VoidCallback onRetry;

  static const double size = 76;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size + 6,
    height: size + 6,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: 6,
          left: 0,
          child: Semantics(
            button: photo.failed,
            label: photo.failed
                ? AppLocalizations.of(context).uiPhotoDidNotUpload
                : photo.isUploading
                ? AppLocalizations.of(context).uiPhotoUploading
                : AppLocalizations.of(context).uiPhotoAdded,
            child: GestureDetector(
              onTap: photo.failed ? onRetry : null,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  height: size,
                  width: size,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(photo.photo.bytes, fit: BoxFit.cover),
                      if (photo.isUploading)
                        Container(
                          color: Colors.black.withValues(alpha: 0.35),
                          alignment: Alignment.center,
                          child: const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      if (photo.failed)
                        Container(
                          color: AppColor.danger.withValues(alpha: 0.72),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.refresh_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                              Text(
                                AppLocalizations.of(context).uiRetry,
                                style: GoogleFonts.manrope(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (photo.isReady)
                        Positioned(
                          left: 5,
                          bottom: 5,
                          child: Container(
                            height: 18,
                            width: 18,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 12,
                              color: AppColor.success,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: Semantics(
            button: true,
            label: AppLocalizations.of(context).homeRemovePhoto,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                height: 22,
                width: 22,
                decoration: BoxDecoration(
                  color: AppColor.textPrimary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 12,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Adds photos. Wide, with a label, while there are none — the first time it
/// has to explain itself; a plain square after. The wide one is as wide as its
/// label needs, so large text grows the tile rather than overflowing it.
class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({required this.wide, required this.onTap});

  final bool wide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: AppLocalizations.of(context).homeAddPhotos,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        height: _TaskPhotoTile.size,
        width: wide ? null : _TaskPhotoTile.size,
        padding: wide ? const EdgeInsets.symmetric(horizontal: 18) : null,
        decoration: BoxDecoration(
          color: AppColor.primary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColor.primary.withValues(alpha: 0.35),
            width: 1.2,
          ),
        ),
        child: wide
            ? Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_a_photo_outlined,
                    size: 20,
                    color: AppColor.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppLocalizations.of(context).disputeAddPhotos,
                    style: GoogleFonts.manrope(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColor.primary,
                    ),
                  ),
                ],
              )
            : const Icon(
                Icons.add_rounded,
                size: 24,
                color: AppColor.primary,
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
        label: AppLocalizations.of(context).homeContinueToPayment,
        height: 52,
        color: AppColor.primary,
        loading: loading,
        onPressed: onContinue,
      ),
    ),
  );
}
