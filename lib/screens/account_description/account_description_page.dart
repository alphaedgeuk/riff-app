import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/account_metadata.dart';
import 'fscs_info_page.dart';
import 'terms_conditions_page.dart';

class AccountDescriptionPage extends StatelessWidget {
  final AccountMetadata accountMetadata;

  const AccountDescriptionPage({
    super.key,
    required this.accountMetadata,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeScreen = screenWidth > 600;

    final scaffold = Scaffold(
      appBar: AppBar(
        title: const Text('Account Details'),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.primaryBlack,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bank Name
            Text(
              accountMetadata.bankName,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),

            // Account Name
            Text(
              accountMetadata.accountName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppTheme.textGray,
              ),
            ),
            const SizedBox(height: 32),

            // Interest Rate Bands Section
            _buildSection(
              context,
              title: 'Interest Rate Bands',
              child: Column(
                children: accountMetadata.interestRateBands.map((band) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          band.balanceRangeFormatted,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.riffGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            band.interestRateFormatted,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppTheme.riffGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            // Term Section
            _buildSection(
              context,
              title: 'Term',
              child: Text(
                '5 years',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 24),

            // Notice Period Section
            _buildSection(
              context,
              title: 'Notice Period',
              child: Text(
                '90 days notice required for withdrawals',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 24),

            // FSCS Protection Section (Clickable)
            _buildClickableSection(
              context,
              title: 'FSCS Protection',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FscsInfoPage(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // Terms & Conditions Section (Clickable)
            _buildClickableSection(
              context,
              title: 'Terms & Conditions',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TermsConditionsPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );

    // On large screens, wrap in iPhone case. On mobile, show directly.
    if (isLargeScreen) {
      return Center(
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: 428,  // iPhone 14 Pro Max width
            maxHeight: 926, // iPhone 14 Pro Max height
          ),
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.black,
              width: 12,
            ),
            borderRadius: BorderRadius.circular(50),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(38),
            child: scaffold,
          ),
        ),
      );
    }

    return scaffold;
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildClickableSection(
    BuildContext context, {
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppTheme.textGray,
            ),
          ],
        ),
      ),
    );
  }
}
