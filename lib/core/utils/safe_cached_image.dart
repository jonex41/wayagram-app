import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:wayagram/core/utils/safe_image_utils.dart';
import 'package:wayagram/core/utils/string_extension.dart';

/// Safe wrapper for CachedNetworkImage that properly handles network errors
class SafeCachedNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final Widget? placeholder;
  final Widget? errorWidget;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Duration fadeInDuration;
  final Duration fadeOutDuration;
  final Widget Function(BuildContext, String)? placeholderBuilder;
  final Widget Function(BuildContext, String, dynamic)? errorWidgetBuilder;
  final ImageWidgetBuilder? imageBuilder;
  final Map<String, String>? httpHeaders;

  const SafeCachedNetworkImage({
    super.key,
    required this.imageUrl,
    this.placeholder,
    this.errorWidget,
    this.width,
    this.height,
    this.fit,
    this.fadeInDuration = const Duration(milliseconds: 500),
    this.fadeOutDuration = const Duration(milliseconds: 1000),
    this.placeholderBuilder,
    this.errorWidgetBuilder,
    this.httpHeaders,
    this.imageBuilder,
  });

  @override
  Widget build(BuildContext context) {
    // Handle null or empty URLs
    if (imageUrl == null || imageUrl!.trim().isEmpty || imageUrl == 'null') {
      return _buildErrorWidget(context, imageUrl ?? '', 'Empty URL');
    }

    // Validate URL first to prevent unnecessary network calls
    if (!imageUrl!.validImageUrl) {
      return _buildErrorWidget(context, imageUrl!, 'Invalid URL');
    }

    // Additional check for common problematic URL patterns
    if (_isProblematicUrl(imageUrl!)) {
      return _buildErrorWidget(context, imageUrl!, 'Non-image URL detected');
    }

    // Check if the URL is an SVG file
    if (SafeImageUtils.isSvgUrl(imageUrl)) {
      return SvgPicture.network(
        imageUrl!,
        width: width,
        height: height,
        fit: fit ?? BoxFit.contain,
        placeholderBuilder: (context) =>
            placeholder ?? _buildDefaultPlaceholder(),
      );
    }

    return CachedNetworkImage(
        imageBuilder: imageBuilder,
        imageUrl: imageUrl!,
        width: width,
        height: height,
        fit: fit,
        fadeInDuration: fadeInDuration,
        fadeOutDuration: fadeOutDuration,
        httpHeaders: httpHeaders,
        placeholder: placeholderBuilder != null
            ? (context, url) => placeholderBuilder!(context, url)
            : (context, url) => placeholder ?? _buildDefaultPlaceholder(),
        errorWidget: (context, url, error) =>
            _buildErrorWidget(context, url, error));
  }

  /// Builds the error widget with fallback options
  Widget _buildErrorWidget(BuildContext context, String url, dynamic error) {
    if (errorWidget != null) {
      return errorWidget!;
    }

    if (errorWidgetBuilder != null) {
      return errorWidgetBuilder!(context, url, error);
    }

    return _buildDefaultErrorWidget();
  }

  /// Default placeholder widget shown while loading
  Widget _buildDefaultPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[200],
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.grey,
        ),
      ),
    );
  }

  /// Default error widget shown when image fails to load
  Widget _buildDefaultErrorWidget() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[100],
      child: Icon(
        Icons.broken_image_outlined,
        color: Colors.grey[400],
        size: _calculateIconSize(),
      ),
    );
  }

  /// Calculates appropriate icon size based on container dimensions
  double _calculateIconSize() {
    if (width != null && height != null) {
      return (width! < height! ? width! : height!) * 0.4;
    }
    return 32.0;
  }

  /// Additional check for problematic URLs that might cause image loading issues
  bool _isProblematicUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final path = uri.path.toLowerCase();

      // Block URLs that are clearly webpage URLs rather than direct image links
      final webpagePaths = [
        '/photos/',
        '/photo/',
        '/post/',
        '/posts/',
        '/article/',
        '/articles/',
        '/blog/',
        '/blogs/',
        '/page/',
        '/pages/',
        '/gallery/',
        '/galleries/',
        '/view/',
        '/watch/',
        '/embed/',
      ];

      // Check if URL contains webpage patterns
      if (webpagePaths.any((webPath) => path.contains(webPath))) {
        return true;
      }

      // Block common social media and content platform patterns
      final blockedPatterns = [
        'unsplash.com/photos/',
        'unsplash.com/photo/',
        'pinterest.com/pin/',
        'flickr.com/photos/',
        'instagram.com/p/',
        'twitter.com/',
        'facebook.com/',
      ];

      final fullUrl = url.toLowerCase();
      if (blockedPatterns.any((pattern) => fullUrl.contains(pattern))) {
        return true;
      }

      return false;
    } catch (e) {
      // If we can't parse the URL, consider it problematic
      return true;
    }
  }
}

/// Utility function to safely create CachedNetworkImage with error handling
Widget safeCachedNetworkImage({
  required String? imageUrl,
  Widget? placeholder,
  Widget? errorWidget,
  double? width,
  double? height,
  BoxFit? fit,
  Map<String, String>? httpHeaders,
}) {
  return SafeCachedNetworkImage(
    imageUrl: imageUrl,
    placeholder: placeholder,
    errorWidget: errorWidget,
    width: width,
    height: height,
    fit: fit,
    httpHeaders: httpHeaders,
  );
}
