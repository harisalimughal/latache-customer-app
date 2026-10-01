import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Profile/model/app_notification.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Profile/widgets/profile_skeletons.dart';
import 'package:latache/Profile/widgets/profile_widgets.dart';
import 'package:latache/core/locale/status_labels.dart';
import 'package:latache/core/notifications/notification_router.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/relative_time.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:provider/provider.dart';

/// The feed behind the bell in every header.
///
/// Split into what has not been seen and what has: the unread group carries the
/// accent rail and the dot, so the eye lands on it before reading a word.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.router});

  /// Injected by tests; the app's own router in the app.
  final NotificationRouter? router;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    implements HomeScreenView {
  late ProfileViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    // The bell is reachable from screens that never mount the Profile tab, so
    // the feed cannot assume the tab has already loaded it.
    _provider.boot();
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  /// Opens what the notification is about — the task, the chat thread, the
  /// dispute, the wallet — and marks it read on the way.
  void _open(ProfileViewModel model, AppNotification notification) {
    model.markRead(notification);
    (widget.router ?? NotificationRouter.shared)?.open(notification);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileViewModel model = context.watch<ProfileViewModel>();
    final List<AppNotification> unread = model.unreadNotifications;
    final List<AppNotification> earlier = model.readNotifications;

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BrandTopBar(
            title: AppLocalizations.of(context).profileNotifications,
            trailing: model.unreadCount == 0
                ? null
                : _MarkAllButton(onTap: model.markAllRead),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: model.refreshNotifications,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  MaxWidthBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _CategoryBar(
                          selected: model.category,
                          onSelect: model.setCategory,
                        ),
                        const SizedBox(height: 16),
                        if (model.notificationsLoading)
                          const NotificationListSkeleton()
                        else ...[
                          if (unread.isNotEmpty) ...[
                            GroupLabel(AppLocalizations.of(context).uiGroupNew),
                            for (final AppNotification item in unread)
                              _NotificationCard(
                                notification: item,
                                onTap: () => _open(model, item),
                              ),
                            const SizedBox(height: 14),
                          ],
                          if (earlier.isNotEmpty) ...[
                            GroupLabel(
                              AppLocalizations.of(context).uiGroupEarlier,
                            ),
                            for (final AppNotification item in earlier)
                              _NotificationCard(
                                notification: item,
                                onTap: () => _open(model, item),
                              ),
                          ],
                          if (!model.hasNotifications)
                            EmptyStateBox(
                              icon: Icons.notifications_none_rounded,
                              message:
                                  model.category == NotificationCategory.all
                                  ? AppLocalizations.of(
                                      context,
                                    ).uiNothingToCatchUp
                                  : AppLocalizations.of(context)
                                        .uiNothingHereUnder(
                                          model.category.localizedLabel(
                                            context,
                                          ),
                                        ),
                            ),
                          if (model.hasMoreNotifications)
                            _LoadMoreButton(
                              loading: model.loadingMoreNotifications,
                              onTap: model.loadMoreNotifications,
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

class _MarkAllButton extends StatelessWidget {
  const _MarkAllButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        AppLocalizations.of(context).uiMarkAllRead,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppColor.primary,
        ),
      ),
    ),
  );
}

/// One notification. Unread ones wear the terracotta rail and the dot; read
/// ones drop both and sit back on the page.
class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool unread = !notification.read;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: unread ? Colors.white : AppColor.fieldFill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kCardBorder),
          boxShadow: unread ? AppShadows.card : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            // The rail is a border rather than a sibling column: a border
            // takes its height from the content beside it, where a stretched
            // child would have no height of its own to offer.
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  width: 4,
                  color: unread ? AppColor.primary : Colors.transparent,
                ),
              ),
            ),
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: notification.kind.color.withValues(alpha: 0.13),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    notification.kind.icon,
                    size: 20,
                    color: notification.kind.color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: GoogleFonts.manrope(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                                letterSpacing: -0.2,
                                color: AppColor.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Flexible so the age keeps its place at a large
                          // text scale and the title wraps instead.
                          Flexible(
                            child: Text(
                              relativeTime(notification.createdAt),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.manrope(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColor.textSecondary,
                              ),
                            ),
                          ),
                          if (unread) ...[
                            const SizedBox(width: 8),
                            Container(
                              height: 8,
                              width: 8,
                              margin: const EdgeInsets.only(top: 5),
                              decoration: const BoxDecoration(
                                color: AppColor.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        notification.body,
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ],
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


/// The category filter above the feed. Each chip re-queries
/// `GET /api/notifications?category=…` rather than filtering what is already
/// loaded — the backend holds more rows than one page does.
class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.selected, required this.onSelect});

  final NotificationCategory selected;
  final ValueChanged<NotificationCategory> onSelect;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 38,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.zero,
      itemCount: NotificationCategory.values.length,
      separatorBuilder: (context, index) => const SizedBox(width: 8),
      itemBuilder: (context, index) {
        final NotificationCategory category =
            NotificationCategory.values[index];
        final bool isSelected = category == selected;
        return GestureDetector(
          onTap: () => onSelect(category),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: isSelected ? AppColor.primary : Colors.white,
              borderRadius: BorderRadius.circular(19),
              border: Border.all(
                color: isSelected ? AppColor.primary : AppColor.fieldBorder,
              ),
            ),
            child: Text(
              category.localizedLabel(context),
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColor.textPrimary,
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Pulls the next page of the feed in under the rows already on screen.
class _LoadMoreButton extends StatelessWidget {
  const _LoadMoreButton({required this.loading, required this.onTap});

  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Center(
      child: GestureDetector(
        onTap: loading ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColor.primary, width: 1.2),
          ),
          child: loading
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColor.primary,
                  ),
                )
              : Text(
                  AppLocalizations.of(context).uiShowMore,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColor.primary,
                  ),
                ),
        ),
      ),
    ),
  );
}
