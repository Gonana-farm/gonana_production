import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';

import '../../presentation/widgets/widgets.dart';
import '../../utilities/api_routes.dart';
import '../../utilities/network.dart';
import 'package:get/get.dart' as getx;
import 'package:dio/dio.dart' as dio;

class AccountUpgradeController extends GetxController {
  final NetworkApi _networkApi = NetworkApi();

  Future<bool> submitUpgradeRequest(
    Map<String, dynamic> formData,
    Map<String, File> imageFiles,
  ) async {
    var responseBody;
    var response;
    try {
      // Create FormData instance
      final dio.FormData formDataPayload = dio.FormData.fromMap({
        ...formData,
        'tier': formData['tier'],
        'idType': formData['idType'],
        'pep': formData['pep'],
      });

      // Add image files to FormData
      for (var entry in imageFiles.entries) {
        final file = entry.value;
        final fileName =
            '${entry.key}_${DateTime.now().millisecondsSinceEpoch}.jpg';

        formDataPayload.files.add(MapEntry(
          entry.key, // Field name matching your API expectations
          await dio.MultipartFile.fromFile(
            file.path,
            filename: fileName,
          ),
        ));
      }

      print("formDataPayload ${formDataPayload.files[0].value.filename}");
      print("formDataPayload ${formDataPayload.fields}");
      // Send request
      response = await _networkApi.dioPostAccount(
        formData: formDataPayload,
        routeUrl: ApiRoute.upgradeWallet,
      );
      print("response $response");
      // responseBody = jsonDecode(response.data);
      print("here again 1");
      if (response.data['status'] == "SUCCESS") {
        print("here again2");
        SuccessSnackbar.show(Get.context!, response.data['message']);
        print("here again");
        return true;
      }

      ErrorSnackbar.show(Get.context!, response['message'] ?? 'Upgrade failed');
      return false;
    } on dio.DioException catch (e, s) {
      ErrorSnackbar.show(
          Get.context!, response['message'] ?? 'Failed to upgrade account');
      print('Dio error: $e\nStack trace: $s');
      return false;
    } catch (e, s) {
      ErrorSnackbar.show(
          Get.context!, response['message'] ?? 'An unexpected error occurred');
      print('Error: $e\nStack trace: $s');
      return false;
    }
  }
}
