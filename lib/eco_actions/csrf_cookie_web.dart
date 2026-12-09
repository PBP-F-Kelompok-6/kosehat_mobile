import 'dart:js_interop';

import 'csrf_cookie_parser.dart';

@JS('document.cookie')
external JSString get _documentCookie;

// Cookies are scoped to a host, not a port; HttpOnly and differently scoped
// cookies are not accessible here and need support from authentication.
String? browserCsrfToken() => parseCsrfCookie(_documentCookie.toDart);
