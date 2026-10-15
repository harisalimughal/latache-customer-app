import 'package:flutter/material.dart';
import 'package:latache/Home/widgets/booking_widgets.dart';
import 'package:latache/Support/view/support_screen.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';

/// The in-app user guide: how a customer signs up, finds a tasker, books,
/// pays, follows the job and gets help — one expandable card per topic.
///
/// Every word of it lives in the language files (`manualS…` keys), so it reads
/// in whichever language the customer has chosen. A topic's steps are one
/// string with a line per step, which keeps a translator's work to a handful
/// of strings per topic; the last topic is question-and-answer pairs
/// separated by `||`.
class UserManualScreen extends StatefulWidget {
  const UserManualScreen({super.key});

  @override
  State<UserManualScreen> createState() => _UserManualScreenState();
}

class _UserManualScreenState extends State<UserManualScreen> {
  /// The topics that are open. The first starts open, so the page is never a
  /// column of closed doors.
  final Set<int> _open = {0};

  void _toggle(int index) => setState(() {
    if (!_open.remove(index)) _open.add(index);
  });

  /// Topics in reading order: the order a customer meets them in.
  List<_Topic> _topics(AppLocalizations t) => [
    _Topic(
      Icons.person_add_alt_1_rounded,
      t.manualS1Title,
      t.manualS1Summary,
      t.manualS1Steps,
      t.manualS1Tip,
    ),
    _Topic(
      Icons.search_rounded,
      t.manualS2Title,
      t.manualS2Summary,
      t.manualS2Steps,
      t.manualS2Tip,
    ),
    _Topic(
      Icons.place_rounded,
      t.manualS3Title,
      t.manualS3Summary,
      t.manualS3Steps,
      t.manualS3Tip,
    ),
    _Topic(
      Icons.event_available_rounded,
      t.manualS4Title,
      t.manualS4Summary,
      t.manualS4Steps,
      t.manualS4Tip,
    ),
    _Topic(
      Icons.forward_to_inbox_rounded,
      t.manualS5Title,
      t.manualS5Summary,
      t.manualS5Steps,
      t.manualS5Tip,
    ),
    _Topic(
      Icons.handyman_rounded,
      t.manualS6Title,
      t.manualS6Summary,
      t.manualS6Steps,
      t.manualS6Tip,
    ),
    _Topic(
      Icons.account_balance_wallet_rounded,
      t.manualS7Title,
      t.manualS7Summary,
      t.manualS7Steps,
      t.manualS7Tip,
    ),
    _Topic(
      Icons.assignment_rounded,
      t.manualS8Title,
      t.manualS8Summary,
      t.manualS8Steps,
      t.manualS8Tip,
    ),
    _Topic(
      Icons.chat_bubble_rounded,
      t.manualS9Title,
      t.manualS9Summary,
      t.manualS9Steps,
      t.manualS9Tip,
    ),
    _Topic(
      Icons.star_rounded,
      t.manualS10Title,
      t.manualS10Summary,
      t.manualS10Steps,
      t.manualS10Tip,
    ),
    _Topic(
      Icons.support_agent_rounded,
      t.manualS11Title,
      t.manualS11Summary,
      t.manualS11Steps,
      t.manualS11Tip,
    ),
    _Topic(
      Icons.tune_rounded,
      t.manualS12Title,
      t.manualS12Summary,
      t.manualS12Steps,
      t.manualS12Tip,
    ),
    _Topic(
      Icons.help_rounded,
      t.manualS13Title,
      t.manualS13Summary,
      t.manualS13Steps,
      t.manualS13Tip,
      faq: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final List<_Topic> topics = _topics(text);

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BookingHero(
            title: text.manualTitle,
            step: 0,
            steps: 0,
            child: Text(
              text.manualSubtitle,
              style: AppFonts.body(
                fontSize: 13.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.88),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
              children: [
                MaxWidthBox(
                  child: Column(
                    children: [
                      for (int i = 0; i < topics.length; i++)
                        _TopicCard(
                          number: i + 1,
                          topic: topics[i],
                          open: _open.contains(i),
                          onToggle: () => _toggle(i),
                        ),
                      const SizedBox(height: 8),
                      _HelpCard(
                        onTap: () => pushScreen(
                          context,
                          withNavBar: true,
                          screen: const SupportScreen(),
                        ),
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

/// One topic of the guide, as its translated strings.
class _Topic {
  const _Topic(
    this.icon,
    this.title,
    this.summary,
    this.steps,
    this.tip, {
    this.faq = false,
  });

  final IconData icon;
  final String title;
  final String summary;

  /// One step per line; `question || answer` per line when [faq].
  final String steps;
  final String tip;
  final bool faq;

  List<String> get lines => steps
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
}

/// The disc colours, cycled down the page so the topics read as a set.
const List<LinearGradient> _discs = [
  LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColor.primary, AppColor.primaryLight],
  ),
  LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFC98A3E), AppColor.sand],
  ),
  LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColor.primaryDark, AppColor.primary],
  ),
];

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.number,
    required this.topic,
    required this.open,
    required this.onToggle,
  });

  final int number;
  final _Topic topic;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final LinearGradient disc = _discs[(number - 1) % _discs.length];
    final AppLocalizations text = AppLocalizations.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: open ? AppColor.primary.withValues(alpha: 0.35) : kCardBorder,
        ),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: open,
            label: topic.title,
            child: GestureDetector(
              onTap: onToggle,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      height: 48,
                      width: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: disc,
                        boxShadow: [
                          BoxShadow(
                            color: disc.colors.first.withValues(alpha: 0.28),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(topic.icon, size: 23, color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            topic.title,
                            style: AppFonts.heading(
                              fontSize: 19,
                              height: 1.2,
                              color: AppColor.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            topic.summary,
                            style: AppFonts.body(
                              fontSize: 12.5,
                              height: 1.35,
                              color: AppColor.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedRotation(
                      turns: open ? 0.5 : 0,
                      duration: const Duration(milliseconds: 220),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 26,
                        color: AppColor.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Divider(height: 1, color: kCardBorder),
                        const SizedBox(height: 14),
                        if (topic.faq)
                          for (final String line in topic.lines)
                            _Question(line: line)
                        else
                          for (int i = 0; i < topic.lines.length; i++)
                            _Step(number: i + 1, text: topic.lines[i]),
                        if (topic.tip.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          _TipBox(label: text.manualTipLabel, tip: topic.tip),
                        ],
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// A numbered step: a small terracotta disc with its number, then the words.
class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 26,
          width: 26,
          alignment: Alignment.center,
          decoration: softTint(AppColor.primary, radius: 13, alpha: 0.10),
          child: Text(
            '$number',
            style: AppFonts.body(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppColor.primary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              text,
              style: AppFonts.body(
                fontSize: 14,
                height: 1.55,
                fontWeight: FontWeight.w500,
                color: AppColor.textPrimary,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// A question and its answer, split from one `question || answer` line.
class _Question extends StatelessWidget {
  const _Question({required this.line});

  final String line;

  @override
  Widget build(BuildContext context) {
    final int split = line.indexOf('||');
    final String question = split < 0 ? line : line.substring(0, split).trim();
    final String answer = split < 0 ? '' : line.substring(split + 2).trim();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 26,
            width: 26,
            decoration: softTint(AppColor.primary, radius: 13, alpha: 0.10),
            child: const Icon(
              Icons.question_mark_rounded,
              size: 15,
              color: AppColor.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question,
                  style: AppFonts.body(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w800,
                    color: AppColor.primaryDark,
                  ),
                ),
                if (answer.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    answer,
                    style: AppFonts.body(
                      fontSize: 13.5,
                      height: 1.5,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A gold-tinted callout at the foot of a topic.
class _TipBox extends StatelessWidget {
  const _TipBox({required this.label, required this.tip});

  final String label;
  final String tip;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: AppColor.sand.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColor.sand.withValues(alpha: 0.45)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.lightbulb_outline_rounded,
          size: 20,
          color: Color(0xFF9A6B21),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label  ',
                  style: AppFonts.body(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF9A6B21),
                  ),
                ),
                TextSpan(text: tip),
              ],
            ),
            style: AppFonts.body(
              fontSize: 13,
              height: 1.5,
              fontWeight: FontWeight.w600,
              color: AppColor.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The way out of the guide: support, for what it does not cover.
class _HelpCard extends StatelessWidget {
  const _HelpCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: AppColor.primaryGradient,
        boxShadow: AppShadows.primary,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text.manualHelpTitle,
            style: AppFonts.heading(
              fontSize: 24,
              height: 1.15,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text.manualHelpBody,
            style: AppFonts.body(
              fontSize: 13.5,
              height: 1.45,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: AppColor.goldGradient,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.support_agent_rounded,
                    size: 20,
                    color: AppColor.primaryDark,
                  ),
                  const SizedBox(width: 9),
                  Flexible(
                    child: Text(
                      text.manualHelpAction,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.body(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColor.primaryDark,
                      ),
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
