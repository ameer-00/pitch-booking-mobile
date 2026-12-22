const _arabicMessages = {
  'Game is full': 'اكتملت اللعبة. اختار لعبة ثانية.',
  'Game is not open for registration': 'التسجيل بهاي اللعبة سكّر.',
  'Already registered in this game': 'إنت مسجّل بهاي اللعبة.',
  'You can have at most 2 upcoming games': 'عندك لعبتين جايات، وهاد الحد الأقصى. الغي وحدة لتسجّل هون.',
  'You have another game at the same time': 'عندك لعبة ثانية بنفس الوقت.',
  'Registration conflict, try again': 'ما زبط التسجيل. جرّب مرة ثانية.',
  'Too late to cancel, contact the field': 'فات وقت الإلغاء. اتصل بالملعب.',
  'You are not registered in this game': 'إنت مش مسجّل بهاي اللعبة.',
  'Game not found': 'هاي اللعبة ما عادت موجودة.',
  'Field not found': 'هاد الملعب ما عاد موجود.',
  'Account suspended': 'حسابك موقوف. تواصل مع إدارة التطبيق.',
  'Profile already exists': 'في حساب مسجّل بهاد الرقم.',
  'Invalid or expired token': 'انتهت الجلسة. سجّل دخول من جديد.',
};

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.detail});

  /// [detail] is the English text the API sends.
  factory ApiException.fromResponse(int statusCode, Object? detail) {
    final text = detail is String ? detail : null;
    return ApiException(
      _arabicMessages[text] ?? 'صار خطأ بالسيرفر. جرّب مرة ثانية.',
      statusCode: statusCode,
      detail: text,
    );
  }

  static const offline =
      ApiException('ما قدرنا نوصل للسيرفر. تأكد من الإنترنت وجرّب مرة ثانية.');

  final String message;
  final int? statusCode;
  final String? detail;

  bool get isProfileMissing => statusCode == 404 && detail == 'Profile not completed';

  @override
  String toString() => message;
}

String errorMessage(Object error) =>
    error is ApiException ? error.message : 'صار خطأ غير متوقع. جرّب مرة ثانية.';
