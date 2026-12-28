import 'package:injectable/injectable.dart';
import 'package:shiftapp/core/bloc/base_cubit.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/data/models/contact_us_params.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/data/repositories/contact_us_repository.dart';

@Injectable()
class ContactUsCubit extends BaseCubit {
  final ContactUsRepository _repository;

  ContactUsCubit(this._repository);

  Future<void> fetchContactInfo() async {
    executeEmitterData(() => _repository.fetchContactInfo());
  }

  Future<void> submitContactUs(ContactUsParams params) async {
    executeEmitterListener(
      () => _repository.submitContactUs(params: params),
    );
  }
}
