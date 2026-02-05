/*
  Author Name: Harsh Master
  File Name: html_utils
  Description: Utilities for handling HTML content
*/

/// Strip HTML tags and decode HTML entities from a string
String stripHtml(String? htmlString) {
  if (htmlString == null || htmlString.isEmpty) return '';

  // Remove HTML tags
  String stripped = htmlString.replaceAll(RegExp(r'<[^>]*>'), '');

  // Decode common HTML entities
  stripped = stripped
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&#x27;', "'")
      .replaceAll('<br>', '\n')
      .replaceAll('<br/>', '\n')
      .replaceAll('<br />', '\n');

  return stripped.trim();
}

/// Build full image URL from server URL and image path
String? buildImageUrl(String? serverUrl, dynamic imageValue) {
  if (imageValue == null || imageValue.toString().isEmpty) {
    return null;
  }

  final str = imageValue.toString();

  // If already a full URL, return as-is
  if (str.startsWith('http://') || str.startsWith('https://')) {
    print('buildImageUrl: Already full URL - $str');
    return str;
  }

  // If serverUrl is not provided, we can't build a full URL
  if (serverUrl == null || serverUrl.isEmpty) {
    print('buildImageUrl: serverUrl is null/empty, cannot build URL for $str');
    return null;
  }

  // Remove trailing slash from serverUrl
  final baseUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;

  // Handle different image path formats
  // Check if it's multiple images (comma-separated)
  final images = str.split(',');
  final firstImage = images.first.trim();

  String finalUrl;
  // Build full URL
  // Images are typically stored in /images/product/ or /public/images/product/
  if (firstImage.startsWith('/')) {
    finalUrl = '$baseUrl$firstImage';
  } else {
    // Assume it's in the images/product directory
    finalUrl = '$baseUrl/images/product/$firstImage';
  }

  print('buildImageUrl: Built URL - $finalUrl from baseUrl=$baseUrl, image=$firstImage');
  return finalUrl;
}
