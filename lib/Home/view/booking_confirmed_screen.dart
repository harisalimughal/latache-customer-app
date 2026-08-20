import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Home/model/booking_confirmation.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Messages/widgets/tasker_chat_sheet.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:provider/provider.dart';

/// Position of the Tasks tab in the dashboard's nav bar.
const int _tasksTabIndex = 1;

/// The end of the booking flow: the receipt, and the two things the user is
/// likely to want next — following the job, or messaging the tasker.
///
/// The receipt arrives from the payment step, so there is nothing to fetch and
/// no view model — the shared [HomeViewModel] is only read to switch tabs.
class BookingConfirmedScreen extends StatelessWidget {
  const BookingConfirmedScreen({super.key, required this.confirmation});

  final BookingConfirmation confirmation;

  /// Tracking lives on the Tasks tab, so this hands off there rather than
  /// pushing a third copy of the same task inside Home.
  void _trackTask(BuildContext context) {
    Navigator.of(context).maybePop();
    context.read<HomeViewModel>().goToTab(_tasksTabIndex);
  }

  void _messageTasker(BuildContext context) => TaskerChatSheet.show(
    context,
    tasker: confirmation.draft.tasker,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          const BrandTopBar(title: 'Booking Confirmed', notificationCount: 3),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              children: [
                MaxWidthBox(
                  child: Column(
                    children: [
                      const _SuccessMark(),
                      const SizedBox(height: 22),
                      Text(
                        'Booking Confirmed!',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.manrope(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          color: AppColor.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your task has been successfully booked',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.manrope(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColor.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _ReceiptCard(confirmation: confirmation),
                      const SizedBox(height: 24),
                      _ConfirmButton(
                        label: 'Track Task',
                        filled: true,
                        onTap: () => _trackTask(context),
                      ),
                      const SizedBox(height: 12),
                      _ConfirmButton(
                        label: 'Message Tasker',
                        filled: false,
                        onTap: () => _messageTasker(context),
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

/// The green tick, ringed in white so it lifts off the cream page. Green is
/// deliberately the only non-brand colour in the flow — it marks the one
/// moment that is finished rather than in progress.
class _SuccessMark extends StatelessWidget {
  const _SuccessMark();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      height: 118,
      width: 118,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColor.success.withValues(alpha: 0.22),
            blurRadius: 26,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Icon(
        Icons.check_circle_outline_rounded,
        size: 78,
        color: Color(0xFF3BB54A),
      ),
    ),
  );
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.confirmation});

  final BookingConfirmation confirmation;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.all(18),
    radius: 20,
    child: Column(
      children: [
        Text(
          'Task ID',
          style: GoogleFonts.manrope(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColor.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            confirmation.taskId,
            maxLines: 1,
            style: GoogleFonts.manrope(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: AppColor.primary,
            ),
          ),
        ),
        const Divider(height: 26, color: kCardBorder),
        Row(
          children: [
            TaskerAvatar.of(confirmation.draft.tasker, size: 50, circle: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        confirmation.draft.tasker.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: AppColor.textPrimary,
                        ),
                      ),
                      if (confirmation.draft.tasker.isElite)
                        const EliteBadge(),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    confirmation.draft.tasker.profession,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 26, color: kCardBorder),
        _ReceiptRow(
          icon: Icons.calendar_today_rounded,
          label: 'Date & Time',
          value: confirmation.draft.formattedDateTime,
        ),
        _ReceiptRow(
          icon: Icons.place_outlined,
          label: 'Location',
          value: confirmation.draft.address,
        ),
        _ReceiptRow(
          icon: Icons.person_outline_rounded,
          label: 'Service',
          value: confirmation.draft.serviceName,
        ),
        _ReceiptRow(
          icon: Icons.attach_money_rounded,
          label: 'Total Cost',
          value: '\$${confirmation.totalPaid.toStringAsFixed(2)}',
          last: true,
        ),
      ],
    ),
  );
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.icon,
    required this.label,
    required this.value,
    this.last = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 17, color: AppColor.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColor.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  height: 1.35,
                  fontWeight: FontWeight.w800,
                  color: AppColor.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 54,
      width: double.infinity,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: filled ? AppColor.primary : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.primary, width: 1.3),
        boxShadow: filled ? AppShadows.primary : null,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.manrope(
          fontSize: 15.5,
          fontWeight: FontWeight.w800,
          color: filled ? Colors.white : AppColor.primary,
        ),
      ),
    ),
  );
}
