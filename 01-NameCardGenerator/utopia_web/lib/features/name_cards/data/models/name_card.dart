enum NameCardState {
  newCard,
  renewed,
  expired,
  recovery,
  deleted,
}

extension NameCardStateLabel on NameCardState {
  String get label => switch (this) {
        NameCardState.newCard => 'NEW CARD',
        NameCardState.renewed => 'RENEWED',
        NameCardState.expired => 'EXPIRED',
        NameCardState.recovery => 'RECOVERY',
        NameCardState.deleted => 'DELETED',
      };
}

class NameCard {
  const NameCard({
    required this.uuid,
    required this.programId,
    required this.name,
    required this.dateOfBirth,
    required this.address,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.race,
    required this.quote,
    required this.photoPath,
    required this.createdAt,
    required this.expiresAt,
    required this.renewalCount,
    required this.lastRenewedAt,
    required this.deletedAt,
    this.lifecycleState = '',
  });

  final String uuid;
  final String programId;
  final String name;
  final DateTime? dateOfBirth;
  final String? address;
  final String gender;
  final int? heightCm;
  final double? weightKg;
  final String race;
  final String quote;
  final String photoPath;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final int renewalCount;
  final DateTime? lastRenewedAt;
  final DateTime? deletedAt;
  final String lifecycleState;

  factory NameCard.fromJson(Map<String, dynamic> json) {
    String readString(List<String> keys, {String fallback = ''}) {
      for (final key in keys) {
        final value = json[key];
        if (value != null) return value.toString();
      }
      return fallback;
    }

    DateTime? readDate(List<String> keys) {
      final value = readString(keys);
      if (value.isEmpty) return null;
      return DateTime.tryParse(value);
    }

    int? readInt(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value is int) return value;
        if (value is num) return value.toInt();
        if (value is String) return int.tryParse(value);
      }
      return null;
    }

    double? readDouble(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value is num) return value.toDouble();
        if (value is String) return double.tryParse(value);
      }
      return null;
    }

    final name = readString(const ['Name', 'name']);
    final programId = readString(
      const ['ProgramID', 'program_id', 'programId'],
    );

    if (name.isEmpty || programId.isEmpty) {
      throw const FormatException(
        'A name card response is missing its name or program ID.',
      );
    }

    final address = readString(const ['Address', 'address']);

    return NameCard(
      uuid: readString(const ['UUID', 'uuid']),
      programId: programId,
      name: name,
      dateOfBirth: readDate(
        const ['DateOfBirth', 'date_of_birth', 'dateOfBirth'],
      ),
      address: address.isEmpty ? null : address,
      gender: readString(
        const ['Gender', 'gender'],
        fallback: 'PREFER NOT TO SAY',
      ),
      heightCm: readInt(const ['HeightCM', 'height_cm', 'heightCm']),
      weightKg: readDouble(const ['WeightKG', 'weight_kg', 'weightKg']),
      race: readString(
        const ['Race', 'race'],
        fallback: 'PREFER NOT TO SAY',
      ),
      quote: readString(const ['Quote', 'quote']),
      photoPath: readString(const ['PhotoPath', 'photo_path', 'photoPath']),
      createdAt: readDate(const ['CreatedAt', 'created_at', 'createdAt']),
      expiresAt: readDate(const ['ExpiresAt', 'expires_at', 'expiresAt']),
      renewalCount: readInt(
            const ['RenewalCount', 'renewal_count', 'renewalCount'],
          ) ??
          0,
      lastRenewedAt: readDate(
        const ['LastRenewedAt', 'last_renewed_at', 'lastRenewedAt'],
      ),
      deletedAt: readDate(const ['DeletedAt', 'deleted_at', 'deletedAt']),
      lifecycleState: readString(
        const ['LifecycleState', 'lifecycle_state', 'lifecycleState'],
      ),
    );
  }

  int? get age {
    final birth = dateOfBirth;
    if (birth == null) return null;

    final now = DateTime.now();
    var value = now.year - birth.year;
    if (now.month < birth.month ||
        (now.month == birth.month && now.day < birth.day)) {
      value--;
    }
    return value < 0 ? null : value;
  }

  NameCardState stateAt([DateTime? referenceTime]) {
    if (referenceTime == null) {
      final persistedState = switch (lifecycleState.trim().toUpperCase()) {
        'NEW CARD' => NameCardState.newCard,
        'RENEWED' => NameCardState.renewed,
        'EXPIRED' => NameCardState.expired,
        'RECOVERY' => NameCardState.recovery,
        'DELETED' => NameCardState.deleted,
        _ => null,
      };
      if (persistedState != null) return persistedState;
    }

    final now = referenceTime ?? DateTime.now();
    final expiry = expiresAt;

    if (deletedAt != null) {
      final recoveryDeadline = deletedAt!.add(const Duration(days: 7));
      final expiryDeadline = expiry?.add(const Duration(days: 7));
      if (!now.isBefore(recoveryDeadline) ||
          (expiryDeadline != null && !now.isBefore(expiryDeadline))) {
        return NameCardState.deleted;
      }
      return NameCardState.recovery;
    }

    if (expiry != null && !now.isBefore(expiry)) {
      return now.isBefore(expiry.add(const Duration(days: 7)))
          ? NameCardState.expired
          : NameCardState.deleted;
    }

    if (renewalCount > 0) return NameCardState.renewed;
    return NameCardState.newCard;
  }

  bool canRenewAt([DateTime? referenceTime]) {
    final now = referenceTime ?? DateTime.now();
    final expiry = expiresAt;
    if (deletedAt != null || expiry == null) return false;

    return !now.isBefore(expiry) &&
        now.isBefore(expiry.add(const Duration(days: 7)));
  }

  bool canRecoverAt([DateTime? referenceTime]) {
    final now = referenceTime ?? DateTime.now();
    final archived = deletedAt;
    if (archived == null) return false;

    return now.isBefore(archived.add(const Duration(days: 7))) &&
        (expiresAt == null ||
            now.isBefore(expiresAt!.add(const Duration(days: 7))));
  }

  bool get canChange {
    final state = stateAt();
    return state == NameCardState.newCard ||
        state == NameCardState.renewed ||
        state == NameCardState.expired;
  }

  bool get canArchive => canChange;
}
