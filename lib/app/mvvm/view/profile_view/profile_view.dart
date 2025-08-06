import 'package:custom_cached_image/custom_cached_image_with_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:layer_x_chat_app/app/config/padding_extensions.dart';
import 'package:layer_x_chat_app/app/mvvm/view_model/profile_controller.dart';
import 'package:layer_x_chat_app/app/widgets/bg_graphics.dart';
import 'package:layer_x_chat_app/app/widgets/custom_button.dart';
import 'package:layer_x_chat_app/app/widgets/custom_filed.dart';
import 'package:layerx_fire_chat/mvvm/model/firebase_user_model.dart';
import 'package:layerx_fire_chat/mvvm/view_models/chat_controller.dart';
import 'package:layerx_fire_chat/repo/chat_repo.dart';
import 'package:layerx_fire_chat/utils/sizedbox_extension.dart';
import '../../../config/app_colors.dart';
import '../../../config/app_routes.dart';
import '../../../config/app_strings.dart';
import '../../../config/app_text_style.dart';
import '../../view_model/auth_contoller.dart';
// // where getUserInfo is defined
//
// class ProfileView extends StatefulWidget {
//   final String userId;
//
//   const ProfileView({super.key, required this.userId});
//
//   @override
//   State<ProfileView> createState() => _ProfileViewState();
// }
//
// class _ProfileViewState extends State<ProfileView> {
//
//
//   final chatController = Get.find<ChatController>();
//   final profileController = Get.find<ProfileController>();
//   final authController = Get.find<AuthController>();
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//
//
//   }
//   @override
//   Widget build(BuildContext context) {
//     profileController.userFuture.value = chatController.getUserInfo(widget.userId ?? '');
//
//
//     return Scaffold(
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         automaticallyImplyLeading: false,
//         title: const Text("Profile"),
//         centerTitle: true,
//         elevation: 0,
//         backgroundColor: Colors.transparent,
//       ),
//       body: RefreshIndicator(
//         onRefresh: () async{
//           profileController.userFuture.value = chatController.getUserInfo(widget.userId ?? '');
//           },
//         child: CustomBackGround(
//           child: Obx(() =>SingleChildScrollView(
//               child: FutureBuilder<FireBaseUserModel?>(
//                 future: profileController.userFuture.value,
//                 builder: (context, snapshot) {
//                   if (snapshot.connectionState == ConnectionState.waiting) {
//                     return _buildSkeletonLoader(context);
//                   }
//
//                   if (!snapshot.hasData || snapshot.data == null) {
//                     return const Center(child: Text("User not found."));
//                   }
//
//                   final user = snapshot.data!;
//
//                   profileController.setProfile(user: user);
//
//                   return Column(
//                     children: [
//                       20.h.height,
//                       CustomCachedImage(height: 120.sp,width: 120.sp, imageUrl: user.profileImage ?? '', borderRadius: 100.sp,),
//                       CustomTextField(
//                         label: 'Name', hintText: 'Enter your name',
//                         controller: profileController.nameController ),
//                       CustomTextField(label: 'Email', hintText: 'Enter your Email',
//                         controller: profileController.emailController),
//                       CustomTextField(label: 'Phone Number', hintText: 'Enter your number',
//                         controller: profileController.phoneController ),
//                       20.h.height,
//                       CustomAnimatedButton(title: 'Update', onPressed: (){
//
//                         profileController.updateFirebaseUser();
//                         profileController.userFuture.value = chatController.getUserInfo(widget.userId ?? '');
//
//                       }),
//
//                       20.h.height,
//                       CustomAnimatedButton(title: 'Logout', onPressed: (){
//                         authController.logout();
//                         Get.offAllNamed(AppRoutes.loginView);
//                       }),
//
//                     ],
//                   ).paddingHorizontal(20.w);
//
//                 },
//               ).paddingTop(90.h),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   /// Skeleton loading while fetching user
//   Widget _buildSkeletonLoader(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.all(20.w),
//       child: Column(
//         children: [
//           30.h.height,
//           // Skeleton Avatar
//           Container(
//             width: 120.w,
//             height: 120.w,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               color: Colors.grey[300],
//             ),
//           ).animate().shimmer(delay: 0.ms, duration: 800.ms),
//           20.h.height,
//           // Name shimmer
//           Container(
//             width: 160.w,
//             height: 20.h,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(10.r),
//               color: Colors.grey[300],
//             ),
//           ).animate().shimmer(delay: 100.ms),
//           10.h.height,
//           // Phone shimmer
//           Container(
//             width: 100.w,
//             height: 16.h,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(10.r),
//               color: Colors.grey[300],
//             ),
//           ).animate().shimmer(delay: 200.ms),
//           30.h.height,
//           // About shimmer box
//           Container(
//             width: double.infinity,
//             height: 120.h,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(18.r),
//               color: Colors.grey[300],
//             ),
//           ).animate().shimmer(delay: 300.ms),
//         ],
//       ),
//     );
//   }
// }

class ProfileView extends StatefulWidget {
  final String userId;

  const ProfileView({super.key, required this.userId});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final chatController = Get.find<ChatController>();
  final profileController = Get.find<ProfileController>();
  final authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    profileController.refreshUser(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Profile"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          profileController.refreshUser(widget.userId);
        },
        child: CustomBackGround(
          child: Obx(
                () => FutureBuilder<FireBaseUserModel?>(
              future: profileController.userFuture.value,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildSkeletonLoader(context);
                }

                if (!snapshot.hasData || snapshot.data == null) {
                  return const Center(child: Text("User not found."));
                }

                final user = snapshot.data!;
                profileController.setProfile(user: user);

                return SingleChildScrollView(
                  child: Column(
                    children: [
                      20.h.height,
                      CustomCachedImage(
                        height: 120.sp,
                        width: 120.sp,
                        imageUrl: user.profileImage ?? '',
                        borderRadius: 100.sp,
                      ),
                      20.h.height,
                      CustomTextField(
                        label: 'Name',
                        hintText: 'Enter your name',
                        controller: profileController.nameController,
                      ),
                      CustomTextField(
                        label: 'Email',
                        hintText: 'Enter your Email',
                        controller: profileController.emailController,
                      ),
                      CustomTextField(
                        label: 'Phone Number',
                        hintText: 'Enter your number',
                        controller: profileController.phoneController,
                      ),
                      20.h.height,
                      CustomAnimatedButton(
                        title: 'Update',
                        onPressed: () async {
                          final updated = await profileController.updateFirebaseUser();
                          if (updated) {
                            profileController.refreshUser(widget.userId);
                          }
                        },
                      ),
                      20.h.height,
                      CustomAnimatedButton(
                        title: 'Logout',
                        onPressed: () {
                          authController.logout();
                          Get.offAllNamed(AppRoutes.loginView);
                        },
                      ),
                      30.h.height,
                    ],
                  ).paddingHorizontal(20.w).paddingTop(90.h),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Skeleton loading while fetching user
  Widget _buildSkeletonLoader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Column(
        children: [
          30.h.height,
          Container(
            width: 120.w,
            height: 120.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[300],
            ),
          ).animate().shimmer(delay: 0.ms, duration: 800.ms),
          20.h.height,
          Container(
            width: 160.w,
            height: 20.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.r),
              color: Colors.grey[300],
            ),
          ).animate().shimmer(delay: 100.ms),
          10.h.height,
          Container(
            width: 100.w,
            height: 16.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.r),
              color: Colors.grey[300],
            ),
          ).animate().shimmer(delay: 200.ms),
          30.h.height,
          Container(
            width: double.infinity,
            height: 120.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18.r),
              color: Colors.grey[300],
            ),
          ).animate().shimmer(delay: 300.ms),
        ],
      ),
    );
  }
}
