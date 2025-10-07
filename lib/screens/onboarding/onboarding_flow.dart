import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/app_theme.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressLine1Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _postcodeController = TextEditingController();
  final _dobController = TextEditingController();
  final _nationalityController = TextEditingController();

  // Additional fields
  final _employmentStatusController = TextEditingController();
  final _annualIncomeController = TextEditingController();
  final _sourceOfFundsController = TextEditingController();
  final _accountPurposeController = TextEditingController();

  String? _selectedEmploymentStatus;
  String? _selectedIncomeRange;
  String? _selectedSourceOfFunds;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressLine1Controller.dispose();
    _cityController.dispose();
    _postcodeController.dispose();
    _dobController.dispose();
    _nationalityController.dispose();
    _employmentStatusController.dispose();
    _annualIncomeController.dispose();
    _sourceOfFundsController.dispose();
    _accountPurposeController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _firstNameController.text = prefs.getString('onboarding_firstName') ?? '';
      _lastNameController.text = prefs.getString('onboarding_lastName') ?? '';
      _emailController.text = prefs.getString('onboarding_email') ?? '';
      _phoneController.text = prefs.getString('onboarding_phone') ?? '';
      _addressLine1Controller.text = prefs.getString('onboarding_addressLine1') ?? '';
      _cityController.text = prefs.getString('onboarding_city') ?? '';
      _postcodeController.text = prefs.getString('onboarding_postcode') ?? '';
      _dobController.text = prefs.getString('onboarding_dob') ?? '';
      _nationalityController.text = prefs.getString('onboarding_nationality') ?? '';
      _accountPurposeController.text = prefs.getString('onboarding_accountPurpose') ?? '';
      _selectedEmploymentStatus = prefs.getString('onboarding_employmentStatus');
      _selectedIncomeRange = prefs.getString('onboarding_incomeRange');
      _selectedSourceOfFunds = prefs.getString('onboarding_sourceOfFunds');
      _currentStep = prefs.getInt('onboarding_currentStep') ?? 0;
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('onboarding_firstName', _firstNameController.text);
    await prefs.setString('onboarding_lastName', _lastNameController.text);
    await prefs.setString('onboarding_email', _emailController.text);
    await prefs.setString('onboarding_phone', _phoneController.text);
    await prefs.setString('onboarding_addressLine1', _addressLine1Controller.text);
    await prefs.setString('onboarding_city', _cityController.text);
    await prefs.setString('onboarding_postcode', _postcodeController.text);
    await prefs.setString('onboarding_dob', _dobController.text);
    await prefs.setString('onboarding_nationality', _nationalityController.text);
    await prefs.setString('onboarding_accountPurpose', _accountPurposeController.text);
    if (_selectedEmploymentStatus != null) {
      await prefs.setString('onboarding_employmentStatus', _selectedEmploymentStatus!);
    }
    if (_selectedIncomeRange != null) {
      await prefs.setString('onboarding_incomeRange', _selectedIncomeRange!);
    }
    if (_selectedSourceOfFunds != null) {
      await prefs.setString('onboarding_sourceOfFunds', _selectedSourceOfFunds!);
    }
    await prefs.setInt('onboarding_currentStep', _currentStep);
  }

  Future<void> _clearSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('onboarding_firstName');
    await prefs.remove('onboarding_lastName');
    await prefs.remove('onboarding_email');
    await prefs.remove('onboarding_phone');
    await prefs.remove('onboarding_addressLine1');
    await prefs.remove('onboarding_city');
    await prefs.remove('onboarding_postcode');
    await prefs.remove('onboarding_dob');
    await prefs.remove('onboarding_nationality');
    await prefs.remove('onboarding_accountPurpose');
    await prefs.remove('onboarding_employmentStatus');
    await prefs.remove('onboarding_incomeRange');
    await prefs.remove('onboarding_sourceOfFunds');
    await prefs.remove('onboarding_currentStep');
  }

  void _nextStep() {
    if (_formKey.currentState?.validate() ?? false) {
      _saveData();
      if (_currentStep < 5) {
        setState(() {
          _currentStep++;
        });
      } else {
        _completeOnboarding();
      }
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _saveData();
      setState(() {
        _currentStep--;
      });
    }
  }

  void _completeOnboarding() {
    _saveData();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Onboarding Complete!'),
        content: const Text('Your application has been submitted. We\'ll review it and get back to you shortly.'),
        actions: [
          TextButton(
            onPressed: () async {
              await _clearSavedData();
              if (context.mounted) {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              }
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Personal Information',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Let\'s start with the basics',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textGray,
          ),
        ),
        const SizedBox(height: 32),
        TextFormField(
          controller: _firstNameController,
          decoration: const InputDecoration(
            labelText: 'First Name',
            hintText: 'Enter your first name',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your first name';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _lastNameController,
          decoration: const InputDecoration(
            labelText: 'Last Name',
            hintText: 'Enter your last name',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your last name';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _dobController,
          decoration: const InputDecoration(
            labelText: 'Date of Birth',
            hintText: 'DD/MM/YYYY',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your date of birth';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _nationalityController,
          decoration: const InputDecoration(
            labelText: 'Nationality',
            hintText: 'e.g., British',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your nationality';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildContactInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Contact Details',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'How can we reach you?',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textGray,
          ),
        ),
        const SizedBox(height: 32),
        TextFormField(
          controller: _emailController,
          decoration: const InputDecoration(
            labelText: 'Email Address',
            hintText: 'your.email@example.com',
          ),
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your email';
            }
            if (!value.contains('@')) {
              return 'Please enter a valid email';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _phoneController,
          decoration: const InputDecoration(
            labelText: 'Phone Number',
            hintText: '+44 7xxx xxxxxx',
          ),
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your phone number';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildAddressStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Address',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Where do you live?',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textGray,
          ),
        ),
        const SizedBox(height: 32),
        TextFormField(
          controller: _addressLine1Controller,
          decoration: const InputDecoration(
            labelText: 'Address Line 1',
            hintText: 'Street address',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your address';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _cityController,
          decoration: const InputDecoration(
            labelText: 'City',
            hintText: 'Enter your city',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your city';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _postcodeController,
          decoration: const InputDecoration(
            labelText: 'Postcode',
            hintText: 'e.g., SW1A 1AA',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your postcode';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildEmploymentStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Employment & Income',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tell us about your employment',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textGray,
          ),
        ),
        const SizedBox(height: 32),
        DropdownButtonFormField<String>(
          value: _selectedEmploymentStatus,
          decoration: const InputDecoration(
            labelText: 'Employment Status',
            hintText: 'Select your employment status',
          ),
          items: const [
            DropdownMenuItem(value: 'employed', child: Text('Employed')),
            DropdownMenuItem(value: 'self-employed', child: Text('Self-Employed')),
            DropdownMenuItem(value: 'unemployed', child: Text('Unemployed')),
            DropdownMenuItem(value: 'student', child: Text('Student')),
            DropdownMenuItem(value: 'retired', child: Text('Retired')),
          ],
          onChanged: (value) {
            setState(() {
              _selectedEmploymentStatus = value;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select your employment status';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _selectedIncomeRange,
          decoration: const InputDecoration(
            labelText: 'Annual Income',
            hintText: 'Select your income range',
          ),
          items: const [
            DropdownMenuItem(value: '0-20k', child: Text('£0 - £20,000')),
            DropdownMenuItem(value: '20k-40k', child: Text('£20,000 - £40,000')),
            DropdownMenuItem(value: '40k-60k', child: Text('£40,000 - £60,000')),
            DropdownMenuItem(value: '60k-100k', child: Text('£60,000 - £100,000')),
            DropdownMenuItem(value: '100k+', child: Text('£100,000+')),
          ],
          onChanged: (value) {
            setState(() {
              _selectedIncomeRange = value;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select your income range';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildFinancialInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Financial Information',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Help us understand your financial situation',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textGray,
          ),
        ),
        const SizedBox(height: 32),
        DropdownButtonFormField<String>(
          value: _selectedSourceOfFunds,
          decoration: const InputDecoration(
            labelText: 'Source of Funds',
            hintText: 'Where will your savings come from?',
          ),
          items: const [
            DropdownMenuItem(value: 'salary', child: Text('Salary/Wages')),
            DropdownMenuItem(value: 'business', child: Text('Business Income')),
            DropdownMenuItem(value: 'investment', child: Text('Investments')),
            DropdownMenuItem(value: 'inheritance', child: Text('Inheritance')),
            DropdownMenuItem(value: 'savings', child: Text('Existing Savings')),
            DropdownMenuItem(value: 'other', child: Text('Other')),
          ],
          onChanged: (value) {
            setState(() {
              _selectedSourceOfFunds = value;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select your source of funds';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _accountPurposeController,
          decoration: const InputDecoration(
            labelText: 'Account Purpose',
            hintText: 'e.g., Emergency fund, House deposit, General savings',
          ),
          maxLines: 2,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please describe your account purpose';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildVerificationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Identity Verification',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Verify your identity with Veriff',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textGray,
          ),
        ),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.lightGreen,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(
                Icons.verified_user,
                size: 64,
                color: AppTheme.primaryGreen,
              ),
              const SizedBox(height: 16),
              Text(
                'ID Verification Required',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.primaryGreen,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'You\'ll need to provide:',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.primaryGreen,
                ),
              ),
              const SizedBox(height: 16),
              _buildVerificationItem('Valid government-issued ID'),
              _buildVerificationItem('Proof of address (recent utility bill)'),
              _buildVerificationItem('A selfie for liveness check'),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.security, color: AppTheme.primaryGreen, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Powered by Veriff - Your data is secure and encrypted',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'This step will open Veriff\'s secure verification portal. The process typically takes 2-3 minutes.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppTheme.textGray,
          ),
        ),
      ],
    );
  }

  Widget _buildVerificationItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: AppTheme.primaryGreen, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.primaryGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Review & Submit',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Please review your information',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textGray,
          ),
        ),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.lightGreen,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildReviewItem('Name', '${_firstNameController.text} ${_lastNameController.text}'),
              const SizedBox(height: 12),
              _buildReviewItem('Date of Birth', _dobController.text),
              const SizedBox(height: 12),
              _buildReviewItem('Nationality', _nationalityController.text),
              const SizedBox(height: 12),
              _buildReviewItem('Email', _emailController.text),
              const SizedBox(height: 12),
              _buildReviewItem('Phone', _phoneController.text),
              const SizedBox(height: 12),
              _buildReviewItem('Address', '${_addressLine1Controller.text}, ${_cityController.text}, ${_postcodeController.text}'),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.backgroundGray,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: AppTheme.textGray, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'By submitting, you agree to our terms and conditions',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textGray,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppTheme.primaryGreen,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.primaryGreen,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeScreen = screenWidth > 600; // Show iPhone case on screens wider than 600px

    final scaffold = Scaffold(
            appBar: AppBar(
              title: const Text('Account Onboarding'),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    children: List.generate(6, (index) {
                      return Expanded(
                        child: Container(
                          height: 4,
                          margin: EdgeInsets.only(right: index < 5 ? 8 : 0),
                          decoration: BoxDecoration(
                            color: index <= _currentStep
                                ? AppTheme.primaryGreen
                                : AppTheme.backgroundGray,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Step ${_currentStep + 1} of 6',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textGray,
                    ),
                  ),
                ],
              ),
            ),

            // Form content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      if (_currentStep == 0) _buildPersonalInfoStep(),
                      if (_currentStep == 1) _buildContactInfoStep(),
                      if (_currentStep == 2) _buildAddressStep(),
                      if (_currentStep == 3) _buildEmploymentStep(),
                      if (_currentStep == 4) _buildFinancialInfoStep(),
                      if (_currentStep == 5) _buildVerificationStep(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),

            // Navigation buttons
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousStep,
                        child: const Text('Back'),
                      ),
                    ),
                  if (_currentStep > 0) const SizedBox(width: 16),
                  Expanded(
                    flex: _currentStep > 0 ? 1 : 1,
                    child: ElevatedButton(
                      onPressed: _nextStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(_currentStep == 5 ? 'Start Verification' : 'Continue'),
                    ),
                  ),
                ],
              ),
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

    // On small screens (mobile), return scaffold directly
    return scaffold;
  }
}
