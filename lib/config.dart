const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://pitch-booking-api-dt5o.onrender.com',
);

/// Set only in development builds, with --dart-define. Shows the test login.
const devLoginSecret = String.fromEnvironment('DEV_LOGIN_SECRET');
