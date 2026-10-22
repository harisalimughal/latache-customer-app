import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/core/locale/status_labels.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:latache/Disputes/model/dispute.dart';
import 'package:latache/Disputes/view/dispute_screen.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Support/model/support_ticket.dart';
import 'package:latache/Support/view/new_support_request_screen.dart';
import 'package:latache/Support/view/support_ticket_screen.dart';
import 'package:latache/Support/view_model/support_view_model.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/services/disputes_service.dart';
import 'package:latache/services/support_service.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:provider/provider.dart';

/// Help & Support: ask Latache for help, and follow every request and every
/// dispute from one place.
class SupportScreen extends StatelessWidget {
  const SupportScreen({
    super.key,
    this.support,
    this.disputes,
    this.uploads,
    this.realtime,
    this.pickPhotos = pickTaskPhotos,
  });

  final SupportService? support;
  final DisputesService? disputes;
  final UploadsService? uploads;
  final RealtimeService? realtime;
  final PhotosPicker pickPhotos;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => SupportViewModel(
      support: support,
      disputes: disputes,
      realtime: realtime,
    )..init(),
    child: _SupportBody(screen: this),
  );
}

class _SupportBody extends StatelessWidget {
  const _SupportBody({required this.screen});

  final SupportScreen screen;

  Future<void> _push(BuildContext context, Widget page) async {
    final SupportViewModel model = context.read<SupportViewModel>();
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
    await model.load();
  }

  /// Back into the live chat that is still going, or a new one: the first
  /// message is asked for in a sheet, and the chat opens once it is sent.
  Future<void> _openLiveChat(BuildContext context) async {
    final SupportViewModel model = context.read<SupportViewModel>();
    final SupportTicket? ongoing = model.activeLiveChat;
    if (ongoing != null) {
      await _push(context, _conversation(ongoing.id));
      return;
    }
    final SupportTicket? started = await showModalBottomSheet<SupportTicket>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeNotifierProvider<SupportViewModel>.value(
        value: model,
        child: const _StartLiveChatSheet(),
      ),
    );
    if (started == null || !context.mounted) return;
    await _push(context, _conversation(started.id));
  }

  Widget _conversation(String ticketId) => SupportTicketScreen(
    ticketId: ticketId,
    support: screen.support,
    uploads: screen.uploads,
    realtime: screen.realtime,
    pickPhotos: screen.pickPhotos,
  );

  @override
  Widget build(BuildContext context) {
    final SupportViewModel model = context.watch<SupportViewModel>();
    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BrandTopBar(title: AppLocalizations.of(context).supportTitle),
          Expanded(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: model.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                children: [
                  MaxWidthBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PageHeading(
                          title: AppLocalizations.of(context)
                              .supportHowCanWeHelp,
                          subtitle: AppLocalizations.of(context).uiSupportIntro,
                        ),
                        const SizedBox(height: 16),
                        _LiveChatCard(
                          enabled: model.liveChatEnabled,
                          ongoing: model.activeLiveChat != null,
                          onTap: () => _openLiveChat(context),
                        ),
                        const SizedBox(height: 12),
                        PrimaryButton(
                          label: AppLocalizations.of(context).supportContact,
                          icon: Icons.support_agent_rounded,
                          onPressed: () => _push(
                            context,
                            NewSupportRequestScreen(
                              support: screen.support,
                              uploads: screen.uploads,
                              realtime: screen.realtime,
                              pickPhotos: screen.pickPhotos,
                            ),
                          ),
                        ),
                        const SizedBox(height: 26),
                        SectionHeading(
                          title: AppLocalizations.of(context)
                              .supportYourRequests,
                        ),
                        const SizedBox(height: 10),
                        if (model.loading)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColor.primary,
                              ),
                            ),
                          )
                        else if (model.loadError.isNotEmpty)
                          EmptyStateBox(
                            icon: Icons.cloud_off_rounded,
                            message: model.loadError,
                          )
                        else if (model.tickets.isEmpty)
                          EmptyStateBox(
                            icon: Icons.forum_outlined,
                            message: AppLocalizations.of(context)
                                .supportNoRequests,
                          )
                        else
                          for (final SupportTicket ticket in model.tickets)
                            _TicketRow(
                              ticket: ticket,
                              onTap: () => _push(
                                context,
                                SupportTicketScreen(
                                  ticketId: ticket.id,
                                  support: screen.support,
                                  uploads: screen.uploads,
                                  realtime: screen.realtime,
                                  pickPhotos: screen.pickPhotos,
                                ),
                              ),
                            ),
                        if (model.disputes.isNotEmpty) ...[
                          const SizedBox(height: 22),
                          SectionHeading(
                            title: AppLocalizations.of(context)
                                .supportYourDisputes,
                            subtitle: AppLocalizations.of(context)
                                .supportDisputesSubtitle,
                          ),
                          const SizedBox(height: 10),
                          _DisputeFilters(
                            selected: model.disputeFilter,
                            onSelected: model.filterDisputes,
                          ),
                          const SizedBox(height: 10),
                          if (model.visibleDisputes.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              child: Text(
                                model.disputeFilter == DisputeFilter.active
                                    ? AppLocalizations.of(context)
                                          .disputeNoneActive
                                    : AppLocalizations.of(context)
                                          .disputeNoneClosed,
                                textAlign: TextAlign.center,
                                style: AppFonts.body(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColor.textSecondary,
                                ),
                              ),
                            ),
                          for (final Dispute dispute in model.visibleDisputes)
                            _DisputeRow(
                              dispute: dispute,
                              onTap: () => _push(
                                context,
                                DisputeScreen(
                                  disputeId: dispute.id,
                                  disputes: screen.disputes,
                                  uploads: screen.uploads,
                                  pickPhotos: screen.pickPhotos,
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
        ],
      ),
    );
  }
}

class _RowCard extends StatelessWidget {
  const _RowCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        padding: const EdgeInsets.all(14),
        radius: 16,
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: softTint(AppColor.primary, radius: 11, alpha: 0.1),
              child: Icon(icon, size: 20, color: AppColor.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 14.5,
                      fontWeight: badge > 0 ? FontWeight.w900 : FontWeight.w800,
                      color: AppColor.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                trailing,
                if (badge > 0) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$badge new',
                      style: AppFonts.body(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _TicketRow extends StatelessWidget {
  const _TicketRow({required this.ticket, required this.onTap});

  final SupportTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DateTime? when = ticket.lastMessageAt ?? ticket.createdAt;
    return _RowCard(
      icon: ticket.isLiveChat ? Icons.forum_rounded : ticket.category.icon,
      title: ticket.subject,
      subtitle: [
        if (ticket.isLiveChat)
          AppLocalizations.of(context).supportLiveChatTitle,
        if (ticket.reference.isNotEmpty) ticket.reference,
        if (when != null) DateFormat('d MMM').format(when),
      ].join(' · '),
      trailing: SupportStatusChip(status: ticket.status),
      badge: ticket.unreadCount,
      onTap: onTap,
    );
  }
}

class _DisputeRow extends StatelessWidget {
  const _DisputeRow({required this.dispute, required this.onTap});

  final Dispute dispute;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = dispute.isActive
        ? AppColor.danger
        : AppColor.textSecondary;
    return _RowCard(
      icon: Icons.flag_outlined,
      title: dispute.category.localizedLabel(context),
      subtitle: [
        if (dispute.serviceName.isNotEmpty) dispute.serviceName,
        if (dispute.createdAt != null)
          DateFormat('d MMM').format(dispute.createdAt!),
      ].join(' · '),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: softTint(color, radius: 20, alpha: 0.12),
        child: Text(
          localizedDisputeStatus(AppLocalizations.of(context), dispute.status),
          style: AppFonts.body(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ),
      onTap: onTap,
    );
  }
}

/// The way into a live chat with the support team, at the top of Help &
/// Support: "Start chat", or "Continue chat" when one is still going. When an
/// admin has switched live chat off it says so, and the request form below is
/// the way to reach support instead.
class _LiveChatCard extends StatelessWidget {
  const _LiveChatCard({
    required this.enabled,
    required this.ongoing,
    required this.onTap,
  });

  final bool enabled;
  final bool ongoing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    // A chat already going can always be returned to, even if new ones are off.
    final bool open = enabled || ongoing;
    return Semantics(
      button: open,
      child: GestureDetector(
        onTap: open ? onTap : null,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: open ? AppColor.primaryGradient : null,
            color: open ? null : AppColor.fieldFill,
            borderRadius: BorderRadius.circular(22),
            border: open ? null : Border.all(color: AppColor.fieldBorder),
            boxShadow: open ? AppShadows.primary : null,
          ),
          child: Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: open
                      ? Colors.white.withValues(alpha: 0.18)
                      : AppColor.textSecondary.withValues(alpha: 0.12),
                ),
                child: Icon(
                  Icons.forum_rounded,
                  size: 23,
                  color: open ? Colors.white : AppColor.textSecondary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text.supportLiveChatTitle,
                      style: AppFonts.heading(
                        fontSize: 20,
                        height: 1.15,
                        color: open ? Colors.white : AppColor.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      open
                          ? text.supportLiveChatSubtitle
                          : text.supportLiveChatUnavailable,
                      style: AppFonts.body(
                        fontSize: 12.5,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: open
                            ? Colors.white.withValues(alpha: 0.88)
                            : AppColor.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (open) ...[
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColor.goldGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    ongoing
                        ? text.supportLiveChatContinue
                        : text.supportLiveChatStart,
                    style: AppFonts.body(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColor.primaryDark,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks for the first message, then opens the live chat with it. Closes with
/// the new chat, or with nothing if the customer backs out.
class _StartLiveChatSheet extends StatefulWidget {
  const _StartLiveChatSheet();

  @override
  State<_StartLiveChatSheet> createState() => _StartLiveChatSheetState();
}

class _StartLiveChatSheetState extends State<_StartLiveChatSheet> {
  final TextEditingController _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final SupportViewModel model = context.read<SupportViewModel>();
    final SupportTicket? ticket = await model.startLiveChat(
      _message.text,
      subject: AppLocalizations.of(context).supportLiveChatSubject,
    );
    if (ticket != null && mounted) Navigator.of(context).pop(ticket);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final SupportViewModel model = context.watch<SupportViewModel>();
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                height: 4,
                width: 42,
                decoration: BoxDecoration(
                  color: AppColor.fieldBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              text.supportLiveChatPrompt,
              style: AppFonts.heading(
                fontSize: 24,
                height: 1.15,
                color: AppColor.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              text.supportLiveChatSubtitle,
              style: AppFonts.body(fontSize: 13, color: AppColor.textSecondary),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _message,
              autofocus: true,
              minLines: 3,
              maxLines: 6,
              maxLength: 5000,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              style: AppFonts.body(fontSize: 14.5, height: 1.45),
              decoration: InputDecoration(
                hintText: text.supportLiveChatHint,
                counterText: '',
                filled: true,
                fillColor: AppColor.fieldFill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            if (model.startError.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                model.startError,
                style: AppFonts.body(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColor.danger,
                ),
              ),
            ],
            const SizedBox(height: 14),
            PrimaryButton(
              label: text.supportLiveChatStart,
              icon: Icons.forum_rounded,
              height: 52,
              borderRadius: 26,
              loading: model.startingChat,
              onPressed: _message.text.trim().isEmpty ? null : _start,
            ),
          ],
        ),
      ),
    );
  }
}

/// All / Active / Closed, over the customer's disputes.
class _DisputeFilters extends StatelessWidget {
  const _DisputeFilters({required this.selected, required this.onSelected});

  final DisputeFilter selected;
  final ValueChanged<DisputeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    String label(DisputeFilter filter) => switch (filter) {
      DisputeFilter.all => text.disputeFilterAll,
      DisputeFilter.active => text.disputeFilterActive,
      DisputeFilter.closed => text.disputeFilterClosed,
    };
    return Row(
      children: [
        for (final DisputeFilter filter in DisputeFilter.values) ...[
          Semantics(
            button: true,
            selected: filter == selected,
            child: GestureDetector(
              onTap: () => onSelected(filter),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: filter == selected ? AppColor.primary : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: filter == selected
                        ? AppColor.primary
                        : AppColor.fieldBorder,
                  ),
                ),
                child: Text(
                  label(filter),
                  style: AppFonts.body(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: filter == selected
                        ? Colors.white
                        : AppColor.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ],
    );
  }
}
