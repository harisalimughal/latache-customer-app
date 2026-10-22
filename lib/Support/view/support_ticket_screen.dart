import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/core/locale/status_labels.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Messages/widgets/chat_photo_widgets.dart';
import 'package:latache/Support/model/support_ticket.dart';
import 'package:latache/Support/view_model/support_ticket_view_model.dart';
import 'package:latache/Tasker/widgets/review_sheet.dart';
import 'package:latache/Tasker/widgets/task_live_widgets.dart';
import 'package:latache/Utils/app_dialog.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/services/support_service.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:provider/provider.dart';

/// One support request: where it stands and the conversation with support.
class SupportTicketScreen extends StatelessWidget {
  const SupportTicketScreen({
    super.key,
    required this.ticketId,
    this.support,
    this.uploads,
    this.realtime,
    this.pickPhotos = pickTaskPhotos,
  });

  final String ticketId;
  final SupportService? support;
  final UploadsService? uploads;
  final RealtimeService? realtime;
  final PhotosPicker pickPhotos;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => SupportTicketViewModel(
      ticketId: ticketId,
      support: support,
      uploads: uploads,
      realtime: realtime,
    )..init(),
    child: _TicketBody(pickPhotos: pickPhotos),
  );
}

class _TicketBody extends StatefulWidget {
  const _TicketBody({required this.pickPhotos});

  final PhotosPicker pickPhotos;

  @override
  State<_TicketBody> createState() => _TicketBodyState();
}

class _TicketBodyState extends State<_TicketBody> {
  final TextEditingController _reply = TextEditingController();
  final ScrollController _scroll = ScrollController();
  int _rating = 0;
  int _shownMessages = 0;

  @override
  void initState() {
    super.initState();
    context
        .read<SupportTicketViewModel>()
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
    _reply.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _reply.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// New messages land at the bottom; follow them there.
  void _followNewMessages(int count) {
    if (count == _shownMessages) return;
    _shownMessages = count;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(SupportTicketViewModel model) async {
    final String text = _reply.text;
    _reply.clear();
    if (!await model.send(text) && mounted && _reply.text.isEmpty) {
      _reply.text = text;
    }
  }

  Future<void> _sendPhotos(SupportTicketViewModel model) async {
    final ImageSource? source = await PhotoSourceSheet.show(
      context,
      title: AppLocalizations.of(context).uiSendScreenshots,
      subtitle: AppLocalizations.of(context).uiUpToFive,
      libraryLabel: AppLocalizations.of(context).uiChoosePhotos,
    );
    if (source == null || !mounted) return;
    try {
      final List<PickedPhoto> photos = await widget.pickPhotos(source, 5);
      if (photos.isEmpty) return;
      final String text = _reply.text;
      _reply.clear();
      await model.send(text, photos: photos);
    } catch (_) {
      model.onMessage?.call(
        AppLocalizations.of(context).uiCouldNotOpenPhotos,
        error: true,
      );
    }
  }

  Future<void> _close(SupportTicketViewModel model) async {
    final bool sure = await showConfirmDialog(
      context,
      title: AppLocalizations.of(context).supportCloseRequest,
      message: AppLocalizations.of(context).uiCloseRequestHint,
      confirmLabel: AppLocalizations.of(context).uiCloseRequest,
      icon: Icons.check_circle_outline_rounded,
    );
    if (sure) await model.close();
  }

  @override
  Widget build(BuildContext context) {
    final SupportTicketViewModel model = context
        .watch<SupportTicketViewModel>();
    final SupportTicket? ticket = model.ticket;
    _followNewMessages(model.messages.length + (model.agentTyping ? 1 : 0));

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BrandTopBar(
            // A live chat is titled as one; a ticket by its reference.
            title: ticket?.isLiveChat == true
                ? AppLocalizations.of(context).supportLiveChatTitle
                : ticket?.reference.isNotEmpty == true
                ? ticket!.reference
                : 'Support',
          ),
          Expanded(
            child: ticket == null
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
                      controller: _scroll,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                      children: [
                        MaxWidthBox(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Header(ticket: ticket),
                              const SizedBox(height: 16),
                              if (model.messages.isEmpty)
                                Text(
                                  AppLocalizations.of(context).uiNoMessages,
                                  textAlign: TextAlign.center,
                                  style: AppFonts.body(
                                    color: AppColor.textSecondary,
                                  ),
                                ),
                              for (final SupportMessage message
                                  in model.messages)
                                _Bubble(message: message),
                              if (model.agentTyping) const _AgentTyping(),
                              if (ticket.status.isFinished) ...[
                                const SizedBox(height: 8),
                                _FinishedCard(
                                  ticket: ticket,
                                  rating: _rating,
                                  onRate: (value) =>
                                      setState(() => _rating = value),
                                  model: model,
                                ),
                              ] else ...[
                                const SizedBox(height: 4),
                                Center(
                                  child: TextButton.icon(
                                    onPressed: model.isBusy(SupportAction.close)
                                        ? null
                                        : () => _close(model),
                                    icon: const Icon(
                                      Icons.check_circle_outline_rounded,
                                      size: 18,
                                    ),
                                    label: Text(
                                      AppLocalizations.of(context)
                                          .uiProblemSolved,
                                      style: AppFonts.body(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColor.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          if (ticket != null && model.canReply)
            _Composer(
              controller: _reply,
              sending: model.sending,
              onSend: () => _send(model),
              onAttach: () => _sendPhotos(model),
              onChanged: model.onInputChanged,
            ),
        ],
      ),
    );
  }
}

Color _statusColor(SupportStatus status) => switch (status) {
  SupportStatus.waiting => AppColor.danger,
  SupportStatus.resolved => AppColor.success,
  SupportStatus.closed => AppColor.textSecondary,
  _ => const Color(0xFF9A6B21),
};

/// The status chip, shared with the list rows.
class SupportStatusChip extends StatelessWidget {
  const SupportStatusChip({super.key, required this.status});

  final SupportStatus status;

  @override
  Widget build(BuildContext context) {
    final Color color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: softTint(color, radius: 20, alpha: 0.12),
      child: Text(
        status.localizedLabel(context),
        style: AppFonts.body(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.ticket});

  final SupportTicket ticket;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.all(16),
    radius: 20,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                ticket.subject,
                style: AppFonts.body(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColor.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            SupportStatusChip(status: ticket.status),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          [
            ticket.category.localizedLabel(context),
            if (ticket.bookingServiceName.isNotEmpty)
              'Booking: ${ticket.bookingServiceName}',
            if (ticket.createdAt != null)
              DateFormat('d MMM yyyy').format(ticket.createdAt!),
          ].join(' · '),
          style: AppFonts.body(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColor.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          switch (ticket.status) {
            SupportStatus.waiting => AppLocalizations.of(
              context,
            ).uiSupportWaitingReply,
            SupportStatus.resolved || SupportStatus.closed =>
              ticket.resolutionSummary.isNotEmpty
                  ? ticket.resolutionSummary
                  : AppLocalizations.of(context).uiRequestFinished,
            _ when ticket.agentName.isNotEmpty => AppLocalizations.of(
              context,
            ).uiAgentIsOnIt(ticket.agentName),
            _ => AppLocalizations.of(context).uiAgentWillReplySoon,
          },
          style: AppFonts.body(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColor.primaryDark,
          ),
        ),
      ],
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final SupportMessage message;

  @override
  Widget build(BuildContext context) {
    final bool mine = !message.fromSupport;
    final List<SupportAttachment> photos = [
      for (final SupportAttachment a in message.attachments)
        if (a.isImage && a.url.isNotEmpty) a,
    ];
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: mine ? AppColor.primary : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: mine ? null : Border.all(color: AppColor.fieldBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!mine)
              Text(
                message.senderName.isEmpty
                    ? AppLocalizations.of(context).uiLatacheSupport
                    : AppLocalizations.of(context)
                          .uiNameSupport(message.senderName),
                style: AppFonts.body(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColor.primary,
                ),
              ),
            if (message.body.isNotEmpty)
              Text(
                message.body,
                style: AppFonts.body(
                  fontSize: 13.5,
                  height: 1.4,
                  color: mine ? Colors.white : AppColor.textPrimary,
                ),
              ),
            if (photos.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (int i = 0; i < photos.length; i++)
                    GestureDetector(
                      onTap: () => ChatPhotoViewer.show(context, [
                        for (final SupportAttachment p in photos)
                          ChatPhoto(url: p.url),
                      ], i),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 90,
                          height: 90,
                          child: ChatPhoto(url: photos[i].url).build(),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 3),
            Text(
              message.pending
                  ? 'Sending…'
                  : message.createdAt == null
                  ? ''
                  : DateFormat('d MMM, h:mm a').format(message.createdAt!),
              style: AppFonts.body(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: mine
                    ? Colors.white.withValues(alpha: 0.75)
                    : AppColor.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FinishedCard extends StatelessWidget {
  const _FinishedCard({
    required this.ticket,
    required this.rating,
    required this.onRate,
    required this.model,
  });

  final SupportTicket ticket;
  final int rating;
  final ValueChanged<int> onRate;
  final SupportTicketViewModel model;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.all(16),
    radius: 20,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          ticket.feedbackScore > 0
              ? AppLocalizations.of(context).uiYourRatingOfHelp
              : AppLocalizations.of(context).uiHowDidSupportDo,
          textAlign: TextAlign.center,
          style: AppFonts.body(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColor.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: StarRatingInput(
            rating: ticket.feedbackScore > 0 ? ticket.feedbackScore : rating,
            onChanged: ticket.canRate ? onRate : null,
          ),
        ),
        if (ticket.canRate && rating > 0) ...[
          const SizedBox(height: 12),
          PrimaryButton(
            label: AppLocalizations.of(context).supportSendRating,
            height: 46,
            loading: model.isBusy(SupportAction.rate),
            onPressed: () => model.rate(rating),
          ),
        ],
        const SizedBox(height: 12),
        OutlineAction(
          label: AppLocalizations.of(context).supportReopen,
          icon: Icons.replay_rounded,
          loading: model.isBusy(SupportAction.reopen),
          onTap: model.reopen,
        ),
      ],
    ),
  );
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.sending,
    required this.onSend,
    required this.onAttach,
    this.onChanged,
  });

  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;
  final VoidCallback onAttach;

  /// Every edit — what tells the agent the customer is typing.
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => Container(
    color: Colors.white,
    padding: EdgeInsets.fromLTRB(
      10,
      8,
      10,
      8 + MediaQuery.paddingOf(context).bottom,
    ),
    child: Row(
      children: [
        IconButton(
          tooltip: AppLocalizations.of(context).msgSendPhotos,
          onPressed: sending ? null : onAttach,
          icon: const Icon(
            Icons.add_photo_alternate_outlined,
            color: AppColor.primary,
          ),
        ),
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            style: AppFonts.body(fontSize: 14),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).supportWriteToSupport,
              isDense: true,
              filled: true,
              fillColor: AppColor.fieldFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        IconButton.filled(
          tooltip: AppLocalizations.of(context).msgSend,
          onPressed: sending || controller.text.trim().isEmpty ? null : onSend,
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
  );
}

/// "Support is typing…", on the agent's side of the conversation, while they
/// write a reply on a live chat.
class _AgentTyping extends StatelessWidget {
  const _AgentTyping();

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kCardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.support_agent_rounded,
            size: 16,
            color: AppColor.primary,
          ),
          const SizedBox(width: 8),
          Text(
            AppLocalizations.of(context).supportAgentTyping,
            style: AppFonts.body(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
        ],
      ),
    ),
  );
}
