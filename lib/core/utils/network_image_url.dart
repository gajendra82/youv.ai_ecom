import '../constants/api_constants.dart';

/// Returns a usable http(s) image URL, or empty if invalid.
String normalizeNetworkImageUrl(String? raw) {
  var u = (raw ?? '').trim();
  if (u.isEmpty) return '';

  final lower = u.toLowerCase();
  if (lower.endsWith('/img/default.png') || lower.contains('img/default.png')) {
    return '';
  }

  // Protocol-relative: //cdn.example.com/x.png
  if (u.startsWith('//')) {
    u = 'https:$u';
  }

  // Root-relative path: /storage/...
  if (u.startsWith('/')) {
    final origin = Uri.parse(ApiConstants.baseUrl).origin;
    u = '$origin$u';
  } else {
    final parsed = Uri.tryParse(u);
    final hasHttpScheme = parsed != null &&
        parsed.hasScheme &&
        (parsed.scheme == 'http' || parsed.scheme == 'https');
    // Relative path without scheme: storage/banners/x.png
    if (!hasHttpScheme) {
      final origin = Uri.parse(ApiConstants.baseUrl).origin;
      u = '$origin/${u.replaceFirst(RegExp(r'^/+'), '')}';
    }
  }

  final uri = Uri.tryParse(u);
  if (uri == null ||
      !uri.hasScheme ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty) {
    return '';
  }
  return u;
}

bool isValidNetworkImageUrl(String? raw) =>
    normalizeNetworkImageUrl(raw).isNotEmpty;
