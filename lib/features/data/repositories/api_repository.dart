import 'package:dio/dio.dart';
import 'package:gonana/core/network/api_client.dart';
import 'package:http/http.dart' as http;

/// Contract for all remote API interactions.
/// Controllers depend on this layer instead of the low-level ApiClient.
abstract class ApiRepository {
  Future<http.Response> post(Map<String, dynamic> data, String routeUrl);
  Future<http.Response> authPost(
    Map<String, dynamic> data,
    String routeUrl, {
    FormData? formData,
  });
  Future<http.Response> get(String routeUrl);
  Future<http.Response> authGet(String routeUrl);
  Future<http.Response> authPut(
    Map<String, dynamic> data,
    String routeUrl, {
    FormData? formData,
  });
  Future<http.Response> authPatch(
    Map<String, dynamic> data,
    String routeUrl, {
    FormData? formData,
  });
  Future<http.Response> authDelete(Map<String, dynamic>? data, String routeUrl);
}

/// Default implementation that delegates to [ApiClient].
class ApiRepositoryImpl implements ApiRepository {
  ApiRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<http.Response> post(Map<String, dynamic> data, String routeUrl) {
    return _apiClient.post(data, routeUrl);
  }

  @override
  Future<http.Response> authPost(
    Map<String, dynamic> data,
    String routeUrl, {
    FormData? formData,
  }) {
    return _apiClient.authPost(data, routeUrl, formData: formData);
  }

  @override
  Future<http.Response> get(String routeUrl) {
    return _apiClient.get(routeUrl);
  }

  @override
  Future<http.Response> authGet(String routeUrl) {
    return _apiClient.authGet(routeUrl);
  }

  @override
  Future<http.Response> authPut(
    Map<String, dynamic> data,
    String routeUrl, {
    FormData? formData,
  }) {
    return _apiClient.authPut(data, routeUrl, formData: formData);
  }

  @override
  Future<http.Response> authPatch(
    Map<String, dynamic> data,
    String routeUrl, {
    FormData? formData,
  }) {
    return _apiClient.authPatch(data, routeUrl, formData: formData);
  }

  @override
  Future<http.Response> authDelete(
    Map<String, dynamic>? data,
    String routeUrl,
  ) {
    return _apiClient.authDelete(data, routeUrl);
  }
}


