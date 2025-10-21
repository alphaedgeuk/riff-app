import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/app_theme.dart';
import '../../services/riff_api_service.dart';
import '../../models/account_metadata.dart';
import '../../models/account.dart';
import '../../models/news.dart';
import '../account_description/account_description_page.dart';

class BanksPage extends StatefulWidget {
  const BanksPage({super.key});

  @override
  State<BanksPage> createState() => _BanksPageState();
}

class _BanksPageState extends State<BanksPage> {
  final RiffApiService _apiService = RiffApiService();
  List<Account>? _userAccounts;
  List<AccountMetadata>? _marketAccounts;
  List<News>? _news;
  bool _isLoadingUserAccounts = true;
  bool _isLoadingMarketAccounts = true;
  bool _isLoadingNews = true;
  String? _userAccountsErrorMessage;
  String? _marketAccountsErrorMessage;
  String? _newsErrorMessage;

  @override
  void initState() {
    super.initState();
    _loadUserAccounts();
    _loadMarketAccounts();
    _loadNews();
  }

  Future<void> _loadUserAccounts() async {
    setState(() {
      _isLoadingUserAccounts = true;
      _userAccountsErrorMessage = null;
    });

    try {
      final accounts = await _apiService.getAccounts();
      setState(() {
        _userAccounts = accounts;
        _isLoadingUserAccounts = false;
      });
    } catch (e) {
      setState(() {
        _userAccountsErrorMessage = e.toString();
        _isLoadingUserAccounts = false;
      });
    }
  }

  Future<void> _loadMarketAccounts() async {
    setState(() {
      _isLoadingMarketAccounts = true;
      _marketAccountsErrorMessage = null;
    });

    try {
      final accounts = await _apiService.getAccountMetadata();
      setState(() {
        _marketAccounts = accounts;
        _isLoadingMarketAccounts = false;
      });
    } catch (e) {
      setState(() {
        _marketAccountsErrorMessage = e.toString();
        _isLoadingMarketAccounts = false;
      });
    }
  }

  Future<void> _loadNews() async {
    setState(() {
      _isLoadingNews = true;
      _newsErrorMessage = null;
    });

    try {
      final news = await _apiService.getNews();
      setState(() {
        _news = news;
        _isLoadingNews = false;
      });
    } catch (e) {
      setState(() {
        _newsErrorMessage = e.toString();
        _isLoadingNews = false;
      });
    }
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
                  'News',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                if (_isLoadingNews)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                if (!_isLoadingNews && !(_newsErrorMessage != null))
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 20),
                    onPressed: _loadNews,
                    tooltip: 'Refresh',
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Top Stories Section
            _buildNewsSection(
              context,
              title: 'Top',
              news: _news?.where((n) => n.isTop).toList(),
              isLoading: _isLoadingNews,
              errorMessage: _newsErrorMessage,
            ),
            const SizedBox(height: 16),

            // Recent Stories Section
            _buildNewsSection(
              context,
              title: 'Recent',
              news: _news?.where((n) => !n.isTop).toList(),
              isLoading: _isLoadingNews,
              errorMessage: _newsErrorMessage,
            ),
            const SizedBox(height: 32),

            // Your Accounts Header
            Row(
              children: [
                Icon(
                  Icons.account_balance_wallet,
                  color: AppTheme.primaryBlack,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Your Accounts',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                if (_isLoadingUserAccounts)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                if (!_isLoadingUserAccounts && !(_userAccountsErrorMessage != null))
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 20),
                    onPressed: _loadUserAccounts,
                    tooltip: 'Refresh',
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Error message for user accounts
            if (_userAccountsErrorMessage != null && !_isLoadingUserAccounts)
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Failed to load your accounts',
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _userAccountsErrorMessage!,
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // User Accounts Cards
            if (_userAccounts != null && _userAccounts!.isNotEmpty)
              SizedBox(
                height: 180,
                child: ListView.separated(
                  itemCount: _userAccounts!.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final account = _userAccounts![index];
                    return _buildUserAccountCard(
                      context,
                      account: account,
                    );
                  },
                ),
              ),

            // Show loading indicator for user accounts
            if (_isLoadingUserAccounts)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40.0),
                  child: CircularProgressIndicator(),
                ),
              ),

            // Show empty state for user accounts
            if (!_isLoadingUserAccounts && _userAccounts != null && _userAccounts!.isEmpty && _userAccountsErrorMessage == null)
              Container(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Text(
                    'No accounts yet',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textGray,
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 32),

            // Wider Market Header
            Row(
              children: [
                Icon(
                  Icons.credit_card,
                  color: AppTheme.primaryBlack,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Wider Market',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                if (_isLoadingMarketAccounts)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                if (!_isLoadingMarketAccounts && !(_marketAccountsErrorMessage != null))
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 20),
                    onPressed: _loadMarketAccounts,
                    tooltip: 'Refresh',
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Error message for market accounts
            if (_marketAccountsErrorMessage != null && !_isLoadingMarketAccounts)
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Failed to load market accounts',
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _marketAccountsErrorMessage!,
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Market Accounts Cards
            if (_marketAccounts != null && _marketAccounts!.isNotEmpty)
              SizedBox(
                height: 180,
                child: ListView.separated(
                  itemCount: _marketAccounts!.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final account = _marketAccounts![index];
                    return _buildMarketAccountCard(
                      context,
                      account: account,
                    );
                  },
                ),
              ),

            // Show loading indicator for market accounts
            if (_isLoadingMarketAccounts)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40.0),
                  child: CircularProgressIndicator(),
                ),
              ),

            // Show empty state for market accounts
            if (!_isLoadingMarketAccounts && _marketAccounts != null && _marketAccounts!.isEmpty && _marketAccountsErrorMessage == null)
              Container(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Text(
                    'No accounts available',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textGray,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserAccountCard(
    BuildContext context, {
    required Account account,
  }) {
    final metadata = account.accountMetadata;

    return GestureDetector(
      onTap: () {
        if (metadata != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AccountDescriptionPage(
                accountMetadata: metadata,
              ),
            ),
          );
        }
      },
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Bank name and account type
          Text(
            metadata?.bankName ?? 'Unknown Bank',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            metadata?.accountName ?? 'Unknown Account',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textGray,
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),

          // Balance
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Balance',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textGray,
                  fontSize: 11,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.riffGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  account.balanceFormatted,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.riffGreen,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildMarketAccountCard(
    BuildContext context, {
    required AccountMetadata account,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AccountDescriptionPage(
              accountMetadata: account,
            ),
          ),
        );
      },
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Bank name and account type
          Text(
            account.bankName,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            account.accountName,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textGray,
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),

          // Interest rates from bands
          ...account.interestRateBands.map((band) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    band.balanceRangeFormatted,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textGray,
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.riffGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    band.interestRateFormatted,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.riffGreen,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
        ),
      ),
    );
  }

  Widget _buildNewsSection(
    BuildContext context, {
    required String title,
    required List<News>? news,
    required bool isLoading,
    required String? errorMessage,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),

          // Loading state
          if (isLoading)
            const SizedBox(
              height: 280,
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),

          // Error state
          if (!isLoading && errorMessage != null)
            SizedBox(
              height: 280,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade700, size: 32),
                      const SizedBox(height: 8),
                      Text(
                        'Failed to load news',
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        errorMessage,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Empty state
          if (!isLoading && errorMessage == null && (news == null || news.isEmpty))
            SizedBox(
              height: 280,
              child: Center(
                child: Text(
                  'No news available',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textGray,
                  ),
                ),
              ),
            ),

          // News items
          if (!isLoading && errorMessage == null && news != null && news.isNotEmpty)
            SizedBox(
              height: 280,
              child: ListView.separated(
                itemCount: news.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _buildNewsItem(context, news: news[index]);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNewsItem(
    BuildContext context, {
    required News news,
  }) {
    return GestureDetector(
      onTap: () async {
        final url = Uri.parse(news.link);
        if (await canLaunchUrl(url)) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        }
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Headline
                Text(
                  news.headline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
                      news.source,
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
                      news.timeAgo,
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
          // Floating category badge
          Positioned(
            top: -5,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.riffGreen,
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                news.category,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 9,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
