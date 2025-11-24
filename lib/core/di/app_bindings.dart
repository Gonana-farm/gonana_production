import 'package:get/get.dart';
import 'package:gonana/core/storage/storage_service.dart';
import 'package:gonana/core/services/cache_service.dart';
import 'package:gonana/core/network/api_client.dart';
import 'package:gonana/features/data/repositories/api_repository.dart';
import 'package:gonana/features/controllers/auth/sign_in_controller.dart';
import 'package:gonana/features/controllers/auth/sign_up_controller.dart';
import 'package:gonana/features/controllers/auth/passcode_controller.dart';
import 'package:gonana/features/controllers/auth/otp_controller.dart';
import 'package:gonana/features/controllers/auth/password_controller.dart';
import 'package:gonana/features/controllers/auth/profile_controller.dart';
import 'package:gonana/features/controllers/auth/notification_controller.dart';
import 'package:gonana/features/controllers/auth/activate_user_controller.dart';
import 'package:gonana/features/controllers/user/user_controller.dart';
import 'package:gonana/features/controllers/cart/cart_controller.dart';
import 'package:gonana/features/controllers/market/market_controllers.dart';
import 'package:gonana/features/controllers/post/post_controllers.dart';
import 'package:gonana/features/controllers/order/order_controller.dart';
import 'package:gonana/features/controllers/fiat_wallet/transaction_controller.dart';
import 'package:gonana/features/controllers/fiat_wallet/bank_controller.dart';
import 'package:gonana/features/controllers/chat/chat_controller.dart';
import 'package:gonana/features/controllers/chat/chat_badge_controller.dart';
import 'package:gonana/features/controllers/auth/get_details.dart';

/// Centralized dependency injection using GetX bindings
/// All controllers and services are registered here
class AppBindings extends Bindings {
  @override
  void dependencies() {
    // ==================== Core Services ====================
    // Initialize storage service first (singleton)
    Get.putAsync<StorageService>(
      () async {
        final service = StorageService.instance;
        await service.init();
        return service;
      },
    );

    // Cache service (singleton)
    Get.lazyPut<CacheService>(() => CacheService(), fenix: true);

    // API client (singleton)
    Get.lazyPut<ApiClient>(() => ApiClient(), fenix: true);

    // Repository layer (depends on ApiClient)
    Get.lazyPut<ApiRepository>(
      () => ApiRepositoryImpl(Get.find<ApiClient>()),
      fenix: true,
    );

    // ==================== Auth Controllers ====================
    Get.lazyPut<SignInController>(() => SignInController(), fenix: true);
    Get.lazyPut<SignUpController>(() => SignUpController(), fenix: true);
    Get.lazyPut<PasscodeController>(() => PasscodeController(), fenix: true);
    Get.lazyPut<OTPController>(() => OTPController(), fenix: true);
    Get.lazyPut<ForgotPassWordController>(() => ForgotPassWordController(), fenix: true);
    Get.lazyPut<ProfileController>(() => ProfileController(), fenix: true);
    Get.lazyPut<NotificationController>(() => NotificationController(), fenix: true);

    // ==================== User Controllers ====================
    Get.lazyPut<UserController>(() => UserController(), fenix: true);

    // ==================== Market Controllers ====================
    Get.lazyPut<ProductController>(() => ProductController(), fenix: true);
    Get.lazyPut<PostController>(() => PostController(), fenix: true);
    Get.lazyPut<CartController>(() => CartController(), fenix: true);
    Get.lazyPut<OrderController>(() => OrderController(), fenix: true);

    // ==================== Wallet Controllers ====================
    Get.lazyPut<TransactionController>(
      () => TransactionController(),
      fenix: true,
    );
    Get.lazyPut<BankController>(() => BankController(), fenix: true);

    // ==================== Chat Controllers ====================
    Get.lazyPut<ChatController>(() => ChatController(), fenix: true);
    Get.lazyPut<ChatBadgeController>(
      () => ChatBadgeController(),
      fenix: true,
    );

    // ==================== Utility Controllers ====================
    Get.lazyPut<GetDetailsController>(() => GetDetailsController(), fenix: true);
  }
}

