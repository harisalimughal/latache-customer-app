import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';

/// A photo picked for upload, already shrunk.
@immutable
class PickedPhoto {
  const PickedPhoto({
    required this.bytes,
    required this.filename,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String filename;
  final String mimeType;
}

/// Picks a photo from [source]. Injectable so a test can hand one in without
/// the platform picker.
typedef PhotoPicker = Future<PickedPhoto?> Function(ImageSource source);

/// Picks up to `limit` photos from `source` — several at once from the
/// library, one from the camera. Injectable for the same reason.
typedef PhotosPicker = Future<List<PickedPhoto>> Function(
  ImageSource source,
  int limit,
);

/// The longest side a profile photo is kept at. It is shown at under 100
/// logical pixels, so 1024 is sharp on any screen — and it keeps a 12-megapixel
/// phone photo to a few hundred kilobytes, well within what the upload route
/// accepts.
const double _profileMaxSide = 1024;

/// The longest side a task or chat photo is kept at. These are looked at full
/// screen — a leak under a sink, a crack in a wall — so they keep more detail
/// than an avatar, and still come in under a megabyte.
const double _taskMaxSide = 1600;

/// The default [PhotoPicker]: the system camera or library through
/// `image_picker`, resized and recompressed on the device before anything is
/// sent.
Future<PickedPhoto?> pickProfilePhoto(ImageSource source) async {
  final XFile? file = await ImagePicker().pickImage(
    source: source,
    maxWidth: _profileMaxSide,
    maxHeight: _profileMaxSide,
    imageQuality: 85,
    // The selfie camera for a profile photo.
    preferredCameraDevice: CameraDevice.front,
  );
  return file == null ? null : _picked(file);
}

/// The default [PhotosPicker], for photos of a job — in a booking or a chat.
///
/// The library allows several at once, up to [limit]; the camera takes one.
Future<List<PickedPhoto>> pickTaskPhotos(ImageSource source, int limit) async {
  if (limit < 1) return const [];
  final ImagePicker picker = ImagePicker();
  final List<XFile> files;
  if (source == ImageSource.camera || limit == 1) {
    // `pickMultiImage` rejects a limit of one, so a single remaining slot is
    // filled the single-photo way.
    final XFile? file = await picker.pickImage(
      source: source,
      maxWidth: _taskMaxSide,
      maxHeight: _taskMaxSide,
      imageQuality: 82,
    );
    files = file == null ? const [] : [file];
  } else {
    files = await picker.pickMultiImage(
      maxWidth: _taskMaxSide,
      maxHeight: _taskMaxSide,
      imageQuality: 82,
      limit: limit,
    );
  }
  return [for (final XFile file in files.take(limit)) await _picked(file)];
}

Future<PickedPhoto> _picked(XFile file) async => PickedPhoto(
  bytes: await file.readAsBytes(),
  filename: file.name,
  mimeType: file.mimeType ?? mimeTypeFor(file.name),
);

/// The MIME type a file name implies. The picker does not always say, and the
/// upload route checks the type against what the folder allows.
@visibleForTesting
String mimeTypeFor(String filename) {
  final String extension = filename.split('.').last.toLowerCase();
  return switch (extension) {
    'png' => 'image/png',
    'webp' => 'image/webp',
    'heic' || 'heif' => 'image/heic',
    _ => 'image/jpeg',
  };
}

/// "Take photo" or "Choose from library". Resolves to the chosen source, or
/// null when dismissed.
class PhotoSourceSheet extends StatelessWidget {
  const PhotoSourceSheet({
    super.key,
    this.title,
    this.subtitle,
    this.libraryLabel,
  });

  /// Null falls back to the translated default at draw time, which a
  /// constructor default could not do.
  final String? title;
  final String? subtitle;

  /// "Choose from library", or "Choose photos" where several can be picked.
  final String? libraryLabel;

  static Future<ImageSource?> show(
    BuildContext context, {
    String? title,
    String? subtitle,
    String? libraryLabel,
  }) => showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => PhotoSourceSheet(
      title: title,
      subtitle: subtitle,
      libraryLabel: libraryLabel,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: MaxWidthBox(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  title ?? text.uiProfilePhoto,
                  style: AppFonts.body(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle ?? text.uiTaskersSeeItOnBookings,
                  style: AppFonts.body(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                _SourceRow(
                  icon: Icons.photo_camera_outlined,
                  label: text.utilsTakePhoto,
                  onTap: () => Navigator.of(context).pop(ImageSource.camera),
                ),
                _SourceRow(
                  icon: Icons.photo_library_outlined,
                  label: libraryLabel ?? text.uiChooseFromLibrary,
                  onTap: () => Navigator.of(context).pop(ImageSource.gallery),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.fieldFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.fieldBorder),
      ),
      child: Row(
        children: [
          IconBadge(icon: icon, size: 40, iconSize: 19, radius: 12),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: AppFonts.body(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: AppColor.textPrimary,
              ),
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColor.textSecondary,
          ),
        ],
      ),
    ),
  );
}
