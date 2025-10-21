import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../config/app_theme.dart';
import 'transaction_log_page.dart';
import 'opportunity_detail_page.dart';

class AgentsPage extends StatefulWidget {
  const AgentsPage({super.key});

  @override
  State<AgentsPage> createState() => _AgentsPageState();
}

class _AgentsPageState extends State<AgentsPage> {
  String _selectedSaverType = 'Avg. Saver';
  String _selectedTimePeriod = 'Max';
  late PageController _chartPageController;
  int _currentChartPage = 0;

  @override
  void initState() {
    super.initState();
    _chartPageController = PageController();
  }

  @override
  void dispose() {
    _chartPageController.dispose();
    super.dispose();
  }

  String _getDisplayName(User? user) {
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      // Extract first name from display name
      final firstName = user.displayName!.split(' ').first;
      return firstName;
    }
    return user?.email ?? "User";
  }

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

          // Agent Header
          _buildAgentHeader(context),
          const SizedBox(height: 24),

          // Total Value Card
          _buildTotalValueCard(context),
          const SizedBox(height: 16),

          // Agent Settings Toggle
          _buildAgentSettingsToggle(context),
          const SizedBox(height: 12),

          // Transaction Log Button
          _buildTransactionLogButton(context),
          const SizedBox(height: 24),

          // Agent Insight Banner
          _buildAgentInsight(context),
          const SizedBox(height: 24),

          // Growth Chart
          _buildGrowthChart(context),
          const SizedBox(height: 24),

          // Account Distribution Bar Chart
          _buildAccountDistributionChart(context),
          const SizedBox(height: 24),

          // Identified Opportunities
          _buildIdentifiedOpportunities(context),
        ],
        ),
      ),
    );
  }

  Widget _buildAgentHeader(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = _getDisplayName(user);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.psychology,
              color: AppTheme.primaryBlack,
              size: 28,
            ),
            const SizedBox(width: 12),
            Text(
              '$displayName\'s Agent',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.sensors,
              color: AppTheme.riffGreen,
              size: 24,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Icon(
              Icons.trending_up,
              color: AppTheme.textGray,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              'Lifetime added value',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textGray,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.riffGreen,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '£5,200',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAgentSettingsToggle(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.settings,
            color: AppTheme.textGray,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'Agent Settings',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Icon(
          Icons.chevron_right,
          color: AppTheme.textGray,
          size: 20,
        ),
      ],
    );
  }

  Widget _buildTransactionLogButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const TransactionLogPage(),
          ),
        );
      },
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.receipt_long,
              color: AppTheme.textGray,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Transaction Log',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Icon(
            Icons.chevron_right,
            color: AppTheme.textGray,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildAgentInsight(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.riffGreen.withOpacity(0.1),
        border: Border.all(color: AppTheme.riffGreen.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.riffGreen,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Agent Insight',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 10,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '2 new opportunities to boost savings',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.primaryBlack,
                fontSize: 13,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrowthChart(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.show_chart,
                color: AppTheme.primaryBlack,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Performance',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.trending_up,
                        color: AppTheme.textGray,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '£10,018.79',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppTheme.primaryBlack,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.chevron_right,
                        color: AppTheme.textGray,
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Total value today',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textGray,
                    ),
                  ),
                ],
              ),
              Icon(
                Icons.info,
                color: AppTheme.textGray,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '£3,738.04',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.primaryBlack,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Net contributions',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textGray,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '+£6,280.75',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.primaryBlack,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Earnings',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textGray,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Line chart
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: AppTheme.backgroundGray,
              borderRadius: BorderRadius.circular(8),
            ),
            child: CustomPaint(
              painter: _PerformanceChartPainter(),
              child: Container(),
            ),
          ),
          const SizedBox(height: 16),
          // Time period buttons
          Center(
            child: Wrap(
              spacing: 6,
              alignment: WrapAlignment.center,
              children: [
                _buildTimePeriodButton(context, '3m'),
                _buildTimePeriodButton(context, '6m'),
                _buildTimePeriodButton(context, '1y'),
                _buildTimePeriodButton(context, 'Max'),
                _buildTimePeriodButton(context, 'Future'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Past performance is not a reliable guide to future gains. You may get back less than you invest.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textGray,
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTimePeriodButton(BuildContext context, String label) {
    final isSelected = _selectedTimePeriod == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTimePeriod = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.riffGreen : Colors.transparent,
          border: Border.all(
            color: isSelected ? AppTheme.riffGreen : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: isSelected ? Colors.white : AppTheme.textGray,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildTotalValueCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.riffGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Value',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '£85,370 @ 4.32%',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
              fontSize: 32,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),

          // Saver Type Toggle
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _buildSaverToggle('Low Saver', '@ 3.41%'),
                _buildSaverToggle('Avg. Saver', '@ 4.32%'),
                _buildSaverToggle('High Saver', '@ 4.51%'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaverToggle(String label, String rate) {
    final isSelected = _selectedSaverType == label;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedSaverType = label;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isSelected ? AppTheme.riffGreen : Colors.white.withOpacity(0.9),
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 11,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              Text(
                rate,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isSelected ? AppTheme.riffGreen : Colors.white.withOpacity(0.9),
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 11,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAgentSettingsCard(BuildContext context, String title, IconData icon) {
    return GestureDetector(
      onTap: () {
        // TODO: Navigate to detailed settings
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.backgroundGray,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: AppTheme.primaryBlack,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppTheme.textGray,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgentLiveDecision(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Agent Live Decision',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundGray,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Product',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textGray,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        'Amount',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textGray,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        'Rate',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textGray,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Example row - Instant Access
              _buildDecisionRow(
                context,
                'Instant Access',
                '',
                '',
                '<1 year',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Empty state
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.smart_toy,
                  size: 48,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 12),
                Text(
                  'No active decisions',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textGray,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Agent decisions will appear here',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textGray,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDecisionRow(
    BuildContext context,
    String product,
    String amount,
    String rate,
    String term,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  term,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textGray,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              amount,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              rate,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountDistributionChart(BuildContext context) {
    // Sample data for the bars (in GBP)
    // Note: <Xy bars are cumulative (e.g., <5y includes all accounts maturing in less than 5 years)

    // Total Account Distribution (Graph 1)
    final Map<String, double> totalAccountData = {
      'Current\nAccount': 2500,
      'Instant\nAccess': 5000,
      '<1y': 2000,
      '<2y': 3500,
      '<3y': 4500,
      '<4y': 5500,
      '<5y': 6000,
    };

    // Everyday Account Distribution (Graph 2) - subset of total
    final Map<String, double> everydayAccountData = {
      'Current\nAccount': 2500, // Same as total - all current account is everyday
      'Instant\nAccess': 3000, // ~60% of instant access
      '<1y': 1200, // ~60% of <1y
      '<2y': 2000, // ~57% of <2y
      '<3y': 2500, // ~56% of <3y
      '<4y': 3000, // ~55% of <4y
      '<5y': 3300, // ~55% of <5y
    };

    // ISA Account Distribution (Graph 3) - remaining subset of total
    // Note: No current account in ISA wrapper, so we exclude it
    final Map<String, double> isaAccountData = {
      'Instant\nAccess': 2000, // ~40% of instant access
      '<1y': 800, // ~40% of <1y
      '<2y': 1500, // ~43% of <2y
      '<3y': 2000, // ~44% of <3y
      '<4y': 2500, // ~45% of <4y
      '<5y': 2700, // ~45% of <5y
    };

    // Min and max settings for Current Account (sample values)
    final double minCurrentAccount = 1000;
    final double maxCurrentAccount = 3000;

    // Find max value across all datasets for consistent scaling
    final allValues = [
      ...totalAccountData.values,
      ...everydayAccountData.values,
      ...isaAccountData.values,
    ];
    final double maxValue = allValues.reduce((a, b) => a > b ? a : b);

    // Chart titles for each page
    final List<String> chartTitles = [
      'Account Distribution',
      'Everyday Account Distribution',
      'ISA Account Distribution',
    ];

    // Select the appropriate data based on the page
    final List<Map<String, double>> chartDataList = [
      totalAccountData,
      everydayAccountData,
      isaAccountData,
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.bar_chart,
                color: AppTheme.primaryBlack,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  chartTitles[_currentChartPage],
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // PageView with 3 different charts
          SizedBox(
            height: 220,
            child: PageView.builder(
              controller: _chartPageController,
              itemCount: 3,
              onPageChanged: (index) {
                setState(() {
                  _currentChartPage = index;
                });
              },
              itemBuilder: (context, pageIndex) {
                final chartData = chartDataList[pageIndex];
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: chartData.entries.map((entry) {
                    final isCurrentAccount = entry.key == 'Current\nAccount';
                    // Only show min/max lines for current account on the first graph
                    final showMinMaxLines = pageIndex == 0 && isCurrentAccount;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _buildBar(
                          context,
                          entry.key,
                          entry.value,
                          maxValue,
                          minLine: showMinMaxLines ? minCurrentAccount : null,
                          maxLine: showMinMaxLines ? maxCurrentAccount : null,
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),

          // Page indicators (dots)
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentChartPage == index
                      ? AppTheme.riffGreen
                      : Colors.grey.shade300,
                ),
              );
            }),
          ),

          // Legend for min/max lines (fixed height container to prevent jumping)
          const SizedBox(height: 20),
          SizedBox(
            height: 20, // Fixed height to match legend height
            child: _currentChartPage == 0
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLegendItem(context, 'Min', Colors.red),
                      const SizedBox(width: 16),
                      _buildLegendItem(context, 'Max', AppTheme.riffGreen),
                    ],
                  )
                : const SizedBox.shrink(), // Empty but maintains height
          ),
        ],
      ),
    );
  }

  Widget _buildBar(
    BuildContext context,
    String label,
    double value,
    double maxValue, {
    double? minLine,
    double? maxLine,
  }) {
    final barHeight = (value / maxValue) * 160; // 160 is max bar height
    final minLineHeight = minLine != null ? (minLine / maxValue) * 160 : null;
    final maxLineHeight = maxLine != null ? (maxLine / maxValue) * 160 : null;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Bar with lines
        SizedBox(
          height: 160,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // The bar
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  height: barHeight,
                  decoration: BoxDecoration(
                    color: AppTheme.riffGreen.withOpacity(0.8),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                  ),
                ),
              ),

              // Min line (red)
              if (minLineHeight != null)
                Positioned(
                  bottom: minLineHeight,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 2,
                    color: Colors.red,
                  ),
                ),

              // Max line (green)
              if (maxLineHeight != null)
                Positioned(
                  bottom: maxLineHeight,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 2,
                    color: AppTheme.riffGreen,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),

        // Label (fixed height to ensure alignment)
        SizedBox(
          height: 28, // Fixed height for 2 lines of text
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 9,
                fontWeight: FontWeight.w500,
                color: AppTheme.primaryBlack,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ),
        ),
        const SizedBox(height: 2),

        // Value
        Text(
          '£${value.toStringAsFixed(0)}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 9,
            color: AppTheme.textGray,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLegendItem(BuildContext context, String label, Color color) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 2,
          color: color,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 11,
            color: AppTheme.textGray,
          ),
        ),
      ],
    );
  }

  Widget _buildIdentifiedOpportunities(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.lightbulb_outline,
              color: AppTheme.primaryBlack,
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              'Identified Opportunities',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildOpportunityCard(
          context,
          fromAccount: 'Current Account',
          fromRate: 0.5,
          toAccount: 'Instant Access',
          toRate: 2.8,
          amount: 1000,
        ),
        const SizedBox(height: 12),
        _buildOpportunityCard(
          context,
          fromAccount: 'Savings Account1',
          fromRate: 3.2,
          toAccount: 'Savings Account2',
          toRate: 3.8,
          amount: 18000,
        ),
        const SizedBox(height: 12),
        _buildOpportunityCard(
          context,
          fromAccount: 'Savings Account3',
          fromRate: 1.8,
          toAccount: 'Savings Account4',
          toRate: 3.4,
          amount: 8000,
          fromAccountNote: '3.6% → 1.8%',
        ),
      ],
    );
  }

  Widget _buildOpportunityCard(
    BuildContext context, {
    required String fromAccount,
    required double fromRate,
    required String toAccount,
    required double toRate,
    required double amount,
    String? fromAccountNote,
  }) {
    // Calculate annual gain
    final rateDifference = toRate - fromRate;
    final annualGain = amount * (rateDifference / 100);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with amount
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '£${amount.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlack,
                    ),
                  ),
                  Text(
                    '+£${annualGain.round()}/year',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.riffGreen,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Movement details
          Row(
            children: [
              // From account
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'From',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textGray,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fromAccount,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (fromAccountNote != null) ...[
                      Text(
                        fromAccountNote,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ] else ...[
                      Text(
                        '$fromRate%',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textGray,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Arrow
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(
                  Icons.arrow_forward,
                  color: AppTheme.riffGreen,
                  size: 24,
                ),
              ),

              // To account
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'To',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textGray,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      toAccount,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$toRate%',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textGray,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _showDismissDialog(context);
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OpportunityDetailPage(
                          fromAccount: fromAccount,
                          fromRate: fromRate,
                          toAccount: toAccount,
                          toRate: toRate,
                          amount: amount,
                          fromAccountNote: fromAccountNote,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.riffGreen,
                    padding: const EdgeInsets.symmetric(vertical: 12),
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
    );
  }

  void _showDismissDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Dismiss Opportunity'),
          content: const Text('What would you like to do with this suggestion?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Remind me later',
                style: TextStyle(color: AppTheme.textGray),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Don\'t suggest again',
                style: TextStyle(color: AppTheme.riffGreen),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PerformanceChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Dummy data points for account balance (unpredictable fluctuations with long-term upward trend)
    final List<double> balanceData = [
      8000, 8450, 8420, 8600, 8150, 7950, 8300, 8750, 8720, 8700,
      8680, 8950, 9200, 9180, 9150, 9140, 9400, 9100, 8850, 9050,
      9500, 9480, 9850, 9820, 9400, 9650, 10100, 10050, 9700, 9950,
      10300, 10250, 10600, 10200, 10450, 10500,
    ];

    // Calculate earnings data (balance + 4% growth)
    final List<double> earningsData = balanceData.asMap().entries.map((entry) {
      int index = entry.key;
      double balance = entry.value;
      // Apply 4% growth progressively over time
      double growthFactor = 1 + (0.04 * (index / balanceData.length));
      return balance * growthFactor;
    }).toList();

    // Find min and max for scaling
    final allData = [...balanceData, ...earningsData];
    final double minValue = allData.reduce((a, b) => a < b ? a : b);
    final double maxValue = allData.reduce((a, b) => a > b ? a : b);
    final double range = maxValue - minValue;

    // Add padding for axes
    final double leftPadding = 45; // Space for Y-axis labels
    final double rightPadding = 10;
    final double topPadding = 10;
    final double bottomPadding = 30; // Space for X-axis labels

    final double chartWidth = size.width - leftPadding - rightPadding;
    final double chartHeight = size.height - topPadding - bottomPadding;

    // Helper function to convert data point to canvas position
    Offset dataToPosition(int index, double value, int dataLength) {
      final x = leftPadding + (index / (dataLength - 1)) * chartWidth;
      final y = topPadding + chartHeight - ((value - minValue) / range) * chartHeight;
      return Offset(x, y);
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 1;

    // Y-axis
    canvas.drawLine(
      Offset(leftPadding, topPadding),
      Offset(leftPadding, topPadding + chartHeight),
      axisPaint,
    );

    // X-axis
    canvas.drawLine(
      Offset(leftPadding, topPadding + chartHeight),
      Offset(leftPadding + chartWidth, topPadding + chartHeight),
      axisPaint,
    );

    // Draw Y-axis labels (in thousands)
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    final int numYLabels = 4;
    for (int i = 0; i <= numYLabels; i++) {
      final value = minValue + (range * i / numYLabels);
      final yPos = topPadding + chartHeight - (chartHeight * i / numYLabels);

      // Format value in thousands with £
      final labelText = '£${(value / 1000).toStringAsFixed(0)}k';

      textPainter.text = TextSpan(
        text: labelText,
        style: TextStyle(
          color: AppTheme.textGray,
          fontSize: 9,
          fontWeight: FontWeight.w500,
        ),
      );
      textPainter.layout();

      textPainter.paint(
        canvas,
        Offset(leftPadding - textPainter.width - 5, yPos - textPainter.height / 2),
      );
    }

    // Draw X-axis labels (months - showing 3 year span)
    final months = ['Jan', 'Apr', 'Jul', 'Oct', 'Jan', 'Apr', 'Jul', 'Oct', 'Jan', 'Apr', 'Jul', 'Oct'];
    final int numXLabels = 6; // Show 6 labels across the chart

    for (int i = 0; i < numXLabels; i++) {
      final xPos = leftPadding + (chartWidth * i / (numXLabels - 1));
      final monthIndex = (i * (months.length ~/ numXLabels)) % months.length;

      textPainter.text = TextSpan(
        text: months[monthIndex],
        style: TextStyle(
          color: AppTheme.textGray,
          fontSize: 9,
          fontWeight: FontWeight.w500,
        ),
      );
      textPainter.layout();

      textPainter.paint(
        canvas,
        Offset(xPos - textPainter.width / 2, topPadding + chartHeight + 5),
      );
    }

    // Draw balance line (blue)
    final balancePaint = Paint()
      ..color = AppTheme.accentBlue
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final balancePath = Path();
    for (int i = 0; i < balanceData.length; i++) {
      final position = dataToPosition(i, balanceData[i], balanceData.length);
      if (i == 0) {
        balancePath.moveTo(position.dx, position.dy);
      } else {
        balancePath.lineTo(position.dx, position.dy);
      }
    }
    canvas.drawPath(balancePath, balancePaint);

    // Draw earnings line (green)
    final earningsPaint = Paint()
      ..color = AppTheme.riffGreen
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final earningsPath = Path();
    for (int i = 0; i < earningsData.length; i++) {
      final position = dataToPosition(i, earningsData[i], earningsData.length);
      if (i == 0) {
        earningsPath.moveTo(position.dx, position.dy);
      } else {
        earningsPath.lineTo(position.dx, position.dy);
      }
    }
    canvas.drawPath(earningsPath, earningsPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
