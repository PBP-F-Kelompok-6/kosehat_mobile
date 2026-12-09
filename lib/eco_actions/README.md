# Eco Actions mobile

Eco Actions reads the `CookieRequest` supplied by the application Provider and builds all URLs with `ApiConfig.url` (`KOSEHAT_BASE_URL`). The module does not create a login session or change authentication. The overview uses the current week's summary and up to three latest check-ins across all dates; history and check-in success can select a past week.

`pbp_django_auth` 0.4.0 supports GET and POST only. PUT and DELETE use an HTTP client with the shared request's session cookie and CSRF header; on web the browser sends cookies with credentials. Before every mutation, Eco Actions obtains the current token from `/auth/api/csrf/` through the shared session and sends it in `X-CSRFToken`. Native requests also send the backend origin as the HTTPS Referer. If the token is unavailable, the UI reports the error. The Eco Actions backend currently exempts its session-authenticated endpoints from CSRF checks to match the group mobile API policy; this exposes session-based mutations to CSRF risk, and CORS alone does not provide CSRF protection. Authentication & Profile must provide a working session and expose the current CSRF token, including after rotation on login. Cookie availability, browser credentials, CORS, CSRF trusted origins, and secure cookie settings need end-to-end verification for the deployed origins. The merged Django code provides JSON login, logout and profile endpoints; deployment and security settings still require verification.

To run locally after group authentication is available:

```sh
flutter pub get
flutter run -d chrome --dart-define=KOSEHAT_BASE_URL=http://localhost:8000
# Android emulator: --dart-define=KOSEHAT_BASE_URL=http://10.0.2.2:8000
```

Open the shared drawer and select Eco Actions. Run `flutter analyze` and `flutter test` for static and mocked widget checks. The tests do not establish a real Django session or exercise a deployed server.

## Preview UI development

Run `flutter run -d chrome --dart-define=ECO_PREVIEW=true` to use the isolated in-memory preview repository. The app bar displays PREVIEW. It starts with an empty history and zero points. Changes exist for the lifetime of the running application, and no API requests or real records are used. Preview works only in debug builds and is never selected as an automatic response to API errors. For production use, omit the flag and configure `KOSEHAT_BASE_URL` normally.

Flutter Web on a different port is a different browser origin. The Django server must allow that specific origin with credentials and must answer CORS preflight requests; CSRF trusted origins and the current CSRF token are separately required for mutations. Do not use wildcard CORS with credentials; CORS does not replace CSRF protection. Coordinate this shared server configuration with the group.

## Local cross-origin test

Use a fixed Flutter Web port and explicitly add its origin to Django CSRF trusted origins (alongside the existing project settings):

```sh
KOSEHAT_EXTRA_CSRF_TRUSTED_ORIGINS=http://127.0.0.1:57093 env/bin/python manage.py runserver 127.0.0.1:8001
flutter run -d chrome --web-port=57093 --dart-define=KOSEHAT_BASE_URL=http://127.0.0.1:8001
```

Use matching frontend and backend hostnames so the CSRF cookie is visible to the web client. This configuration does not disable CSRF. For different hosts or domains, the shared authentication flow must provide the token securely; do not assume browser JavaScript can read a cookie scoped to another host.

For Flutter Web on a fixed local port against PWS, configure that exact origin in `KOSEHAT_EXTRA_CORS_ALLOWED_ORIGINS` on the server. Other CSRF-protected endpoints may also require `KOSEHAT_EXTRA_CSRF_TRUSTED_ORIGINS`. Browsers must allow the cross-site session and CSRF cookies.
