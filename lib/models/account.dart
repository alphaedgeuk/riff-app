import 'account_metadata.dart';

/// Model for transaction
class Transaction {
  final DateTime? transactionDate;
  final String? description;
  final double? amount;
  final double? balanceAfter;
  final String? category;

  Transaction({
    this.transactionDate,
    this.description,
    this.amount,
    this.balanceAfter,
    this.category,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      transactionDate: json['transactionDate'] != null
          ? DateTime.parse(json['transactionDate'] as String)
          : null,
      description: json['description'] as String?,
      amount: json['amount'] != null ? (json['amount'] as num).toDouble() : null,
      balanceAfter: json['balanceAfter'] != null ? (json['balanceAfter'] as num).toDouble() : null,
      category: json['category'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transactionDate': transactionDate?.toIso8601String(),
      'description': description,
      'amount': amount,
      'balanceAfter': balanceAfter,
      'category': category,
    };
  }
}

/// Model for user account response from the API
class Account {
  final String id;
  final String userId;
  final String accountMetadataId;
  final AccountMetadata? accountMetadata;
  final double balance;
  final List<Transaction> transactions;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Account({
    required this.id,
    required this.userId,
    required this.accountMetadataId,
    this.accountMetadata,
    required this.balance,
    required this.transactions,
    this.createdAt,
    this.updatedAt,
  });

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      id: json['id'] as String,
      userId: json['userId'] as String,
      accountMetadataId: json['accountMetadataId'] as String,
      accountMetadata: json['accountMetadata'] != null
          ? AccountMetadata.fromJson(json['accountMetadata'] as Map<String, dynamic>)
          : null,
      balance: (json['balance'] as num).toDouble(),
      transactions: (json['transactions'] as List<dynamic>)
          .map((t) => Transaction.fromJson(t as Map<String, dynamic>))
          .toList(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'accountMetadataId': accountMetadataId,
      'accountMetadata': accountMetadata?.toJson(),
      'balance': balance,
      'transactions': transactions.map((t) => t.toJson()).toList(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Format balance as currency string
  String get balanceFormatted {
    return '£${balance.toStringAsFixed(2)}';
  }
}
