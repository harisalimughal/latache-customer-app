import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/core/locale/status_labels.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latache/Disputes/model/dispute.dart';
import 'package:latache/Disputes/view/dispute_screen.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Tasker/widgets/task_action_sheets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/disputes_service.dart';
import 'package:latache/services/uploads_service.dart';

/// Tells Latache support something went wrong with a job.
///
/// Opening a dispute holds the tasker's payout for the booking while support
/// looks into it, so the form asks for what they need to decide: what kind of
/// problem, what happened, and photos when there are any.
class ReportProblemScreen extends StatefulWidget {
  const ReportProblemScreen({
    super.key,
    required this.bookingId,
    required this.taskerName,
    this.serviceName = '',
    this.disputes,
    this.uploads,
    this.pickPhotos = pickTaskPhotos,
  });

  final String bookingId;
  final String taskerName;
  final String serviceName;
  final DisputesService? disputes;
  final UploadsService? uploads;
  final PhotosPicker pickPhotos;

  /// The fewest characters the API accepts for a description.
  static const int minDescription = 20;
  static const int maxPhotos = 5;

  @override
  State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}

class _ReportProblemScreenState extends State<ReportProblemScreen> {
  late final DisputesService _api =
      widget.disputes ?? DisputesService(FlutterDio());
  late final UploadsService _uploads =
      widget.uploads ?? UploadsService(FlutterDio());
  final TextEditingController _description = TextEditingController();

  /// One key per attempt at this report, so a retry after a dropped
  /// connection returns the dispute already opened.
  final String _requestKey = DisputesService.newRequestKey();

  DisputeCategory? _category;
  List<PickedPhoto> _photos = const [];
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _description.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  bool get _valid =>
      _category != null &&
      _description.text.trim().length >= ReportProblemScreen.minDescription;

  Future<void> _addPhotos() async {
    final int room = ReportProblemScreen.maxPhotos - _photos.length;
    if (room <= 0) return;
    final ImageSource? source = await PhotoSourceSheet.show(
      context,
      title: AppLocalizations.of(context).disputeAddPhotos,
      subtitle: AppLocalizations.of(context).uiShowWhatWentWrong(room),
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
            folder: UploadFolder.bookingAttachments,
          ),
      ]);
      final String id = await _api.open(
        widget.bookingId,
        category: _category!,
        description: _description.text,
        photos: files,
        idempotencyKey: _requestKey,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => DisputeScreen(
            disputeId: id,
            disputes: _api,
            uploads: _uploads,
            pickPhotos: widget.pickPhotos,
          ),
        ),
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      _toast(
        error.displayMessage.isEmpty
            ? AppLocalizations.of(context).uiProblemNotReported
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

  @override
  Widget build(BuildContext context) {
    final int length = _description.text.trim().length;
    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BrandTopBar(title: AppLocalizations.of(context).disputeReportProblem),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                MaxWidthBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PageHeading(
                        title: AppLocalizations.of(context)
                            .disputeWhatWentWrong,
                        subtitle: AppLocalizations.of(context)
                            .uiReportHoldsPayment(widget.taskerName),
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final DisputeCategory category
                              in DisputeCategory.values)
                            ChoiceTile(
                              label: category.localizedLabel(context),
                              selected: _category == category,
                              onTap: () => setState(() => _category = category),
                            ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      SectionHeading(
                        title: AppLocalizations.of(context).disputeTellUs,
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _description,
                        maxLines: 6,
                        maxLength: 5000,
                        textCapitalization: TextCapitalization.sentences,
                        style: AppFonts.body(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(context)
                              .uiDescribeProblem,
                          hintStyle: AppFonts.body(
                            color: AppColor.textSecondary,
                          ),
                          helperText:
                              length < ReportProblemScreen.minDescription
                              ? AppLocalizations.of(context).uiAtLeastChars(
                                  ReportProblemScreen.minDescription,
                                )
                              : null,
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: AppColor.fieldBorder,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: AppColor.fieldBorder,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SectionHeading(
                        title: AppLocalizations.of(context).disputePhotos,
                        subtitle:
                            'Optional — up to ${ReportProblemScreen.maxPhotos}',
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
                          if (_photos.length < ReportProblemScreen.maxPhotos)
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
                        label: AppLocalizations.of(context).disputeSubmitReport,
                        icon: Icons.flag_outlined,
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
