import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:get/get.dart' as getx;
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:gonana/features/data/models/comments_model.dart';
import 'package:gonana/features/data/models/post_model_id.dart';
import 'package:gonana/features/data/models/post_model.dart';
import 'package:gonana/features/data/models/user_liked_feeds.dart';
import 'package:gonana/features/presentation/widgets/widgets.dart';
import '../../../consts.dart';
import '../../data/models/feeds_model.dart' as FeedsModel;
import '../../data/models/get_post_model.dart';
import '../../utilities/api_routes.dart';
import 'package:dio/dio.dart';

import '../../utilities/network.dart';

class PostController extends GetxController {
  //List<PostModel> postModel = [];
  FeedsModel.FeedsModel? postModel;
  GetPostModel getPostModel = GetPostModel();
  RxString title = "".obs;
  RxString body = "".obs;
  var image = File("").obs;
  RxString comment = "".obs;
  var posts = <PostModel>[].obs;
  String postItem = "";
  RxBool hasMorePosts = true.obs;
  RxBool isFetchingMorePosts = false.obs;

  void updateTitle(String newTitle) {
    title.value = newTitle;
    update();
  }

  void updateBody(String newBody) {
    body.value = newBody;
    update();
  }

  void updateImage(var newImage) {
    image.value = newImage;
    update();
  }

  void updateComment(String newComment) {
    comment.value = newComment;
    update();
  }

  Future<bool> createPost(String? body, File? image) async {
    MultipartFile productImage;

    String id = DateTime.now().millisecondsSinceEpoch.toString();
    // Map<String, dynamic> noMediaReq = {}..addAll(val);
    List files = [];
    productImage = await MultipartFile.fromFile(
      image!.path,
      filename: '$id/${image}',
    );
    files.insert(0, productImage);
    FormData formData = FormData.fromMap({
      'title': "Market",
      'body': body,
      'type': 'post',
      'status': "published",
      'files': files,
      'delivery_company': "DHL",
      'address': "4 penguin close zoo estate,ogui junction, Enugu",
    });
    log("FD =>${formData.fields}");
    try {
      var res = await NetworkApi()
          .dioPost(formData: formData, routeUrl: ApiRoute.createPost);
      final result = jsonDecode(res.body);
      log('MarketResult => $result');
      // log(res);

      return true;
    } catch (e, s) {
      log('e=>$e');
      log('s=.>$s');
      return false;
    }
  }

  var userLikedFeeds = UserLikedFeeds().obs;
  Future<bool> getUserLikedFeeds(String postId) async {
    try {
      var res =
          await NetworkApi().authGetData("api/catalog/posts/likes/$postId");
      final response = jsonDecode(res.body);
      if (res.statusCode == 200) {
        userLikedFeeds.value = userLikedFeedsFromJson(res.body);
        log("Users that have liked posts|| $response");
        return true;
      } else {
        return false;
      }
    } catch (e) {
      log("UsersLiked: $e");
      return false;
    }
  }

  int postPage = 1;
  int postLimit = 15;
  Future<bool> getPosts() async {
    postPage = 1;
    hasMorePosts.value = true;
    try {
      log("posts got");
      var res = await NetworkApi().authGetData(
          "api/catalog/posts?page=$postPage&limit=$postLimit&type=post");
      log("posts got hereeeeee");
      final decoded = jsonDecode(res.body);
      postModel = FeedsModel.feedsModelFromJson(res.body);
      final data = decoded['data'] as List<dynamic>? ?? [];
      if (data.length < postLimit) {
        hasMorePosts.value = false;
      }
      update();
      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<void> getMorePosts() async {
    if (postModel == null ||
        postModel!.data == null ||
        isFetchingMorePosts.value ||
        !hasMorePosts.value) {
      return;
    }
    isFetchingMorePosts.value = true;
    postPage++;
    try {
      var responseBody = await NetworkApi().authGetData(
          "api/catalog/posts?page=$postPage&limit=$postLimit&type=post");
      var response = jsonDecode(responseBody.body);
      if (response != null) {
        final dataToAdd = (response["data"] as List<dynamic>?)?.map((item) {
              return FeedsModel.Datum.fromJson(item);
            })?.toList() ??
            [];
        if (dataToAdd.isEmpty) {
          hasMorePosts.value = false;
        } else {
          postModel!.data!.addAll(dataToAdd);
          if (dataToAdd.length < postLimit) {
            hasMorePosts.value = false;
          }
          update();
        }
      }
    } catch (e, s) {
      print(e);
      print(s);
    } finally {
      isFetchingMorePosts.value = false;
    }
  }

  PostmodelById? idPostModel;
  Future<bool> getPostsById(var userId, var type) async {
    try {
      var res = await NetworkApi().authGetData(
          "api/catalog/posts/any-user-products?id=$userId&type=$type");
      final response = jsonDecode(res.body);
      idPostModel = postmodelByIdFromJson(res.body);
      print("posts id got here || $response");
      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<String?> postUserIdAddress(int index) async {
    if (idPostModel! != null &&
        idPostModel!.data![index] != null &&
        idPostModel!.data![index].product! != null &&
        idPostModel!.data![index].product!.address![0] != null) {
      String? state;
      String? addressString =
          idPostModel!.data![index].product!.address![0].address;
      List<String> components = addressString!.split(", ");
      for (String component in components) {
        if (nigerianStates.contains(component)) {
          state = component;
          break;
        }
      }
      print("State now: $state");
      return state;
    } else {
      return "";
    }
  }

  Future<bool> fetchPostItem() async {
    try {
      var responseBody =
          await NetworkApi().authGetData("${ApiRoute.getPostItem}/$postItem");
      final response = jsonDecode(responseBody.body);
      getPostModel = getPostModelFromJson(responseBody.body);
      print("post || ${responseBody.body}");
      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<bool> updatePost() async {
    String? title;
    String? body;
    String? status;
    try {
      var data = {
        'title': title,
        'body': body,
        'status': status,
      };
      var responseBody =
          await NetworkApi().putData(data, "${ApiRoute.updatePost}/$postItem");
      var response = jsonDecode(responseBody.body);
      log("post updated || ${responseBody.body}");
      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<bool> likePost(String? postId) async {
    log("called likepost");
    var data = {"postId": postId};
    try {
      var res = await NetworkApi().authPostData(data, ApiRoute.likePost);
      var response = jsonDecode(res.body);
      log('LikeResponse: $response && ${res.statusCode}');
      if (res.statusCode == 201) {
        return true;
      } else {
        return false;
      }
    } catch (e, s) {
      log('likeError: $e');
      log('likeErrorStack: $s');
      return false;
    }
  }

  Future<bool> unlikePost(String? postId) async {
    log("called unlikepost");
    var data = {"postId": postId};
    try {
      var res = await NetworkApi().authPostData(data, ApiRoute.unlikePost);
      var response = jsonDecode(res.body);
      log('UnlikeResponse: $response && ${res.statusCode}');
      if (res.statusCode == 201) {
        return true;
      } else {
        return false;
      }
    } catch (e, s) {
      log('unlikeError: $e');
      log('unlikeErrorStack: $s');
      return false;
    }
  }

  Future<bool> makeComment(
    String postId,
    String comment,
    var context,
  ) async {
    var data = {"postId": postId, "comment": comment};
    try {
      var res = await NetworkApi().authPostData(data, ApiRoute.comment);
      var response = jsonDecode(res.body);
      log("CommentResponse: $response && statcode: ${res.statusCode}");
      if (res.statusCode == 201) {
        SuccessSnackbar.show(context, response['message']);
        return true;
      } else {
        ErrorSnackbar.show(context, response['message']);
        return false;
      }
      return false;
    } catch (e, s) {
      log('CommentError: $e');
      log('CommentErrorStack: $s');
      return false;
    }
  }

  CommentsModel? commentModel;
  Future<bool> getCommentsForPost(String postId) async {
    try {
      var res =
          await NetworkApi().authGetData("${ApiRoute.getComments}/$postId");
      var response = jsonDecode(res.body);
      log("CommentResponse: $response && statcode: ${res.statusCode}");
      if (res.statusCode == 200) {
        commentModel = commentsModelFromJson(res.body);
        print('response model: ${commentModel!.comments![0].comment}');
        return true;
      } else {
        return false;
      }
    } catch (e, s) {
      log("getCommentsForPostError: $e");
      log("getCommentsForPostStacck: $s");
      return false;
    }
  }
}
