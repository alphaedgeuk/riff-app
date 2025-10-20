import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../config/app_theme.dart';
import '../../widgets/profile/profile_photo_upload_widget.dart';
import '../../widgets/profile/profile_name_widget.dart';
import '../../services/riff_api_service.dart';
import '../../models/client.dart';

// Full page with scaffold (for backwards compatibility)
class CustomProfilePage extends StatelessWidget {
  const CustomProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          TextButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
            child: const Text('Sign Out'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: const ProfilePageContent(),
    );
  }
}

// Profile page content without scaffold (used inside MainScaffold)
class ProfilePageContent extends StatefulWidget {
  const ProfilePageContent({super.key});

  @override
  State<ProfilePageContent> createState() => _ProfilePageContentState();
}

class _ProfilePageContentState extends State<ProfilePageContent> {
  final RiffApiService _apiService = RiffApiService();
  Client? _clientData;
  bool _isLoading = true;
  String? _errorMessage;
  String? _authToken;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      final client = await _apiService.getMe();
      final token = user != null ? await user.getIdToken() : null;

      setState(() {
        _clientData = client;
        _authToken = token;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Profile',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _loadUserData,
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: 40),

          // Profile photo section
          const ProfilePhotoUploadWidget(),
          const SizedBox(height: 32),

          // Name section
          ProfileNameWidget(user: user),
          const SizedBox(height: 40),

          // Loading indicator
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(40.0),
                child: CircularProgressIndicator(),
              ),
            ),

          // Error message
          if (_errorMessage != null && !_isLoading)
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
                          'Failed to load profile data',
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _errorMessage!,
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

          // Account information section
          if (_clientData != null && !_isLoading) ...[
            Text(
              'Account Information',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundGray,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_clientData!.status != null) ...[
                      _buildInfoRow(
                        context,
                        'Status',
                        _clientData!.status!,
                      ),
                      const SizedBox(height: 20),
                    ],
                    _buildInfoRow(
                      context,
                      'Email',
                      _clientData!.email,
                    ),
                    const SizedBox(height: 20),
                    _buildInfoRow(
                      context,
                      'Email Verified',
                      _clientData!.emailVerified ? 'Yes' : 'No',
                    ),
                    if (_clientData!.uid.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _buildInfoRow(
                        context,
                        'User ID',
                        _clientData!.uid,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Personal information section
            if (_clientData!.firstName != null ||
                _clientData!.lastName != null ||
                _clientData!.dateOfBirth != null ||
                _clientData!.nationality != null) ...[
              Text(
                'Personal Information',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundGray,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_clientData!.firstName != null) ...[
                        _buildInfoRow(
                          context,
                          'First Name',
                          _clientData!.firstName!,
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (_clientData!.lastName != null) ...[
                        _buildInfoRow(
                          context,
                          'Last Name',
                          _clientData!.lastName!,
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (_clientData!.dateOfBirth != null) ...[
                        _buildInfoRow(
                          context,
                          'Date of Birth',
                          _clientData!.dateOfBirth!,
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (_clientData!.nationality != null)
                        _buildInfoRow(
                          context,
                          'Nationality',
                          _clientData!.nationality!,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],

            // Contact information section
            if (_clientData!.phoneNumber != null) ...[
              Text(
                'Contact Information',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundGray,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow(
                        context,
                        'Phone Number',
                        _clientData!.phoneNumber!,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],

            // Address information section
            if (_clientData!.address != null) ...[
              Text(
                'Address',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundGray,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_clientData!.address!.addressLine1 != null) ...[
                        _buildInfoRow(
                          context,
                          'Address Line 1',
                          _clientData!.address!.addressLine1!,
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (_clientData!.address!.addressLine2 != null) ...[
                        _buildInfoRow(
                          context,
                          'Address Line 2',
                          _clientData!.address!.addressLine2!,
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (_clientData!.address!.cityOrTown != null) ...[
                        _buildInfoRow(
                          context,
                          'City/Town',
                          _clientData!.address!.cityOrTown!,
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (_clientData!.address!.postcode != null)
                        _buildInfoRow(
                          context,
                          'Postcode',
                          _clientData!.address!.postcode!.toUpperCase(),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],

            // Account metadata section
            Text(
              'Account Metadata',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundGray,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow(
                      context,
                      'Account Created',
                      _formatTimestamp(_clientData!.createdAt),
                    ),
                    const SizedBox(height: 20),
                    _buildInfoRow(
                      context,
                      'Last Sign In',
                      _formatTimestamp(_clientData!.lastSignInAt),
                    ),
                    const SizedBox(height: 20),
                    _buildInfoRow(
                      context,
                      'Account Disabled',
                      _clientData!.disabled ? 'Yes' : 'No',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Developer Tools section
            Text(
              'Developer Tools',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundGray,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Authorization Token',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textGray,
                            fontSize: 13,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy, size: 18),
                          onPressed: _authToken != null ? _copyTokenToClipboard : null,
                          tooltip: 'Copy token to clipboard',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_authToken != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: SelectableText(
                          _authToken!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            fontSize: 11,
                          ),
                          maxLines: 3,
                        ),
                      )
                    else
                      Text(
                        'Token not available',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textGray,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],

          // Sign out button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Sign Out'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppTheme.textGray,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _formatTimestamp(int millisecondsSinceEpoch) {
    final date = DateTime.fromMillisecondsSinceEpoch(millisecondsSinceEpoch);
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _copyTokenToClipboard() async {
    if (_authToken != null) {
      await Clipboard.setData(ClipboardData(text: _authToken!));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Authorization token copied to clipboard'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }
}
