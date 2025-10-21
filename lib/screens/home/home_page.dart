import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../config/app_theme.dart';
import '../main_scaffold.dart';
import 'portfolio_detail_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const MainScaffold();
  }
}

// Home page content without scaffold (used inside MainScaffold)
class HomePageContent extends StatelessWidget {
  final Function(int)? onNavigateToTab;
  final VoidCallback? onNavigateToPortfolioDetail;

  const HomePageContent({
    super.key,
    this.onNavigateToTab,
    this.onNavigateToPortfolioDetail,
  });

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
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;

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
            children: <Widget>[
              const SizedBox(height: 20),
              // Main heading
              RichText(
                text: TextSpan(
                  text: 'Welcome back, ',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: 28,
                    color: AppTheme.primaryBlack,
                  ),
                  children: [
                    TextSpan(
                      text: _getDisplayName(user),
                      style: TextStyle(
                        color: AppTheme.riffGreen,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Top News Banner
              CyclingNewsBanner(onNavigateToTab: onNavigateToTab),
              const SizedBox(height: 24),

              // Agent Section
              _buildAgentSection(context, onNavigateToTab),
              const SizedBox(height: 24),

              // Agent Insight
              _buildAgentInsight(context, onNavigateToTab),
              const SizedBox(height: 24),

              // Portfolio Overview
              _buildPortfolioOverview(context, onNavigateToPortfolioDetail),
              const SizedBox(height: 16),

              // Banking Split
              _buildBankingSplit(context),
            ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAgentSection(BuildContext context, Function(int)? onNavigateToTab) {
    return GestureDetector(
      onTap: () {
        // Navigate to Agent tab (index 1)
        onNavigateToTab?.call(1);
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  Icons.psychology,
                  color: AppTheme.primaryBlack,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  '${_getDisplayName(FirebaseAuth.instance.currentUser)}\'s Agent',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
          const SizedBox(height: 20),
          _buildAgentMetric(
            context,
            Icons.rocket_launch,
            'Earning boost',
            '+1.52%',
          ),
          const SizedBox(height: 12),
          _buildAgentMetric(
            context,
            Icons.swap_horiz,
            'Smart moves',
            '2',
          ),
          const SizedBox(height: 12),
          _buildAgentMetric(
            context,
            Icons.trending_up,
            'Growth so far',
            '£1,200',
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildAgentMetric(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppTheme.textGray,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.primaryBlack,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.riffGreen,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAgentInsight(BuildContext context, Function(int)? onNavigateToTab) {
    return GestureDetector(
      onTap: () {
        // Navigate to Agent tab (index 1)
        onNavigateToTab?.call(1);
      },
      child: Container(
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
            Icon(
              Icons.chevron_right,
              color: AppTheme.textGray,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPortfolioOverview(BuildContext context, VoidCallback? onNavigateToPortfolioDetail) {
    return GestureDetector(
      onTap: () {
        onNavigateToPortfolioDetail?.call();
      },
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.riffGreen,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total portfolio',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '£0.00',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: 40,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '@ 0.00%',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'AER',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                Text(
                  ' | ',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
                Text(
                  'Gross',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.show_chart,
                  color: Colors.white.withOpacity(0.8),
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankingSplit(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBankingCategory(
          context,
          'Everyday',
          '£0.00',
          'Current Account',
          Icons.account_balance_wallet,
        ),
        const SizedBox(height: 12),
        _buildBankingCategory(
          context,
          'Instant Access Saving',
          '£0.00',
          'Instant Access',
          Icons.savings,
        ),
        const SizedBox(height: 12),
        _buildBankingCategory(
          context,
          'Term Saving',
          '£0.00',
          '>1 day saving',
          Icons.trending_up,
        ),
      ],
    );
  }

  Widget _buildBankingCategory(
    BuildContext context,
    String title,
    String amount,
    String subtitle,
    IconData icon, {
    bool isTotal = false,
  }) {
    return GestureDetector(
      onTap: () {
        // TODO: Navigate to detailed view
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isTotal ? AppTheme.backgroundGray : Colors.white,
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isTotal ? AppTheme.riffGreen.withOpacity(0.1) : AppTheme.backgroundGray,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isTotal ? AppTheme.riffGreen : AppTheme.primaryBlack,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textGray,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              amount,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 18,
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
      ),
    );
  }

}

// Cycling News Banner Widget
class CyclingNewsBanner extends StatefulWidget {
  final Function(int)? onNavigateToTab;

  const CyclingNewsBanner({super.key, this.onNavigateToTab});

  @override
  State<CyclingNewsBanner> createState() => _CyclingNewsBannerState();
}

class _CyclingNewsBannerState extends State<CyclingNewsBanner> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  int _nextIndex = 1;
  AnimationController? _animationController;

  final List<String> _newsItems = [
    'Nationwide launches new 5% ISA',
    'BOE holds rates at 4.5%',
    'New instant access account at 4.2% AER',
  ];

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    // Start the cycling timer
    Future.delayed(const Duration(seconds: 5), _cycleNews);
  }

  void _cycleNews() {
    if (!mounted || _animationController == null) return;

    // Prepare next index
    setState(() {
      _nextIndex = (_currentIndex + 1) % _newsItems.length;
    });

    // Slide up
    _animationController!.forward().then((_) {
      if (!mounted) return;

      // Update current index and reset animation
      setState(() {
        _currentIndex = _nextIndex;
        _animationController!.reset();
      });

      // Schedule next cycle
      Future.delayed(const Duration(seconds: 5), _cycleNews);
    });
  }

  @override
  void dispose() {
    _animationController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_animationController == null) {
      return GestureDetector(
        onTap: () {
          // Navigate to Banks tab (index 2)
          widget.onNavigateToTab?.call(2);
        },
        child: Container(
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
                  'Top News',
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
                  _newsItems[_currentIndex],
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.primaryBlack,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: AppTheme.textGray,
                size: 18,
              ),
            ],
          ),
        ),
      );
    }

    final slideUpAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -1),
    ).animate(CurvedAnimation(
      parent: _animationController!,
      curve: Curves.easeInOut,
    ));

    final fadeOutAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController!,
        curve: Curves.easeInOut,
      ),
    );

    final slideInAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController!,
      curve: Curves.easeInOut,
    ));

    final fadeInAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController!,
        curve: Curves.easeInOut,
      ),
    );

    return GestureDetector(
      onTap: () {
        // Navigate to Banks tab (index 2)
        widget.onNavigateToTab?.call(2);
      },
      child: Container(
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
                'Top News',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ClipRect(
                child: Stack(
                  children: [
                    // Current text sliding up
                    SlideTransition(
                      position: slideUpAnimation,
                      child: FadeTransition(
                        opacity: fadeOutAnimation,
                        child: Text(
                          _newsItems[_currentIndex],
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.primaryBlack,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    // Next text sliding up from below
                    SlideTransition(
                      position: slideInAnimation,
                      child: FadeTransition(
                        opacity: fadeInAnimation,
                        child: Text(
                          _newsItems[_nextIndex],
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.primaryBlack,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppTheme.textGray,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
