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
                          for (final Dispute dispute in model.disputes)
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
      icon: ticket.category.icon,
      title: ticket.subject,
      subtitle: [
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
