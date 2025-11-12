import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Centralized API client with dependency injection support
/// Handles all HTTP requests with proper error handling and token management
class ApiClient {
  static const String _baseUrl = 'https://seashell-app-5ur6m.ondigitalocean.app';
  
  // Singleton instance
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  /// Get authentication token from SharedPreferences
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  /// Get common headers
  Future<Map<String, String>> _getHeaders({bool requiresAuth = false}) async {
    final headers = <String, String>{
      'Content-type': 'application/json',
    };

    if (requiresAuth) {
      final token = await _getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  /// POST request without authentication
  Future<http.Response> post(String routeUrl, Map<String, dynamic> data) async {
    try {
      final url = Uri.parse('$_baseUrl/$routeUrl');
      final response = await http.post(
        url,
        headers: await _getHeaders(),
        body: jsonEncode(data),
      );
      return response;
    } catch (e) {
      log('POST Error: $e');
      rethrow;
    }
  }

  /// POST request with authentication
  Future<http.Response> authPost(
    String routeUrl,
    Map<String, dynamic> data, {
    FormData? formData,
  }) async {
    try {
      final token = await _getToken();
      
      // If formData is provided, use Dio for multipart
      if (formData != null) {
        final dio = Dio();
        final response = await dio.post(
          '$_baseUrl/$routeUrl',
          data: formData,
          options: Options(
            method: 'POST',
            headers: {
              'Authorization': 'Bearer $token',
            },
            responseType: ResponseType.plain,
          ),
        );
        // Convert Dio response to http.Response for consistency
        return http.Response(
          response.data.toString(),
          response.statusCode ?? 200,
        );
      }

      // Otherwise use http for JSON
      final url = Uri.parse('$_baseUrl/$routeUrl');
      final response = await http.post(
        url,
        headers: await _getHeaders(requiresAuth: true),
        body: jsonEncode(data),
      );
      return response;
    } catch (e) {
      log('Auth POST Error: $e');
      rethrow;
    }
  }

  /// GET request without authentication
  Future<http.Response> get(String routeUrl) async {
    try {
      final url = Uri.parse('$_baseUrl/$routeUrl');
      final response = await http.get(
        url,
        headers: {
          'Content-type': 'application/json',
          'x-api-key': 'gJN3=m~;0e93X[@y_rcOJ)=t(',
        },
      );
      return response;
    } catch (e) {
      log('GET Error: $e');
      rethrow;
    }
  }

  /// GET request with authentication
  Future<http.Response> authGet(String routeUrl) async {
    try {
      final url = Uri.parse('$_baseUrl/$routeUrl');
      final response = await http.get(
        url,
        headers: await _getHeaders(requiresAuth: true),
      );
      return response;
    } catch (e) {
      log('Auth GET Error: $e');
      rethrow;
    }
  }

  /// PUT request with authentication
  Future<http.Response> authPut(
    String routeUrl,
    Map<String, dynamic> data, {
    FormData? formData,
  }) async {
    try {
      final token = await _getToken();

      // If formData is provided, use Dio
      if (formData != null) {
        final dio = Dio();
        final response = await dio.put(
          '$_baseUrl/$routeUrl',
          data: formData,
          options: Options(
            method: 'PUT',
            headers: {
              'Authorization': 'Bearer $token',
              'Content-type': 'application/json',
            },
            responseType: ResponseType.plain,
          ),
        );
        return http.Response(response.data.toString(), response.statusCode ?? 200);
      }

      // Otherwise use http
      final url = Uri.parse('$_baseUrl/$routeUrl');
      final response = await http.put(
        url,
        headers: await _getHeaders(requiresAuth: true),
        body: jsonEncode(data),
      );
      return response;
    } catch (e) {
      log('Auth PUT Error: $e');
      rethrow;
    }
  }

  /// PATCH request with authentication
  Future<http.Response> authPatch(
    String routeUrl,
    Map<String, dynamic> data, {
    FormData? formData,
  }) async {
    try {
      final token = await _getToken();

      // If formData is provided, use Dio
      if (formData != null) {
        final dio = Dio();
        final response = await dio.patch(
          '$_baseUrl/$routeUrl',
          data: formData,
          options: Options(
            method: 'PATCH',
            headers: {
              'Authorization': 'Bearer $token',
              'Content-type': 'application/json',
            },
            responseType: ResponseType.plain,
          ),
        );
        // Return a Response-like object for consistency
        return http.Response(response.data.toString(), response.statusCode ?? 200);
      }

      // Otherwise use http
      final url = Uri.parse('$_baseUrl/$routeUrl');
      final response = await http.patch(
        url,
        headers: await _getHeaders(requiresAuth: true),
        body: jsonEncode(data),
      );
      return response;
    } catch (e) {
      log('Auth PATCH Error: $e');
      rethrow;
    }
  }

  /// DELETE request with authentication
  Future<http.Response> authDelete(String routeUrl, Map<String, dynamic>? data) async {
    try {
      final url = Uri.parse('$_baseUrl/$routeUrl');
      final response = await http.delete(
        url,
        headers: await _getHeaders(requiresAuth: true),
        body: data != null ? jsonEncode(data) : null,
      );
      return response;
    } catch (e) {
      log('Auth DELETE Error: $e');
      rethrow;
    }
  }
}

/// Legacy NetworkApi class for backward compatibility
/// This will be gradually replaced by ApiClient
@Deprecated('Use ApiClient instead')
class NetworkApi {
  final _apiClient = ApiClient();

  Future<http.Response> postData(Map<String, dynamic> formData, String routeUrl) {
    return _apiClient.post(routeUrl, formData);
  }

  Future<dynamic> authPostData(
    Map<String, dynamic> data,
    String routeUrl, {
    FormData? multimediaRequest,
  }) {
    return _apiClient.authPost(routeUrl, data, formData: multimediaRequest);
  }

  Future<http.Response> putData(
    Map<String, dynamic> data,
    String routeUrl, {
    FormData? multimediaRequest,
  }) {
    return _apiClient.authPut(routeUrl, data, formData: multimediaRequest);
  }

  Future<dynamic> dioPost({FormData? formData, String? routeUrl}) {
    if (routeUrl == null) throw ArgumentError('routeUrl is required');
    return _apiClient.authPost(routeUrl, {}, formData: formData);
  }

  Future<http.Response> getData(String routeUrl) {
    return _apiClient.get(routeUrl);
  }

  Future<http.Response> authGetData(String routeUrl) {
    return _apiClient.authGet(routeUrl);
  }

  Future<http.Response> deleteData(Map<String, dynamic> data, String routeUrl) {
    return _apiClient.authDelete(routeUrl, data);
  }

  Future<dynamic> patchData({FormData? formData, String? routeUrl}) {
    if (routeUrl == null) throw ArgumentError('routeUrl is required');
    return _apiClient.authPatch(routeUrl, {}, formData: formData);
  }

  Future<dynamic> patch(
    Map<String, dynamic> data,
    String routeUrl, {
    FormData? multimediaRequest,
  }) {
    return _apiClient.authPatch(routeUrl, data, formData: multimediaRequest);
  }
}

