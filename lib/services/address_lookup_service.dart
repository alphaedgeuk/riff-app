import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/address.dart';

/// Service for looking up UK addresses using Ideal Postcodes API
class AddressLookupService {
  /// Get the API key from environment configuration
  static String get _apiKey {
    final key = dotenv.env['IDEAL_POSTCODES_API_KEY'];
    if (key == null || key.isEmpty) {
      throw Exception('IDEAL_POSTCODES_API_KEY not found in environment configuration');
    }
    return key;
  }

  /// Get the base URL from environment configuration
  static String get _baseUrl {
    final url = dotenv.env['IDEAL_POSTCODES_API_URL'];
    if (url == null || url.isEmpty) {
      throw Exception('IDEAL_POSTCODES_API_URL not found in environment configuration');
    }
    return url;
  }

  /// Looks up addresses for a given UK postcode
  /// Returns a list of addresses or throws an exception if the lookup fails
  Future<List<UKAddress>> lookupPostcode(String postcode) async {
    // Clean and format the postcode (remove extra spaces, convert to uppercase)
    final cleanPostcode = postcode.trim().toUpperCase();

    if (cleanPostcode.isEmpty) {
      throw Exception('Please enter a postcode');
    }

    // Build the API URL
    final url = Uri.parse('$_baseUrl/postcodes/$cleanPostcode?api_key=$_apiKey');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Check if the response contains results
        if (data['result'] != null && data['result'] is List) {
          final List<dynamic> results = data['result'];

          if (results.isEmpty) {
            throw Exception('No addresses found for this postcode');
          }

          // Convert JSON results to UKAddress objects
          return results.map((json) => UKAddress.fromJson(json)).toList();
        } else {
          throw Exception('Invalid response from address lookup service');
        }
      } else if (response.statusCode == 404) {
        throw Exception('Postcode not found. Please check and try again.');
      } else if (response.statusCode == 401) {
        throw Exception('API authentication failed');
      } else if (response.statusCode == 402) {
        throw Exception('API quota exceeded. Please contact support.');
      } else {
        throw Exception('Failed to lookup postcode: ${response.statusCode}');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Network error: Unable to connect to address lookup service');
    }
  }

  /// Validates UK postcode format (basic validation)
  bool isValidPostcodeFormat(String postcode) {
    final cleanPostcode = postcode.trim().toUpperCase();

    // UK postcode regex pattern
    // Format: AA9A 9AA, A9A 9AA, A9 9AA, A99 9AA, AA9 9AA, AA99 9AA
    final postcodeRegex = RegExp(
      r'^[A-Z]{1,2}[0-9][A-Z0-9]?\s?[0-9][A-Z]{2}$',
      caseSensitive: false,
    );

    return postcodeRegex.hasMatch(cleanPostcode);
  }
}
