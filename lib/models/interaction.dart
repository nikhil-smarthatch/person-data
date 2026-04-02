enum InteractionType {
  call,
  meeting,
  email,
  message,
  other,
}

extension InteractionTypeExtension on InteractionType {
  String get displayName {
    switch (this) {
      case InteractionType.call:
        return 'Call';
      case InteractionType.meeting:
        return 'Meeting';
      case InteractionType.email:
        return 'Email';
      case InteractionType.message:
        return 'Message';
      case InteractionType.other:
        return 'Other';
    }
  }

  String get iconName {
    switch (this) {
      case InteractionType.call:
        return 'phone';
      case InteractionType.meeting:
        return 'event';
      case InteractionType.email:
        return 'email';
      case InteractionType.message:
        return 'message';
      case InteractionType.other:
        return 'notes';
    }
  }

  String get storageValue {
    return name;
  }

  static InteractionType fromString(String value) {
    return InteractionType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => InteractionType.other,
    );
  }
}

class Interaction {
  final String id;
  final String personId;
  final InteractionType type;
  String? notes;
  final DateTime date;

  Interaction({
    required this.id,
    required this.personId,
    required this.type,
    this.notes,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'personId': personId,
      'type': type.storageValue,
      'notes': notes,
      'date': date.toIso8601String(),
    };
  }

  factory Interaction.fromMap(Map<String, dynamic> map) {
    return Interaction(
      id: map['id'] as String,
      personId: map['personId'] as String,
      type: InteractionTypeExtension.fromString(map['type'] as String),
      notes: map['notes'] as String?,
      date: DateTime.parse(map['date'] as String),
    );
  }

  Interaction copyWith({
    String? id,
    String? personId,
    InteractionType? type,
    String? notes,
    DateTime? date,
  }) {
    return Interaction(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      type: type ?? this.type,
      notes: notes ?? this.notes,
      date: date ?? this.date,
    );
  }

  @override
  String toString() {
    return 'Interaction(personId: $personId, type: ${type.displayName}, date: $date)';
  }
}
