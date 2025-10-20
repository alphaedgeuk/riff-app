/// Model for interest rate band
class InterestRateBand {
  final double minBalance;
  final double? maxBalance;
  final double interestRate;

  InterestRateBand({
    required this.minBalance,
    this.maxBalance,
    required this.interestRate,
  });

  factory InterestRateBand.fromJson(Map<String, dynamic> json) {
    return InterestRateBand(
      minBalance: (json['minBalance'] as num).toDouble(),
      maxBalance: json['maxBalance'] != null ? (json['maxBalance'] as num).toDouble() : null,
      interestRate: (json['interestRate'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'minBalance': minBalance,
      'maxBalance': maxBalance,
      'interestRate': interestRate,
    };
  }

  /// Format the balance range as a string (e.g., "£0-£2.5K" or "£5K+")
  String get balanceRangeFormatted {
    final minFormatted = _formatCurrency(minBalance);

    // If no maxBalance, show as "£5K+"
    if (maxBalance == null) {
      return '$minFormatted+';
    }

    final maxFormatted = _formatCurrency(maxBalance!);
    return '$minFormatted-$maxFormatted';
  }

  /// Format the interest rate as a percentage string (e.g., "5.1%")
  String get interestRateFormatted {
    return '${interestRate.toStringAsFixed(1)}%';
  }

  String _formatCurrency(double amount) {
    if (amount >= 1000000) {
      return '£${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '£${(amount / 1000).toStringAsFixed(0)}K';
    } else {
      return '£${amount.toStringAsFixed(0)}';
    }
  }
}

/// Model for account metadata
class AccountMetadata {
  final String id;
  final String bankName;
  final String accountName;
  final String? logoPath;
  final List<InterestRateBand> interestRateBands;

  AccountMetadata({
    required this.id,
    required this.bankName,
    required this.accountName,
    this.logoPath,
    required this.interestRateBands,
  });

  factory AccountMetadata.fromJson(Map<String, dynamic> json) {
    return AccountMetadata(
      id: json['id'] as String,
      bankName: json['bankName'] as String,
      accountName: json['accountName'] as String,
      logoPath: json['logoPath'] as String?,
      interestRateBands: (json['interestRateBands'] as List<dynamic>)
          .map((band) => InterestRateBand.fromJson(band as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bankName': bankName,
      'accountName': accountName,
      'logoPath': logoPath,
      'interestRateBands': interestRateBands.map((band) => band.toJson()).toList(),
    };
  }
}
