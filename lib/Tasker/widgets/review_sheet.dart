import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';

/// Five stars, tappable. [onChanged] null makes it display-only.
class StarRatingInput extends StatelessWidget {
  const StarRatingInput({
    super.key,
    required this.rating,
    this.onChanged,
    this.size = 38,
  });

  final int rating;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (int star = 1; star <= 5; star++)
        Semantics(
          button: onChanged != null,
          selected: star <= rating,
          label: AppLocalizations.of(context).uiStarsCount(star),
          child: GestureDetector(
            onTap: onChanged == null ? null : () => onChanged!(star),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Icon(
                star <= rating
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                size: size,
                color: star <= rating
                    ? AppColor.sand
                    : AppColor.textSecondary.withValues(alpha: 0.45),
              ),
            ),
          ),
        ),
    ],
  );
}

/// Rate a finished job. Resolves to `(rating, comment)`, or null when closed.
class ReviewSheet extends StatefulWidget {
  const ReviewSheet({
    super.key,
    required this.taskerName,
    this.initialRating = 0,
    this.initialComment = '',
  });

  final String taskerName;
  final int initialRating;
  final String initialComment;

  static Future<({int rating, String comment})?> show(
    BuildContext context, {
    required String taskerName,
    int initialRating = 0,
    String initialComment = '',
  }) => showModalBottomSheet<({int rating, String comment})>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ReviewSheet(
      taskerName: taskerName,
      initialRating: initialRating,
      initialComment: initialComment,
    ),
  );

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
  /// The four aspects the tasker is rated on, each one to five stars. A review
  /// being changed starts with every aspect at its overall rating.
  late final List<int> _aspects = List<int>.filled(4, widget.initialRating);

  bool get _allRated => _aspects.every((s) => s > 0);

  /// The average of the aspects rated so far; 0 before any.
  double get _average {
    final List<int> given = [for (final int s in _aspects) if (s > 0) s];
    return given.isEmpty ? 0 : given.reduce((a, b) => a + b) / given.length;
  }

  /// The one overall rating the server takes: the aspects' average, rounded.
  int get _rating => _average == 0 ? 0 : _average.round().clamp(1, 5);

  static List<String> _aspectNames(AppLocalizations text) => [
    text.rateAspectService,
    text.rateAspectCommunication,
    text.rateAspectBehaviour,
    text.rateAspectRate,
  ];

  Widget _heading(String text) => Text(
    text.toUpperCase(),
    textAlign: TextAlign.center,
    style: AppFonts.body(
      fontSize: 13,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.2,
      color: AppColor.primary,
    ),
  );
  late final TextEditingController _comment = TextEditingController(
    text: widget.initialComment,
  );

  /// The word for each star count, 1–5; index 0 is "nothing chosen yet".
  static List<String> _words(AppLocalizations text) => <String>[
    '',
    text.uiRatingPoor,
    text.uiRatingCouldBeBetter,
    text.uiRatingGood,
    text.uiRatingGreat,
    text.uiRatingExcellent,
  ];

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColor.surface,
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: MaxWidthBox(
          child: SingleChildScrollView(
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
                const SizedBox(height: 18),
                Text(
                  AppLocalizations.of(context)
                      .uiHowDidNameDo(widget.taskerName),
                  textAlign: TextAlign.center,
                  style: AppFonts.body(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context).uiReviewHelps(widget.taskerName),
                  textAlign: TextAlign.center,
                  style: AppFonts.body(
                    fontSize: 12.5,
                    color: AppColor.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                _heading(AppLocalizations.of(context).rateThisTasker),
                const SizedBox(height: 10),
                for (int i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _aspectNames(AppLocalizations.of(context))[i],
                            style: AppFonts.body(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColor.textPrimary,
                            ),
                          ),
                        ),
                        StarRatingInput(
                          rating: _aspects[i],
                          size: 28,
                          onChanged: (value) =>
                              setState(() => _aspects[i] = value),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                // The overall score, as it will be sent.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _average == 0
                      ? Text(
                          AppLocalizations.of(context).rateTapEachHint,
                          key: const ValueKey('hint'),
                          textAlign: TextAlign.center,
                          style: AppFonts.body(
                            fontSize: 12.5,
                            color: AppColor.textSecondary,
                          ),
                        )
                      : Container(
                          key: const ValueKey('overall'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.blush,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.star_rounded,
                                size: 20,
                                color: AppColor.sand,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _average.toStringAsFixed(1),
                                style: AppFonts.body(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColor.primaryDark,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _words(AppLocalizations.of(context))[_rating],
                                style: AppFonts.body(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 18),
                _heading(AppLocalizations.of(context).rateGiveReview),
                const SizedBox(height: 10),
                const SizedBox(height: 14),
                TextField(
                  controller: _comment,
                  maxLines: 4,
                  maxLength: 2000,
                  textCapitalization: TextCapitalization.sentences,
                  style: AppFonts.body(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context).taskReviewHint,
                    hintStyle: AppFonts.body(color: AppColor.textSecondary),
                    filled: true,
                    fillColor: AppColor.fieldFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: AppColor.fieldBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: AppColor.fieldBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                PrimaryButton(
                  label: widget.initialRating == 0
                      ? AppLocalizations.of(context).uiSubmitReview
                      : AppLocalizations.of(context).uiUpdateReview,
                  icon: Icons.rate_review_outlined,
                  height: 50,
                  onPressed: !_allRated
                      ? null
                      : () => Navigator.of(
                          context,
                        ).pop((rating: _rating, comment: _comment.text.trim())),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
