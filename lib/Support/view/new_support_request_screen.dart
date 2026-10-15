import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/core/locale/status_labels.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Support/model/support_ticket.dart';
import 'package:latache/Support/view/support_ticket_screen.dart';
import 'package:latache/Tasker/widgets/task_action_sheets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/support_service.dart';
import 'package:latache/services/uploads_service.dart';

/// Asks Latache support for help: what it is about, a short subject, what
/// happened, and screenshots when they help. Opened from Help & Support, or
/// from a booking — which it is then linked to, so the agent sees the job.
class NewSupportRequestScreen extends StatefulWidget {
  const NewSupportRequestScreen({
    super.key,
    this.bookingId = '',
    this.bookingLabel = '',
    this.support,
    this.uploads,
    this.realtime,
    this.pickPhotos = pickTaskPhotos,
  });

  final String bookingId;

  /// "Electrician on 12 Sep" — shown so the customer sees what is linked.
  final String bookingLabel;
  final SupportService? support;
  final UploadsService? uploads;
  final RealtimeService? realtime;
  final PhotosPicker pickPhotos;

  static const int minSubject = 3;
  static const int minDescription = 10;
  static const int maxPhotos = 5;

  @override
  State<NewSupportRequestScreen> createState() =>
      _NewSupportRequestScreenState();
}

class _NewSupportRequestScreenState extends State<NewSupportRequestScreen> {
  late final SupportService _api =
      widget.support ?? SupportService(FlutterDio());
  late final UploadsService _uploads =
      widget.uploads ?? UploadsService(FlutterDio());
  final TextEditingController _subject = TextEditingController();
  final TextEditingController _description = TextEditingController();

  /// One id per attempt, so a retry after a dropped answer returns the request
  /// already opened rather than a second one.
  final String _requestKey = SupportService.newKey('ticket');

  late SupportCategory? _category = widget.bookingId.isEmpty
      ? null
      : SupportCategory.booking;
  List<PickedPhoto> _photos = const [];
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _subject.addListener(() => setState(() {}));
    _description.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _subject.dispose();
    _description.dispose();
    super.dispose();
  }

  bool get _valid =>
      _category != null &&
      _subject.text.trim().length >= NewSupportRequestScreen.minSubject &&
      _description.text.trim().length >= NewSupportRequestScreen.minDescription;

  Future<void> _addPhotos() async {
    final int room = NewSupportRequestScreen.maxPhotos - _photos.length;
    if (room <= 0) return;
    final ImageSource? source = await PhotoSourceSheet.show(
      context,
      title: AppLocalizations.of(context).uiAddScreenshots,
      subtitle: AppLocalizations.of(context).uiUpToMore(room),
      libraryLabel: AppLocalizations.of(context).uiChoosePhotos,
    );
    if (source == null || !mounted) return;
    try {
      final List<PickedPhoto> picked = await widget.pickPhotos(source, room);
      if (mounted) setState(() => _photos = [..._photos, ...picked.take(room)]);
    } catch (_) {
      _toast(AppLocalizations.of(context).uiCouldNotOpenPhotos);
    }
  }

  Future<void> _submit() async {
    if (!_valid || _sending) return;
    setState(() => _sending = true);
    try {
      final List<UploadedFile> files = await Future.wait([
        for (final PickedPhoto photo in _photos)
          _uploads.uploadSingle(
            bytes: photo.bytes,
            filename: photo.filename,
            mimeType: photo.mimeType,
            folder: UploadFolder.supportAttachments,
          ),
      ]);
      final SupportTicket ticket = await _api.create(
        category: _category!,
        subject: _subject.text,
        description: _description.text,
        bookingId: widget.bookingId,
        attachments: files,
        clientRequestId: _requestKey,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => SupportTicketScreen(
            ticketId: ticket.id,
            support: _api,
            uploads: _uploads,
            realtime: widget.realtime,
            pickPhotos: widget.pickPhotos,
          ),
        ),
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      _toast(
        error.displayMessage.isEmpty
            ? AppLocalizations.of(context).uiRequestNotSent
            : error.displayMessage,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.danger,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      text: message,
    );
  }

  InputDecoration _field(String hint, {String? helper}) => InputDecoration(
    hintText: hint,
    hintStyle: AppFonts.body(color: AppColor.textSecondary),
    helperText: helper,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColor.fieldBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColor.fieldBorder),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final int length = _description.text.trim().length;
    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BrandTopBar(title: AppLocalizations.of(context).supportContact),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                MaxWidthBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PageHeading(
                        title: AppLocalizations.of(context).supportHowCanWeHelp,
                        subtitle: AppLocalizations.of(context)
                            .uiSupportFormIntro,
                      ),
                      if (widget.bookingLabel.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: softTint(
                            AppColor.primary,
                            radius: 12,
                            alpha: 0.08,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.event_note_rounded,
                                size: 18,
                                color: AppColor.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  AppLocalizations.of(context)
                                      .uiAboutYourBooking(widget.bookingLabel),
                                  style: AppFonts.body(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColor.primaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      SectionHeading(
                        title: AppLocalizations.of(context)
                            .supportWhatIsItAbout,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final SupportCategory category
                              in SupportCategory.values)
                            ChoiceTile(
                              label: category.localizedLabel(context),
                              selected: _category == category,
                              onTap: () => setState(() => _category = category),
                            ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      SectionHeading(
                        title: AppLocalizations.of(context).supportSubject,
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _subject,
                        maxLength: 200,
                        textCapitalization: TextCapitalization.sentences,
                        style: AppFonts.body(fontSize: 14),
                        decoration: _field('e.g. I was charged twice'),
                      ),
                      const SizedBox(height: 10),
                      SectionHeading(
                        title: AppLocalizations.of(context).supportTellUsMore,
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _description,
                        maxLines: 6,
                        maxLength: 5000,
                        textCapitalization: TextCapitalization.sentences,
                        style: AppFonts.body(fontSize: 14),
                        decoration: _field(
                          AppLocalizations.of(context).uiWhatHappenedHint,
                          helper:
                              length < NewSupportRequestScreen.minDescription
                              ? AppLocalizations.of(context).uiAtLeastChars(
                                  NewSupportRequestScreen.minDescription,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SectionHeading(
                        title: AppLocalizations.of(context).supportScreenshots,
                        subtitle:
                            'Optional — up to ${NewSupportRequestScreen.maxPhotos}',
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (int i = 0; i < _photos.length; i++)
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.memory(
                                    _photos[i].bytes,
                                    width: 76,
                                    height: 76,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 2,
                                  right: 2,
                                  child: GestureDetector(
                                    onTap: () => setState(
                                      () => _photos = [..._photos]..removeAt(i),
                                    ),
                                    child: const CircleAvatar(
                                      radius: 11,
                                      backgroundColor: Colors.black54,
                                      child: Icon(
                                        Icons.close_rounded,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          if (_photos.length <
                              NewSupportRequestScreen.maxPhotos)
                            GestureDetector(
                              onTap: _addPhotos,
                              child: Container(
                                width: 76,
                                height: 76,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColor.fieldBorder,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.add_a_photo_outlined,
                                  color: AppColor.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      PrimaryButton(
                        label: AppLocalizations.of(context)
                            .supportSendToSupport,
                        icon: Icons.send_rounded,
                        loading: _sending,
                        onPressed: _valid ? _submit : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
