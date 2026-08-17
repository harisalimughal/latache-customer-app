import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ProfileAvatar extends StatelessWidget {
  final String imageUrl;
  final double size;
  final Color backgroundColor;

  const ProfileAvatar({
    Key? key,
    required this.imageUrl,
    this.size = 49.0,
    this.backgroundColor = const Color(0xFFE6F1F9),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Scaffold.of(context).openEndDrawer(),
      child: Row(
        children: [
          Container(
            height: size,
            width: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size / 2),
              color: backgroundColor,
            ),
            child: ClipOval(
              child: CachedNetworkImage(
                filterQuality: FilterQuality.high,
                colorBlendMode: BlendMode.overlay,
                memCacheHeight: null,
                maxHeightDiskCache: null,
                memCacheWidth: null,
                maxWidthDiskCache: null,
                imageUrl: imageUrl,
                fit: BoxFit.fill,
                placeholder: (context, url) => const Icon(
                  Icons.person,
                  size: 30,
                ),
                errorWidget: (context, url, error) => const Icon(
                  Icons.person,
                  size: 30,
                ),
              ),
            ),
          ),
          const SizedBox(
            width: 10,
          ),
        ],
      ),
    );
  }
}