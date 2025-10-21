import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:html' as html;
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import '../config/env_config.dart';
import '../models/client.dart';
import '../models/account_metadata.dart';
import '../models/account.dart';
import '../models/news.dart';

/// Service for interacting with the Riff API
class RiffApiService {
  /// Get the base URL from environment configuration
  static String get baseUrl => EnvConfig.riffApiUrl;

  /// Get the current authenticated user's information from /riff/v1/me
  /// If the user doesn't exist in the database, they will be created with status NEW_USER
  Future<Client> getMe() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    final token = await user.getIdToken();
    if (token == null) {
      throw Exception('Failed to get authentication token');
    }

    final url = '$baseUrl/riff/v1/me';
    final origin = html.window.location.origin;
    developer.log('Flutter app origin: $origin', name: 'RiffApiService.getMe');
    developer.log('Fetching user info from: $url', name: 'RiffApiService.getMe');

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      developer.log('Response status: ${response.statusCode}', name: 'RiffApiService.getMe');
      developer.log('Response body: ${response.body}', name: 'RiffApiService.getMe');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Client.fromJson(jsonData);
      } else {
        final errorMsg = 'Failed to get user information: ${response.statusCode} ${response.body}';
        developer.log(errorMsg, name: 'RiffApiService.getMe', error: errorMsg);
        throw Exception(errorMsg);
      }
    } catch (e, stackTrace) {
      // Log the exception with full details
      developer.log(
        'Exception in getMe - URL: $url, Error: $e',
        name: 'RiffApiService.getMe',
        error: e,
        stackTrace: stackTrace,
      );

      // Enhanced error logging
      if (e.toString().contains('XMLHttpRequest') || e.toString().contains('ClientException')) {
        throw Exception('Error: $e');
      }
      rethrow;
    }
  }

  /// Update the current authenticated user's profile using PUT /riff/v1/me
  Future<Client> updateMe(UpdateProfileRequest request) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    final token = await user.getIdToken();
    if (token == null) {
      throw Exception('Failed to get authentication token');
    }

    final url = '$baseUrl/riff/v1/me';
    developer.log('Updating user profile at: $url', name: 'RiffApiService.updateMe');
    developer.log('Request body: ${json.encode(request.toJson())}', name: 'RiffApiService.updateMe');

    try {
      final response = await http.put(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(request.toJson()),
      );

      developer.log('Response status: ${response.statusCode}', name: 'RiffApiService.updateMe');
      developer.log('Response body: ${response.body}', name: 'RiffApiService.updateMe');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Client.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        final errorMsg = 'User not found. Please ensure you have accessed /riff/v1/me (GET) first to create the user.';
        developer.log(errorMsg, name: 'RiffApiService.updateMe', error: errorMsg);
        throw Exception(errorMsg);
      } else {
        final errorMsg = 'Failed to update user profile: ${response.statusCode} ${response.body}';
        developer.log(errorMsg, name: 'RiffApiService.updateMe', error: errorMsg);
        throw Exception(errorMsg);
      }
    } catch (e, stackTrace) {
      // Log the exception with full details
      developer.log(
        'Exception in updateMe - URL: $url, Error: $e',
        name: 'RiffApiService.updateMe',
        error: e,
        stackTrace: stackTrace,
      );

      // Enhanced error logging
      if (e.toString().contains('XMLHttpRequest') || e.toString().contains('ClientException')) {
        throw Exception('Error: $e');
      }
      rethrow;
    }
  }

  /// Get user's accounts from /riff/v1/accounts
  Future<List<Account>> getAccounts() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    final token = await user.getIdToken();
    if (token == null) {
      throw Exception('Failed to get authentication token');
    }

    final url = '$baseUrl/riff/v1/accounts';
    developer.log('Fetching user accounts from: $url', name: 'RiffApiService.getAccounts');

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      developer.log('Response status: ${response.statusCode}', name: 'RiffApiService.getAccounts');
      developer.log('Response body: ${response.body}', name: 'RiffApiService.getAccounts');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as List<dynamic>;
        return jsonData
            .map((item) => Account.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        final errorMsg = 'Failed to get user accounts: ${response.statusCode} ${response.body}';
        developer.log(errorMsg, name: 'RiffApiService.getAccounts', error: errorMsg);
        throw Exception(errorMsg);
      }
    } catch (e, stackTrace) {
      // Log the exception with full details
      developer.log(
        'Exception in getAccounts - URL: $url, Error: $e',
        name: 'RiffApiService.getAccounts',
        error: e,
        stackTrace: stackTrace,
      );

      // Enhanced error logging
      if (e.toString().contains('XMLHttpRequest') || e.toString().contains('ClientException')) {
        throw Exception('Error: $e');
      }
      rethrow;
    }
  }

  /// Get account metadata from /riff/v1/account-description
  Future<List<AccountMetadata>> getAccountMetadata() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    final token = await user.getIdToken();
    if (token == null) {
      throw Exception('Failed to get authentication token');
    }

    final url = '$baseUrl/riff/v1/account-description';
    developer.log('Fetching account metadata from: $url', name: 'RiffApiService.getAccountMetadata');

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      developer.log('Response status: ${response.statusCode}', name: 'RiffApiService.getAccountMetadata');
      developer.log('Response body: ${response.body}', name: 'RiffApiService.getAccountMetadata');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as List<dynamic>;
        return jsonData
            .map((item) => AccountMetadata.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        final errorMsg = 'Failed to get account metadata: ${response.statusCode} ${response.body}';
        developer.log(errorMsg, name: 'RiffApiService.getAccountMetadata', error: errorMsg);
        throw Exception(errorMsg);
      }
    } catch (e, stackTrace) {
      // Log the exception with full details
      developer.log(
        'Exception in getAccountMetadata - URL: $url, Error: $e',
        name: 'RiffApiService.getAccountMetadata',
        error: e,
        stackTrace: stackTrace,
      );

      // Enhanced error logging
      if (e.toString().contains('XMLHttpRequest') || e.toString().contains('ClientException')) {
        throw Exception('Error: $e');
      }
      rethrow;
    }
  }

  /// Get news items from /riff/v1/news
  Future<List<News>> getNews() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    final token = await user.getIdToken();
    if (token == null) {
      throw Exception('Failed to get authentication token');
    }

    final url = '$baseUrl/riff/v1/news';
    developer.log('Fetching news from: $url', name: 'RiffApiService.getNews');

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      developer.log('Response status: ${response.statusCode}', name: 'RiffApiService.getNews');
      developer.log('Response body: ${response.body}', name: 'RiffApiService.getNews');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as List<dynamic>;
        return jsonData
            .map((item) => News.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        final errorMsg = 'Failed to get news: ${response.statusCode} ${response.body}';
        developer.log(errorMsg, name: 'RiffApiService.getNews', error: errorMsg);
        throw Exception(errorMsg);
      }
    } catch (e, stackTrace) {
      // Log the exception with full details
      developer.log(
        'Exception in getNews - URL: $url, Error: $e',
        name: 'RiffApiService.getNews',
        error: e,
        stackTrace: stackTrace,
      );

      // Enhanced error logging
      if (e.toString().contains('XMLHttpRequest') || e.toString().contains('ClientException')) {
        throw Exception('Error: $e');
      }
      rethrow;
    }
  }
}
