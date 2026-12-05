import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/painting.dart';

import '../../../../shared/app_assets.dart';
import '../../data/about_data.dart';
import '../../data/about_repository.dart';

/// The image to show for a photo stored in the dashboard: the bundled portrait
/// for the default value, a decoded `data:` URI, or the photo on the website.
/// `null` when there is no photo.
ImageProvider? teamPortraitProvider(String path) {
  final trimmed = path.trim();
  if (trimmed.isEmpty) return null;
  if (trimmed == CeoProfile.defaultAvatar) {
    return const AssetImage(AppAssets.aboutCeo);
  }
  if (trimmed.startsWith('data:')) {
    final comma = trimmed.indexOf(',');
    if (comma < 0) return null;
    try {
      return MemoryImage(base64Decode(trimmed.substring(comma + 1)));
    } catch (_) {
      return null;
    }
  }
  return CachedNetworkImageProvider(AboutRepository.assetUrl(trimmed));
}
