# تطبيق حجز الملاعب (Flutter)

تطبيق اللاعب لحجز مكان بألعاب كرة القدم بإربد. الباك إند بريبو `pitch-booking`.

## التشغيل

```bash
flutter pub get
flutter run
```

للدخول التجريبي أثناء التطوير (أرقام `079000000x` بس):

```bash
flutter run --dart-define=DEV_LOGIN_SECRET=<القيمة من إعدادات Render>
```

لتجربة سيرفر ثاني، ضيف `--dart-define=API_BASE_URL=<الرابط>`.

## ترتيب الكود

| المجلد | شو فيه |
|---|---|
| `lib/api` | الاتصال بالسيرفر ورسائل الخطأ بالعربي |
| `lib/models` | البيانات اللي بترجع من السيرفر |
| `lib/screens` | الشاشات |
| `lib/widgets` | أجزاء مشتركة بين الشاشات |
| `lib/utils` | الوقت والسعر ورقم الموبايل |

## الفحص

```bash
flutter analyze --no-fatal-infos
flutter test
```

بيشتغلوا لحالهم على GitHub مع كل push. ولرسم الشاشات كصور:

```bash
flutter test --update-goldens tool/screenshots_test.dart
```
