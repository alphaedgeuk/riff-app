import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../config/app_theme.dart';

class BanksPage extends StatelessWidget {
  const BanksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
        },
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // Accounts Available Header
            Row(
              children: [
                Icon(
                  Icons.credit_card,
                  color: AppTheme.primaryBlack,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Accounts Available',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Accounts Available Cards (Horizontal Scroll)
            SizedBox(
              height: 240,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildAccountCard(
                    context,
                    bankName: 'Nationwide',
                    accountType: 'FlexDirect',
                    rates: [
                      {'amount': '£0-£2,500', 'rate': '5.0%'},
                      {'amount': '£2,500+', 'rate': '3.5%'},
                    ],
                    totalInvested: '£2,500',
                  ),
                  const SizedBox(width: 12),
                  _buildAccountCard(
                    context,
                    bankName: 'HSBC',
                    accountType: 'Fixed Rate Bond',
                    rates: [
                      {'amount': '£1,000-£10,000', 'rate': '4.8%'},
                      {'amount': '£10,000+', 'rate': '5.1%'},
                    ],
                    totalInvested: '£15,000',
                  ),
                  const SizedBox(width: 12),
                  _buildAccountCard(
                    context,
                    bankName: 'Barclays',
                    accountType: 'Blue Rewards',
                    rates: [
                      {'amount': 'All balances', 'rate': '2.8%'},
                    ],
                    totalInvested: '£0',
                  ),
                  const SizedBox(width: 12),
                  _buildAccountCard(
                    context,
                    bankName: 'Santander',
                    accountType: 'Edge Saver',
                    rates: [
                      {'amount': '£0-£4,000', 'rate': '4.5%'},
                      {'amount': '£4,000+', 'rate': '3.8%'},
                    ],
                    totalInvested: '£5,000',
                  ),
                  const SizedBox(width: 12),
                  _buildAccountCard(
                    context,
                    bankName: 'Lloyds',
                    accountType: 'Club Lloyds',
                    rates: [
                      {'amount': 'All balances', 'rate': '3.2%'},
                    ],
                    totalInvested: '£0',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Banking News Header
            Row(
              children: [
                Icon(
                  Icons.newspaper,
                  color: AppTheme.primaryBlack,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Banking News',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // News Feed (Fixed Height with Scroll)
            SizedBox(
              height: 500,
              child: ListView(
                children: [
            _buildNewsItem(
              context,
              headline: 'Bank of England holds interest rates at 4.5%',
              source: 'Financial Times',
              timeAgo: '2 hours ago',
              category: 'Rates',
            ),
            const SizedBox(height: 12),
            _buildNewsItem(
              context,
              headline: 'Nationwide launches new 5.2% easy access savings account',
              source: 'MoneySavingExpert',
              timeAgo: '5 hours ago',
              category: 'Savings',
            ),
            const SizedBox(height: 12),
            _buildNewsItem(
              context,
              headline: 'New ISA rules announced for 2025 tax year',
              source: 'Gov.uk',
              timeAgo: '1 day ago',
              category: 'ISAs',
            ),
            const SizedBox(height: 12),
            _buildNewsItem(
              context,
              headline: 'HSBC increases fixed rate bond to 4.8% AER',
              source: 'This is Money',
              timeAgo: '1 day ago',
              category: 'Bonds',
            ),
            const SizedBox(height: 12),
            _buildNewsItem(
              context,
              headline: 'Inflation falls to 2.1%, lowest in three years',
              source: 'BBC News',
              timeAgo: '2 days ago',
              category: 'Economy',
            ),
            const SizedBox(height: 12),
            _buildNewsItem(
              context,
              headline: 'Best savings rates comparison: Top 10 accounts this week',
              source: 'Which?',
              timeAgo: '3 days ago',
              category: 'Savings',
            ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountCard(
    BuildContext context, {
    required String bankName,
    required String accountType,
    required List<Map<String, String>> rates,
    required String totalInvested,
  }) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bank name and account type
          Text(
            bankName,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            accountType,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textGray,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),

          // Interest rates
          ...rates.map((rate) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  rate['amount']!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textGray,
                    fontSize: 12,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.riffGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    rate['rate']!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.riffGreen,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          )),

          const Spacer(),

          // Total invested
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.backgroundGray,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total invested',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textGray,
                    fontSize: 11,
                  ),
                ),
                Text(
                  totalInvested,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewsItem(
    BuildContext context, {
    required String headline,
    required String source,
    required String timeAgo,
    required String category,
  }) {
    return GestureDetector(
      onTap: () {
        // TODO: Open news article
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category tag
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.riffGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                category,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.riffGreen,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Headline
            Text(
              headline,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 8),

            // Source and time
            Row(
              children: [
                Text(
                  source,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textGray,
                    fontSize: 12,
                  ),
                ),
                Text(
                  ' • ',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textGray,
                    fontSize: 12,
                  ),
                ),
                Text(
                  timeAgo,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textGray,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
