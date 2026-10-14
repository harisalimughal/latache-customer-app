import 'package:flutter/material.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';

/// The pieces the three booking screens share — the date and time step, the
/// cost estimate and the confirmation — so they read as one flow rather than
/// three separate pages: the same terracotta banner, the same serif headings,
/// the same rounded cards.

/// The banner every booking step opens with: a back button, the step's title in
/// the display serif, three progress pills, and — when a step has something to
/// hang under the title, like who is being booked — [child].
class BookingHero extends StatelessWidget {
  const BookingHero({
    super.key,
    required this.title,
    required this.step,
    this.steps = 4,
    this.child,
    this.showBack = true,
  });

  final String title;

  /// Which step this is (1-based), drawn as progress pills out of [steps].
  final int step;
  final int steps;

  /// Under the title, inside the banner.
  final Widget? child;

  /// Off on the last step, where there is no going back into the form.
  final bool showBack;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      gradient: AppColor.primaryGradient,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      boxShadow: [
        BoxShadow(
          color: Color(0x3D7A331F),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: Stack(
        children: [
          Positioned(
            top: -90,
            right: -60,
            child: SoftGlow(
              size: 250,
              color: AppColor.sand.withValues(alpha: 0.30),
            ),
          ),
          Positioned(
            bottom: -110,
            left: -80,
            child: SoftGlow(
              size: 240,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: MaxWidthBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        if (showBack) ...[
                          Semantics(
                            button: true,
                            label: MaterialLocalizations.of(context)
                                .backButtonTooltip,
                            child: GestureDetector(
                              onTap: () => Navigator.of(context).maybePop(),
                              behavior: HitTestBehavior.opaque,
                              child: Container(
                                height: 42,
                                width: 42,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.16),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.28),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 17,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppFonts.heading(
                              fontSize: 26,
                              height: 1.15,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        _StepPills(step: step, steps: steps),
                      ],
                    ),
                    if (child != null) ...[const SizedBox(height: 16), child!],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Three small pills, the current step's stretched and gold.
class _StepPills extends StatelessWidget {
  const _StepPills({required this.step, required this.steps});

  final int step;
  final int steps;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (int i = 1; i <= steps; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsetsDirectional.only(start: 4),
          height: 6,
          width: i == step ? 20 : 6,
          decoration: BoxDecoration(
            color: i == step
                ? AppColor.sandLight
                : Colors.white.withValues(alpha: i < step ? 0.8 : 0.32),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
    ],
  );
}

/// Who is being booked, on a frosted strip inside the banner: photo, name,
/// trade and the hourly rate.
class BookingTaskerStrip extends StatelessWidget {
  const BookingTaskerStrip({super.key, required this.tasker});

  final Tasker tasker;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.20),
          Colors.white.withValues(alpha: 0.08),
        ],
      ),
      border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
    ),
    child: Row(
      children: [
        TaskerAvatar.of(tasker, size: 48, circle: true),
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
                    tasker.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.heading(
                      fontSize: 19,
                      height: 1.15,
                      color: Colors.white,
                    ),
                  ),
                  if (tasker.showsEliteBadge) EliteBadge.of(tasker),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                tasker.profession,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.body(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.84),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tasker.rateLabel,
              maxLines: 1,
              style: AppFonts.heading(
                fontSize: 22,
                height: 1.1,
                color: AppColor.sandLight,
              ),
            ),
            Text(
              '/ hr',
              style: AppFonts.body(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Colors.white.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

/// A form section's title: the display serif, with a small gold-tinted icon
/// disc in front when the section has an icon.
class BookingSectionTitle extends StatelessWidget {
  const BookingSectionTitle(this.label, {super.key, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (icon != null) ...[
        Container(
          height: 30,
          width: 30,
          decoration: softTint(AppColor.primary, radius: 15, alpha: 0.10),
          child: Icon(icon, size: 16, color: AppColor.primary),
        ),
        const SizedBox(width: 10),
      ],
      Flexible(
        child: Text(
          label,
          style: AppFonts.heading(
            fontSize: 21,
            height: 1.15,
            color: AppColor.textPrimary,
          ),
        ),
      ),
    ],
  );
}
