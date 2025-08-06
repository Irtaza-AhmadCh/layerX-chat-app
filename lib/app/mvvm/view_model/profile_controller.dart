import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:layer_x_chat_app/app/mvvm/view_model/auth_contoller.dart';
import 'package:layer_x_chat_app/app/repository/firebase/firebase_auth_repo.dart';
import 'package:layerx_fire_chat/mvvm/model/firebase_user_model.dart';
import 'package:layerx_fire_chat/repo/chat_repo.dart';
import 'package:layerx_fire_chat/widgets/custom_snack_bar.dart';

import '../../config/logger_services.dart';
//
// class ProfileController extends GetxController{
//   Rx<Future<FireBaseUserModel?>?> userFuture = Rx<Future<FireBaseUserModel?>?>(null);
//
//
//   TextEditingController nameController = TextEditingController();
//   TextEditingController phoneController = TextEditingController();
//   TextEditingController emailController = TextEditingController();
//   FireBaseUserModel? userModel;
// RxString profileImage = ''.obs;
//
// RxBool isEdit = false.obs;
//
//   Future<bool> updateFirebaseUser() async {
//     try {
//       AuthRepo.updateUserDataOnFirebase( userDataModel: FireBaseUserModel(
//           userName: nameController.text,
//           userPhone: phoneController.text,
//           userEmail: emailController.text,
//           userAppId: userModel?.userAppId,
//           status: userModel?.status,
//           profileImage: userModel?.profileImage,
//           fcmToken:userModel?. fcmToken,
//           inboxIds:userModel?. inboxIds ?? [], role: userModel?.role)
//       );
//       CustomSnackbar.showSuccess(title: 'Success', messageList: ['User Updated Successfully']);
//       return true;
//     } on FirebaseAuthException catch (e) {
//
//       CustomSnackbar.showError(title: 'Login Failed' , messageList: ['Error occur ${e.message}']);
//       LoggerService.e(e.message);
//       return false;
//     }
//   }
//
// void setProfile(
//   {
//     required FireBaseUserModel user
//
// }
//     ){
//     userModel = user;
//     LoggerService.wtf('User setting $user');
//
//   nameController.text = user.userName ?? 'N/A';
//   phoneController.text = user.userPhone ?? 'N/A';
//   emailController.text = user.userEmail ?? 'N/A';
//   profileImage.value = user.profileImage ?? 'N/A';
//
// }
//
//
// }


class ProfileController extends GetxController {
  Rx<Future<FireBaseUserModel?>?> userFuture = Rx<Future<FireBaseUserModel?>?>(null);

  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  RxString profileImage = ''.obs;

  FireBaseUserModel? userModel;
  RxBool isEdit = false.obs;

  /// Call this method to fetch the user from Firebase
  void refreshUser(String userId) {
    userFuture.value = ChatRepo.getFireBaseUsersIdOneTime(userId);
  }

  void setProfile({required FireBaseUserModel user}) {
    userModel = user;

    nameController.text = user.userName ?? '';
    phoneController.text = user.userPhone ?? '';
    emailController.text = user.userEmail ?? '';
    profileImage.value = user.profileImage ?? '';
  }

  Future<bool> updateFirebaseUser() async {
    try {
      await AuthRepo.updateUserDataOnFirebase(
        userDataModel: FireBaseUserModel(
          userName: nameController.text,
          userPhone: phoneController.text,
          userEmail: emailController.text,
          userAppId: userModel?.userAppId,
          status: userModel?.status,
          profileImage: userModel?.profileImage,
          fcmToken: userModel?.fcmToken,
          inboxIds: userModel?.inboxIds ?? [],
          role: userModel?.role,
        ),
      );
      CustomSnackbar.showSuccess(
        title: 'Success',
        messageList: ['User Updated Successfully'],
      );
      return true;
    } catch (e) {
      CustomSnackbar.showError(
        title: 'Update Failed',
        messageList: ['Error: ${e.toString()}'],
      );
      return false;
    }
  }
}
