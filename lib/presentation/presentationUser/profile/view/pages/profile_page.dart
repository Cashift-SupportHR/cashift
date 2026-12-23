import 'package:flutter/material.dart';
import 'package:shiftapp/presentation/presentationUser/common/common_state.dart';
import 'package:shiftapp/presentation/presentationUser/profile/view/pages/profile_screen.dart';
import 'package:shiftapp/presentation/presentationUser/profile/view/bloc/profile_ui_state.dart';
import 'package:shiftapp/presentation/shared/components/base_widget_bloc.dart';
import 'package:shiftapp/presentation/shared/components/dialogs_manager.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/profile_shimmer.dart';

import '../../../../../main_index.dart';
import '../bloc/profile_cubit.dart';

class ProfilePage extends BaseBlocWidget<ProfileInitialize, ProfileCubit> {
  @override
  void loadInitialData(BuildContext context) {
    bloc.fetchProfileData();
  }

  @override
  bool detectRequiredTasks() {
    return false;
  }

  @override
  Widget loadingWidget() => ProfileShimmer();

  @override
  Widget buildWidget(BuildContext context, ProfileInitialize state) {
    return ProfileScreen(
      user: state,
      onUpdateState: (state) {
        handleProfileUpdateState(state);
      },
    );
  }

  logout() {
    DialogsManager.showLogoutDialog(context, onClickOk: () {
      bloc.checkLogout();
    });
  }

  @override
  buildListener(BuildContext context, dynamic state) {
    super.buildListener(context, state);
    if (state is UpdateHomeState) {
      Navigator.pushNamedAndRemoveUntil(
          context, Routes.home, (route) => false);
    }
  }

  deleteAccount() {
    DialogsManager.showConfirmationAnimatedDialog(context,
        message: strings.delete_account_message, onConfirm: () {
      bloc.deleteAccount();
    });
  }

  void handleProfileUpdateState(ProfileUiState state) {
    if (state is UpdateProfilePictureState) {
      bloc.updateProfileImage(state.file);
    }
    if (state is LogoutState) {
      logout();
    }
    if (state is DeleteAccountState) {
      deleteAccount();
    }
  }

  @override
  Widget handleApiErrorPlaceHolder(error,
      {Function()? onReload, String? buttonName, double? height}) {
    return super.handleApiErrorPlaceHolder(error, onReload: () {
      bloc.localLogout();
    }, buttonName: strings.logout, height: height);
  }

  @override
  void onSuccessDismissed() {
    super.onSuccessDismissed();
    bloc.fetchProfileData();
  }
}
