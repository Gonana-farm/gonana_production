import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as https;
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:developer';

import 'api_routes.dart';

class NetworkApi {
  final baseurl = 'https://web-production-c9459.up.railway.app';
  // final baseurl = 'https://starfish-app-4q3vo.ondigitalocean.app';
  // final baseurl = 'https://gonana-test.up.railway.app';
  // final baseurl = 'https://gonana-backend-v2-payment-test.up.railway.app';

  postData(formData, routeUrl) async {
    var url = Uri.parse('$baseurl/$routeUrl');
    var response = await https.post(url,
        headers: {
          'Content-type': 'application/json',
        },
        body: jsonEncode(formData));
    return response;
  }

  authPostData(data, routeUrl, {FormData? multimediaRequest}) async {
    var client = https.Client();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var token = prefs.getString('token');
    //If does not include files, use http request.
    if (multimediaRequest == null) {
      var url = Uri.parse('$baseurl/$routeUrl');
      var response = await client.post(url,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-type': 'application/json',
          },
          body: jsonEncode(data));
      return response;
    }
    //If includes files, use dio request.
    else {
      Dio dio = Dio();
      Response responseBody = await dio.post(
        '$baseurl/$routeUrl',
        data: multimediaRequest,
        options: Options(
          method: 'POST',
          contentType: "application/json",
          headers: {
            'Authorization': 'Bearer $token',
            'Content-type': 'application/json',
          },
          responseType: ResponseType.plain,
        ),
      );
      print(responseBody.data);
      print(responseBody.statusCode);
      return responseBody.data;
    }
  }

  Future<https.StreamedResponse> authMultipartPostData(
    Map<String, https.MultipartFile> files,
    String route,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var token = prefs.getString('token');
    final url = baseurl + route;
    print("Uploading to: $url");

    final request = https.MultipartRequest('POST', Uri.parse(url));
    request.headers['Authorization'] = 'Bearer $token';
    request.files.addAll(files.values);

    // Add timeout and better error handling
    try {
      final response = await request.send().timeout(Duration(seconds: 30));
      print("Response status: ${response.statusCode}");
      return response;
    } on SocketException catch (e) {
      print("Socket error: $e");
      throw Exception('No Internet connection');
    } on TimeoutException catch (e) {
      print("Timeout error: $e");
      throw Exception('Request timed out');
    }
  }

  putData(data, routeUrl, {FormData? multimediaRequest}) async {
    var client = https.Client();
    Dio dio = Dio();
    var responseJson;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var token = prefs.getString('token');
    //If does not include files, use http request.
    if (multimediaRequest == null) {
      try {
        var url = Uri.parse('$baseurl/$routeUrl');
        var response = await client.put(url,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-type': 'application/json',
            },
            body: jsonEncode(data));
        // print(response);
        responseJson = response;
      } catch (e) {
        print("Error: $e");
      }
      // print(responseJson);
      return responseJson;
    } else {
      Dio dio = Dio();
      try {
        Response response = await dio.put(
          '$baseurl/$routeUrl',
          data: multimediaRequest,
          options: Options(
            method: 'PUT',
            contentType: "application/json",
            headers: {
              'Authorization': 'Bearer $token',
              'Content-type': 'application/json',
            },
            responseType: ResponseType.plain,
          ),
        );
        // print(response);
        responseJson = response;
      } catch (e) {
        print("Error: $e");
      }
      // print(responseJson);
      return responseJson;
      // log(response.data.toString());
      // log(response.statusCode.toString());
      // return response.data;
    }
  }

  dioPostAccount({FormData? formData, String? routeUrl}) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString('token');

      final options = BaseOptions(
        receiveDataWhenStatusError: true,
        followRedirects: false,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      );

      Dio dio = Dio(options);

      print("Starting request to $baseurl/$routeUrl");
      print("Headers: Authorization: Bearer $token");
      print("FormData fields: ${formData?.fields}");
      print("FormData files: ${formData?.files}");

      Response responseBody = await dio.post(
        '$baseurl/$routeUrl',
        data: formData,
        options: Options(
          method: 'POST',
          contentType: "multipart/form-data", // Set correct content type
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      print("Response received: ${responseBody}");
      return responseBody;
    } on DioException catch (e, s) {
      if (e.response != null) {
        print("Dio error response: ${e.response?.data}");
        return e.response?.data;
      }
      print("DioException: ${e.message}");
      return e.message;
    } catch (e, s) {
      print("Unexpected error: $e\nStackTrace: $s");
    }
  }

  dioPost({FormData? formData, String? routeUrl}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var token = prefs.getString('token');
    final options = BaseOptions(
      receiveDataWhenStatusError: true,
      followRedirects: false,
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
    );
    Dio dio = Dio(options);
    print("here first");
    Response responseBody = await dio.post(
      '$baseurl/$routeUrl',
      data: formData,
      options: Options(
        method: 'POST',
        contentType: "application/json",
        headers: {
          'Authorization': 'Bearer $token',
          // 'Content-type': 'application/json',
        },
        responseType: ResponseType.plain,
      ),
    );
    log(responseBody.data.toString());
    log(responseBody.statusCode.toString());
    return responseBody;
  }

  getData(routeUrl) async {
    var url = Uri.parse('$baseurl/$routeUrl');
    var response = await https.get(url, headers: {
      'Content-type': 'application/json',
    });
    return response;
  }

  authGetData(routeUrl) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var token = prefs.getString('token');
    var url = Uri.parse('$baseurl/$routeUrl');
    var response = await https.get(url, headers: {
      'Authorization': 'Bearer $token',
      'Content-type': 'application/json',
    });
    return response;
  }

  deleteData(data, routeUrl) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var token = prefs.getString('token');
    var client = https.Client();
    var url = Uri.parse('$baseurl/$routeUrl');
    var response = await client.delete(url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-type': 'application/json',
        },
        body: jsonEncode(data));
    return response;
  }

  patchData({FormData? formData, String? routeUrl}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var token = prefs.getString('token');
    Dio dio = Dio();
    var client = https.Client();
    Response response = await dio.patch(
      '$baseurl/$routeUrl',
      data: formData,
      options: Options(
        method: 'PATCH',
        contentType: 'application/json',
        headers: {
          'Authorization': 'Bearer $token',
          'Content-type': 'application/json',
        },
        responseType: ResponseType.plain,
      ),
    );
    return response;
  }

  patch(data, routeUrl, {FormData? multimediaRequest}) async {
    var client = https.Client();
    Dio dio = Dio();
    var responseJson;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var token = prefs.getString('token');
    //If does not include files, use http request.
    if (multimediaRequest == null) {
      try {
        var url = Uri.parse('$baseurl/$routeUrl');
        var response = await client.patch(url,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-type': 'application/json',
            },
            body: jsonEncode(data));
        // print(response);
        responseJson = response;
      } catch (e) {
        print("Error: $e");
      }
      // print(responseJson);
      return responseJson;
    } else {
      Dio dio = Dio();
      try {
        Response response = await dio.patch(
          '$baseurl/$routeUrl',
          data: multimediaRequest,
          options: Options(
            method: 'PUT',
            contentType: "application/json",
            headers: {
              'Authorization': 'Bearer $token',
              'Content-type': 'application/json',
            },
            responseType: ResponseType.plain,
          ),
        );
        // print(response);
        responseJson = response;
      } catch (e) {
        print("Error: $e");
      }
      // print(responseJson);
      return responseJson;
      // log(response.data.toString());
      // log(response.statusCode.toString());
      // return response.data;
    }
  }
}
