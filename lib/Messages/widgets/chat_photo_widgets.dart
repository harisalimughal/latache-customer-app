import 'package:latache/Utils/app_fonts.dart';

import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Messages/model/chat_message.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';

/// The pieces a chat needs for photos: the tray of picked photos above the
/// composer, the grid inside a bubble, the full-screen viewer, and a chip for
/// the files a tasker may send that are not photos.

/// One photo in a message: the copy on this device while there is one, the
/// uploaded copy otherwise.
class ChatPhoto {
  const ChatPhoto({this.bytes, this.url = ''});

  final Uint8List? bytes;
  final String url;

  Widget build({BoxFit fit = BoxFit.cover}) {
    final Widget placeholder = Container(color: AppColor.fieldFill);
    if (bytes != null) {
      return Image.memory(bytes!, fit: fit, gaplessPlayback: true);
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      placeholder: (context, url) => placeholder,
      errorWidget: (context, url, error) => Container(
        color: AppColor.fieldFill,
        alignment: Alignment.center,
        child: const Icon(
          Icons.broken_image_outlined,
          color: AppColor.textSecondary,
        ),
      ),
    );
  }
}

List<ChatPhoto> _photosOf(ChatMessage message) => message.localImages.isNotEmpty
    ? [
        for (final Uint8List bytes in message.localImages)
          ChatPhoto(bytes: bytes),
      ]
    : [
        for (final BookingAttachment file in message.attachments)
          if (file.isImage) ChatPhoto(url: file.url),
      ];

/// The photos of one message, as a grid inside its bubble.
///
/// One photo fills the bubble's width; two sit side by side; more go two to
/// a row, with an odd last one taking the full width — so the grid always
/// ends square, never with a gap. While the message is sending a spinner sits
/// over them; tapping one opens it full screen.
class MessagePhotos extends StatelessWidget {
  const MessagePhotos({super.key, required this.message, required this.width});

  final ChatMessage message;
  final double width;

  static const double _gap = 3;

  @override
  Widget build(BuildContext context) {
    final List<ChatPhoto> photos = _photosOf(message);
    if (photos.isEmpty) return const SizedBox.shrink();

    Widget tile(int index, double w, double h) => GestureDetector(
      onTap: message.isPending
          ? null
          : () => ChatPhotoViewer.show(context, photos, index),
      child: SizedBox(width: w, height: h, child: photos[index].build()),
    );

    final Widget grid;
    if (photos.length == 1) {
      grid = tile(0, width, width * 0.75);
    } else {
      final double half = (width - _gap) / 2;
      final List<Widget> rows = [];
      for (int i = 0; i < photos.length; i += 2) {
        final bool lone = i + 1 >= photos.length;
        rows.add(
          lone
              ? tile(i, width, half)
              : Row(
                  children: [
                    tile(i, half, half),
                    const SizedBox(width: _gap),
                    tile(i + 1, half, half),
                  ],
                ),
        );
        if (i + 2 < photos.length) rows.add(const SizedBox(height: _gap));
      }
      grid = Column(mainAxisSize: MainAxisSize.min, children: rows);
    }

    return Semantics(
      label: photos.length == 1 ? 'Photo' : '${photos.length} photos',
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            grid,
            if (message.isPending)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.28),
                  alignment: Alignment.center,
                  child: const SizedBox(
                    height: 26,
                    width: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.6,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Photos full screen: swipe between them, pinch to zoom.
class ChatPhotoViewer extends StatefulWidget {
  const ChatPhotoViewer._({required this.photos, required this.initialIndex});

  final List<ChatPhoto> photos;
  final int initialIndex;

  static Future<void> show(
    BuildContext context,
    List<ChatPhoto> photos,
    int index,
  ) => Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black,
      pageBuilder: (_, _, _) =>
          ChatPhotoViewer._(photos: photos, initialIndex: index),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );

  @override
  State<ChatPhotoViewer> createState() => _ChatPhotoViewerState();
}

class _ChatPhotoViewerState extends State<ChatPhotoViewer> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: Stack(
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: widget.photos.length,
          onPageChanged: (index) => setState(() => _index = index),
          itemBuilder: (context, index) => InteractiveViewer(
            maxScale: 4,
            child: Center(
              child: widget.photos[index].build(fit: BoxFit.contain),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
            child: Row(
              children: [
                IconButton(
                  tooltip: AppLocalizations.of(context).actionClose,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
                const Spacer(),
                if (widget.photos.length > 1)
                  Text(
                    '${_index + 1} / ${widget.photos.length}',
                    style: AppFonts.body(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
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

/// A file that is not a photo — a quote as a PDF, say — as a tappable chip
/// that opens it in the phone's own viewer.
class AttachmentChip extends StatelessWidget {
  const AttachmentChip({super.key, required this.file, required this.mine});

  final BookingAttachment file;

  /// On the user's own terracotta bubble the chip goes light on dark.
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final Color ink = mine ? Colors.white : AppColor.textPrimary;
    return GestureDetector(
      onTap: file.url.isEmpty
          ? null
          : () => launchUrl(
              Uri.parse(file.url),
              mode: LaunchMode.externalApplication,
            ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
        decoration: BoxDecoration(
          color: mine
              ? Colors.white.withValues(alpha: 0.16)
              : AppColor.fieldFill,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.insert_drive_file_outlined, size: 20, color: ink),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.fileName.isEmpty ? 'Attachment' : file.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  if (file.bytes > 0)
                    Text(
                      file.sizeLabel,
                      style: AppFonts.body(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: ink.withValues(alpha: 0.7),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The photos picked for the next message, above the composer: each can be
/// dropped before sending, and a last tile adds more while there is room.
class ChatPhotoTray extends StatelessWidget {
  const ChatPhotoTray({
    super.key,
    required this.photos,
    required this.max,
    required this.onRemove,
    required this.onAddMore,
  });

  final List<Uint8List> photos;
  final int max;
  final ValueChanged<int> onRemove;
  final VoidCallback onAddMore;

  static const double _size = 68;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${photos.length} of $max photos · add a caption below, or just send',
          style: AppFonts.body(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: AppColor.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: _size + 6,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: photos.length + (photos.length < max ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              if (index == photos.length) {
                return Semantics(
                  button: true,
                  label: AppLocalizations.of(context).msgAddMorePhotos,
                  child: GestureDetector(
                    onTap: onAddMore,
                    child: Container(
                      margin: const EdgeInsets.only(top: 6),
                      height: _size,
                      width: _size,
                      decoration: BoxDecoration(
                        color: AppColor.fieldFill,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColor.fieldBorder),
                      ),
                      child: const Icon(
                        Icons.add_photo_alternate_outlined,
                        color: AppColor.primary,
                      ),
                    ),
                  ),
                );
              }
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    height: _size,
                    width: _size,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColor.fieldBorder),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.memory(photos[index], fit: BoxFit.cover),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: -6,
                    child: Semantics(
                      button: true,
                      label: AppLocalizations.of(context)
                          .uiRemovePhotoNumber(index + 1),
                      child: GestureDetector(
                        onTap: () => onRemove(index),
                        child: Container(
                          height: 22,
                          width: 22,
                          decoration: BoxDecoration(
                            color: AppColor.textPrimary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}
