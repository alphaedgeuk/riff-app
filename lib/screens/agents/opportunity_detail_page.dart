import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../account_description/fscs_info_page.dart';
import '../account_description/terms_conditions_page.dart';

class OpportunityDetailPage extends StatelessWidget {
  final String fromAccount;
  final double fromRate;
  final String toAccount;
  final double toRate;
  final double amount;
  final String? fromAccountNote;

  const OpportunityDetailPage({
    super.key,
    required this.fromAccount,
    required this.fromRate,
    required this.toAccount,
    required this.toRate,
    required this.amount,
    this.fromAccountNote,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeScreen = screenWidth > 600;

    // Calculate annual gain
    final rateDifference = toRate - fromRate;
    final annualGain = amount * (rateDifference / 100);

    final scaffold = Scaffold(
      appBar: AppBar(
        title: const Text('Opportunity Details'),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.primaryBlack,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Agent Suggested Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.riffGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Agent Suggested',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.riffGreen,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Amount Section
            _buildDetailRow(
              context,
              label: 'Amount',
              value: '£${amount.toStringAsFixed(2)}',
              isLarge: true,
            ),
            const SizedBox(height: 16),

            // Annual Gain
            _buildDetailRow(
              context,
              label: 'Annual Gain',
              value: '+£${annualGain.toStringAsFixed(2)}/year',
              valueColor: AppTheme.riffGreen,
            ),
            const SizedBox(height: 24),

            // From Section
            Container(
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
                    'From',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(context, label: 'Bank', value: fromAccount),
                  const SizedBox(height: 8),
                  if (fromAccountNote != null)
                    _buildDetailRow(
                      context,
                      label: 'Rate Change',
                      value: fromAccountNote!,
                      valueColor: Colors.red,
                    )
                  else
                    _buildDetailRow(
                      context,
                      label: 'Current Rate',
                      value: '$fromRate%',
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Arrow icon
            Center(
              child: Icon(
                Icons.arrow_downward,
                color: AppTheme.riffGreen,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),

            // To Section
            Container(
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
                    'To',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(context, label: 'Bank', value: toAccount),
                  const SizedBox(height: 8),
                  _buildDetailRow(context, label: 'New Rate', value: '$toRate%'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // FSCS Protection (Clickable)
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

            // Terms & Conditions (Clickable)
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
            const SizedBox(height: 32),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    child: Text(
                      'Dismiss',
                      style: TextStyle(
                        color: AppTheme.textGray,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // TODO: Accept action
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.riffGreen,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Accept',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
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

  Widget _buildDetailRow(
    BuildContext context, {
    required String label,
    required String value,
    bool isLarge = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textGray,
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            style: isLarge
                ? Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? AppTheme.primaryBlack,
                  )
                : Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? AppTheme.primaryBlack,
                  ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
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
