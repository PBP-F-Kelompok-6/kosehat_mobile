/// Reads a non-HttpOnly CSRF cookie from the browser's cookie string.
String? parseCsrfCookie(String cookieHeader) {
  for (final item in cookieHeader.split(';')) {
    final separator = item.indexOf('=');
    if (separator < 0 || item.substring(0, separator).trim() != 'csrftoken') {
      continue;
    }
    final value = item.substring(separator + 1);
    if (value.isEmpty) return null;
    try {
      return Uri.decodeComponent(value);
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
  }
  return null;
}
