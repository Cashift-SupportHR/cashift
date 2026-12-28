import 'package:flutter/material.dart';
import 'package:shiftapp/presentation/presentationUser/common/common_state.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/data/models/contact_us_params.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/domain/entities/contact_info.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/presentation/bloc/contact_us_cubit.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/presentation/pages/contact_us_screen.dart';
import 'package:shiftapp/presentation/shared/components/base_widget_bloc.dart';

class ContactUsPage
    extends BaseBlocWidget<Initialized<ContactInfo?>, ContactUsCubit> {
  @override
  bool detectRequiredTasks() {
    return false;
  }

  @override
  void loadInitialData(BuildContext context) {
    bloc.fetchContactInfo();
  }

  @override
  Widget buildWidget(BuildContext context, Initialized<ContactInfo?> state) {
    return ContactUsScreen(
      contactInfo: state.data,
      onSubmit: (ContactUsParams params) {
        bloc.submitContactUs(params);
      },
    );
  }

  @override
  void onSuccessDismissed() {
    Navigator.pop(context);
  }
}
