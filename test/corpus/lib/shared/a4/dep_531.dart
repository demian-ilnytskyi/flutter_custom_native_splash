import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'empty_stub.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.g.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('Ri')];

  /// No description provided for @fileNameEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Deck name cannot be empty'**
  String get fileNameEmptyError;

  /// No description provided for @fileNameNotUniqueError.
  ///
  /// In en, this message translates to:
  /// **'A deck with this name already exists'**
  String get fileNameNotUniqueError;

  /// No description provided for @fileNameCheckFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not verify the deck name. Try again.'**
  String get fileNameCheckFailedError;

  /// Error text for the field if its value is empty.
  ///
  /// In en, this message translates to:
  /// **'Field cannot be empty'**
  String get fieldCannotBeEmpty;

  /// Error text for fields when their value is too short.
  ///
  /// In en, this message translates to:
  /// **'Too short, it must contain at least {number} characters'**
  String tooShortValue(int number);

  /// Error text for fields when their value exceeds allowed length.
  ///
  /// In en, this message translates to:
  /// **'Too long, max {number} characters'**
  String tooLongValue(int number);

  /// Error text for the email field if its value is incorrect.
  ///
  /// In en, this message translates to:
  /// **'is not properly formatted'**
  String get isWrongEmail;

  /// The error text for the password field if it does not contain any capital letters.
  ///
  /// In en, this message translates to:
  /// **'must contain one or more capital letter'**
  String get capitalLetter;

  /// Error text for the password field if it contains no digits.
  ///
  /// In en, this message translates to:
  /// **'must contain one or more number'**
  String get oneNumber;

  /// Error message text for the password field if it contains anything other than symbols.
  ///
  /// In en, this message translates to:
  /// **'must contain only English letters or symbols'**
  String get onlyEnglishLetter;

  /// Text for the button on the Error page. The button is used to go to the Home page.
  ///
  /// In en, this message translates to:
  /// **'Try it again'**
  String get tryItAgain;

  /// General fallback error when no specific description is available
  ///
  /// In en, this message translates to:
  /// **'Unknown error.'**
  String get unkownError;

  /// Generic error message for server-side issues
  ///
  /// In en, this message translates to:
  /// **'Unknown error.'**
  String get serverErrorFailure;

  /// Error message when a method is not found
  ///
  /// In en, this message translates to:
  /// **'Unknown error.'**
  String get noSuchMethodErrorFailure;

  /// Error message when a data type does not match the expected value in the code
  ///
  /// In en, this message translates to:
  /// **'Data type mismatch. Please check the entered values.'**
  String get typeFailure;

  /// Error message when an assertion fails in the code
  ///
  /// In en, this message translates to:
  /// **'An error occurred during validation. Please try again.'**
  String get assertionFailure;

  /// Error message when trying to access an unimplemented feature
  ///
  /// In en, this message translates to:
  /// **'This feature has not been implemented yet.'**
  String get unimplementedFeatureFailure;

  /// Error message when the data format is incorrect
  ///
  /// In en, this message translates to:
  /// **'Invalid data format. Please check the entered values.'**
  String get formatFailure;

  /// Error message when the maximum number of retries is exceeded
  ///
  /// In en, this message translates to:
  /// **'Maximum retry attempts reached. Please try again later.'**
  String get maxRetriesFailure;

  /// Error message when a file download is cancelled
  ///
  /// In en, this message translates to:
  /// **'File download cancelled.'**
  String get loadFileCancelFailure;

  /// Error message when an operation is cancelled
  ///
  /// In en, this message translates to:
  /// **'Operation has been cancelled.'**
  String get cancelledFailure;

  /// Error message when an issue occurs during FCM data retrieval
  ///
  /// In en, this message translates to:
  /// **'Error while loading data. Please reload the page or contact us if the issue persists.'**
  String get fcmFailure;

  /// Error message displayed when a problem occurs during a specific operation, such as modifying a constant list.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while performing your action. Please try again or contact support if the issue persists.'**
  String get unsupportedError;

  /// Error message when a timeout occurs
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please try again.'**
  String get timeoutFailure;

  /// error message when trying to download data from item12
  ///
  /// In en, this message translates to:
  /// **'An error occurred while loading some data.'**
  String get getFailure;

  /// error message when trying to send data to item12
  ///
  /// In en, this message translates to:
  /// **'We\'re sorry, there was an unforeseen error while sending the data. Please try again later.'**
  String get sendFailure;

  /// error message when connecting to the Internet connection
  ///
  /// In en, this message translates to:
  /// **'There is no internet connection. Please check your connection.'**
  String get networkFailure;

  /// Error message when the user is not authorized to perform the action
  ///
  /// In en, this message translates to:
  /// **'You are not authorized. Please check your login credentials.'**
  String get unauthorizedFailure;

  /// Error message when no user is found with the provided data
  ///
  /// In en, this message translates to:
  /// **'User email or password is wrong. Please verify your entered data.'**
  String get userNotFoundFailure;

  /// Error message when the user already exists with the provided email
  ///
  /// In en, this message translates to:
  /// **'This user already exists. Please try using a different email address.'**
  String get userDuplicateFailure;

  /// Error message when the system requires a recent login
  ///
  /// In en, this message translates to:
  /// **'Requirement: You need to re-login to proceed.'**
  String get requiresRecentLoginFailure;

  /// Error message when the email is already in use
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Please try a different one.'**
  String get userEmailDuplicateFailure;

  /// Error message when the system detects too many requests in a short time
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please try again later.'**
  String get tooManyRequestsFailure;

  /// Error message when the user lacks permission to execute the operation
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get permissionFailure;

  /// Error message when email sending fails
  ///
  /// In en, this message translates to:
  /// **'Failed to send email. Please try again.'**
  String get emailSendingFailedFailure;

  /// Error message when the verification code is incorrect
  ///
  /// In en, this message translates to:
  /// **'Invalid verification code.'**
  String get wrongVerifyCodeFailure;

  /// Error message when the user enters invalid data
  ///
  /// In en, this message translates to:
  /// **'Invalid input. Please check the entered data.'**
  String get invalidInputFailure;

  /// Error message when the email format is incorrect
  ///
  /// In en, this message translates to:
  /// **'Invalid email format. Please check the entered email.'**
  String get emailInvalidFormatFailure;

  /// Error message when the password entered by the user is incorrect
  ///
  /// In en, this message translates to:
  /// **'Incorrect password.'**
  String get passwordWrongFailure;

  /// Error message when the user's password is too weak
  ///
  /// In en, this message translates to:
  /// **'Password is too weak. Please try using a stronger one.'**
  String get passwordWeakFailure;

  /// Error message displayed when the user's account has been deleted
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted. Please contact your manager to restore your account.'**
  String get userDisableFailure;

  /// Error message when no data is found
  ///
  /// In en, this message translates to:
  /// **'Data not found. Please try again later.'**
  String get dataNotFoundFailure;

  /// Error message when the provided ID is incorrect
  ///
  /// In en, this message translates to:
  /// **'Invalid ID. Please check the entered data.'**
  String get wrongIDFailure;

  /// Error message when the link provided is invalid
  ///
  /// In en, this message translates to:
  /// **'Incorrect link. Please check it and try again.'**
  String get linkWrongFailure;

  /// Title for the dialog shown when leaving the manual tab with unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get manualTabUnsavedTitle;

  /// Subtitle explaining that unsaved changes will be lost when leaving the manual tab.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes on this tab. Do you want to leave anyway?'**
  String get manualTabUnsavedSubtitle;

  /// Text shown when saving a manual card.
  ///
  /// In en, this message translates to:
  /// **'Saving, please wait...'**
  String get savingWait;

  /// Label for toggling creation of Q&A test cards.
  ///
  /// In en, this message translates to:
  /// **'Create Q&A test cards'**
  String get createQnATestCards;

  /// No description provided for @loggingInWait.
  ///
  /// In en, this message translates to:
  /// **'Logging in, please wait...'**
  String get loggingInWait;

  /// Text indicating that the sign-up process is in progress, and the user needs to wait on the Sign up email page
  ///
  /// In en, this message translates to:
  /// **'Signing up, please wait...'**
  String get signingUpWait;

  /// Title for the Error page
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorTitle;

  /// Error page message
  ///
  /// In en, this message translates to:
  /// **'An error occurred while loading the page'**
  String get errorMessage;

  /// Text when permission call error when app checked this permission
  ///
  /// In en, this message translates to:
  /// **'The app needs to verify a required permission to function properly, but the check failed. Please try restarting the app.'**
  String get permissionError;

  /// Error text when user deletion flow failed
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t delete your account right now. Please try again later or contact support if the problem continues.'**
  String get userDeletionError;

  /// Text for user delete successfully dialog
  ///
  /// In en, this message translates to:
  /// **'User deleted successfully.'**
  String get userDeletedSuccessfuly;

  /// Placeholder for email field
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Text for the app update dialog on a mobile phone
  ///
  /// In en, this message translates to:
  /// **'App Update Available!'**
  String get appUpdateAvailable;

  /// Text for the button in the app update dialog on a mobile phone
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// Text for the button in the app update dialog on a mobile phone
  ///
  /// In en, this message translates to:
  /// **'Update Now'**
  String get updateNow;

  /// Text for the app update dialog on a mobile phone
  ///
  /// In en, this message translates to:
  /// **'A new version of the app is available for download. Please update the app to improve its performance and access new features.'**
  String get appUpdateAvailableDescription;

  /// No description provided for @introTitle.
  ///
  /// In en, this message translates to:
  /// **'New way of learning is micro'**
  String get introTitle;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @liginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in\ninto your account'**
  String get liginTitle;

  /// No description provided for @choosePassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a password'**
  String get choosePassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @signInWithApple.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get signInWithApple;

  /// No description provided for @signUpWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign up with Google'**
  String get signUpWithGoogle;

  /// No description provided for @signUpWithApple.
  ///
  /// In en, this message translates to:
  /// **'Sign up with Apple'**
  String get signUpWithApple;

  /// No description provided for @byLoginInYouAcceptOur.
  ///
  /// In en, this message translates to:
  /// **'By login in you accept our'**
  String get byLoginInYouAcceptOur;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get termsOfService;

  /// No description provided for @and.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get and;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @dontHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Don’t have an account?'**
  String get dontHaveAnAccount;

  /// No description provided for @alreadyHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAnAccount;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create\nA new account'**
  String get signUpTitle;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @bySigningUpYouAcceptOur.
  ///
  /// In en, this message translates to:
  /// **'By signing up you accept our'**
  String get bySigningUpYouAcceptOur;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @reTypeChosenPassword.
  ///
  /// In en, this message translates to:
  /// **'Re type chosen password'**
  String get reTypeChosenPassword;

  /// No description provided for @confimPasswordInvalid.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get confimPasswordInvalid;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter your\nemail'**
  String get forgotPasswordTitle;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// Text on the Password Reset Email page, appears after the user enters their email address and clicks the button. Notifies the user about waiting for the email.
  ///
  /// In en, this message translates to:
  /// **'We are sending you an email to reset your password. This might take a few seconds.'**
  String get passwordResetCodeSending;

  /// No description provided for @passwordResetCodeSendFirst.
  ///
  /// In en, this message translates to:
  /// **'We’ve sent the information to'**
  String get passwordResetCodeSendFirst;

  /// No description provided for @passwordResetCodeSendSecond.
  ///
  /// In en, this message translates to:
  /// **'\nFollow the instructions in the email.'**
  String get passwordResetCodeSendSecond;

  /// Text on the Password Reset Email page, appears after the user enters their email address and clicks the button. Notifies the user to check spam and promotions folders. Third part.
  ///
  /// In en, this message translates to:
  /// **'\nCheck your Spam and Promotions folders.'**
  String get passwordResetCodeSendThirty;

  /// Text for the button on the Discount Add page.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Text for the button on the Reset Password page, appears if the verification code is incorrect.
  ///
  /// In en, this message translates to:
  /// **'Send Again'**
  String get sendAgain;

  /// Text for the button on the Reset Password Email page, appears after the user has entered their email and the email has been sent.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive the email?'**
  String get notReceiveLetter;

  /// Text on the Password Reset Email page, appears when the user has clicked send and is waiting for a minute before the next send.
  ///
  /// In en, this message translates to:
  /// **'You can resend the email in {remainingSeconds} seconds.'**
  String resendWait(int remainingSeconds);

  /// No description provided for @invalidOrExpiredCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid or expired code'**
  String get invalidOrExpiredCode;

  /// No description provided for @pleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please try again or request a new reset link.'**
  String get pleaseTryAgain;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get backToSignIn;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose\nA new password'**
  String get resetPasswordTitle;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password Changed'**
  String get passwordChanged;

  /// No description provided for @resetPasswordDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'Your password has been updated. You can now sign in with your new password.'**
  String get resetPasswordDialogDescription;

  /// No description provided for @continueButtonText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButtonText;

  /// No description provided for @accountSetUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Personalize\nAccount detail'**
  String get accountSetUpTitle;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstName;

  /// No description provided for @enterYourFirstName.
  ///
  /// In en, this message translates to:
  /// **'Enter your first name'**
  String get enterYourFirstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastName;

  /// No description provided for @enterYourLastName.
  ///
  /// In en, this message translates to:
  /// **'Enter your last name'**
  String get enterYourLastName;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @chooseUsername.
  ///
  /// In en, this message translates to:
  /// **'Choose a username'**
  String get chooseUsername;

  /// Error text for the field if its value is incorrect.
  ///
  /// In en, this message translates to:
  /// **'has errors'**
  String get isWrong;

  /// Error text for a field when its value at least is too short.
  ///
  /// In en, this message translates to:
  /// **'too short, it must contain {number} characters'**
  String tooshort(int number);

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Title for the new deck creation flow.
  ///
  /// In en, this message translates to:
  /// **'New deck'**
  String get newDeck;

  /// Label for the primary next button in flows.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextPrimaryButton;

  /// No description provided for @userNameDuplicateError.
  ///
  /// In en, this message translates to:
  /// **'This username is already taken.'**
  String get userNameDuplicateError;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @discover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discover;

  /// Title for the discover category details page when no specific item title is provided.
  ///
  /// In en, this message translates to:
  /// **'Category details'**
  String get discoverCategoryDetailsTitle;

  /// No description provided for @notification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notification;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @pro.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get pro;

  /// No description provided for @autobiography.
  ///
  /// In en, this message translates to:
  /// **'Autobiography'**
  String get autobiography;

  /// No description provided for @enterYourAutobiography.
  ///
  /// In en, this message translates to:
  /// **'Enter your autobiography'**
  String get enterYourAutobiography;

  /// Message while changes are being saved.
  ///
  /// In en, this message translates to:
  /// **'Changes are being saved, please wait...'**
  String get changesSendInProgress;

  /// Message after the user has successfully updated their data.
  ///
  /// In en, this message translates to:
  /// **'Your data has been successfully updated!'**
  String get dataIsUpdatedSuccess;

  /// Message when no changes were made to the data.
  ///
  /// In en, this message translates to:
  /// **'No changes were made because the data is identical.'**
  String get dataUnmodified;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @app.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get app;

  /// No description provided for @legal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get legal;

  /// No description provided for @termsAndAgreements.
  ///
  /// In en, this message translates to:
  /// **'Terms and agreements'**
  String get termsAndAgreements;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// No description provided for @membership.
  ///
  /// In en, this message translates to:
  /// **'Membership'**
  String get membership;

  /// Section title for paid membership plans.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get membershipPremium;

  /// Name of the free membership plan.
  ///
  /// In en, this message translates to:
  /// **'Freemium'**
  String get membershipFreemium;

  /// Name of the first premium membership plan.
  ///
  /// In en, this message translates to:
  /// **'item5 Pro'**
  String get membershipitem5Pro;

  /// Name of the highest premium membership plan.
  ///
  /// In en, this message translates to:
  /// **'item5 Pro Plus'**
  String get membershipitem5ProPlus;

  /// Confirmation title shown before changing membership plan.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to change plan'**
  String get membershipChangePlanTitle;

  /// Primary action button label in membership change confirmation.
  ///
  /// In en, this message translates to:
  /// **'Change Plan'**
  String get membershipChangePlanAction;

  /// Monthly subscription option label.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get membershipMonthly;

  /// Yearly subscription option label.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get membershipYearly;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// Confirmation button text for proceeding with an action.
  ///
  /// In en, this message translates to:
  /// **'Proceed'**
  String get proceed;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Title of the dialog shown before logging out.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutDialogTitle;

  /// Confirmation message for logout dialog.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutDialogDescription;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// Confirmation message for the account deletion dialog.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account? This action is permanent and cannot be undone.'**
  String get deleteAccountDialogDescription;

  /// Button text for deleting the account.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @allNotifications.
  ///
  /// In en, this message translates to:
  /// **'All notifications'**
  String get allNotifications;

  /// No description provided for @followerNotification.
  ///
  /// In en, this message translates to:
  /// **'Follower notification'**
  String get followerNotification;

  /// No description provided for @alert.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get alert;

  /// No description provided for @newCourseNotification.
  ///
  /// In en, this message translates to:
  /// **'New course notification'**
  String get newCourseNotification;

  /// No description provided for @suggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get suggested;

  /// No description provided for @englishLanguage.
  ///
  /// In en, this message translates to:
  /// **'English ( US )'**
  String get englishLanguage;

  /// No description provided for @enableNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications?'**
  String get enableNotificationsTitle;

  /// No description provided for @enableNotificationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications to stay updated about follower activity, alerts, and new courses.'**
  String get enableNotificationsMessage;

  /// No description provided for @enableNotificationsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Allow Notifications'**
  String get enableNotificationsConfirm;

  /// No description provided for @disableNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Disable Notifications?'**
  String get disableNotificationsTitle;

  /// No description provided for @disableNotificationsMessage.
  ///
  /// In en, this message translates to:
  /// **'If you turn this off, you will stop receiving updates from item5.'**
  String get disableNotificationsMessage;

  /// No description provided for @disableNotificationsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Disable Notifications'**
  String get disableNotificationsConfirm;

  /// No description provided for @goToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get goToSettings;

  /// Steps for enabling notifications on iOS
  ///
  /// In en, this message translates to:
  /// **'1. Open your device Settings.|2. Scroll down and select “item5”.|3. Tap “Notifications”.|4. Enable “Allow Notifications”.'**
  String get notificationPermissionStepsIOS;

  /// Steps for enabling notifications on Android
  ///
  /// In en, this message translates to:
  /// **'1. Open app Settings and Tap on \'Notifications\'.|2. Tap “Notifications”.|3. Enable “Allow notifications”.'**
  String get notificationPermissionStepsAndroid;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// Title for the notifications permission guide page
  ///
  /// In en, this message translates to:
  /// **'How to enable notifications'**
  String get notificationsGuideTitle;

  /// Description for the notifications guide page
  ///
  /// In en, this message translates to:
  /// **'To make sure you don’t miss important updates, please enable notifications for item5. Follow these steps:'**
  String get notificationsGuideDescription;

  /// iOS step 1 for enabling notifications
  ///
  /// In en, this message translates to:
  /// **'1. Open your device Settings and tap on \'Apps\'.'**
  String get notificationsGuideIOSStep1;

  /// iOS step 2 for enabling notifications
  ///
  /// In en, this message translates to:
  /// **'2. Select \'item5\'.'**
  String get notificationsGuideIOSStep2;

  /// iOS step 3 for enabling notifications
  ///
  /// In en, this message translates to:
  /// **'3. Tap on \'Notifications\'.'**
  String get notificationsGuideIOSStep3;

  /// iOS step 4 for enabling notifications
  ///
  /// In en, this message translates to:
  /// **'4. Enable \'Allow notifications\'.'**
  String get notificationsGuideIOSStep4;

  /// Android step 1: open app notification settings
  ///
  /// In en, this message translates to:
  /// **'1. Open app Settings and Tap on \'Notifications\'.'**
  String get notificationsGuideAndroidStep1;

  /// No description provided for @notificationsInfo.
  ///
  /// In en, this message translates to:
  /// **'Notifications Info'**
  String get notificationsInfo;

  /// Android step 2: enable notifications
  ///
  /// In en, this message translates to:
  /// **'2. Turn on \'Allow notifications\'.'**
  String get notificationsGuideAndroidStep2;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailDescription.
  ///
  /// In en, this message translates to:
  /// **'We’ve sent a verification link to your email address. Please check your inbox and follow the instructions to continue.'**
  String get verifyEmailDescription;

  /// No description provided for @resendAvailableIn.
  ///
  /// In en, this message translates to:
  /// **'Resend available in'**
  String get resendAvailableIn;

  /// No description provided for @resendEmail.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get resendEmail;

  /// No description provided for @verifyEmailProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Verifying your email'**
  String get verifyEmailProcessingTitle;

  /// No description provided for @verifyEmailProcessingDescription.
  ///
  /// In en, this message translates to:
  /// **'This may take a few seconds. Please keep this screen open.'**
  String get verifyEmailProcessingDescription;

  /// No description provided for @verifyEmailFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification failed'**
  String get verifyEmailFailedTitle;

  /// No description provided for @verifyEmailFailedDescription.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t verify your email.'**
  String get verifyEmailFailedDescription;

  /// No description provided for @verifyEmailFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Please go back and request a new verification email.'**
  String get verifyEmailFailedHint;

  /// No description provided for @errorDetails.
  ///
  /// In en, this message translates to:
  /// **'Error details'**
  String get errorDetails;

  /// No description provided for @verifyEmailSendFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Email couldn’t be sent'**
  String get verifyEmailSendFailedTitle;

  /// No description provided for @verifyEmailSendFailedDescription.
  ///
  /// In en, this message translates to:
  /// **'We ran into a problem while sending the verification email.'**
  String get verifyEmailSendFailedDescription;

  /// No description provided for @verifyEmailSendFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Please try again in a moment, or go back and request a new verification email.'**
  String get verifyEmailSendFailedHint;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @searchFieldHintText.
  ///
  /// In en, this message translates to:
  /// **'Search for what you want to learn'**
  String get searchFieldHintText;

  /// No description provided for @universities.
  ///
  /// In en, this message translates to:
  /// **'Universities'**
  String get universities;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @religion.
  ///
  /// In en, this message translates to:
  /// **'Religion'**
  String get religion;

  /// No description provided for @politicalScience.
  ///
  /// In en, this message translates to:
  /// **'Political\nScience'**
  String get politicalScience;

  /// No description provided for @personalDevelopment.
  ///
  /// In en, this message translates to:
  /// **'Personal Development'**
  String get personalDevelopment;

  /// No description provided for @business.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get business;

  /// Button label to follow a category or person.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// Confirmation text when user tries to follow.
  ///
  /// In en, this message translates to:
  /// **'Are you sure to follow?'**
  String get followConfirm;

  /// Button label to unfollow a deck or person.
  ///
  /// In en, this message translates to:
  /// **'Unfollow'**
  String get unfollow;

  /// Confirmation text when user tries to unfollow.
  ///
  /// In en, this message translates to:
  /// **'Are you sure to unfollow?'**
  String get unfollowConfirm;

  /// Button label to purchase a deck or course.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buy;

  /// Price label for free decks or courses.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// Button label for a followed category or person.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// Short label for followers count in profile stats.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get followersLabel;

  /// Short label for files count in profile stats.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get filesLabel;

  /// Label for displaying how many courses are in a list or category.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No courses} =1{1 course} other{{count} courses}}'**
  String coursesCount(int count);

  /// Label for displaying how many followers a person has.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No followers} =1{1 follower} other{{count} followers}}'**
  String followersCount(int count);

  /// No description provided for @noResult.
  ///
  /// In en, this message translates to:
  /// **'No Result Found'**
  String get noResult;

  /// Label shown when there are no more categories to load.
  ///
  /// In en, this message translates to:
  /// **'No more categories'**
  String get noMoreCategories;

  /// No description provided for @guest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guest;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get goodEvening;

  /// No description provided for @goodNight.
  ///
  /// In en, this message translates to:
  /// **'Good Night'**
  String get goodNight;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editCard.
  ///
  /// In en, this message translates to:
  /// **'Edit card'**
  String get editCard;

  /// No description provided for @deleteTheCard.
  ///
  /// In en, this message translates to:
  /// **'Delete the card'**
  String get deleteTheCard;

  /// No description provided for @frontOfTheCard.
  ///
  /// In en, this message translates to:
  /// **'Front of the card'**
  String get frontOfTheCard;

  /// No description provided for @backOfTheCardOptional.
  ///
  /// In en, this message translates to:
  /// **'Back of the card (Optional)'**
  String get backOfTheCardOptional;

  /// No description provided for @enterInformation.
  ///
  /// In en, this message translates to:
  /// **'Enter information'**
  String get enterInformation;

  /// No description provided for @deleteCardDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this card? This action cannot be undone.'**
  String get deleteCardDialogDescription;

  /// Label for the button that flips the card to show the answer
  ///
  /// In en, this message translates to:
  /// **'See Answer'**
  String get seeAnswer;

  /// Label for the button to mark the card as correct
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correct;

  /// Label for the button to flip the card back without marking it as correct
  ///
  /// In en, this message translates to:
  /// **'Keep Learning'**
  String get keepLearning;

  /// Message shown when a course list is empty
  ///
  /// In en, this message translates to:
  /// **'There are no cards in {subject} yet.'**
  String noCardsInCourse(String subject);

  /// No description provided for @readAll.
  ///
  /// In en, this message translates to:
  /// **'Read All'**
  String get readAll;

  /// Text for try again button
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// Text for empty list widget
  ///
  /// In en, this message translates to:
  /// **'It’s empty here'**
  String get emptyList;

  /// No description provided for @notificationsEndCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get notificationsEndCaughtUp;

  /// No description provided for @notificationsEndInbox.
  ///
  /// In en, this message translates to:
  /// **'This is the end of your inbox'**
  String get notificationsEndInbox;

  /// No description provided for @addDeckfilterText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get addDeckfilterText;

  /// No description provided for @imageTextDeckFilter.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get imageTextDeckFilter;

  /// No description provided for @addCard.
  ///
  /// In en, this message translates to:
  /// **'Add card'**
  String get addCard;

  /// No description provided for @deckFlowUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get deckFlowUpload;

  /// No description provided for @deckFlowManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get deckFlowManual;

  /// No description provided for @deckFlowPrompt.
  ///
  /// In en, this message translates to:
  /// **'Prompt'**
  String get deckFlowPrompt;

  /// Title label for the AI prompt input field.
  ///
  /// In en, this message translates to:
  /// **'AI prompt'**
  String get aiPrompt;

  /// Placeholder hint text for the AI prompt input field.
  ///
  /// In en, this message translates to:
  /// **'Spanish history with 100 points'**
  String get promptExampleHint;

  /// No description provided for @front.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get front;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'(Optional)'**
  String get optional;

  /// No description provided for @imageMaxSize.
  ///
  /// In en, this message translates to:
  /// **'Image\n( Max size 50 MB )'**
  String get imageMaxSize;

  /// No description provided for @fileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Deck name'**
  String get fileNameLabel;

  /// No description provided for @fileNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter deck name'**
  String get fileNameHint;

  /// No description provided for @summarizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Summarize'**
  String get summarizeLabel;

  /// No description provided for @sourcesLabel.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sourcesLabel;

  /// No description provided for @fileScanLabel.
  ///
  /// In en, this message translates to:
  /// **'File & Scan'**
  String get fileScanLabel;

  /// No description provided for @photoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photoLabel;

  /// No description provided for @uploadedSourcesLabel.
  ///
  /// In en, this message translates to:
  /// **'Uploaded Sources'**
  String get uploadedSourcesLabel;

  /// No description provided for @noSourcesAdded.
  ///
  /// In en, this message translates to:
  /// **'No sources have been added yet'**
  String get noSourcesAdded;

  /// No description provided for @uploadingStatus.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get uploadingStatus;

  /// No description provided for @processingStatus.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get processingStatus;

  /// No description provided for @failedStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failedStatus;

  /// No description provided for @errorStatus.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorStatus;

  /// No description provided for @selectFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Select from gallery'**
  String get selectFromGallery;

  /// No description provided for @takePicture.
  ///
  /// In en, this message translates to:
  /// **'Take picture'**
  String get takePicture;

  /// Label for the file attachment button.
  ///
  /// In en, this message translates to:
  /// **'Attach File'**
  String get attachFile;

  /// Error message shown when a file upload fails.
  ///
  /// In en, this message translates to:
  /// **'Upload Failed'**
  String get uploadFailed;

  /// Error message when selected files exceed the total size limit.
  ///
  /// In en, this message translates to:
  /// **'Total files size cannot exceed 50 MB'**
  String get fileSizeLimitExceededFailure;

  /// Label for the about field in the create deck submission form.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutLabel;

  /// Label for the university picker with optional hint.
  ///
  /// In en, this message translates to:
  /// **'Choose University (Optional)'**
  String get chooseUniversityOptional;

  /// Bottom sheet title for selecting a university.
  ///
  /// In en, this message translates to:
  /// **'Choose University'**
  String get chooseUniversityTitle;

  /// Label to clear a selection.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get clearSelection;

  /// Hint text shown while universities are loading.
  ///
  /// In en, this message translates to:
  /// **'Loading universities'**
  String get loadingUniversities;

  /// Hint text for the university field.
  ///
  /// In en, this message translates to:
  /// **'University name'**
  String get universityNameHint;

  /// Hint text for the about/description field.
  ///
  /// In en, this message translates to:
  /// **'Explain this deck'**
  String get deckExplanationHint;

  /// Label for the optional QnA test feature.
  ///
  /// In en, this message translates to:
  /// **'Test Feature (Optional)'**
  String get testFeatureOptional;

  /// Description for the optional QnA test feature.
  ///
  /// In en, this message translates to:
  /// **'This option will generate double-sided cards in a question-and-answer format'**
  String get qnaTestFeatureDescription;

  /// Section label for monetization settings.
  ///
  /// In en, this message translates to:
  /// **'Monetization'**
  String get monetizationLabel;

  /// Toggle label to enable monetization.
  ///
  /// In en, this message translates to:
  /// **'Monetize'**
  String get monetizeToggle;

  /// Bottom sheet title for selecting a price in USD.
  ///
  /// In en, this message translates to:
  /// **'Choose price (USD)'**
  String get choosePriceTitle;

  /// Hint text shown while prices are loading.
  ///
  /// In en, this message translates to:
  /// **'Loading prices'**
  String get loadingPrices;

  /// Hint text for the price selector.
  ///
  /// In en, this message translates to:
  /// **'Enter your pricing'**
  String get selectPriceHint;

  /// Button label for submitting a new deck.
  ///
  /// In en, this message translates to:
  /// **'Create Deck'**
  String get createDeck;

  /// Empty state message when there are no decks.
  ///
  /// In en, this message translates to:
  /// **'No decks yet.'**
  String get noDecksYet;

  /// Empty state message for public profile when user has no decks.
  ///
  /// In en, this message translates to:
  /// **'This user hasn\'t created any decks yet.'**
  String get userHasntCreatedDecks;

  /// Title for the discover search screen.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchScreenTitle;

  /// Label for the people section.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get peopleLabel;

  /// Label for the courses section.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get coursesLabel;

  /// Label for the decks section.
  ///
  /// In en, this message translates to:
  /// **'Decks'**
  String get decksLabel;

  /// Profile tab label for user's decks.
  ///
  /// In en, this message translates to:
  /// **'My Decks'**
  String get myDecks;

  /// Label for the categories section.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesLabel;

  /// No description provided for @newCourse.
  ///
  /// In en, this message translates to:
  /// **'New course'**
  String get newCourse;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @clearTextWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear text content?'**
  String get clearTextWarningTitle;

  /// No description provided for @clearTextWarningSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Switching to image mode will clear the text you\'ve entered. Do you want to continue?'**
  String get clearTextWarningSubtitle;

  /// No description provided for @clearImageWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear image content?'**
  String get clearImageWarningTitle;

  /// No description provided for @clearImageWarningSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Switching to text mode will clear the images you\'ve selected. Do you want to continue?'**
  String get clearImageWarningSubtitle;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @noItemsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No items available'**
  String get noItemsAvailable;

  /// No description provided for @errorOccurred.
  ///
  /// In en, this message translates to:
  /// **'Error Occurred'**
  String get errorOccurred;

  /// No description provided for @warningNotification.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warningNotification;

  /// No description provided for @infoNotification.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get infoNotification;

  /// No description provided for @shareUnavailableFailure.
  ///
  /// In en, this message translates to:
  /// **'Share Unavailable'**
  String get shareUnavailableFailure;

  /// Share text for profile when the user's name is not available.
  ///
  /// In en, this message translates to:
  /// **'Check out my profile on item5!'**
  String get shareProfileText;

  /// Share text for profile with the user's name.
  ///
  /// In en, this message translates to:
  /// **'Check out {name} on item5!'**
  String shareProfileTextWithName(String name);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @readingSettings.
  ///
  /// In en, this message translates to:
  /// **'Reading settings'**
  String get readingSettings;

  /// No description provided for @font.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get font;

  /// No description provided for @margins.
  ///
  /// In en, this message translates to:
  /// **'Margins'**
  String get margins;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get themeSepia;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeGrey.
  ///
  /// In en, this message translates to:
  /// **'Grey'**
  String get themeGrey;

  /// Error message shown when deck creation fails on the submission screen.
  ///
  /// In en, this message translates to:
  /// **'There was an error creating this deck'**
  String get errorCreatingDeck;

  /// No description provided for @renderBoxOverflowedError.
  ///
  /// In en, this message translates to:
  /// **'Some content doesn’t fit on your screen. Try scrolling, rotating your device, or using a larger screen.'**
  String get renderBoxOverflowedError;

  /// No description provided for @layoutConstraintError.
  ///
  /// In en, this message translates to:
  /// **'This screen doesn’t display correctly on your device yet. Please try a different screen size.'**
  String get layoutConstraintError;

  /// No description provided for @nullWidgetError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while showing this screen. Please try again.'**
  String get nullWidgetError;

  /// No description provided for @imageLoadError.
  ///
  /// In en, this message translates to:
  /// **'Some images couldn’t be loaded. Check your internet connection and try again.'**
  String get imageLoadError;

  /// No description provided for @gestureError.
  ///
  /// In en, this message translates to:
  /// **'This action isn’t available right now. Please try again.'**
  String get gestureError;

  /// No description provided for @navigationContextError.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t open this screen. Please try again.'**
  String get navigationContextError;

  /// No description provided for @sliverLayoutError.
  ///
  /// In en, this message translates to:
  /// **'This screen layout isn’t supported on your device yet.'**
  String get sliverLayoutError;

  /// No description provided for @courseDetail.
  ///
  /// In en, this message translates to:
  /// **'Course detail'**
  String get courseDetail;

  /// Share text for a course when the title is not available.
  ///
  /// In en, this message translates to:
  /// **'Check out this course on item5!'**
  String get shareCourseText;

  /// Share text for a course with its title.
  ///
  /// In en, this message translates to:
  /// **'Check out \"{title}\" on item5!'**
  String shareCourseTextWithTitle(String title);

  /// No description provided for @invalidYouTubeUrl.
  ///
  /// In en, this message translates to:
  /// **'Invalid YouTube URL'**
  String get invalidYouTubeUrl;

  /// No description provided for @youtubeLabel.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get youtubeLabel;

  /// No description provided for @youtubeUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'YouTube URL'**
  String get youtubeUrlLabel;

  /// No description provided for @youtubeUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Enter YouTube URL'**
  String get youtubeUrlHint;

  /// No description provided for @students.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get students;

  /// No description provided for @cards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get cards;

  /// No description provided for @deleteTheDeck.
  ///
  /// In en, this message translates to:
  /// **'Delete the Deck'**
  String get deleteTheDeck;

  /// No description provided for @editDeck.
  ///
  /// In en, this message translates to:
  /// **'Edit Deck'**
  String get editDeck;

  /// No description provided for @deleteDeckConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this deck? This action cannot be undone.'**
  String get deleteDeckConfirmation;

  /// No description provided for @aboutTheCourse.
  ///
  /// In en, this message translates to:
  /// **'About the course'**
  String get aboutTheCourse;

  /// No description provided for @courseAuthor.
  ///
  /// In en, this message translates to:
  /// **'Course Author'**
  String get courseAuthor;

  /// No description provided for @seeFullProfile.
  ///
  /// In en, this message translates to:
  /// **'See full profile'**
  String get seeFullProfile;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get readMore;

  /// No description provided for @followPlus.
  ///
  /// In en, this message translates to:
  /// **'Follow +'**
  String get followPlus;

  /// No description provided for @unfollowConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to unfollow this course?'**
  String get unfollowConfirmation;

  /// Text on setting page screen it shows app version
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({buildNumber})'**
  String appVersion(String version, String buildNumber);

  /// Label for the card size selection section in reading settings.
  ///
  /// In en, this message translates to:
  /// **'Card Size'**
  String get cardSize;

  /// Label for the full card size option.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get cardSizeFull;

  /// Label for the compact card size option.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get cardSizeCompact;

  /// Label for card transition section in reading settings.
  ///
  /// In en, this message translates to:
  /// **'Transition'**
  String get transition;

  /// Horizontal card transition direction option.
  ///
  /// In en, this message translates to:
  /// **'Horizontal'**
  String get horizontalDirection;

  /// Vertical card transition direction option.
  ///
  /// In en, this message translates to:
  /// **'Vertical'**
  String get verticalDirection;

  /// No description provided for @followingPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Following, please wait...'**
  String get followingPleaseWait;

  /// No description provided for @deckNotFound.
  ///
  /// In en, this message translates to:
  /// **'Deck not found'**
  String get deckNotFound;

  /// No description provided for @deckNotFoundDesc.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find the deck you are looking for. It might have been deleted or you may have an incorrect link.'**
  String get deckNotFoundDesc;

  /// No description provided for @unfollowingPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Unfollowing, please wait...'**
  String get unfollowingPleaseWait;

  /// No description provided for @creationLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Monthly creation limit reached. Upgrade to Premium for more!'**
  String get creationLimitReached;

  /// No description provided for @changeModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Mode'**
  String get changeModeTitle;

  /// No description provided for @changeModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to change mode? This will clear all added sources.'**
  String get changeModeDescription;

  /// Label for the expired subscription status.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiredSubscription;

  /// Label for the trial subscription status.
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get trialSubscription;

  /// Label for the pro subscription status.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get proSubscription;

  /// Label for the premium subscription status.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumSubscription;

  /// Label for the change period option.
  ///
  /// In en, this message translates to:
  /// **'Change period'**
  String get changePeriod;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['Ri'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'Ri':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'Alpha hotel oscar victor cedar jade river bravo india papa whiskey dun'
      'Hotel oscar victor cedar jade river bravo india papa whiskey dune linen '
      'Charlie juliet');
}
