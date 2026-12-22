double _toDouble(Object value) => double.parse(value.toString());

double? _toDoubleOrNull(Object? value) => value == null ? null : _toDouble(value);

class UserProfile {
  const UserProfile({
    required this.id,
    required this.phone,
    required this.fullName,
    required this.role,
  });

  final int id;
  final String phone;
  final String fullName;
  final String role;

  bool get isPlayer => role == 'player';

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] as int,
        phone: json['phone'] as String,
        fullName: json['full_name'] as String,
        role: json['role'] as String,
      );
}

class Area {
  const Area({required this.id, required this.name});

  final int id;
  final String name;

  factory Area.fromJson(Map<String, dynamic> json) =>
      Area(id: json['id'] as int, name: json['name'] as String);
}

class Game {
  const Game({
    required this.id,
    required this.fieldId,
    required this.fieldName,
    required this.area,
    required this.nightDate,
    required this.startsAt,
    required this.endsAt,
    required this.price,
    required this.registeredCount,
    required this.capacity,
    required this.status,
    required this.isRegistered,
  });

  /// Matches CANCEL_DEADLINE in the API.
  static const cancelDeadline = Duration(hours: 3);

  final int id;
  final int fieldId;
  final String fieldName;
  final String area;
  final DateTime nightDate;
  final DateTime startsAt;
  final DateTime endsAt;
  final double price;
  final int registeredCount;
  final int capacity;
  final String status;
  final bool isRegistered;

  bool get isFull => status == 'full';
  bool get isCancelled => status == 'cancelled';
  int get spotsLeft => capacity - registeredCount;
  DateTime get cancelUntil => startsAt.subtract(cancelDeadline);
  bool hasStarted(DateTime now) => !startsAt.isAfter(now);

  factory Game.fromJson(Map<String, dynamic> json) => Game(
        id: json['id'] as int,
        fieldId: json['field_id'] as int,
        fieldName: json['field_name'] as String,
        area: json['area'] as String,
        nightDate: DateTime.parse(json['night_date'] as String),
        startsAt: DateTime.parse(json['starts_at'] as String),
        endsAt: DateTime.parse(json['ends_at'] as String),
        price: _toDouble(json['price_per_player'] as Object),
        registeredCount: json['registered_count'] as int,
        capacity: json['capacity'] as int,
        status: json['status'] as String,
        isRegistered: json['is_registered'] as bool,
      );
}

class FieldSummary {
  const FieldSummary({
    required this.id,
    required this.name,
    required this.area,
    required this.price,
    required this.isFavorite,
  });

  final int id;
  final String name;
  final String area;
  final double? price;
  final bool isFavorite;

  factory FieldSummary.fromJson(Map<String, dynamic> json) => FieldSummary(
        id: json['id'] as int,
        name: json['name'] as String,
        area: json['area'] as String,
        price: _toDoubleOrNull(json['default_price']),
        isFavorite: json['is_favorite'] as bool,
      );
}

class FieldDetails {
  const FieldDetails({
    required this.id,
    required this.name,
    required this.area,
    required this.latitude,
    required this.longitude,
    required this.contactPhone,
    required this.photoUrls,
    required this.isFavorite,
  });

  final int id;
  final String name;
  final String area;
  final double? latitude;
  final double? longitude;
  final String? contactPhone;
  final List<String> photoUrls;
  final bool isFavorite;

  factory FieldDetails.fromJson(Map<String, dynamic> json) => FieldDetails(
        id: json['id'] as int,
        name: json['name'] as String,
        area: json['area'] as String,
        latitude: _toDoubleOrNull(json['latitude']),
        longitude: _toDoubleOrNull(json['longitude']),
        contactPhone: json['contact_phone'] as String?,
        photoUrls: [
          for (final photo in json['photos'] as List)
            (photo as Map<String, dynamic>)['url'] as String,
        ],
        isFavorite: json['is_favorite'] as bool,
      );
}

class MyRegistration {
  const MyRegistration({
    required this.registrationId,
    required this.registrationStatus,
    required this.gameId,
    required this.gameStatus,
    required this.fieldName,
    required this.area,
    required this.nightDate,
    required this.startsAt,
    required this.price,
    required this.canCancel,
  });

  final int registrationId;
  final String registrationStatus;
  final int gameId;
  final String gameStatus;
  final String fieldName;
  final String area;
  final DateTime nightDate;
  final DateTime startsAt;
  final double price;
  final bool canCancel;

  DateTime get cancelUntil => startsAt.subtract(Game.cancelDeadline);

  factory MyRegistration.fromJson(Map<String, dynamic> json) => MyRegistration(
        registrationId: json['registration_id'] as int,
        registrationStatus: json['registration_status'] as String,
        gameId: json['game_id'] as int,
        gameStatus: json['game_status'] as String,
        fieldName: json['field_name'] as String,
        area: json['area'] as String,
        nightDate: DateTime.parse(json['night_date'] as String),
        startsAt: DateTime.parse(json['starts_at'] as String),
        price: _toDouble(json['price_per_player'] as Object),
        canCancel: json['can_cancel'] as bool,
      );
}
