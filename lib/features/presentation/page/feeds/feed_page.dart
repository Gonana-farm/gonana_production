// ignore_for_file: unnecessary_null_comparison

import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:gonana/features/controllers/post/post_controllers.dart';
import 'package:gonana/features/data/models/post_model.dart';
import 'package:gonana/features/presentation/page/feeds/story_view.dart';
import 'package:gonana/features/presentation/page/feeds/user_store.dart';
import 'package:gonana/features/presentation/page/market/cart_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

// import 'package:uni_links/uni_links.dart';
import '../../../../consts.dart';
import '../../../../core/utils/pagination_manager.dart';
import '../../../../core/widgets/cached_image.dart';
import '../../../../core/widgets/cart_badge_icon.dart';
import '../../../controllers/cart/cart_controller.dart';
import '../../../controllers/user/user_controller.dart';
import '../../widgets/warning_widget.dart';
import 'create_post.dart';
// import 'package:flutter/services.dart' show PlatformException;

class FeedsPage extends StatefulWidget {
  const FeedsPage({Key? key}) : super(key: key);

  @override
  State<FeedsPage> createState() => _FeedsPageState();
}

class _FeedsPageState extends State<FeedsPage> {
  PostController postController = Get.put(PostController());
  UserController userController = Get.put(UserController());
  PostModel postModel = PostModel();
  CartController cartController = Get.put(CartController());
  final TextEditingController commentController = TextEditingController();
  bool isLoadingComments = true;
  // @override
  // void initState() {
  //   super.initState();
  //   postController.fetchPosts();
  //   print("initState() called");
  // }

  List storyList = [
    const MyStoryIcon(),
    const Story(),
    const EmptyStory(),
    const Story(),
    const Story(),
  ];
  String placeholderAssetName = 'assets/images/gonanas_profile.png';
  bool isCommentLoading = false;
  final Set<int> _loadingStoreIndices = <int>{};
  Widget getImageWidget(String imageUrl) {
    try {
      if (imageUrl.isNotEmpty && Uri.parse(imageUrl).isAbsolute) {
        return CachedImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          placeholder: Image.asset(placeholderAssetName),
        );
      } else {
        return Image.asset(placeholderAssetName);
      }
    } catch (e) {
      // Handle the exception (e.g., log it) and return the placeholder image
      print("Error loading image: $e");
      return Image.asset(placeholderAssetName);
    }
  }

  bool? BVNisSubmited = false;
  getBVNStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    BVNisSubmited = prefs.getBool('bvnSubmission');
    print("${userController.userModel.value!.virtualAccountNumber}");
  }

  ScrollController scrollController = ScrollController();
  PaginationManager? paginationManager;
  bool isPaginating = false;
  bool isInitialLoading = true;

  Future<void> getMoreData() async {
    if (isPaginating ||
        !postController.hasMorePosts.value ||
        postController.isFetchingMorePosts.value) {
      return;
    }
    setState(() {
      isPaginating = true;
    });
    await postController.getMorePosts();
    if (mounted) {
      setState(() {
        isPaginating = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getBVNStatus();
    // Fetch posts if not already loaded
    if (postController.postModel == null ||
        postController.postModel!.data == null ||
        postController.postModel!.data!.isEmpty) {
      postController.getPosts().then((_) {
        if (mounted) {
          setState(() {
            isInitialLoading = false;
          });
        }
      });
    } else {
      setState(() {
        isInitialLoading = false;
      });
    }

    paginationManager = PaginationManager(
      controller: scrollController,
      onLoadMore: getMoreData,
      canLoadMore: () => postController.hasMorePosts.value,
      isLoading: () => isPaginating,
    )..attach();

    if (postController.postModel != null) {
      for (int i = 0; i < postController.postModel!.data!.length; i++) {
        final product = postController.postModel!.data![i].product;

        if (product != null &&
            product.likes != null &&
            userController.userModel.value != null &&
            product.likes!.any((like) =>
                like is Map<String, dynamic> &&
                like['id'] == userController.userModel.value.id)) {
          likedPostIndices.add(i);
        }
      }
    }
  }

  @override
  void dispose() {
    paginationManager?.detach();
    scrollController.dispose();
    commentController.dispose();
    super.dispose();
  }

  Set<int> likedPostIndices = Set<int>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff29844B),
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 30,
        ),
        onPressed: () {
          Get.to(() => const CreatePost());
        },
      ),
      backgroundColor: const Color(0xffF1F1F1),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 20.0, 25, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          userController.userModel.value != null
                              ? (userController.userModel.value.profilePhoto
                                          ?.isEmpty ??
                                      true)
                                  ? Container(
                                      height: 50,
                                      width: 50,
                                      child: ClipOval(
                                        child: getImageWidget(
                                          "${userController.userModel.value.profilePhoto}",
                                        ),
                                      ),
                                    )
                                  : Obx(() {
                                      return Container(
                                        height: 50,
                                        width: 50,
                                        child: ClipOval(
                                          child: CachedImage(
                                            imageUrl: userController
                                                .userModel.value.profilePhoto,
                                            fit: BoxFit.cover,
                                            borderRadius: 25,
                                            placeholder: const Image(
                                              image: AssetImage(
                                                  "assets/images/gonanas_profile.png"),
                                            ),
                                          ),
                                        ),
                                      );
                                    })
                              : Container(),
                          // Handle the case when userModel.value is null
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.03,
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              userController.userModel.value != null
                                  ? Container(
                                      width: MediaQuery.of(context).size.width *
                                          0.4,
                                      child: Text(
                                        '${userController.userModel.value.lastName ?? ''} ${userController.userModel.value.firstName ?? ''}',
                                        style: const TextStyle(
                                          overflow: TextOverflow.ellipsis,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    )
                                  : Container(),
                              // Handle the case when userModel.value is null
                            ],
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          CartBadgeIcon(
                            onTap: () => Get.to(() => const CartPage()),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(
                  thickness: 1,
                ),
                Center(
                  child: Container(
                    // height: MediaQuery.of(context).size.height * 0.3,
                    // width: 342,
                    child: isInitialLoading
                        ? Container(
                            height: MediaQuery.of(context).size.height * 0.5,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: greenColor,
                              ),
                            ),
                          )
                        : Obx(() {
                            final hasData = postController.postModel != null &&
                                postController.postModel!.data != null &&
                                postController.postModel!.data!.isNotEmpty;

                            return hasData
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      ((BVNisSubmited != null &&
                                                      BVNisSubmited!) ||
                                                  (userController.userModel !=
                                                          null &&
                                                      userController
                                                              .userModel
                                                              .value
                                                              .virtualAccountNumber !=
                                                          null &&
                                                      userController
                                                          .userModel
                                                          .value
                                                          .virtualAccountNumber!
                                                          .isNotEmpty)) ||
                                              (userController.userModel !=
                                                      null &&
                                                  userController.userModel.value
                                                          .country !=
                                                      null &&
                                                  !userController
                                                      .userModel.value.country!
                                                      .contains("Nigeria"))
                                          ? Container(height: 1)
                                          : const WarningWidget(),
                                      Container(
                                        height:
                                            MediaQuery.of(context).size.height *
                                                0.7,
                                        child: Column(
                                          children: [
                                            Expanded(
                                              child: ListView.builder(
                                                  controller: scrollController,
                                                  itemCount: postController
                                                          .postModel
                                                          ?.data
                                                          ?.length ??
                                                      0,
                                                  // itemCount: postModel.body!.length,
                                                  itemBuilder:
                                                      (BuildContext context,
                                                          int index) {
                                                    final reversedIndex =
                                                        (postController
                                                                    .postModel!
                                                                    .data!
                                                                    .length -
                                                                1) -
                                                            index;
                                                    // bool postLiked = likedPostIndices
                                                    //     .contains(index);
                                                    bool postLiked = postController
                                                        .postModel!
                                                        .data![index]
                                                        .product!
                                                        .likes!
                                                        .any((like) =>
                                                            like is Map<String,
                                                                dynamic> &&
                                                            like['id'] ==
                                                                userController
                                                                    .userModel
                                                                    .value
                                                                    .id);
                                                    bool unliked = true;
                                                    // if (postController.postModel!
                                                    //     .data![index].product!.likes!
                                                    //     .any((like) =>
                                                    //         like.id ==
                                                    //         userController.userModel
                                                    //             .value.id)) {
                                                    //   likedPostIndices.add(index);
                                                    //   // postLiked = true;
                                                    //   unliked = false;
                                                    // }
                                                    return Container(
                                                        margin: const EdgeInsets
                                                            .only(bottom: 20),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(24),
                                                          boxShadow: [
                                                            BoxShadow(
                                                              color: Colors
                                                                  .black
                                                                  .withOpacity(
                                                                      0.05),
                                                              blurRadius: 20,
                                                              offset:
                                                                  const Offset(
                                                                      0, 8),
                                                            ),
                                                          ],
                                                        ),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .fromLTRB(
                                                                      12,
                                                                      12,
                                                                      12,
                                                                      0),
                                                              child: ListTile(
                                                                dense: true,
                                                                contentPadding:
                                                                    EdgeInsets
                                                                        .zero,
                                                                leading: postController
                                                                            .postModel!
                                                                            .data?[index]
                                                                            ?.ownerPhoto
                                                                            ?.isEmpty ??
                                                                        true
                                                                    ? ClipOval(
                                                                        child:
                                                                            SizedBox(
                                                                          height:
                                                                              48,
                                                                          width:
                                                                              48,
                                                                          child:
                                                                              getImageWidget(postController.postModel!.data?[index]?.ownerPhoto ?? ''),
                                                                        ),
                                                                      )
                                                                    : ClipOval(
                                                                        child:
                                                                            SizedBox(
                                                                          height:
                                                                              48,
                                                                          width:
                                                                              48,
                                                                          child:
                                                                              CachedImage(
                                                                            imageUrl:
                                                                                postController.postModel!.data?[index]?.ownerPhoto,
                                                                            fit:
                                                                                BoxFit.cover,
                                                                            borderRadius:
                                                                                24,
                                                                            placeholder:
                                                                                const Image(
                                                                              image: AssetImage("assets/images/gonanas_profile.png"),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                title: Text(
                                                                  postController
                                                                      .postModel!
                                                                      .data![
                                                                          index]
                                                                      .ownerName!,
                                                                  style:
                                                                      const TextStyle(
                                                                    fontSize:
                                                                        16,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .all(
                                                                      15.0),
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Text(
                                                                    postController
                                                                        .postModel!
                                                                        .data![
                                                                            index]
                                                                        .product!
                                                                        .body!,
                                                                    style: const TextStyle(
                                                                        fontSize:
                                                                            15,
                                                                        fontWeight:
                                                                            FontWeight.w400),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            postController
                                                                    .postModel!
                                                                    .data![
                                                                        index]
                                                                    .product!
                                                                    .images!
                                                                    .isNotEmpty
                                                                ? Padding(
                                                                    padding:
                                                                        const EdgeInsets
                                                                            .fromLTRB(
                                                                            15,
                                                                            0,
                                                                            15,
                                                                            12),
                                                                    child:
                                                                        ClipRRect(
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              18),
                                                                      child:
                                                                          AspectRatio(
                                                                        aspectRatio:
                                                                            4 / 3,
                                                                        child:
                                                                            CachedImage(
                                                                          imageUrl: postController
                                                                              .postModel!
                                                                              .data![index]
                                                                              .product!
                                                                              .images![0],
                                                                          fit: BoxFit
                                                                              .cover,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  )
                                                                : const SizedBox
                                                                    .shrink(),
                                                            sizeVer(5),
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .all(8.0),
                                                              child: Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
                                                                  SizedBox(
                                                                    width: 90,
                                                                    child: Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .spaceEvenly,
                                                                      children: [
                                                                        IconButton(
                                                                          icon: likedPostIndices.contains(index)
                                                                              ? const Icon(
                                                                                  Icons.favorite,
                                                                                  color: Colors.red,
                                                                                  size: 30,
                                                                                )
                                                                              : const Icon(
                                                                                  Icons.favorite_outline,
                                                                                  size: 30,
                                                                                ),
                                                                          onPressed:
                                                                              () async {
                                                                            bool
                                                                                liked;
                                                                            if (likedPostIndices.contains(index)) {
                                                                              setState(() {
                                                                                likedPostIndices.remove(index);
                                                                              });
                                                                              liked = await postController.unlikePost(
                                                                                postController.postModel!.data![index].product!.id,
                                                                              );
                                                                              setState(() {
                                                                                unliked = true;
                                                                              });
                                                                            } else {
                                                                              setState(() {
                                                                                likedPostIndices.add(index);
                                                                              });
                                                                              unliked = await postController.likePost(
                                                                                postController.postModel!.data![index].product!.id,
                                                                              );
                                                                            }

                                                                            print(likedPostIndices);
                                                                            setState(() {
                                                                              postLiked = likedPostIndices.contains(index);
                                                                              log(postLiked ? "post liked" : "post unliked");
                                                                              log("likedPostIndices: $likedPostIndices");
                                                                            });
                                                                          },
                                                                        ),
                                                                        InkWell(
                                                                            onTap:
                                                                                () {
                                                                              _makeComment(context, index);
                                                                            },
                                                                            child: SvgPicture.asset('assets/svgs/emails_messages_icon.svg',
                                                                                height: 30,
                                                                                width: 30)),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                  //Visit Store button
                                                                  Padding(
                                                                    padding: const EdgeInsets
                                                                        .only(
                                                                        right:
                                                                            10.0),
                                                                    child:
                                                                        SizedBox(
                                                                      height:
                                                                          40,
                                                                      width:
                                                                          92.5,
                                                                      child: ElevatedButton(
                                                                          style: ElevatedButton.styleFrom(
                                                                            backgroundColor:
                                                                                const Color(0xff29844B),
                                                                            shape:
                                                                                RoundedRectangleBorder(
                                                                              borderRadius: BorderRadius.circular(5.0),
                                                                            ),
                                                                          ),
                                                                          onPressed: _loadingStoreIndices.contains(index)
                                                                              ? null
                                                                              : () async {
                                                                                  setState(() {
                                                                                    _loadingStoreIndices.add(index);
                                                                                  });
                                                                                  try {
                                                                                    bool created = await postController.getPostsById(postController.postModel!.data![index].ownerId, "product");
                                                                                    log("${postController.postModel!.data![index].ownerId}");
                                                                                    if (created) {
                                                                                      log("${postController.idPostModel!.data!.length}");
                                                                                      Get.to(() => const UserStore());
                                                                                    }
                                                                                  } finally {
                                                                                    if (mounted) {
                                                                                      setState(() {
                                                                                        _loadingStoreIndices.remove(index);
                                                                                      });
                                                                                    }
                                                                                  }
                                                                                },
                                                                          child: _loadingStoreIndices.contains(index)
                                                                              ? Container(
                                                                                  height: 15,
                                                                                  width: 15,
                                                                                  child: const CircularProgressIndicator(
                                                                                    color: Colors.white,
                                                                                  ))
                                                                              : const Text('Visit Store', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600))),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            // SizedBox(
                                                            //     height: 45,
                                                            //     width:
                                                            //         MediaQuery.of(context)
                                                            //                 .size
                                                            //                 .width *
                                                            //             0.01,
                                                            //     child: ListView.builder(
                                                            //         itemCount: 2,
                                                            //         itemBuilder:
                                                            //             (BuildContext
                                                            //                     context,
                                                            //                 int index) {
                                                            //           return CommentWidget(
                                                            //             userName:
                                                            //                 "Za Khiing",
                                                            //             userComment: postController
                                                            //                     .postModel
                                                            //                     .data![
                                                            //                         index]
                                                            //                     .product!
                                                            //                     .comments![index]! ??
                                                            //                 "Nuffin",
                                                            //           );
                                                            //         })),
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          8.0),
                                                              child: SizedBox(
                                                                width: MediaQuery.of(
                                                                            context)
                                                                        .size
                                                                        .width *
                                                                    0.85,
                                                                //height: 43,
                                                                child:
                                                                    TextField(
                                                                        // expands: true,
                                                                        minLines:
                                                                            null,
                                                                        maxLines:
                                                                            null,
                                                                        controller:
                                                                            commentController,
                                                                        decoration:
                                                                            InputDecoration(
                                                                          suffixIcon: InkWell(
                                                                              onTap: () {
                                                                                log("Commentted");
                                                                              },
                                                                              child: Padding(
                                                                                padding: EdgeInsets.only(top: 15.0),
                                                                                child: InkWell(
                                                                                  onTap: () async {
                                                                                    bool commented;
                                                                                    setState(() {
                                                                                      isCommentLoading = true;
                                                                                    });
                                                                                    commented = await postController.makeComment(postController.postModel!.data![index].product!.id!, commentController.text, context);
                                                                                    if (commented) {
                                                                                      commentController.clear();
                                                                                      setState(() {
                                                                                        isCommentLoading = false;
                                                                                      });
                                                                                    } else {
                                                                                      setState(() {
                                                                                        isCommentLoading = false;
                                                                                      });
                                                                                    }
                                                                                  },
                                                                                  child: isCommentLoading
                                                                                      ? Padding(
                                                                                          padding: const EdgeInsets.all(15.0),
                                                                                          child: Container(
                                                                                              height: 25,
                                                                                              width: 25,
                                                                                              child: const CircularProgressIndicator(
                                                                                                color: Color.fromRGBO(41, 132, 75, 1),
                                                                                              )),
                                                                                        )
                                                                                      : const Text('Post',
                                                                                          style: TextStyle(
                                                                                            color: greenColor,
                                                                                          )),
                                                                                ),
                                                                              )),
                                                                          hintText:
                                                                              'Add a comment',
                                                                          enabledBorder:
                                                                              const OutlineInputBorder(
                                                                            borderSide:
                                                                                BorderSide(width: 1, color: Colors.black),
                                                                          ),
                                                                          focusedBorder:
                                                                              const OutlineInputBorder(
                                                                            //<-- SEE HERE
                                                                            borderSide:
                                                                                BorderSide(width: 2, color: greenColor),
                                                                          ),
                                                                        )),
                                                              ),
                                                            ),
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .all(8.0),
                                                              child:
                                                                  const Divider(
                                                                thickness: 2,
                                                              ),
                                                            ),
                                                          ],
                                                        ));
                                                  }),
                                            ),
                                            sizeVer(10),
                                            isPaginating
                                                ? const SizedBox(
                                                    height: 30,
                                                    width: 30,
                                                    child:
                                                        CircularProgressIndicator(
                                                      color: Color.fromRGBO(
                                                          41, 132, 75, 1),
                                                    ),
                                                  )
                                                : (!postController
                                                        .hasMorePosts.value
                                                    ? const SizedBox(height: 16)
                                                    : Container(height: 1))
                                          ],
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    children: [
                                      ((BVNisSubmited != null &&
                                                      BVNisSubmited!) ||
                                                  (userController.userModel !=
                                                          null &&
                                                      userController
                                                              .userModel
                                                              .value
                                                              .virtualAccountNumber !=
                                                          null &&
                                                      userController
                                                          .userModel
                                                          .value
                                                          .virtualAccountNumber!
                                                          .isNotEmpty)) ||
                                              (userController.userModel !=
                                                      null &&
                                                  userController.userModel.value
                                                          .country !=
                                                      null &&
                                                  !userController
                                                      .userModel.value.country!
                                                      .contains("Nigeria"))
                                          ? Container(height: 0)
                                          : const WarningWidget(),
                                      // Empty state when no data
                                      Center(
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                              top: MediaQuery.of(context)
                                                      .size
                                                      .height *
                                                  0.15),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              SvgPicture.asset(
                                                "assets/svgs/empty_product.svg",
                                                width: 189.71,
                                                height: 156.03,
                                              ),
                                              const Text(
                                                'Sorry! No posts yet',
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 24,
                                                  fontFamily: 'Proxima Nova',
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const Text(
                                                'All posts will be visible here',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 16,
                                                  fontFamily: 'Proxima Nova',
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                          }),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _makeComment(context, int index) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      backgroundColor: const Color(0xffF9F9F9),
      builder: (BuildContext context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.65,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.topCenter,
                  child: Column(
                    children: [
                      Text(
                        'Comments',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Divider(),
                    ],
                  ),
                ),
                FutureBuilder<bool>(
                  future: postController.getCommentsForPost(
                    "${postController.postModel!.data![index].product!.id}",
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Center(
                            child: SizedBox(
                              height: 40,
                              width: 40,
                              child: CircularProgressIndicator(
                                color: Color.fromRGBO(41, 132, 75, 1),
                              ),
                            ),
                          ),
                        ],
                      );
                    } else if (snapshot.hasError || !snapshot.data!) {
                      return const Text('Failed to load comments.');
                    } else {
                      return SizedBox(
                        height: MediaQuery.of(context).size.height * 0.55,
                        child: ListView.builder(
                          itemCount:
                              postController.commentModel!.comments?.length ??
                                  0,
                          itemBuilder: (BuildContext context, int index) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8.0, horizontal: 8),
                              child: Row(children: [
                                postController.commentModel != null &&
                                        (postController
                                                    .commentModel!.comments !=
                                                null ||
                                            postController.commentModel!
                                                .comments!.isNotEmpty)
                                    ? (postController
                                                .commentModel!
                                                .comments![index]
                                                .image!
                                                .isNotEmpty ||
                                            postController.commentModel!
                                                    .comments![index].image !=
                                                null)
                                        ? Container(
                                            height: 25,
                                            width: 25,
                                            child: ClipOval(
                                              child: getImageWidget(
                                                "${postController.commentModel!.comments![index].image}",
                                              ),
                                            ),
                                          )
                                        : Container(
                                            height: 25,
                                            width: 25,
                                            child: ClipOval(
                                                child: CachedImage(
                                              imageUrl: postController
                                                  .commentModel!
                                                  .comments![index]
                                                  .image,
                                              fit: BoxFit.cover,
                                              borderRadius: 12.5,
                                              placeholder: const Image(
                                                image: AssetImage(
                                                    "assets/images/gonanas_profile.png"),
                                              ),
                                            )),
                                          )
                                    : Container(),
                                // Handle the case when userModel.value is null
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.03,
                                ),
                                postController.commentModel != null &&
                                        (postController
                                                    .commentModel!.comments !=
                                                null &&
                                            postController.commentModel!
                                                .comments!.isNotEmpty)
                                    ? Container(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.2,
                                        child: Text(
                                          postController.commentModel!
                                                  .comments![index].username ??
                                              '',
                                          style: const TextStyle(
                                            overflow: TextOverflow.ellipsis,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      )
                                    : Container(),
                                Flexible(
                                  child: Column(
                                    children: [
                                      SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.01,
                                      ),
                                      postController.commentModel != null &&
                                              (postController.commentModel!
                                                          .comments !=
                                                      null &&
                                                  postController.commentModel!
                                                      .comments!.isNotEmpty)
                                          ? Text(
                                              "${postController.commentModel!.comments![index].comment}")
                                          : Container()
                                    ],
                                  ),
                                ),
                              ]),
                            );
                          },
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CommentWidget extends StatelessWidget {
  final String userName;
  final String userComment;
  const CommentWidget({
    super.key,
    required this.userName,
    required this.userComment,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text('Daniel Cho',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        sizeHor(8),
        const Text('I love these',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400))
      ],
    );
  }
}

class MyStoryIcon extends StatelessWidget {
  const MyStoryIcon({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 67,
      width: 67,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset("assets/images/john_david_photo.png"),
          const Icon(
            color: Colors.white,
            Icons.add,
            size: 40,
          ),
        ],
      ),
    );
  }
}

class EmptyStory extends StatelessWidget {
  const EmptyStory({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.to(() => const StoryView());
      },
      child: Container(
        height: 67,
        width: 67,
        decoration: BoxDecoration(
          border: Border.all(
            color: const Color(0xff29844B),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    );
  }
}

class Story extends StatelessWidget {
  const Story({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.to(() => const StoryView());
      },
      child: Container(
        height: 67,
        width: 67,
        decoration: BoxDecoration(
          border: Border.all(
            color: const Color(0xff29844B),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(5),
        ),
        child:
            Center(child: Image.asset("assets/images/story_profile_photo.png")),
      ),
    );
  }
}
