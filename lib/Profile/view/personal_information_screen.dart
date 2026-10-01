import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/Profile/widgets/profile_widgets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/core/toast_message.dart';
import 'package:provider/provider.dart';

/// The account form behind "Personal Information".
///
/// Backed by the shared [ProfileViewModel], which owns the controllers — so
/// saving here updates the header on the tab behind with nothing in between.
class PersonalInformationScreen extends StatefulWidget {
  const PersonalInformationScreen({
    super.key,
    this.pickPhoto = pickProfilePhoto,
  });

  /// Where a new profile photo comes from — the system camera or library by
  /// default. A test hands in its own.
  final PhotoPicker pickPhoto;

  @override
  State<PersonalInformationScreen> createState() =>
      _PersonalInformationScreenState();
}

class _PersonalInformationScreenState extends State<PersonalInformationScreen>
    implements HomeScreenView {
  late ProfileViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    // Seeds the fields from the stored profile, so an abandoned edit does not
    // survive into the next visit.
    _provider.beginEdit();
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  /// Themed here rather than app-wide: it is the only Material dialog on this
  /// screen, and it should wear the brand terracotta like everything around it.
  Future<void> _pickDateOfBirth() async {
    final DateTime last = _provider.lastSelectableBirthday;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _provider.dateOfBirth ?? DateTime(last.year - 25),
      firstDate: DateTime(last.year - 100),
      lastDate: last,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColor.primary,
            onPrimary: Colors.white,
            onSurface: AppColor.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) _provider.setDateOfBirth(picked);
  }

  /// Camera or library, then up and onto the account. The avatar shows the
  /// picked photo straight away, under a spinner, until it is saved.
  Future<void> _changePhoto() async {
    if (_provider.uploadingPhoto) return;
    final ImageSource? source = await PhotoSourceSheet.show(context);
    if (source == null) return;
    final PickedPhoto? photo;
    try {
      photo = await widget.pickPhoto(source);
    } catch (e) {
      // Refused camera or library access is the usual reason; the system has
      // already asked, so this just says why nothing happened.
      final AppLocalizations text = AppLocalizations.of(context);
      final String what = source == ImageSource.camera
          ? text.uiWordCamera
          : text.uiWordPhotos;
      showError(text.uiCouldNotOpenWhat(what));
      return;
    }
    if (photo == null) return;
    await _provider.changePhoto(
      bytes: photo.bytes,
      filename: photo.filename,
      mimeType: photo.mimeType,
    );
  }

  Future<void> _save() async {
    final bool saved = await _provider.saveProfile();
    if (saved && mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileViewModel model = context.watch<ProfileViewModel>();

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BrandTopBar(title: AppLocalizations.of(context).profilePersonalInformation),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
              children: [
                MaxWidthBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Column(
                          children: [
                            AccountAvatar(
                              profile: model.profile,
                              size: 96,
                              preview: model.pendingPhoto,
                              onCameraTap: _changePhoto,
                            ),
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: _changePhoto,
                              behavior: HitTestBehavior.opaque,
                              child: Text(
                                model.uploadingPhoto
                                    ? AppLocalizations.of(
                                        context,
                                      ).uiUploadingPhoto
                                    : AppLocalizations.of(
                                        context,
                                      ).uiChangeProfilePhoto,
                                style: GoogleFonts.manrope(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                      SoftCard(
                        padding: const EdgeInsets.all(18),
                        radius: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FieldLabel(AppLocalizations.of(context).uiFullName),
                            AppTextField(
                              controller: model.nameController,
                              hintText: AppLocalizations.of(context).profileYourName,
                              icon: Icons.person_outline_rounded,
                              textCapitalization: TextCapitalization.words,
                              autofillHints: const [AutofillHints.name],
                            ),
                            const SizedBox(height: 18),
                            FieldLabel(
                              AppLocalizations.of(context).uiEmailAddress,
                            ),
                            AppTextField(
                              controller: model.emailController,
                              hintText: 'you@example.com',
                              icon: Icons.mail_outline_rounded,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                            ),
                            const SizedBox(height: 18),
                            FieldLabel(
                              AppLocalizations.of(context).uiPhoneNumber,
                            ),
                            AppTextField(
                              controller: model.phoneController,
                              hintText: '+966 55 123 4567',
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              autofillHints: const [
                                AutofillHints.telephoneNumber,
                              ],
                            ),
                            const SizedBox(height: 18),
                            FieldLabel(
                              AppLocalizations.of(context).profileDateOfBirth,
                            ),
                            _DateField(
                              label: model.profile.dateOfBirth == null &&
                                      model.dateOfBirth == null
                                  ? ''
                                  : _formatted(model),
                              onTap: _pickDateOfBirth,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: AppLocalizations.of(context).profileSaveChanges,
                        height: 52,
                        loading: model.saving,
                        onPressed: _save,
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          child: Text(
                            AppLocalizations.of(context).actionCancel,
                            style: GoogleFonts.manrope(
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The picked date wins over the stored one, so the field shows what the
  /// user just chose rather than what is still on the server.
  String _formatted(ProfileViewModel model) {
    final DateTime? date = model.dateOfBirth ?? model.profile.dateOfBirth;
    if (date == null) return '';
    return '${_month(date.month)} ${date.day.toString().padLeft(2, '0')}, '
        '${date.year}';
  }

  String _month(int month) => const [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ][month - 1];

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

/// Read-only field that opens the date picker, styled to sit in the same
/// column as the text fields above it.
class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      decoration: BoxDecoration(
        color: AppColor.fieldFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.fieldBorder),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_today_rounded,
            size: 18,
            color: AppColor.textSecondary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label.isEmpty
                  ? AppLocalizations.of(context).uiSelectDateOfBirth
                  : label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.manrope(
                fontSize: 14.5,
                fontWeight: label.isEmpty ? FontWeight.w400 : FontWeight.w600,
                color: label.isEmpty
                    ? AppColor.textSecondary
                    : AppColor.textPrimary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
