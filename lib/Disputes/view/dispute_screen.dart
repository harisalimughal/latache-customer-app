import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/core/locale/status_labels.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:latache/Disputes/model/dispute.dart';
import 'package:latache/Disputes/view_model/dispute_view_model.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Messages/widgets/chat_photo_widgets.dart';
import 'package:latache/Tasker/widgets/review_sheet.dart';
import 'package:latache/Tasker/widgets/task_live_widgets.dart';
import 'package:latache/Utils/app_dialog.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/services/disputes_service.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:provider/provider.dart';

/// One dispute, followed through: where it stands, what support proposes or
/// decided, what they need from the customer, and a thread to talk on.
class DisputeScreen extends StatelessWidget {
  const DisputeScreen({
    super.key,
    required this.disputeId,
    this.disputes,
    this.uploads,
    this.pickPhotos = pickTaskPhotos,
  });

  final String disputeId;
  final DisputesService? disputes;
  final UploadsService? uploads;
  final PhotosPicker pickPhotos;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => DisputeViewModel(
      disputeId: disputeId,
      disputes: disputes,
      uploads: uploads,
    )..load(),
    child: _DisputeBody(pickPhotos: pickPhotos),
  );
}

class _DisputeBody extends StatefulWidget {
  const _DisputeBody({required this.pickPhotos});

  final PhotosPicker pickPhotos;

  @override
  State<_DisputeBody> createState() => _DisputeBodyState();
}

class _DisputeBodyState extends State<_DisputeBody> {
  final TextEditingController _comment = TextEditingController();
  int _rating = 0;

  /// What the customer writes with their rating of how it was handled.
  final TextEditingController _ratingNote = TextEditingController();
  String _savedNote = '';
  late final DisputeViewModel _model = context.read<DisputeViewModel>();

  /// Takes in what the server holds as the comment whenever it changes, so
  /// the box shows the saved comment and a re-rate starts from it.
  void _seedRatingNote() {
    final String saved = _model.dispute?.satisfactionComment ?? '';
    if (saved == _savedNote) return;
    _savedNote = saved;
    _ratingNote.text = saved;
  }

  bool _ratingChanged(Dispute dispute) {
    final int rating = _rating == 0 ? dispute.satisfactionRating : _rating;
    if (rating == 0) return false;
    return rating != dispute.satisfactionRating ||
        _ratingNote.text.trim() != dispute.satisfactionComment.trim();
  }

  @override
  void initState() {
    super.initState();
    _model.addListener(_seedRatingNote);
    context
        .read<DisputeViewModel>()
        .onMessage = (message, {bool error = false}) {
      if (!mounted) return;
      ToastMessages.showToast(
        context: context,
        bgColor: error ? AppColor.danger : AppColor.toastSuccess,
        icon: Icon(
          error ? Icons.error_outline : Icons.check_circle_outline,
          color: Colors.white,
        ),
        text: message,
      );
    };
  }

  @override
  void dispose() {
    _comment.dispose();
    _model.removeListener(_seedRatingNote);
    _ratingNote.dispose();
    super.dispose();
  }

  Future<void> _sendComment(DisputeViewModel model) async {
    if (await model.comment(_comment.text)) _comment.clear();
  }

  Future<void> _addEvidence(DisputeViewModel model) async {
    final ImageSource? source = await PhotoSourceSheet.show(
      context,
      title: AppLocalizations.of(context).disputeAddEvidence,
      subtitle: AppLocalizations.of(context).disputeEvidenceHint,
      libraryLabel: AppLocalizations.of(context).uiChoosePhotos,
    );
    if (source == null || !mounted) return;
    try {
      await model.addEvidence(await widget.pickPhotos(source, 5));
    } catch (_) {
      model.onMessage?.call(
        AppLocalizations.of(context).uiCouldNotOpenPhotos,
        error: true,
      );
    }
  }

  Future<void> _withdraw(DisputeViewModel model) async {
    final bool sure = await showConfirmDialog(
      context,
      title: AppLocalizations.of(context).uiWithdrawDisputeQ,
      message: AppLocalizations.of(context).uiWithdrawDisputeHint,
      confirmLabel: AppLocalizations.of(context).uiWithdraw,
      icon: Icons.undo_rounded,
      destructive: true,
    );
    if (sure) await model.withdraw();
  }

  Future<void> _appeal(DisputeViewModel model) async {
    final TextEditingController reason = TextEditingController();
    final String? message = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          AppLocalizations.of(context).uiAppealDecision,
          style: AppFonts.body(fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: reason,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context).uiWhyReview,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppLocalizations.of(context).actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(reason.text.trim()),
            child: Text(AppLocalizations.of(context).disputeSendAppeal),
          ),
        ],
      ),
    );
    reason.dispose();
    if (message != null && message.isNotEmpty) await model.appeal(message);
  }

  @override
  Widget build(BuildContext context) {
    final DisputeViewModel model = context.watch<DisputeViewModel>();
    final Dispute? dispute = model.dispute;

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BrandTopBar(title: AppLocalizations.of(context).disputeTitle),
          Expanded(
            child: dispute == null
                ? Center(
                    child: model.loadError.isEmpty
                        ? const CircularProgressIndicator(
                            color: AppColor.primary,
                          )
                        : Padding(
                            padding: const EdgeInsets.all(24),
                            child: EmptyStateBox(
                              icon: Icons.cloud_off_rounded,
                              message: model.loadError,
                            ),
                          ),
                  )
                : RefreshIndicator(
                    color: AppColor.primary,
                    onRefresh: model.load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                      children: [
                        MaxWidthBox(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: _sections(model, dispute),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> _sections(DisputeViewModel model, Dispute dispute) {
    final DisputeOutcome? proposal = dispute.proposal;
    final DisputeOutcome? resolution = dispute.resolution;
    return [
      _StatusCard(dispute: dispute),
      const SizedBox(height: 14),
      if (proposal != null && proposal.status == 'proposed')
        StageCard(
          icon: Icons.handshake_outlined,
          color: const Color(0xFF9A6B21),
          title: AppLocalizations.of(context).uiProposedResolution(
            localizedDisputeOutcome(
              AppLocalizations.of(context),
              proposal.type,
            ),
          ),
          message: [
            if (proposal.refundAmount != null && proposal.refundAmount! > 0)
              AppLocalizations.of(context).uiRefundOf(
                proposal.currency.formatExact(proposal.refundAmount!),
              ),
            if (proposal.summary.isNotEmpty) proposal.summary,
            if (proposal.responseDueAt != null)
              AppLocalizations.of(context).uiPleaseRespondBy(
                DateFormat("d MMM 'at' h:mm a").format(proposal.responseDueAt!),
              ),
          ].join('\n'),
          children: [
            if (dispute.can('accept_proposal'))
              Row(
                children: [
                  Expanded(
                    child: OutlineAction(
                      label: AppLocalizations.of(context).actionDecline,
                      icon: Icons.close_rounded,
                      color: AppColor.textSecondary,
                      loading: model.isBusy(DisputeAction.reject),
                      onTap: () => model.respondToProposal(accept: false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PrimaryButton(
                      label: AppLocalizations.of(context).actionAccept,
                      height: 46,
                      shadow: false,
                      loading: model.isBusy(DisputeAction.accept),
                      onPressed: () => model.respondToProposal(accept: true),
                    ),
                  ),
                ],
              )
            else if (proposal.myResponse.isNotEmpty)
              Text(
                proposal.myResponse == 'accept_proposal'
                    ? AppLocalizations.of(context).uiYouAcceptedResolution
                    : AppLocalizations.of(context).uiYouDeclinedResolution,
                style: AppFonts.body(
                  fontWeight: FontWeight.w700,
                  color: AppColor.textSecondary,
                ),
              ),
          ],
        ),
      if (resolution != null)
        StageCard(
          icon: Icons.gavel_rounded,
          color: AppColor.success,
          title: AppLocalizations.of(context).uiDecisionLabel(
            localizedDisputeOutcome(
              AppLocalizations.of(context),
              resolution.type,
            ),
          ),
          message: [
            if (resolution.refundAmount != null && resolution.refundAmount! > 0)
              AppLocalizations.of(context).uiRefundOf(
                resolution.currency.formatExact(resolution.refundAmount!),
              ),
            if (resolution.refundAmount != null &&
                resolution.refundAmount! > 0 &&
                localizedRefundStatus(
                  AppLocalizations.of(context),
                  resolution.refundStatus,
                ).isNotEmpty)
              localizedRefundStatus(
                AppLocalizations.of(context),
                resolution.refundStatus,
              ),
            if (resolution.summary.isNotEmpty) resolution.summary,
            if ((resolution.appliedAt ?? dispute.resolvedAt) != null)
              AppLocalizations.of(context).disputeDecidedOn(
                DateFormat('d MMM yyyy')
                    .format((resolution.appliedAt ?? dispute.resolvedAt)!),
              ),
          ].join('\n'),
          children: [
            if (dispute.can('appeal'))
              OutlineAction(
                label: AppLocalizations.of(context).disputeAppeal,
                icon: Icons.replay_rounded,
                loading: model.isBusy(DisputeAction.appeal),
                onTap: () => _appeal(model),
              ),
          ],
        ),
      for (final EvidenceRequest request in dispute.openRequests)
        StageCard(
          icon: Icons.add_photo_alternate_outlined,
          color: AppColor.danger,
          title: AppLocalizations.of(context).disputeNeedsEvidence,
          message: [
            request.message,
            if (request.dueAt != null)
              AppLocalizations.of(context).disputeEvidenceDue(
                DateFormat("d MMM 'at' h:mm a").format(request.dueAt!),
              ),
          ].join('\n'),
          children: [
            PrimaryButton(
              label: AppLocalizations.of(context).disputeAddPhotos,
              icon: Icons.upload_rounded,
              height: 48,
              loading: model.isBusy(DisputeAction.evidence),
              onPressed: () => _addEvidence(model),
            ),
          ],
        ),
      SoftCard(
        padding: const EdgeInsets.all(16),
        radius: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeading(
              title: AppLocalizations.of(context).disputeWhatYouReported,
            ),
            const SizedBox(height: 10),
            Text(
              dispute.description,
              style: AppFonts.body(
                fontSize: 13.5,
                height: 1.5,
                color: AppColor.textPrimary,
              ),
            ),
            if (dispute.myEvidence.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (int i = 0; i < dispute.myEvidence.length; i++)
                    GestureDetector(
                      onTap: () => ChatPhotoViewer.show(context, [
                        for (final DisputeEvidence e in dispute.myEvidence)
                          ChatPhoto(url: e.url),
                      ], i),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 64,
                          height: 64,
                          child: ChatPhoto(url: dispute.myEvidence[i].url)
                              .build(),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 14),
      _CommentsCard(
        dispute: dispute,
        controller: _comment,
        sending: model.isBusy(DisputeAction.comment),
        onSend: () => _sendComment(model),
      ),
      if (dispute.canRate) ...[
        const SizedBox(height: 14),
        SoftCard(
          padding: const EdgeInsets.all(16),
          radius: 20,
          child: Column(
            children: [
              Text(
                dispute.satisfactionRating > 0
                    ? AppLocalizations.of(context).uiYourRatingOfHandling
                    : AppLocalizations.of(context).uiHowDidWeHandle,
                style: AppFonts.body(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColor.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              StarRatingInput(
                rating: _rating == 0 ? dispute.satisfactionRating : _rating,
                onChanged: (value) => setState(() => _rating = value),
              ),
              if (_rating > 0 || dispute.satisfactionRating > 0) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _ratingNote,
                  minLines: 2,
                  maxLines: 4,
                  maxLength: 2000,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  style: AppFonts.body(fontSize: 13.5, height: 1.45),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)
                        .disputeRatingCommentHint,
                    counterText: '',
                    filled: true,
                    fillColor: AppColor.fieldFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
              if (_ratingChanged(dispute)) ...[
                const SizedBox(height: 12),
                PrimaryButton(
                  label: AppLocalizations.of(context).supportSendRating,
                  height: 46,
                  loading: model.isBusy(DisputeAction.rate),
                  onPressed: () => model.rate(
                    _rating == 0 ? dispute.satisfactionRating : _rating,
                    comment: _ratingNote.text,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
      if (dispute.can('withdraw')) ...[
        const SizedBox(height: 18),
        OutlineAction(
          label: AppLocalizations.of(context).uiWithdrawDispute,
          icon: Icons.undo_rounded,
          color: AppColor.danger,
          loading: model.isBusy(DisputeAction.withdraw),
          onTap: () => _withdraw(model),
        ),
      ],
    ];
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.dispute});

  final Dispute dispute;

  @override
  Widget build(BuildContext context) {
    final Color color = dispute.isActive
        ? const Color(0xFF9A6B21)
        : dispute.status == 'resolved'
        ? AppColor.success
        : AppColor.textSecondary;
    return SoftCard(
      padding: const EdgeInsets.all(16),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  dispute.category.localizedLabel(context),
                  style: AppFonts.body(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: softTint(color, radius: 20, alpha: 0.12),
                child: Text(
                  localizedDisputeStatus(
                    AppLocalizations.of(context),
                    dispute.status,
                  ),
                  style: AppFonts.body(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            [
              if (dispute.serviceName.isNotEmpty) dispute.serviceName,
              if (dispute.createdAt != null)
                AppLocalizations.of(context).disputeReportedOn(
                  DateFormat('d MMM yyyy').format(dispute.createdAt!),
                ),
            ].join(' · '),
            style: AppFonts.body(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
          if (dispute.isActive && dispute.slaDueAt != null) ...[
            const SizedBox(height: 10),
            Text(
              AppLocalizations.of(context).uiSupportRespondBy(
                DateFormat("d MMM 'at' h:mm a").format(dispute.slaDueAt!),
              ),
              style: AppFonts.body(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColor.primaryDark,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CommentsCard extends StatelessWidget {
  const _CommentsCard({
    required this.dispute,
    required this.controller,
    required this.sending,
    required this.onSend,
  });

  final Dispute dispute;
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.all(16),
    radius: 20,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(title: AppLocalizations.of(context).disputeUpdates),
        const SizedBox(height: 10),
        if (dispute.comments.isEmpty)
          Text(
            AppLocalizations.of(context).uiNoComments,
            style: AppFonts.body(color: AppColor.textSecondary),
          ),
        for (final DisputeComment comment in dispute.comments)
          Align(
            alignment: comment.mine
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              constraints: const BoxConstraints(maxWidth: 300),
              decoration: BoxDecoration(
                color: comment.mine ? AppColor.primary : AppColor.fieldFill,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!comment.mine)
                    Text(
                      comment.authorName.isEmpty
                          ? comment.authorRole
                          : comment.authorName,
                      style: AppFonts.body(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColor.primary,
                      ),
                    ),
                  Text(
                    comment.body,
                    style: AppFonts.body(
                      fontSize: 13.5,
                      color: comment.mine ? Colors.white : AppColor.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (dispute.can('comment')) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  style: AppFonts.body(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context).disputeAddComment,
                    isDense: true,
                    filled: true,
                    fillColor: AppColor.fieldFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: AppLocalizations.of(context).uiSendComment,
                onPressed: sending ? null : onSend,
                style: IconButton.styleFrom(backgroundColor: AppColor.primary),
                icon: sending
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded, color: Colors.white),
              ),
            ],
          ),
        ],
      ],
    ),
  );
}
