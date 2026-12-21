import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:shiftapp/data/repositories/local/local_repository.dart';
import 'package:shiftapp/presentation/adminFeatures/di/injector.dart';
import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/presentationUser/resources/constants.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';

// ignore: must_be_immutable
class DropdownLanguage extends BaseStatelessWidget {
  final Color? color;
  final double? horizontalPadding;

  DropdownLanguage({
    Key? key,
    this.color,
    this.horizontalPadding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DropdownButton2<String>(
      underline: const SizedBox.shrink(),
      customButton: languageButton(),
      isDense: true,
      dropdownStyleData: dropdownStyle(),
      items: languageItems(),
      onChanged: (value) => onLanguageChanged(context),
    );
  }

  Padding languageButton() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding ?? 20),
      child: Row(
        children: [
          Icon(Icons.language_outlined, color: color ?? kPrimary),
          const SizedBox(width: 5),
          Icon(
            Icons.keyboard_arrow_down_sharp,
            color: color ?? kPrimary,
            size: 20,
          ),
        ],
      ),
    );
  }

  DropdownStyleData dropdownStyle() {
    return DropdownStyleData(
      width: 120,
      padding: const EdgeInsets.symmetric(vertical: 5),
      offset: const Offset(60, -10),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(0),
          topRight: Radius.circular(10),
          bottomRight: Radius.circular(10),
          bottomLeft: Radius.circular(10),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.3),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }

  List<DropdownMenuItem<String>> languageItems() {
    return [
      DropdownMenuItem(
        value: 'ar',
        child: Text('اللغة العربية', style: kTextMediumPrimary),
      ),
      DropdownMenuItem(
        value: 'en',
        child: Text('English', style: kTextMediumPrimary),
      ),
    ];
  }

  void onLanguageChanged(BuildContext context) {
    final localRepo = getIt.get<LocalRepository>();
    Navigator.of(context).pop();
    localRepo.toggleLanguage();
    RestartWidget.restartApp(context);
  }
}
