import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Utilities for safe image loading that handles SVG files and prevents crashes
class SafeImageUtils {
  SafeImageUtils._();

  /// Check if the URL points to an SVG file
  static bool isSvgUrl(String? url) {
    try {
      if (url == null || url.trim().isEmpty) {
        return false;
      }
      final uri = Uri.parse(url);
      final path = uri.path.toLowerCase();
      return path.endsWith('.svg');
    } catch (e) {
      return false;
    }
  }

  /// Returns a safe NetworkImage or null for SVG files to prevent crashes
  /// Use this for CircleAvatar.backgroundImage and similar widgets
  static ImageProvider? safeNetworkImage(String? url) {
    try {
      // Return null for null or empty URLs
      if (url == null || url.trim().isEmpty || url == 'null') {
        return null;
      }

      // Skip SVG files as they can't be used with NetworkImage
      if (isSvgUrl(url)) {
        return null;
      }

      return NetworkImage(url);
    } catch (e) {
      // Return null for invalid URLs
      return null;
    }
  }

  /// Returns a safe ImageProvider with transparent fallback for SVG files
  /// Use this for PhotoView and other widgets that require ImageProvider
  static ImageProvider safeNetworkImageProvider(String? url) {
    try {
      // Return transparent fallback for null or empty URLs
      if (url == null || url.trim().isEmpty) {
        return _createTransparentImageProvider();
      }

      // For SVG files, return a transparent image fallback since PhotoView requires ImageProvider
      if (isSvgUrl(url)) {
        return _createTransparentImageProvider();
      }

      return NetworkImage(url);
    } catch (e) {
      // Return a transparent fallback image for invalid URLs
      return _createTransparentImageProvider();
    }
  }

  /// Creates a 1x1 transparent PNG image as MemoryImage
  static MemoryImage _createTransparentImageProvider() {
    return MemoryImage(
      Uint8List.fromList([
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
        0x00,
        0x00,
        0x00,
        0x0D,
        0x49,
        0x48,
        0x44,
        0x52,
        0x00,
        0x00,
        0x00,
        0x01,
        0x00,
        0x00,
        0x00,
        0x01,
        0x08,
        0x04,
        0x00,
        0x00,
        0x00,
        0xB5,
        0x1C,
        0x0C,
        0x02,
        0x00,
        0x00,
        0x00,
        0x0B,
        0x49,
        0x44,
        0x41,
        0x54,
        0x78,
        0x9C,
        0x62,
        0x00,
        0x00,
        0x00,
        0x02,
        0x00,
        0x01,
        0xE2,
        0x21,
        0xBC,
        0x33,
        0x00,
        0x00,
        0x00,
        0x00,
        0x49,
        0x45,
        0x4E,
        0x44,
        0xAE,
        0x42,
        0x60,
        0x82
      ]),
    );
  }
}
