import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Navigation/router_path.dart' as routes;
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/core/session.dart';
import 'package:provider/provider.dart';

/// The one way a guest is asked to sign in.
///
/// Every locked feature routes through [require], so the wording, the look and
/// the way back are identical wherever the user meets the wall — and so no
/// screen has to decide for itself what "signed in" means.
class SignInGate {
  const SignInGate._();

  /// Returns true when the caller may go ahead.
  ///
  /// A member always may. A guest is shown what they are being asked to sign
  /// in *for* — [reason] completes "Sign in to …" — and is sent to the login
  /// screen if they agree. Returns false either way, because signing in leaves
  /// this screen behind: the action is not resumed behind their back, it is
  /// theirs to take again once they are in.
  static Future<bool> require(
    BuildContext context, {
    required String reason,
  }) async {
    if (context.read<SessionViewModel>().isMember) return true;

    final bool? go = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => _SignInSheet(reason: reason),
    );

    if (go == true && context.mounted) {
      Navigator.of(context, rootNavigator: true).pushNamed(routes.Login);
    }
    return false;
  }
}

class _SignInSheet extends StatelessWidget {
  const _SignInSheet({required this.reason});

  /// Completes "Sign in to …" — "book this tasker", "message your tasker".
  final String reason;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: GlassContainer(
      radius: 24,
      solidity: 0.88,
      width: double.infinity,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              height: 54,
              width: 54,
              decoration: softTint(AppColor.primary, radius: 17),
              child: Icon(
                Icons.lock_outline_rounded,
                color: AppColor.primary,
                size: 26,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context).uiSignInTo(reason),
            textAlign: TextAlign.center,
            style: AppFonts.body(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: AppColor.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).uiGuestHint,
            textAlign: TextAlign.center,
            style: AppFonts.body(
              fontSize: 13.5,
              height: 1.45,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: AppLocalizations.of(context).uiSignIn,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                AppLocalizations.of(context).uiKeepBrowsing,
                style: AppFonts.body(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColor.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
