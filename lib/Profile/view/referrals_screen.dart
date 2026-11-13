import 'package:latache/Utils/app_spinner.dart';
import 'package:latache/Utils/app_fonts.dart';

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Profile/model/referral.dart';
import 'package:latache/Profile/view_model/referrals_view_model.dart';
import 'package:latache/Profile/widgets/profile_widgets.dart';
import 'package:latache/Tasker/widgets/task_live_widgets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

/// Invite Friends: the customer's code, what it earns, a friend's code to use,
/// and who has joined.
class ReferralsScreen extends StatelessWidget {
  const ReferralsScreen({super.key, this.viewModel, this.onShare});

  /// For tests; the app builds its own on the shared network layer.
  final ReferralsViewModel? viewModel;

  /// For tests; the app opens the system share sheet.
  final Future<void> Function(String text)? onShare;

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<ReferralsViewModel>(
        create: (_) => viewModel ?? ReferralsViewModel(),
        child: _ReferralsBody(onShare: onShare),
      );
}

class _ReferralsBody extends StatefulWidget {
  const _ReferralsBody({this.onShare});

  final Future<void> Function(String text)? onShare;

  @override
  State<_ReferralsBody> createState() => _ReferralsBodyState();
}

class _ReferralsBodyState extends State<_ReferralsBody> {
  final TextEditingController _code = TextEditingController();
  late final ReferralsViewModel _model;

  @override
  void initState() {
    super.initState();
    _model = context.read<ReferralsViewModel>();
    _model.onError = (String m) => _toast(m, error: true);
    _model.onSuccess = (String m) => _toast(m);
    // After the first frame: loading notifies, which is not allowed while the
    // tree is still being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _model.load();
    });
  }

  @override
  void dispose() {
    _model.onError = null;
    _model.onSuccess = null;
    _code.dispose();
    super.dispose();
  }

  void _toast(String message, {bool error = false}) {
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
  }

  Future<void> _copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    _toast(AppLocalizations.of(context).referralCopied);
  }

  Future<void> _share(ReferralOverview overview) async {
    final String message = AppLocalizations.of(context)
        .referralShareText(overview.code);
    if (widget.onShare != null) {
      await widget.onShare!(message);
      return;
    }
    await SharePlus.instance.share(ShareParams(text: message));
  }

  Future<void> _claim() async {
    FocusScope.of(context).unfocus();
    if (await _model.claim(_code.text) && mounted) _code.clear();
  }

  @override
  Widget build(BuildContext context) {
    final ReferralsViewModel model = context.watch<ReferralsViewModel>();
    final AppLocalizations text = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColor.page,
      body: Column(
        children: [
          BrandTopBar(title: text.referralTitle),
          Expanded(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: model.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [MaxWidthBox(child: _content(context, model, text))],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(
    BuildContext context,
    ReferralsViewModel model,
    AppLocalizations text,
  ) {
    final ReferralOverview? overview = model.overview;
    if (overview == null) {
      if (model.failed) {
        return Column(
          children: [
            EmptyStateBox(
              icon: Icons.cloud_off_rounded,
              message: text.errCouldNotLoadReferrals,
            ),
            OutlineAction(
              label: text.actionRetry,
              icon: Icons.refresh_rounded,
              onTap: model.load,
            ),
          ],
        );
      }
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: AppSpinner(color: AppColor.primary),
        ),
      );
    }
    if (!overview.enabled) {
      return EmptyStateBox(
        icon: Icons.card_giftcard_rounded,
        message: text.referralDisabled,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CodeCard(
          overview: overview,
          onCopy: () => _copy(overview.code),
          onShare: () => _share(overview),
        ),
        const SizedBox(height: 16),
        _Stats(overview: overview),
        const SizedBox(height: 22),
        _claimSection(model, overview, text),
        if (model.invites.isNotEmpty) ...[
          const SizedBox(height: 24),
          GroupLabel(text.referralInvitesGroup),
          for (final ReferralInvite invite in model.invites)
            _InviteRow(invite: invite),
        ],
        if (model.rewards.isNotEmpty) ...[
          const SizedBox(height: 24),
          GroupLabel(text.referralRewardsGroup),
          for (final ReferralReward reward in model.rewards)
            _RewardRow(reward: reward),
        ],
        if ((model.leaderboard ?? const []).isNotEmpty) ...[
          const SizedBox(height: 24),
          GroupLabel(text.referralLeaderboardGroup),
          for (final LeaderboardEntry entry in model.leaderboard!)
            _LeaderboardRow(entry: entry),
        ],
        if (model.invites.isEmpty && model.rewards.isEmpty) ...[
          const SizedBox(height: 22),
          EmptyStateBox(
            icon: Icons.group_add_outlined,
            message: text.referralNoInvites,
          ),
        ],
      ],
    );
  }

  Widget _claimSection(
    ReferralsViewModel model,
    ReferralOverview overview,
    AppLocalizations text,
  ) {
    final ReceivedReferral? received = overview.received;
    if (received != null) {
      return SoftCard(
        padding: const EdgeInsets.all(16),
        radius: 18,
        child: Row(
          children: [
            Icon(
              Icons.favorite_rounded,
              color: AppColor.primary,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                received.referrerName.isEmpty
                    ? text.referralInvitedByFriend
                    : text.referralInvitedBy(received.referrerName),
                style: AppFonts.body(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColor.textPrimary,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return SoftCard(
      padding: const EdgeInsets.all(16),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text.referralHaveCode,
            style: AppFonts.body(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColor.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            text.referralHaveCodeBody,
            style: AppFonts.body(
              fontSize: 12.5,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _code,
            hintText: text.referralCodeHint,
            icon: Icons.card_giftcard_rounded,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            onChanged: (_) => model.clearClaimError(),
            onFieldSubmitted: (_) => _claim(),
          ),
          if (model.claimError.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              model.claimError,
              style: AppFonts.body(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColor.danger,
              ),
            ),
          ],
          const SizedBox(height: 12),
          PrimaryButton(
            label: text.referralApply,
            icon: Icons.check_rounded,
            height: 48,
            loading: model.claiming,
            onPressed: _claim,
          ),
        ],
      ),
    );
  }
}

/// The code itself, large, with the two things anyone does with it.
class _CodeCard extends StatelessWidget {
  const _CodeCard({
    required this.overview,
    required this.onCopy,
    required this.onShare,
  });

  final ReferralOverview overview;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final ReferralPolicy policy = overview.policy;
    final Currency currency = policy.currency;
    final List<String> lines = [
      if (policy.friendDiscountPercent > 0)
        text.referralFriendGets(_percent(policy.friendDiscountPercent)),
      if (policy.referrerBonus > 0)
        text.referralYouGet(
          currency.formatExact(policy.referrerBonus),
          currency.formatExact(policy.minimumBookingAmount),
        ),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColor.primaryGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppShadows.primary,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text.referralHeroTitle,
            style: AppFonts.heading(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          for (final String line in lines) ...[
            const SizedBox(height: 6),
            Text(
              line,
              style: AppFonts.body(
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text.referralYourCode.toUpperCase(),
                  style: AppFonts.body(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  overview.code,
                  textDirection: ui.TextDirection.ltr,
                  style: AppFonts.body(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _LightButton(
                  icon: Icons.copy_rounded,
                  label: text.referralCopy,
                  onTap: onCopy,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _LightButton(
                  icon: Icons.ios_share_rounded,
                  label: text.referralShare,
                  onTap: onShare,
                  filled: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// "10" not "10.0", but "7.5" stays.
  static String _percent(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toString();
}

class _LightButton extends StatelessWidget {
  const _LightButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? AppColor.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: filled ? AppColor.primary : Colors.white),
          const SizedBox(width: 7),
          Text(
            label,
            style: AppFonts.body(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: filled ? AppColor.primary : Colors.white,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Stats extends StatelessWidget {
  const _Stats({required this.overview});

  final ReferralOverview overview;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: _Stat(
            value: '${overview.invitedCount}',
            label: text.referralStatInvited,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Stat(
            value: '${overview.qualifiedCount}',
            label: text.referralStatJoined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Stat(
            value: overview.currency.formatExact(overview.netRewards),
            label: text.referralStatEarned,
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
    radius: 16,
    child: Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            textDirection: ui.TextDirection.ltr,
            style: AppFonts.body(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColor.primary,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: AppFonts.body(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColor.textSecondary,
          ),
        ),
      ],
    ),
  );
}

String _date(BuildContext context, DateTime? at) => at == null
    ? ''
    : DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(at);

class _InviteRow extends StatelessWidget {
  const _InviteRow({required this.invite});

  final ReferralInvite invite;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final (String label, Color color) = switch (invite.status) {
      ReferralStatus.claimed => (
        text.referralStatusClaimed,
        AppColor.textSecondary,
      ),
      ReferralStatus.qualified => (
        text.referralStatusQualified,
        AppColor.success,
      ),
      ReferralStatus.rewarded => (
        text.referralStatusRewarded,
        AppColor.success,
      ),
      ReferralStatus.expired => (
        text.referralStatusExpired,
        AppColor.textSecondary,
      ),
      ReferralStatus.revoked => (text.referralStatusRevoked, AppColor.danger),
    };
    return _Row(
      title: invite.friendName.isEmpty
          ? text.referralFriend
          : invite.friendName,
      subtitle: _date(context, invite.createdAt),
      trailing: label,
      trailingColor: color,
      icon: Icons.person_outline_rounded,
    );
  }
}

class _RewardRow extends StatelessWidget {
  const _RewardRow({required this.reward});

  final ReferralReward reward;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final (String label, Color color) = switch (reward.status) {
      RewardStatus.pending => (
        text.referralRewardPending,
        AppColor.pending,
      ),
      RewardStatus.settled => (text.referralRewardSettled, AppColor.success),
      RewardStatus.reversed => (text.referralRewardReversed, AppColor.danger),
      RewardStatus.cancelled => (
        text.referralRewardCancelled,
        AppColor.textSecondary,
      ),
    };
    return _Row(
      title: reward.isDiscount
          ? text.referralRewardDiscount
          : text.referralRewardCredit,
      subtitle:
          reward.status == RewardStatus.pending && reward.availableAt != null
          ? text.referralClearsOn(_date(context, reward.availableAt))
          : _date(context, reward.createdAt),
      trailing: '${reward.amount.label} · $label',
      trailingColor: color,
      icon: Icons.card_giftcard_rounded,
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  const _LeaderboardRow({required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    return _Row(
      title: entry.isMe ? '${entry.name} · ${text.referralYou}' : entry.name,
      subtitle: text.referralReferralsCount(entry.referrals),
      trailing: '#${entry.rank}',
      trailingColor: entry.isMe ? AppColor.primary : AppColor.textSecondary,
      icon: Icons.emoji_events_outlined,
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.trailingColor,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String trailing;
  final Color trailingColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 16,
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColor.primary),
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
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppFonts.body(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            trailing,
            textAlign: TextAlign.end,
            style: AppFonts.body(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: trailingColor,
            ),
          ),
        ],
      ),
    ),
  );
}
