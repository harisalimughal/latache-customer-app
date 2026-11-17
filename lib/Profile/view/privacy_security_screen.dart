import 'package:latache/Utils/app_spinner.dart';
import 'package:latache/Utils/password_rules.dart';
import 'package:latache/Utils/password_strength_meter.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Profile/model/account_session.dart';
import 'package:latache/Profile/view_model/privacy_security_view_model.dart';
import 'package:latache/Profile/widgets/profile_widgets.dart';
import 'package:latache/Tasker/widgets/task_live_widgets.dart';
import 'package:latache/Utils/app_dialog.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

/// Privacy & Security: the password, and the devices signed in to the account.
///
/// [onSessionEnded] is how this screen hands back when the server has ended
/// *this* device's session — a password change signs every device out, and so
/// does "sign out everywhere". The Profile tab owns leaving an account (storage,
/// saved location, navigator), so it is the one asked to do it.
class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({
    super.key,
    required this.onSessionEnded,
    this.viewModel,
  });

  final VoidCallback onSessionEnded;

  /// For tests; the app builds its own on the shared network layer.
  final PrivacySecurityViewModel? viewModel;

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<PrivacySecurityViewModel>(
        create: (_) => viewModel ?? PrivacySecurityViewModel(),
        child: _PrivacyBody(onSessionEnded: onSessionEnded),
      );
}

class _PrivacyBody extends StatefulWidget {
  const _PrivacyBody({required this.onSessionEnded});

  final VoidCallback onSessionEnded;

  @override
  State<_PrivacyBody> createState() => _PrivacyBodyState();
}

class _PrivacyBodyState extends State<_PrivacyBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _current = TextEditingController();
  final TextEditingController _new = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  final FocusNode _newFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();

  late final PrivacySecurityViewModel _model;

  @override
  void initState() {
    super.initState();
    _model = context.read<PrivacySecurityViewModel>();
    _model.onError = (String m) => _toast(m, error: true);
    _model.onSuccess = (String m) => _toast(m);
    _model.sessionEnded = () {
      if (mounted) widget.onSessionEnded();
    };
    // After the first frame: loading notifies, which is not allowed while the
    // tree is still being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _model.loadSessions();
    });
  }

  @override
  void dispose() {
    _model
      ..onError = null
      ..onSuccess = null
      ..sessionEnded = null;
    for (final TextEditingController c in [_current, _new, _confirm]) {
      c.dispose();
    }
    _newFocus.dispose();
    _confirmFocus.dispose();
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

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await _model.changePassword(
      currentPassword: _current.text,
      newPassword: _new.text,
    );
  }

  Future<void> _confirmRevoke(AccountSession session) async {
    final AppLocalizations text = AppLocalizations.of(context);
    final bool sure = await showConfirmDialog(
      context,
      icon: Icons.devices_other_rounded,
      title: text.privacySignOutDeviceQ,
      message: text.privacySignOutDeviceBody,
      confirmLabel: text.privacySignOutDevice,
      cancelLabel: text.actionCancel,
      destructive: true,
    );
    if (sure && mounted) _model.revoke(session);
  }

  Future<void> _confirmSignOutAll() async {
    final AppLocalizations text = AppLocalizations.of(context);
    final bool sure = await showConfirmDialog(
      context,
      icon: Icons.logout_rounded,
      title: text.privacySignOutAllQ,
      message: text.privacySignOutAllBody,
      confirmLabel: text.privacySignOutAll,
      cancelLabel: text.actionCancel,
      destructive: true,
    );
    if (sure && mounted) _model.signOutEverywhere();
  }

  @override
  Widget build(BuildContext context) {
    final PrivacySecurityViewModel model = context
        .watch<PrivacySecurityViewModel>();
    final AppLocalizations text = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColor.page,
      body: Column(
        children: [
          BrandTopBar(title: text.profilePrivacy),
          Expanded(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: model.loadSessions,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  MaxWidthBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PageHeading(
                          title: text.privacyTitle,
                          subtitle: text.privacySubtitle,
                        ),
                        const SizedBox(height: 22),
                        GroupLabel(text.privacyPasswordGroup),
                        _passwordCard(model, text),
                        const SizedBox(height: 24),
                        GroupLabel(text.privacyDevicesGroup),
                        _devices(model, text),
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

  Widget _passwordCard(PrivacySecurityViewModel model, AppLocalizations text) =>
      SoftCard(
        padding: const EdgeInsets.all(18),
        radius: 20,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FieldLabel(text.privacyCurrentPassword),
              AppTextField(
                controller: _current,
                hintText: text.privacyCurrentPassword,
                icon: Icons.lock_outline_rounded,
                isPassword: true,
                autofillHints: const [AutofillHints.password],
                onChanged: (_) => model.clearFieldErrors(),
                onFieldSubmitted: (_) => _newFocus.requestFocus(),
                validator: (String? v) {
                  if (model.fieldError('currentPassword') != null) {
                    return model.fieldError('currentPassword');
                  }
                  return (v == null || v.isEmpty)
                      ? text.valEnterPassword
                      : null;
                },
              ),
              const SizedBox(height: 16),
              FieldLabel(text.authNewPassword),
              AppTextField(
                controller: _new,
                focusNode: _newFocus,
                hintText: text.authNewPassword,
                icon: Icons.lock_outline_rounded,
                isPassword: true,
                autofillHints: const [AutofillHints.newPassword],
                onChanged: (_) => model.clearFieldErrors(),
                onFieldSubmitted: (_) => _confirmFocus.requestFocus(),
                validator: (String? v) {
                  if (model.fieldError('newPassword') != null) {
                    return model.fieldError('newPassword');
                  }
                  if (v == null || v.isEmpty) return text.valEnterNewPassword;
                  if (v == _current.text) return text.errSamePassword;
                  if (!PasswordRules.valid(v)) return text.valPasswordRules;
                  return null;
                },
              ),
              PasswordStrengthMeter(controller: _new, focusNode: _newFocus),
              const SizedBox(height: 16),
              FieldLabel(text.authConfirmNewPassword),
              AppTextField(
                controller: _confirm,
                focusNode: _confirmFocus,
                hintText: text.authConfirmNewPassword,
                icon: Icons.lock_outline_rounded,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onFieldSubmitted: (_) => _changePassword(),
                validator: (String? v) {
                  if (v == null || v.isEmpty) return text.valConfirmPassword;
                  return v == _new.text ? null : text.valPasswordsMismatch;
                },
              ),
              const SizedBox(height: 8),
              Text(
                text.privacySignedOutNote,
                style: AppFonts.body(
                  fontSize: 12,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: AppColor.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: text.privacyChangePassword,
                icon: Icons.key_rounded,
                height: 50,
                loading: model.changingPassword,
                onPressed: _changePassword,
              ),
            ],
          ),
        ),
      );

  Widget _devices(PrivacySecurityViewModel model, AppLocalizations text) {
    if (model.loadingSessions && model.sessions.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: AppSpinner(color: AppColor.primary),
        ),
      );
    }
    if (model.sessionsFailed) {
      return Column(
        children: [
          EmptyStateBox(
            icon: Icons.cloud_off_rounded,
            message: text.errCouldNotLoadSessions,
          ),
          OutlineAction(
            label: text.actionRetry,
            icon: Icons.refresh_rounded,
            onTap: model.loadSessions,
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final AccountSession session in model.sessions)
          _SessionRow(
            session: session,
            busy: model.isRevoking(session.id),
            onSignOut: () => _confirmRevoke(session),
          ),
        const SizedBox(height: 6),
        OutlineAction(
          label: text.privacySignOutAll,
          icon: Icons.logout_rounded,
          color: AppColor.danger,
          loading: model.signingOutAll,
          onTap: _confirmSignOutAll,
        ),
      ],
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({
    required this.session,
    required this.busy,
    required this.onSignOut,
  });

  final AccountSession session;
  final bool busy;
  final VoidCallback onSignOut;

  String _when(BuildContext context) {
    final DateTime? at = session.lastActive;
    if (at == null) return '';
    final String locale = Localizations.localeOf(context).toString();
    return DateFormat.yMMMd(locale).add_jm().format(at);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final String when = _when(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        radius: 16,
        child: Row(
          children: [
            Icon(
              Icons.smartphone_rounded,
              size: 22,
              color: AppColor.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          session.title.isEmpty
                              ? text.privacyUnknownDevice
                              : session.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.body(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColor.textPrimary,
                          ),
                        ),
                      ),
                      if (session.isCurrent) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.success.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            text.privacyThisDevice,
                            style: AppFonts.body(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColor.success,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (when.isNotEmpty ||
                      session.location.isNotEmpty ||
                      session.ipAddress.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (when.isNotEmpty) text.privacyLastActive(when),
                        if (session.location.isNotEmpty) session.location,
                        if (session.ipAddress.isNotEmpty) session.ipAddress,
                      ].join(' · '),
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
            busy
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: AppSpinner(color: AppColor.danger),
                  )
                : TextButton(
                    onPressed: onSignOut,
                    child: Text(
                      text.privacySignOutDevice,
                      style: AppFonts.body(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColor.danger,
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
