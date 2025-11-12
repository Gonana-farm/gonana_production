import 'package:gonana/core/network/api_client.dart';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as https;

/// Legacy NetworkApi class - delegates to ApiClient
/// This maintains backward compatibility while using the new architecture
class NetworkApi {
  final _apiClient = ApiClient();

  Future<https.Response> postData(Map<String, dynamic> formData, String routeUrl) async {
    return _apiClient.post(routeUrl, formData);
  }

  Future<https.Response> authPostData(
    Map<String, dynamic> data,
    String routeUrl, {
    FormData? multimediaRequest,
  }) async {
    return _apiClient.authPost(routeUrl, data, formData: multimediaRequest);
  }

  Future<https.Response> putData(
    Map<String, dynamic> data,
    String routeUrl, {
    FormData? multimediaRequest,
  }) async {
    return _apiClient.authPut(routeUrl, data, formData: multimediaRequest);
  }

  Future<https.Response> dioPost({FormData? formData, String? routeUrl}) async {
    if (routeUrl == null) throw ArgumentError('routeUrl is required');
    return _apiClient.authPost(routeUrl, {}, formData: formData);
  }

  Future<https.Response> getData(String routeUrl) async {
    return _apiClient.get(routeUrl);
  }

  Future<https.Response> authGetData(String routeUrl) async {
    return _apiClient.authGet(routeUrl);
  }

  Future<https.Response> deleteData(Map<String, dynamic> data, String routeUrl) async {
    return _apiClient.authDelete(routeUrl, data);
  }

  Future<https.Response> patchData({FormData? formData, String? routeUrl}) async {
    if (routeUrl == null) throw ArgumentError('routeUrl is required');
    return _apiClient.authPatch(routeUrl, {}, formData: formData);
  }

  Future<https.Response> patch(
    Map<String, dynamic> data,
    String routeUrl, {
    FormData? multimediaRequest,
  }) async {
    return _apiClient.authPatch(routeUrl, data, formData: multimediaRequest);
  }
}
