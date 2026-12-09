import 'package:flutter_test/flutter_test.dart';
import 'package:kosehat_mobile/eco_actions/csrf_cookie_parser.dart';

void main() {
  test('reads only a nonempty CSRF cookie and decodes it', () {
    expect(
      parseCsrfCookie('sessionid=abc; csrftoken=abc%2Bdef; other=x'),
      'abc+def',
    );
    expect(parseCsrfCookie('other=x; csrftoken='), isNull);
    expect(parseCsrfCookie('notcsrftoken=abc'), isNull);
    expect(parseCsrfCookie('csrftoken=%ZZ'), isNull);
  });
}
