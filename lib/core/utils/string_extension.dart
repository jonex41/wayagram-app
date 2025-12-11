extension WayaString on String {
  String get capitalizeFirst {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1).toLowerCase();
  }

  /// Validates if the string is a valid image URL
  bool get validImageUrl {
    if (isEmpty) return false;

    try {
      final uri = Uri.parse(this);

      // Check basic URL structure
      if (!uri.hasScheme || !uri.hasAuthority || uri.host.isEmpty) {
        return false;
      }

      // Only allow http and https schemes
      if (uri.scheme != 'http' && uri.scheme != 'https') {
        return false;
      }

      // Block known placeholder domains
      final blockedDomains = [
        'example.com',
        'placeholder.com',
        'test.com',
        'localhost',
        ".svg",
        "imgae2.jpg",
        "file:///",
      ];

      if (blockedDomains.any((domain) => uri.host.contains(domain))) {
        return false;
      }

      // Check if URL looks like a direct image link
      final path = uri.path.toLowerCase();
      final supportedExtensions = [
        '.jpg',
        '.jpeg',
        '.png',
        '.gif',
        '.webp',
        '.bmp',
        '.svg'
      ];

      // If it has an image extension, it's likely a valid image URL
      if (supportedExtensions.any((ext) => path.endsWith(ext))) {
        return true;
      }

      // Check for known image hosting patterns that don't use file extensions
      final imageHosts = [
        'images.unsplash.com',
        'source.unsplash.com',
        'cdn.pixabay.com',
        'images.pexels.com',
        'i.imgur.com',
        'media.giphy.com',
        'res.cloudinary.com',
      ];

      // Allow known image hosting services
      if (imageHosts.any((host) => uri.host.contains(host))) {
        return true;
      }

      // Block URLs that are clearly webpage URLs (contain /photos/, /post/, etc.)
      final blockedPaths = [
        '/photos/',
        '/post/',
        '/article/',
        '/blog/',
        '/page/'
      ];
      if (blockedPaths.any((blockPath) => path.contains(blockPath))) {
        return false;
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  //? Removes the first character of the string
  String get removeFirstChar {
    if (isEmpty) return this;
    return substring(1);
  }
}
