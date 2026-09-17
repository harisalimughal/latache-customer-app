import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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

  @override
  void initState() {
    super.initState();
    context.read<DisputeViewModel>().onMessage = (message, {bool error = false}) {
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
    super.dispose();
  }

  Future<void> _sendComment(DisputeViewModel model) async {
    if (await model.comment(_comment.text)) _comment.clear();
  }

  Future<void> _addEvidence(DisputeViewModel model) async {
    final ImageSource? source = await PhotoSourceSheet.show(
      context,
      title: 'Add evidence',
      subtitle: 'Photos that show support what happened.',
      libraryLabel: 'Choose photos',
    );
    if (source == null || !mounted) return;
    try {
      await model.addEvidence(await widget.pickPhotos(source, 5));
    } catch (_) {
      model.onMessage?.call(
        'Latache could not open your photos. Check its access in Settings.',
        error: true,
      );
    }
  }

  Future<void> _withdraw(DisputeViewModel model) async {
    final bool sure = await showConfirmDialog(
      context,
      title: 'Withdraw this dispute?',
      message:
          'Support stops looking into it, and the payment hold on the booking '
          'is released.',
      confirmLabel: 'Withdraw',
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
          'Appeal the decision',
          style: GoogleFonts.manrope(fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: reason,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Why should the decision be reviewed again?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(reason.text.trim()),
            child: const Text('Send appeal'),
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
          const BrandTopBar(title: 'Dispute'),
          Expanded(
            child: dispute == null
                ? Center(
                    child: model.loadError.isEmpty
                        ? const CircularProgressIndicator(color: AppColor.primary)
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
          title: 'Proposed resolution: ${proposal.typeLabel}',
          message: [
            if (proposal.refundAmount != null && proposal.refundAmount! > 0)
              'Refund of ${proposal.currency.formatExact(proposal.refundAmount!)}',
            if (proposal.summary.isNotEmpty) proposal.summary,
            if (proposal.responseDueAt != null)
              'Please respond by ${DateFormat("d MMM 'at' h:mm a").format(proposal.responseDueAt!)}.',
          ].join('\n'),
          children: [
            if (dispute.can('accept_proposal'))
              Row(
                children: [
                  Expanded(
                    child: OutlineAction(
                      label: 'Decline',
                      icon: Icons.close_rounded,
                      color: AppColor.textSecondary,
                      loading: model.isBusy(DisputeAction.reject),
                      onTap: () => model.respondToProposal(accept: false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Accept',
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
                    ? 'You accepted this resolution.'
                    : 'You declined this resolution.',
                style: GoogleFonts.manrope(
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
          title: 'Decision: ${resolution.typeLabel}',
          message: [
            if (resolution.refundAmount != null && resolution.refundAmount! > 0)
              'Refund of ${resolution.currency.formatExact(resolution.refundAmount!)}',
            if (resolution.summary.isNotEmpty) resolution.summary,
          ].join('\n'),
          children: [
            if (dispute.can('appeal'))
              OutlineAction(
                label: 'Appeal decision',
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
          title: 'Support needs more evidence',
          message: [
            request.message,
            if (request.dueAt != null)
              'Due ${DateFormat("d MMM 'at' h:mm a").format(request.dueAt!)}',
          ].join('\n'),
          children: [
            PrimaryButton(
              label: 'Add photos',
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
            const SectionHeading(title: 'What you reported'),
            const SizedBox(height: 10),
            Text(
              dispute.description,
              style: GoogleFonts.manrope(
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
                          child: ChatPhoto(url: dispute.myEvidence[i].url).build(),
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
                    ? 'Your rating of how this was handled'
                    : 'How did we handle this?',
                style: GoogleFonts.manrope(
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
              if (_rating > 0 && _rating != dispute.satisfactionRating) ...[
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'Send rating',
                  height: 46,
                  loading: model.isBusy(DisputeAction.rate),
                  onPressed: () => model.rate(_rating),
                ),
              ],
            ],
          ),
        ),
      ],
      if (dispute.can('withdraw')) ...[
        const SizedBox(height: 18),
        OutlineAction(
          label: 'Withdraw dispute',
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
                  dispute.category.label,
                  style: GoogleFonts.manrope(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: softTint(color, radius: 20, alpha: 0.12),
                child: Text(
                  dispute.statusLabel,
                  style: GoogleFonts.manrope(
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
                'Reported ${DateFormat('d MMM yyyy').format(dispute.createdAt!)}',
            ].join(' · '),
            style: GoogleFonts.manrope(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
          if (dispute.isActive && dispute.slaDueAt != null) ...[
            const SizedBox(height: 10),
            Text(
              'Support aims to respond by '
              '${DateFormat("d MMM 'at' h:mm a").format(dispute.slaDueAt!)}.',
              style: GoogleFonts.manrope(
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
        const SectionHeading(title: 'Updates & comments'),
        const SizedBox(height: 10),
        if (dispute.comments.isEmpty)
          Text(
            'No comments yet.',
            style: GoogleFonts.manrope(color: AppColor.textSecondary),
          ),
        for (final DisputeComment comment in dispute.comments)
          Align(
            alignment: comment.mine ? Alignment.centerRight : Alignment.centerLeft,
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
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColor.primary,
                      ),
                    ),
                  Text(
                    comment.body,
                    style: GoogleFonts.manrope(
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
                  style: GoogleFonts.manrope(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Add a comment',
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
                tooltip: 'Send comment',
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
