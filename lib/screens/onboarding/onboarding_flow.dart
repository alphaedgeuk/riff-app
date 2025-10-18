import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../config/app_theme.dart';
import '../../services/address_lookup_service.dart';
import '../../services/riff_api_service.dart';
import '../../models/address.dart';
import '../../models/client.dart';

/// Custom formatter for DD/MM/YYYY date format
class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    // Remove any non-digit characters except slashes
    String digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');

    // Limit to 8 digits (DDMMYYYY)
    if (digitsOnly.length > 8) {
      digitsOnly = digitsOnly.substring(0, 8);
    }

    // Build formatted string
    String formatted = '';
    for (int i = 0; i < digitsOnly.length; i++) {
      if (i == 2 || i == 4) {
        formatted += '/';
      }
      formatted += digitsOnly[i];
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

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

  // Nationality selection
  String? _selectedNationality;

  // List of nationalities - UK territories at the top, then European nations and USA
  final List<String> _nationalities = [
    // UK and territories at the top
    'British',
    'British Overseas Territories Citizen',
    'Jersey',
    'Guernsey',
    'Isle of Man',
    // European nations alphabetically
    'Albanian',
    'Andorran',
    'Armenian',
    'Austrian',
    'Azerbaijani',
    'Belarusian',
    'Belgian',
    'Bosnian',
    'Bulgarian',
    'Croatian',
    'Cypriot',
    'Czech',
    'Danish',
    'Dutch',
    'Estonian',
    'Finnish',
    'French',
    'Georgian',
    'German',
    'Greek',
    'Hungarian',
    'Icelandic',
    'Irish',
    'Italian',
    'Kazakhstani',
    'Latvian',
    'Liechtensteiner',
    'Lithuanian',
    'Luxembourger',
    'Macedonian',
    'Maltese',
    'Moldovan',
    'Monacan',
    'Montenegrin',
    'Norwegian',
    'Polish',
    'Portuguese',
    'Romanian',
    'Russian',
    'San Marinese',
    'Serbian',
    'Slovak',
    'Slovenian',
    'Spanish',
    'Swedish',
    'Swiss',
    'Turkish',
    'Ukrainian',
    // United States
    'American',
  ];

  // Terms and conditions state
  bool _termsAccepted = false;
  final ScrollController _termsScrollController = ScrollController();
  bool _hasScrolledToBottom = false;

  // Notification consent state (enabled by default)
  bool _emailNotificationsConsent = true;
  bool _pushNotificationsConsent = true;

  // Address lookup state
  late final AddressLookupService _addressLookupService;
  List<UKAddress>? _addressResults;
  UKAddress? _selectedAddress;
  bool _isLoadingAddresses = false;
  String? _addressLookupError;

  // API service
  final RiffApiService _apiService = RiffApiService();

  @override
  void initState() {
    super.initState();
    // Initialize address lookup service
    _addressLookupService = AddressLookupService();
    // Set nationality to British by default
    _selectedNationality = 'British';
    // Set email from authenticated user
    final user = FirebaseAuth.instance.currentUser;
    if (user?.email != null) {
      _emailController.text = user!.email!;
    }

    // Load saved data after setting defaults
    _loadSavedData().then((_) {
      // Ensure nationality is never null or empty
      if (_selectedNationality == null || _selectedNationality!.isEmpty) {
        setState(() {
          _selectedNationality = 'British';
        });
      }
    });

    // Listen to scroll events for terms and conditions
    _termsScrollController.addListener(_onTermsScroll);
  }

  void _onTermsScroll() {
    if (_termsScrollController.hasClients) {
      final maxScroll = _termsScrollController.position.maxScrollExtent;
      final currentScroll = _termsScrollController.position.pixels;
      // Consider scrolled to bottom if within 20 pixels of the end
      if (maxScroll - currentScroll <= 20 && !_hasScrolledToBottom) {
        setState(() {
          _hasScrolledToBottom = true;
        });
      }
    }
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
    _termsScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _firstNameController.text = prefs.getString('onboarding_firstName') ?? '';
      _lastNameController.text = prefs.getString('onboarding_lastName') ?? '';
      // Don't load saved email - always use the authenticated user's email
      _phoneController.text = prefs.getString('onboarding_phone') ?? '';
      _addressLine1Controller.text = prefs.getString('onboarding_addressLine1') ?? '';
      _cityController.text = prefs.getString('onboarding_city') ?? '';
      _postcodeController.text = prefs.getString('onboarding_postcode') ?? '';
      _dobController.text = prefs.getString('onboarding_dob') ?? '';
      _selectedNationality = prefs.getString('onboarding_nationality') ?? 'British';
      _termsAccepted = prefs.getBool('onboarding_termsAccepted') ?? false;
      _emailNotificationsConsent = prefs.getBool('onboarding_emailNotifications') ?? true;
      _pushNotificationsConsent = prefs.getBool('onboarding_pushNotifications') ?? true;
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
    await prefs.setString('onboarding_nationality', _selectedNationality ?? 'British');
    await prefs.setBool('onboarding_termsAccepted', _termsAccepted);
    await prefs.setBool('onboarding_emailNotifications', _emailNotificationsConsent);
    await prefs.setBool('onboarding_pushNotifications', _pushNotificationsConsent);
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
    await prefs.remove('onboarding_termsAccepted');
    await prefs.remove('onboarding_emailNotifications');
    await prefs.remove('onboarding_pushNotifications');
    await prefs.remove('onboarding_currentStep');
  }

  Future<void> _lookupPostcode() async {
    final postcode = _postcodeController.text;

    // Validate postcode format first
    if (!_addressLookupService.isValidPostcodeFormat(postcode)) {
      setState(() {
        _addressLookupError = 'Please enter a valid UK postcode';
        _addressResults = null;
      });
      return;
    }

    setState(() {
      _isLoadingAddresses = true;
      _addressLookupError = null;
      _addressResults = null;
      _selectedAddress = null;
    });

    try {
      final addresses = await _addressLookupService.lookupPostcode(postcode);
      setState(() {
        _addressResults = addresses;
        _isLoadingAddresses = false;
      });
    } catch (e) {
      setState(() {
        _addressLookupError = e.toString().replaceAll('Exception: ', '');
        _isLoadingAddresses = false;
        _addressResults = null;
      });
    }
  }

  void _selectAddress(UKAddress? address) {
    setState(() {
      _selectedAddress = address;
      if (address != null) {
        _addressLine1Controller.text = address.primaryAddressLine;
        _cityController.text = address.city;
      }
    });
  }

  void _nextStep() {
    // Special validation for terms and conditions step
    if (_currentStep == 3 && !_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the terms and conditions to continue'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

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
        // Reset scroll state when going back to terms page
        if (_currentStep == 3) {
          _hasScrolledToBottom = false;
        }
      });
    }
  }

  Future<void> _completeOnboarding() async {
    await _saveData();

    // Show loading dialog
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Submitting your information...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      // Convert DD/MM/YYYY to ISO format (YYYY-MM-DD)
      String? isoDateOfBirth;
      if (_dobController.text.isNotEmpty) {
        final parts = _dobController.text.split('/');
        if (parts.length == 3) {
          isoDateOfBirth = '${parts[2]}-${parts[1]}-${parts[0]}';
        }
      }

      // Format phone number with +44 country code
      String? formattedPhone;
      if (_phoneController.text.isNotEmpty) {
        final cleaned = _phoneController.text.replaceAll(RegExp(r'[\s\-\(\)]'), '');
        formattedPhone = '+44 $cleaned';
      }

      // Create update request
      final updateRequest = UpdateProfileRequest(
        firstName: _firstNameController.text.isNotEmpty ? _firstNameController.text : null,
        lastName: _lastNameController.text.isNotEmpty ? _lastNameController.text : null,
        dateOfBirth: isoDateOfBirth,
        nationality: _selectedNationality,
        phoneNumber: formattedPhone,
        address: Address(
          postcode: _postcodeController.text.isNotEmpty ? _postcodeController.text.toUpperCase() : null,
          addressLine1: _addressLine1Controller.text.isNotEmpty ? _addressLine1Controller.text : null,
          addressLine2: null, // We don't collect addressLine2 in onboarding
          cityOrTown: _cityController.text.isNotEmpty ? _cityController.text : null,
        ),
      );

      // Submit to API
      await _apiService.updateMe(updateRequest);

      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Show success dialog
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Onboarding Complete!'),
          content: const Text('Your application has been submitted successfully. We\'ll review it and get back to you shortly.'),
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
    } catch (e) {
      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Show error dialog
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Submission Failed'),
          content: Text('Failed to submit your information: ${e.toString()}\n\nPlease try again or contact support if the problem persists.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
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
          keyboardType: TextInputType.number,
          inputFormatters: [DateInputFormatter()],
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your date of birth';
            }

            // Check format matches DD/MM/YYYY
            final dateRegex = RegExp(r'^\d{2}/\d{2}/\d{4}$');
            if (!dateRegex.hasMatch(value)) {
              return 'Please enter date in DD/MM/YYYY format';
            }

            // Parse and validate the date
            final parts = value.split('/');
            final day = int.tryParse(parts[0]);
            final month = int.tryParse(parts[1]);
            final year = int.tryParse(parts[2]);

            if (day == null || month == null || year == null) {
              return 'Invalid date';
            }

            // Check valid ranges
            if (month < 1 || month > 12) {
              return 'Month must be between 01 and 12';
            }

            if (day < 1 || day > 31) {
              return 'Day must be between 01 and 31';
            }

            // Check if date is valid (e.g., not 31/02/2000)
            try {
              final date = DateTime(year, month, day);
              // Verify the parsed date matches input (catches invalid dates like Feb 31)
              if (date.day != day || date.month != month || date.year != year) {
                return 'Invalid date';
              }

              // Check if user is at least 18 years old
              final now = DateTime.now();
              final age = now.year - date.year;
              final hasHadBirthdayThisYear = now.month > date.month ||
                  (now.month == date.month && now.day >= date.day);

              if (age < 18 || (age == 18 && !hasHadBirthdayThisYear)) {
                return 'You must be at least 18 years old';
              }

              // Check if date is not in the future
              if (date.isAfter(now)) {
                return 'Date cannot be in the future';
              }

              // Check reasonable age limit (e.g., not older than 120 years)
              if (age > 120) {
                return 'Please enter a valid date of birth';
              }
            } catch (e) {
              return 'Invalid date';
            }

            return null;
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _selectedNationality ?? 'British',
          decoration: const InputDecoration(
            labelText: 'Nationality',
            prefixIcon: Icon(Icons.public),
          ),
          isExpanded: true,
          items: _nationalities.where((n) => n.isNotEmpty).map((nationality) {
            return DropdownMenuItem<String>(
              value: nationality,
              child: Text(nationality),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null && value.isNotEmpty) {
              setState(() {
                _selectedNationality = value;
              });
            }
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select your nationality';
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
          enabled: false,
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
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Country code field (disabled, showing +44)
            SizedBox(
              width: 80,
              child: TextFormField(
                initialValue: '+44',
                decoration: const InputDecoration(
                  labelText: 'Code',
                ),
                enabled: false,
              ),
            ),
            const SizedBox(width: 12),
            // Phone number field
            Expanded(
              child: TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  hintText: '7xxx xxxxxx',
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your phone number';
                  }

                  // Remove spaces and common separators
                  final cleaned = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');

                  // UK mobile numbers: 10 digits starting with 7
                  // UK landline numbers: 10 digits starting with 1, 2, or 3
                  final ukMobileRegex = RegExp(r'^7\d{9}$');
                  final ukLandlineRegex = RegExp(r'^[123]\d{9}$');

                  if (!ukMobileRegex.hasMatch(cleaned) && !ukLandlineRegex.hasMatch(cleaned)) {
                    return 'Please enter a valid UK phone number (10 digits)';
                  }

                  return null;
                },
              ),
            ),
          ],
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

        // Postcode field with Find Address button
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: _postcodeController,
                decoration: const InputDecoration(
                  labelText: 'Postcode',
                  hintText: 'e.g., SW1A 1AA',
                ),
                textCapitalization: TextCapitalization.characters,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your postcode';
                  }
                  return null;
                },
                onChanged: (value) {
                  // Clear address results when postcode changes
                  if (_addressResults != null) {
                    setState(() {
                      _addressResults = null;
                      _selectedAddress = null;
                      _addressLookupError = null;
                    });
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ElevatedButton(
                onPressed: _isLoadingAddresses ? null : _lookupPostcode,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                child: _isLoadingAddresses
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.search, size: 24),
              ),
            ),
          ],
        ),

        // Error message
        if (_addressLookupError != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _addressLookupError!,
                    style: TextStyle(
                      color: Colors.red.shade700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        // Address selection dropdown
        if (_addressResults != null && _addressResults!.isNotEmpty) ...[
          const SizedBox(height: 16),
          DropdownButtonFormField<UKAddress>(
            value: _selectedAddress,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Select Your Address',
              hintText: '${_addressResults!.length} addresses found',
              prefixIcon: const Icon(Icons.location_on),
            ),
            items: _addressResults!.map((address) {
              return DropdownMenuItem<UKAddress>(
                value: address,
                child: Text(
                  address.singleLineAddress,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              );
            }).toList(),
            onChanged: _selectAddress,
            validator: (value) {
              if (value == null && _addressResults != null) {
                return 'Please select an address from the list';
              }
              return null;
            },
          ),
        ],

        // Address fields (auto-filled or manual entry)
        const SizedBox(height: 16),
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
            labelText: 'City/Town',
            hintText: 'Enter your city',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your city';
            }
            return null;
          },
        ),

        // Helper text for manual entry
        if (_addressResults == null || _addressResults!.isEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.lightGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: AppTheme.primaryGreen, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Can\'t find your address? You can enter it manually above.',
                    style: TextStyle(
                      color: AppTheme.primaryGreen,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }


  Widget _buildTermsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Terms & Conditions',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Please review and accept our terms',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textGray,
          ),
        ),
        const SizedBox(height: 24),

        // Scrollable terms container
        Container(
          height: 400,
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.backgroundGray, width: 2),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
          ),
          child: Scrollbar(
            controller: _termsScrollController,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _termsScrollController,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Terms and Conditions of Service',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Last Updated: ${DateTime.now().year}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textGray,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildTermsSection(
                    '1. Introduction',
                    'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.',
                  ),
                  const SizedBox(height: 16),
                  _buildTermsSection(
                    '2. Account Terms',
                    'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Pellentesque habitant morbi tristique senectus et netus et malesuada fames ac turpis egestas. Vestibulum tortor quam, feugiat vitae, ultricies eget, tempor sit amet, ante. Donec eu libero sit amet quam egestas semper. Aenean ultricies mi vitae est. Mauris placerat eleifend leo.',
                  ),
                  const SizedBox(height: 16),
                  _buildTermsSection(
                    '3. Privacy and Data Protection',
                    'Quisque rutrum. Aenean imperdiet. Etiam ultricies nisi vel augue. Curabitur ullamcorper ultricies nisi. Nam eget dui. Etiam rhoncus. Maecenas tempus, tellus eget condimentum rhoncus, sem quam semper libero, sit amet adipiscing sem neque sed ipsum. Nam quam nunc, blandit vel, luctus pulvinar, hendrerit id, lorem.',
                  ),
                  const SizedBox(height: 16),
                  _buildTermsSection(
                    '4. User Responsibilities',
                    'Maecenas nec odio et ante tincidunt tempus. Donec vitae sapien ut libero venenatis faucibus. Nullam quis ante. Etiam sit amet orci eget eros faucibus tincidunt. Duis leo. Sed fringilla mauris sit amet nibh. Donec sodales sagittis magna. Sed consequat, leo eget bibendum sodales, augue velit cursus nunc.',
                  ),
                  const SizedBox(height: 16),
                  _buildTermsSection(
                    '5. Service Availability',
                    'Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium, totam rem aperiam, eaque ipsa quae ab illo inventore veritatis et quasi architecto beatae vitae dicta sunt explicabo. Nemo enim ipsam voluptatem quia voluptas sit aspernatur aut odit aut fugit.',
                  ),
                  const SizedBox(height: 16),
                  _buildTermsSection(
                    '6. Fees and Charges',
                    'At vero eos et accusamus et iusto odio dignissimos ducimus qui blanditiis praesentium voluptatum deleniti atque corrupti quos dolores et quas molestias excepturi sint occaecati cupiditate non provident, similique sunt in culpa qui officia deserunt mollitia animi, id est laborum et dolorum fuga.',
                  ),
                  const SizedBox(height: 16),
                  _buildTermsSection(
                    '7. Limitation of Liability',
                    'Temporibus autem quibusdam et aut officiis debitis aut rerum necessitatibus saepe eveniet ut et voluptates repudiandae sint et molestiae non recusandae. Itaque earum rerum hic tenetur a sapiente delectus, ut aut reiciendis voluptatibus maiores alias consequatur aut perferendis doloribus asperiores repellat.',
                  ),
                  const SizedBox(height: 16),
                  _buildTermsSection(
                    '8. Termination',
                    'Nam libero tempore, cum soluta nobis est eligendi optio cumque nihil impedit quo minus id quod maxime placeat facere possimus, omnis voluptas assumenda est, omnis dolor repellendus. Temporibus autem quibusdam et aut officiis debitis aut rerum necessitatibus saepe eveniet.',
                  ),
                  const SizedBox(height: 16),
                  _buildTermsSection(
                    '9. Governing Law',
                    'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Integer posuere erat a ante venenatis dapibus posuere velit aliquet. Cum sociis natoque penatibus et magnis dis parturient montes, nascetur ridiculus mus. Donec id elit non mi porta gravida at eget metus.',
                  ),
                  const SizedBox(height: 16),
                  _buildTermsSection(
                    '10. Contact Information',
                    'Vivamus sagittis lacus vel augue laoreet rutrum faucibus dolor auctor. Duis mollis, est non commodo luctus, nisi erat porttitor ligula, eget lacinia odio sem nec elit. Cras mattis consectetur purus sit amet fermentum. Donec sed odio dui.',
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Scroll reminder if not scrolled to bottom
        if (!_hasScrolledToBottom)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.orange.shade700, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Please scroll down to read all terms before accepting',
                    style: TextStyle(
                      color: Colors.orange.shade700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),

        if (!_hasScrolledToBottom) const SizedBox(height: 16),

        // Acceptance checkbox
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.lightGreen,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Checkbox(
                value: _termsAccepted,
                onChanged: _hasScrolledToBottom
                    ? (value) {
                        setState(() {
                          _termsAccepted = value ?? false;
                        });
                      }
                    : null,
                activeColor: AppTheme.primaryGreen,
              ),
              Expanded(
                child: GestureDetector(
                  onTap: _hasScrolledToBottom
                      ? () {
                          setState(() {
                            _termsAccepted = !_termsAccepted;
                          });
                        }
                      : null,
                  child: Text(
                    'I have read and agree to the Terms and Conditions',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: _hasScrolledToBottom
                          ? AppTheme.primaryGreen
                          : AppTheme.textGray,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTermsSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            height: 1.5,
          ),
          textAlign: TextAlign.justify,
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

  Widget _buildNotificationsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Notification Preferences',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Stay updated with important information',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textGray,
          ),
        ),
        const SizedBox(height: 32),

        // Email notifications
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _emailNotificationsConsent ? AppTheme.lightGreen : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _emailNotificationsConsent ? AppTheme.primaryGreen : AppTheme.backgroundGray,
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.email_outlined,
                    color: _emailNotificationsConsent ? AppTheme.primaryGreen : AppTheme.textGray,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Email Notifications',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _emailNotificationsConsent ? AppTheme.primaryGreen : Colors.black,
                      ),
                    ),
                  ),
                  Switch(
                    value: _emailNotificationsConsent,
                    onChanged: (value) {
                      setState(() {
                        _emailNotificationsConsent = value;
                      });
                    },
                    activeColor: AppTheme.primaryGreen,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Receive important updates about your account, transactions, and security alerts via email.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: _emailNotificationsConsent ? AppTheme.primaryGreen : AppTheme.textGray,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Push notifications
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _pushNotificationsConsent ? AppTheme.lightGreen : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _pushNotificationsConsent ? AppTheme.primaryGreen : AppTheme.backgroundGray,
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.notifications_outlined,
                    color: _pushNotificationsConsent ? AppTheme.primaryGreen : AppTheme.textGray,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Push Notifications',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _pushNotificationsConsent ? AppTheme.primaryGreen : Colors.black,
                      ),
                    ),
                  ),
                  Switch(
                    value: _pushNotificationsConsent,
                    onChanged: (value) {
                      setState(() {
                        _pushNotificationsConsent = value;
                      });
                    },
                    activeColor: AppTheme.primaryGreen,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Get instant notifications on your device for time-sensitive updates, payment confirmations, and account activity.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: _pushNotificationsConsent ? AppTheme.primaryGreen : AppTheme.textGray,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Information box
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.backgroundGray,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: AppTheme.textGray, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'You can change these preferences at any time in your account settings. We respect your privacy and won\'t spam you.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textGray,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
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
              _buildReviewItem('Nationality', _selectedNationality ?? 'British'),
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
                      if (_currentStep == 3) _buildTermsStep(),
                      if (_currentStep == 4) _buildNotificationsStep(),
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
