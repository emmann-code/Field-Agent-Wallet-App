// ─── Enums ────────────────────────────────────────────────────────────────────

enum TransactionType { cashIn, cashOut }

enum TransactionStatus { pending, syncing, synced, failed }

extension TransactionStatusX on TransactionStatus {
  String get label {
    switch (this) {
      case TransactionStatus.synced:
        return 'Synced';
      case TransactionStatus.pending:
        return 'Pending';
      case TransactionStatus.syncing:
        return 'Syncing…';
      case TransactionStatus.failed:
        return 'Failed';
    }
  }
}

// ─── Customer ─────────────────────────────────────────────────────────────────

class Customer {
  final String id;
  final String name;
  final String phoneNumber;
  final String accountNumber;
  final DateTime createdAt;

  const Customer({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.accountNumber,
    required this.createdAt,
  });

  factory Customer.fromMap(Map<String, dynamic> map) => Customer(
    id: map['id'] as String,
    name: map['name'] as String,
    phoneNumber: map['phoneNumber'] as String,
    accountNumber: map['accountNumber'] as String,
    createdAt: DateTime.parse(map['createdAt'] as String),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'phoneNumber': phoneNumber,
    'accountNumber': accountNumber,
    'createdAt': createdAt.toIso8601String(),
  };

  /// Returns initials (up to 2 chars) for avatar display.
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.trim().substring(0, 1).toUpperCase();
  }
}

// ─── Agent ────────────────────────────────────────────────────────────────────

class Agent {
  final String id;
  final String name;
  final String email;
  final String token;
  final DateTime tokenExpiry;

  const Agent({
    required this.id,
    required this.name,
    required this.email,
    required this.token,
    required this.tokenExpiry,
  });

  factory Agent.fromJson(Map<String, dynamic> json) => Agent(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    token: json['token'] as String,
    tokenExpiry: DateTime.parse(json['tokenExpiry'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'token': token,
    'tokenExpiry': tokenExpiry.toIso8601String(),
  };

  bool get isTokenValid => tokenExpiry.isAfter(DateTime.now());

  /// E.g. "Emeka O."
  String get shortName {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0]} ${parts[1][0]}.';
    return name;
  }

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.trim().substring(0, 1).toUpperCase();
  }
}

// ─── LocalTransaction ─────────────────────────────────────────────────────────

class LocalTransaction {
  final String id;
  final String customerId;
  final double amount;
  final TransactionType transactionType;
  final TransactionStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String notes;
  final int syncAttempts;

  const LocalTransaction({
    required this.id,
    required this.customerId,
    required this.amount,
    required this.transactionType,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.notes,
    required this.syncAttempts,
  });

  factory LocalTransaction.fromMap(Map<String, dynamic> map) =>
      LocalTransaction(
        id: map['id'] as String,
        customerId: map['customerId'] as String,
        amount: (map['amount'] as num).toDouble(),
        transactionType: map['transactionType'] == 'cashIn'
            ? TransactionType.cashIn
            : TransactionType.cashOut,
        status: _parseStatus(map['status'] as String),
        createdAt: DateTime.parse(map['createdAt'] as String),
        updatedAt: DateTime.parse(map['updatedAt'] as String),
        notes: (map['notes'] as String?) ?? '',
        syncAttempts: (map['syncAttempts'] as int?) ?? 0,
      );

  Map<String, dynamic> toMap() => {
    'id': id,
    'customerId': customerId,
    'amount': amount,
    'transactionType': transactionType == TransactionType.cashIn
        ? 'cashIn'
        : 'cashOut',
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'notes': notes,
    'syncAttempts': syncAttempts,
  };

  static TransactionStatus _parseStatus(String s) {
    switch (s) {
      case 'syncing':
        return TransactionStatus.syncing;
      case 'synced':
        return TransactionStatus.synced;
      case 'failed':
        return TransactionStatus.failed;
      default:
        return TransactionStatus.pending;
    }
  }

  LocalTransaction copyWith({
    TransactionStatus? status,
    int? syncAttempts,
    String? notes,
    DateTime? updatedAt,
  }) => LocalTransaction(
    id: id,
    customerId: customerId,
    amount: amount,
    transactionType: transactionType,
    status: status ?? this.status,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    notes: notes ?? this.notes,
    syncAttempts: syncAttempts ?? this.syncAttempts,
  );

  bool get isCashIn => transactionType == TransactionType.cashIn;
}
