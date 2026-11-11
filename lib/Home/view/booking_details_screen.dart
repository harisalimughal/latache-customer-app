import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/task_photo.dart';
import 'package:latache/Home/view/cost_estimate_screen.dart';
import 'package:latache/Home/view_model/booking_view_model.dart';
import 'package:latache/Home/widgets/booking_widgets.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

/// Step two of booking: what the job involves and what it looks like — a
/// description and up to five photos, both optional.
///
/// Runs over the [BookingViewModel] the schedule screen created, handed in
/// rather than rebuilt, so every step reads the same booking. The schedule
/// screen's provider still owns and disposes it.
class BookingDetailsScreen extends StatelessWidget {
  const BookingDetailsScreen({
    super.key,
    required this.model,
    this.pickPhotos = pickTaskPhotos,
  });

  final BookingViewModel model;

  /// Where photos of the job come from — the camera or library by default. A
  /// test hands in its own.
  final PhotosPicker pickPhotos;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: model,
    child: _BookingDetailsView(pickPhotos: pickPhotos),
  );
}

class _BookingDetailsView extends StatefulWidget {
  const _BookingDetailsView({required this.pickPhotos});

  final PhotosPicker pickPhotos;

  @override
  State<_BookingDetailsView> createState() => _BookingDetailsViewState();
}

class _BookingDetailsViewState extends State<_BookingDetailsView>
    implements BookingView {
  late BookingViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.attach(this);
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  /// Camera or library. Each photo starts uploading the moment it is added,
  /// so they are usually already up by the time the customer pays.
  Future<void> _addPhotos() async {
    final AppLocalizations text = AppLocalizations.of(context);
    final int room = _provider.taskPhotoSlotsLeft;
    if (room <= 0) {
      showError(text.uiUpToPhotosPerRequest(BookingViewModel.maxTaskPhotos));
      return;
    }
    final String name = _provider.tasker.name.split(' ').first;
    final ImageSource? source = await PhotoSourceSheet.show(
      context,
      title: text.homePhotosOfJob,
      subtitle: text.uiShowWhatNeedsDoing(name, room),
      libraryLabel: text.uiChoosePhotos,
    );
    if (source == null || !mounted) return;
    try {
      _provider.addTaskPhotos(await widget.pickPhotos(source, room));
    } catch (e) {
      // Refused camera or library access is the usual reason; the system has
      // already asked, so this just says why nothing happened.
      if (!mounted) return;
      final AppLocalizations again = AppLocalizations.of(context);
      final String what = source == ImageSource.camera
          ? again.uiWordCamera
          : again.uiWordPhotos;
      showError(again.uiCouldNotOpenWhat(what));
    }
  }

  /// Prices the booking before moving on: "Continue to Payment" calls
  /// `POST /api/bookings/quote`, and only a priced booking navigates. A user
  /// should never land on a Cost Estimate screen that cannot state a cost.
  Future<void> _continueToPayment() async {
    final BookingDraft? draft = await _provider.continueToPayment();
    if (draft == null || !mounted) return;
    pushScreen(
      context,
      withNavBar: true,
      screen: CostEstimateScreen(model: _provider),
    );
  }

  @override
  Widget build(BuildContext context) {
    final BookingViewModel model = context.watch<BookingViewModel>();
    final AppLocalizations text = AppLocalizations.of(context);
    final String name = model.tasker.name.split(' ').first;

    return Scaffold(
      backgroundColor: AppColor.page,
      body: Column(
        children: [
          BookingHero(
            title: text.uiTaskDetailsLabel,
            step: 2,
            child: Text(
              text.uiTellWhatJobInvolves(name),
              style: AppFonts.body(
                fontSize: 13.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.88),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              children: [
                MaxWidthBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _VenueCard(
                        venue: model.venueController,
                        suite: model.suiteController,
                      ),
                      const SizedBox(height: 10),
                      _DescriptionCard(controller: model.notesController),
                      const SizedBox(height: 12),
                      _PhotosSection(
                        photos: model.taskPhotos,
                        maxPhotos: BookingViewModel.maxTaskPhotos,
                        onAdd: _addPhotos,
                        onRemove: model.removeTaskPhoto,
                        onRetry: model.retryTaskPhoto,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          StickyActionBar(
            child: PrimaryButton(
              label: text.homeContinueToPayment,
              height: 54,
              borderRadius: 27,
              loading: model.quoting,
              onPressed: _continueToPayment,
            ),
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

/// Where the job is. Collapsed it is one line: the venue (from the service
/// location) and the suite if given, with Edit, so the page still opens on the
/// description and photos. It opens by itself when there is no venue yet.
/// They go to the tasker as `bookingDetails.venueAddress` and `apartmentSuite`.
class _VenueCard extends StatefulWidget {
  const _VenueCard({required this.venue, required this.suite});

  final TextEditingController venue;
  final TextEditingController suite;

  /// The endpoint's own limits.
  static const int _venueMax = 500;
  static const int _suiteMax = 120;

  @override
  State<_VenueCard> createState() => _VenueCardState();
}

class _VenueCardState extends State<_VenueCard> {
  /// Whether the two fields are showing. They are open from the start when
  /// there is no venue yet or the screen is tall enough to hold them without
  /// pushing the photos out of sight; on a short phone they fold into a line.
  bool _open = true;
  bool _decided = false;

  /// Screens at least this tall (logical pixels) open with the fields shown.
  static const double _tallScreen = 780;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_decided) return;
    _decided = true;
    _open =
        widget.venue.text.trim().isEmpty ||
        MediaQuery.sizeOf(context).height >= _tallScreen;
  }

  @override
  void initState() {
    super.initState();
    widget.venue.addListener(_changed);
    widget.suite.addListener(_changed);
  }

  @override
  void dispose() {
    widget.venue.removeListener(_changed);
    widget.suite.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final String venue = widget.venue.text.trim();
    final String suite = widget.suite.text.trim();
    final String summary = suite.isEmpty ? venue : '$venue · $suite';

    return SoftCard(
      padding: EdgeInsets.zero,
      radius: 20,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        alignment: Alignment.topCenter,
        child: _open
            ? Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            text.bookingVenueTitle,
                            style: AppFonts.heading(
                              fontSize: 19,
                              height: 1.15,
                              color: AppColor.textPrimary,
                            ),
                          ),
                        ),
                        if (venue.isNotEmpty)
                          GestureDetector(
                            onTap: () => setState(() => _open = false),
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                Icons.keyboard_arrow_up_rounded,
                                color: AppColor.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _Field(
                      controller: widget.venue,
                      label: text.bookingVenueLabel,
                      hint: text.bookingVenueHint,
                      icon: Icons.place_outlined,
                      maxLength: _VenueCard._venueMax,
                      maxLines: 2,
                      textCapitalization: TextCapitalization.words,
                      action: TextInputAction.next,
                    ),
                    const SizedBox(height: 10),
                    _Field(
                      controller: widget.suite,
                      label: text.bookingSuiteLabel,
                      hint: text.bookingSuiteHint,
                      icon: Icons.apartment_rounded,
                      maxLength: _VenueCard._suiteMax,
                      maxLines: 1,
                      textCapitalization: TextCapitalization.words,
                      action: TextInputAction.done,
                    ),
                  ],
                ),
              )
            : InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => setState(() => _open = true),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
                  child: Row(
                    children: [
                      Container(
                        height: 34,
                        width: 34,
                        decoration: softTint(
                          AppColor.primary,
                          radius: 17,
                          alpha: 0.10,
                        ),
                        child: Icon(
                          Icons.location_on_outlined,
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
                              text.bookingVenueLabel,
                              style: AppFonts.body(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColor.textSecondary,
                              ),
                            ),
                            Text(
                              summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppFonts.body(
                                fontSize: 14,
                                height: 1.3,
                                fontWeight: FontWeight.w700,
                                color: AppColor.textPrimary,
                              ),
                            ),
                            // Folded, the customer still sees there is a place
                            // for an apartment or suite, and that a tap adds it.
                            if (suite.isEmpty) ...[
                              const SizedBox(height: 5),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.add_circle_outline_rounded,
                                    size: 15,
                                    color: AppColor.primary,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      text.bookingSuiteLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppFonts.body(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColor.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        text.uiChange,
                        style: AppFonts.body(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColor.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

/// One labelled field of [_VenueCard]: a small caption, then a filled, rounded
/// box with its icon. The counter is hidden; the limit is only a guard.
class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.maxLength,
    required this.maxLines,
    required this.textCapitalization,
    required this.action,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final int maxLength;
  final int maxLines;
  final TextCapitalization textCapitalization;
  final TextInputAction action;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppFonts.body(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: AppColor.textSecondary,
        ),
      ),
      const SizedBox(height: 6),
      TextField(
        controller: controller,
        minLines: 1,
        maxLines: maxLines,
        maxLength: maxLength,
        textCapitalization: textCapitalization,
        textInputAction: action,
        style: AppFonts.body(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          height: 1.4,
          color: AppColor.textPrimary,
        ),
        cursorColor: AppColor.primary,
        decoration: InputDecoration(
          counterText: '',
          isDense: true,
          filled: true,
          fillColor: AppColor.fieldFill,
          prefixIcon: Icon(icon, size: 20, color: AppColor.primary),
          prefixIconConstraints: const BoxConstraints(minWidth: 44),
          hintText: hint,
          hintStyle: AppFonts.body(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColor.textSecondary,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColor.fieldBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColor.fieldBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColor.primary, width: 1.6),
          ),
        ),
      ),
    ],
  );
}

/// The description box: roomy, with the note that it is optional in the corner.
class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard({required this.controller});

  final TextEditingController controller;

  /// The endpoint's own limit on `bookingDetails.description`.
  static const int _maxLength = 5000;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
    radius: 22,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 30,
              width: 30,
              decoration: softTint(AppColor.primary, radius: 15, alpha: 0.10),
              child: Icon(
                Icons.edit_note_rounded,
                size: 18,
                color: AppColor.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppLocalizations.of(context).homeTaskDetails,
                style: AppFonts.heading(
                  fontSize: 21,
                  height: 1.15,
                  color: AppColor.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          minLines: 2,
          maxLines: 8,
          maxLength: _maxLength,
          // The count only appears near the limit; below it, it is noise.
          buildCounter:
              (
                context, {
                required currentLength,
                required isFocused,
                maxLength,
              }) => currentLength > _maxLength - 500
              ? Text(
                  '$currentLength / $_maxLength',
                  style: AppFonts.body(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textSecondary,
                  ),
                )
              : null,
          textCapitalization: TextCapitalization.sentences,
          style: AppFonts.body(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            height: 1.5,
            color: AppColor.textPrimary,
          ),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: AppLocalizations.of(context).uiJobDescriptionHint,
            hintMaxLines: 4,
            hintStyle: AppFonts.body(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              height: 1.5,
              color: AppColor.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The photos: a title with how many of how many, then a grid of square tiles
/// with the add button as the last one.
class _PhotosSection extends StatelessWidget {
  const _PhotosSection({
    required this.photos,
    required this.maxPhotos,
    required this.onAdd,
    required this.onRemove,
    required this.onRetry,
  });

  final List<TaskPhoto> photos;
  final int maxPhotos;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final ValueChanged<int> onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: BookingSectionTitle(
              AppLocalizations.of(context).disputePhotos,
              icon: Icons.photo_library_outlined,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: softTint(AppColor.primary, radius: 20, alpha: 0.09),
            child: Text(
              photos.isEmpty
                  ? 'Optional · up to $maxPhotos'
                  : '${photos.length} of $maxPhotos',
              maxLines: 1,
              style: AppFonts.body(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColor.primary,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      GridView.count(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 10,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (final TaskPhoto photo in photos)
            _PhotoTile(
              photo: photo,
              onRemove: () => onRemove(photo.id),
              onRetry: () => onRetry(photo.id),
            ),
          if (photos.length < maxPhotos) _AddPhotoTile(onTap: onAdd),
        ],
      ),
    ],
  );
}

/// One photo of the job, with where its upload has got to: a spinner while it
/// goes up, a tick once it is there, and — if it failed — a retry on the tile
/// itself.
class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.photo,
    required this.onRemove,
    required this.onRetry,
  });

  final TaskPhoto photo;
  final VoidCallback onRemove;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(
        child: Semantics(
          button: photo.failed,
          label: photo.failed
              ? AppLocalizations.of(context).uiPhotoDidNotUpload
              : photo.isUploading
              ? AppLocalizations.of(context).uiPhotoUploading
              : AppLocalizations.of(context).uiPhotoAdded,
          child: GestureDetector(
            onTap: photo.failed ? onRetry : null,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppShadows.card,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(photo.photo.bytes, fit: BoxFit.cover),
                    if (photo.isUploading)
                      Container(
                        color: Colors.black.withValues(alpha: 0.35),
                        alignment: Alignment.center,
                        child: const SizedBox(
                          height: 22,
                          width: 22,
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
                              size: 22,
                            ),
                            Text(
                              AppLocalizations.of(context).uiRetry,
                              style: AppFonts.body(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (photo.isReady)
                      Positioned(
                        left: 7,
                        bottom: 7,
                        child: Container(
                          height: 20,
                          width: 20,
                          decoration: BoxDecoration(
                            color: AppColor.surface,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 13,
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
      PositionedDirectional(
        top: -6,
        end: -6,
        child: Semantics(
          button: true,
          label: AppLocalizations.of(context).homeRemovePhoto,
          child: GestureDetector(
            onTap: onRemove,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 24,
              width: 24,
              decoration: BoxDecoration(
                color: AppColor.textPrimary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 13,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Adds photos: a square tile with the camera on it and its label underneath,
/// in the same terracotta as the rest of the flow.
class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: AppLocalizations.of(context).homeAddPhotos,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColor.primary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColor.primary.withValues(alpha: 0.35),
            width: 1.3,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 30,
              width: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColor.primaryGradient,
              ),
              child: const Icon(
                Icons.add_a_photo_rounded,
                size: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Flexible(
              child: Text(
                AppLocalizations.of(context).disputeAddPhotos,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.body(
                  fontSize: 10.5,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  color: AppColor.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
