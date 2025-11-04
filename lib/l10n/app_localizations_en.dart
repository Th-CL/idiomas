// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get dashboardEnterButton => 'Start';

  @override
  String get dashboardTipRegisterText => 'Register your books';

  @override
  String get dashboardTipTakeNotesText => 'Take notes';

  @override
  String get dashboardTipVisualizeText => 'Visualize your progress';

  @override
  String get loginTitle => 'Login';

  @override
  String get loginForgottenPassword => 'Forgot your password?';

  @override
  String get loginSignInButton => 'Sign In';

  @override
  String get loginCreateAccountButton => 'Create Account';

  @override
  String get signUpTitle => 'Sign Up';

  @override
  String get signUpSignUpButton => 'Sign Up';

  @override
  String get signUpLoginButton => 'Back to Login';

  @override
  String get email => 'E-mail';

  @override
  String get emailPlaceholder => 'youremail@domain.com';

  @override
  String get password => 'Password';

  @override
  String get name => 'Name';

  @override
  String get namePlaceholder => 'Your name here';
}
