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

  /// Error text for the field if its value is empty.
  ///
  /// In en, this message translates to:
  /// **'Field cannot be empty'**
  String get fieldCannotBeEmpty;

  /// Placeholder for search field
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// Sort button label
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// Sort order: newest first
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortMostRecent;

  /// Sort order: oldest first
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get sortMostOlder;

  /// Initial hint text on search screen
  ///
  /// In en, this message translates to:
  /// **'Search by name, bucket, or keyword'**
  String get searchHint;

  /// Empty state text on search screen when no cards match the query
  ///
  /// In en, this message translates to:
  /// **'Nothing found for your query.\nTry different keywords.'**
  String get searchNoResults;

  /// Error text for fields when their value is too short.
  ///
  /// In en, this message translates to:
  /// **'Too short, it must contain at least {number} characters'**
  String tooShortValue(int number);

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

  /// Error message when no user is found with the provided data
  ///
  /// In en, this message translates to:
  /// **'User password is wrong. Please verify your entered password.'**
  String get userPasswordNotMatchFailure;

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

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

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

  /// Text for data delete successfully dialog, shown for anonymous users
  ///
  /// In en, this message translates to:
  /// **'Data deleted successfully.'**
  String get dataDeletedSuccessfuly;

  /// Placeholder for email field
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Placeholder for phone field
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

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

  /// Primary action button on the last onboarding slide.
  ///
  /// In en, this message translates to:
  /// **'Get Started.'**
  String get getStarted;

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

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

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

  /// No description provided for @confirmPasswordInvalid.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get confirmPasswordInvalid;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPassword;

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

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get dueDate;

  /// No description provided for @expirationDate.
  ///
  /// In en, this message translates to:
  /// **'Expiration Date'**
  String get expirationDate;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Invalid amount'**
  String get invalidAmount;

  /// No description provided for @invalidDueCount.
  ///
  /// In en, this message translates to:
  /// **'Invalid due count'**
  String get invalidDueCount;

  /// No description provided for @invalidInterestRate.
  ///
  /// In en, this message translates to:
  /// **'Invalid interest rate'**
  String get invalidInterestRate;

  /// No description provided for @invalidMinimumDue.
  ///
  /// In en, this message translates to:
  /// **'Invalid minimum due'**
  String get invalidMinimumDue;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get titleRequired;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoon;

  /// No description provided for @listeningWithDuration.
  ///
  /// In en, this message translates to:
  /// **'Listening... ({duration})'**
  String listeningWithDuration(String duration);

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get listening;

  /// Loading label while checking for active voice search on page init
  ///
  /// In en, this message translates to:
  /// **'Checking your searches…'**
  String get voiceCheckingLabel;

  /// Loading label while uploading and processing the voice recording
  ///
  /// In en, this message translates to:
  /// **'Processing your voice…'**
  String get voiceProcessingLabel;

  /// No description provided for @tapToStopAndSearch.
  ///
  /// In en, this message translates to:
  /// **'Tap the button to stop recording and start searching.'**
  String get tapToStopAndSearch;

  /// No description provided for @tapToStopAndCreate.
  ///
  /// In en, this message translates to:
  /// **'Tap the button to stop recording and create a card.'**
  String get tapToStopAndCreate;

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

  /// No description provided for @imageSource.
  ///
  /// In en, this message translates to:
  /// **'Image Source'**
  String get imageSource;

  /// No description provided for @uploadFileOrPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload file / photo'**
  String get uploadFileOrPhoto;

  /// No description provided for @files.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get files;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// Message while changes are being saved.
  ///
  /// In en, this message translates to:
  /// **'Changes are being saved, please wait...'**
  String get changesSendInProgress;

  /// Message while AI is analyzing the document.
  ///
  /// In en, this message translates to:
  /// **'item4 is creating your card…'**
  String get analyzingDocument;

  /// No description provided for @processingDocument.
  ///
  /// In en, this message translates to:
  /// **'item4 is creating your card…'**
  String get processingDocument;

  /// No description provided for @pleaseDoNotCloseApp.
  ///
  /// In en, this message translates to:
  /// **'Please keep the app open while we start creating your card.'**
  String get pleaseDoNotCloseApp;

  /// No description provided for @youCanCloseApp.
  ///
  /// In en, this message translates to:
  /// **'No need to wait. We\'ll notify you when it\'s ready.'**
  String get youCanCloseApp;

  /// Fallback error message when card creation fails.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t create card'**
  String get analyzingFailureMessage;

  /// Error message when a user tries to upload a document that has already been processed
  ///
  /// In en, this message translates to:
  /// **'This document has already been uploaded.'**
  String get duplicateCard;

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

  /// No description provided for @app.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get app;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteData.
  ///
  /// In en, this message translates to:
  /// **'Delete Data'**
  String get deleteData;

  /// Button text for deleting the account.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @alert.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get alert;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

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

  /// No description provided for @verifyEmailProcessingDescription.
  ///
  /// In en, this message translates to:
  /// **'This may take a few seconds. Please keep this screen open.'**
  String get verifyEmailProcessingDescription;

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

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Label for the button to mark the card as correct
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correct;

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

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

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

  /// No description provided for @storeGooglePlay.
  ///
  /// In en, this message translates to:
  /// **'Google Play Store'**
  String get storeGooglePlay;

  /// No description provided for @storeAppleApp.
  ///
  /// In en, this message translates to:
  /// **'Apple App Store'**
  String get storeAppleApp;

  /// No description provided for @storeStripe.
  ///
  /// In en, this message translates to:
  /// **'Stripe'**
  String get storeStripe;

  /// No description provided for @storeAmazon.
  ///
  /// In en, this message translates to:
  /// **'Amazon'**
  String get storeAmazon;

  /// No description provided for @storeRcBilling.
  ///
  /// In en, this message translates to:
  /// **'RC Billing'**
  String get storeRcBilling;

  /// No description provided for @storePaddle.
  ///
  /// In en, this message translates to:
  /// **'Paddle'**
  String get storePaddle;

  /// No description provided for @storePromotional.
  ///
  /// In en, this message translates to:
  /// **'Promotional'**
  String get storePromotional;

  /// No description provided for @changeSubscriptionWrongStore.
  ///
  /// In en, this message translates to:
  /// **'Your active subscription was purchased through a different {store} account. To change your plan, sign in with that account in {store}.'**
  String changeSubscriptionWrongStore(String store);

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

  /// No description provided for @font.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get font;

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

  /// Text on setting page screen it shows app version
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({buildNumber})'**
  String appVersion(String version, String buildNumber);

  /// No description provided for @cameraPermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'Camera Permission Required. We need access to your camera so you can take and send photos. Please enable camera permission in Settings.'**
  String get cameraPermissionDeniedError;

  /// No description provided for @microphonePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'Microphone Permission Required. Please enable microphone permission in Settings.'**
  String get microphonePermissionDeniedError;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @cameraPermissionsDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'To take photos, please allow camera access for {appName} in your app settings.'**
  String cameraPermissionsDialogDescription(Object appName);

  /// No description provided for @cameraPermissionsDialogStepsAndroid.
  ///
  /// In en, this message translates to:
  /// **'Open settings|App|All apps|Find \"{appName}\"|Permissions|Camera|Allow only while using the app'**
  String cameraPermissionsDialogStepsAndroid(Object appName);

  /// No description provided for @cameraPermissionsDialogStepsIOS.
  ///
  /// In en, this message translates to:
  /// **'Open settings|App|Find \"{appName}\"|Switch \"Camera\" switch to ON'**
  String cameraPermissionsDialogStepsIOS(Object appName);

  /// No description provided for @cameraPermissionsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera access is turned off'**
  String get cameraPermissionsDialogTitle;

  /// No description provided for @microphonePermissionsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Microphone access is turned off'**
  String get microphonePermissionsDialogTitle;

  /// No description provided for @microphonePermissionsDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'To record audio, please allow microphone access for {appName} in your app settings.'**
  String microphonePermissionsDialogDescription(Object appName);

  /// No description provided for @microphonePermissionsDialogStepsAndroid.
  ///
  /// In en, this message translates to:
  /// **'Open settings|App|All apps|Find \"{appName}\"|Permissions|Microphone|Allow only while using the app'**
  String microphonePermissionsDialogStepsAndroid(Object appName);

  /// No description provided for @microphonePermissionsDialogStepsIOS.
  ///
  /// In en, this message translates to:
  /// **'Open settings|App|Find \"{appName}\"|Switch \"Microphone\" switch to ON'**
  String microphonePermissionsDialogStepsIOS(Object appName);

  /// No description provided for @galleryPermissionsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Gallery access is turned off'**
  String get galleryPermissionsDialogTitle;

  /// No description provided for @galleryPermissionsDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'To select photos, please allow gallery access for {appName} in your app settings.'**
  String galleryPermissionsDialogDescription(Object appName);

  /// No description provided for @galleryPermissionsDialogStepsAndroid.
  ///
  /// In en, this message translates to:
  /// **'Open settings|App|All apps|Find \"{appName}\"|Permissions|Photos and videos|Allow'**
  String galleryPermissionsDialogStepsAndroid(Object appName);

  /// No description provided for @galleryPermissionsDialogStepsIOS.
  ///
  /// In en, this message translates to:
  /// **'Open settings|App|Find \"{appName}\"|Switch \"Photos\" to \"All Photos\" or \"Selected Photos\"'**
  String galleryPermissionsDialogStepsIOS(Object appName);

  /// No description provided for @locationPermissionsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Location access is turned off'**
  String get locationPermissionsDialogTitle;

  /// No description provided for @locationPermissionsDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'To provide accurate features, please allow location access for {appName} in your app settings.'**
  String locationPermissionsDialogDescription(Object appName);

  /// No description provided for @locationPermissionsDialogStepsAndroid.
  ///
  /// In en, this message translates to:
  /// **'Open settings|App|All apps|Find \"{appName}\"|Permissions|Location|Allow only while using the app'**
  String locationPermissionsDialogStepsAndroid(Object appName);

  /// No description provided for @locationPermissionsDialogStepsIOS.
  ///
  /// In en, this message translates to:
  /// **'Open settings|App|Find \"{appName}\"|Tap \"Location\"|Select \"While Using\" or \"Always\"'**
  String locationPermissionsDialogStepsIOS(Object appName);

  /// No description provided for @otherPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'This feature requires specific permissions to work. Please enable the necessary access in your app settings.'**
  String get otherPermissionDenied;

  /// No description provided for @otherPermissionSteps.
  ///
  /// In en, this message translates to:
  /// **'Open settings|Find \"{appName}\"|Enable required permissions'**
  String otherPermissionSteps(Object appName);

  /// No description provided for @appLabel.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get appLabel;

  /// No description provided for @otherAccountHasSubscriptionError.
  ///
  /// In en, this message translates to:
  /// **'You already have an active subscription on another account. Please cancel it there before activating a subscription on this account.'**
  String get otherAccountHasSubscriptionError;

  /// No description provided for @restoreSubscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Active Subscription'**
  String get restoreSubscriptionTitle;

  /// No description provided for @restoreSubscriptionDescription.
  ///
  /// In en, this message translates to:
  /// **'It looks like you already have an active subscription on another account. You can\'t have the same subscription on multiple accounts. Would you like to move it to this account?'**
  String get restoreSubscriptionDescription;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @allPurchases.
  ///
  /// In en, this message translates to:
  /// **'All Purchases'**
  String get allPurchases;

  /// No description provided for @subscriptionDetails.
  ///
  /// In en, this message translates to:
  /// **'Subscription Details'**
  String get subscriptionDetails;

  /// No description provided for @subscriptionDetailsPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get subscriptionDetailsPlan;

  /// No description provided for @subscriptionDetailsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get subscriptionDetailsStatus;

  /// No description provided for @subscriptionDetailsDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get subscriptionDetailsDuration;

  /// No description provided for @subscriptionDetailsPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get subscriptionDetailsPrice;

  /// No description provided for @subscriptionDetailsStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get subscriptionDetailsStartDate;

  /// No description provided for @subscriptionDetailsEndDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get subscriptionDetailsEndDate;

  /// No description provided for @subscriptionDetailsProductId.
  ///
  /// In en, this message translates to:
  /// **'Product ID'**
  String get subscriptionDetailsProductId;

  /// No description provided for @subscriptionDetailsPlatform.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get subscriptionDetailsPlatform;

  /// No description provided for @subscriptionDetailsLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get subscriptionDetailsLifetime;

  /// No description provided for @subscriptionDetailsDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get subscriptionDetailsDescription;

  /// No description provided for @subscriptionDetailsLifetimeYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get subscriptionDetailsLifetimeYes;

  /// No description provided for @subscriptionDetailsLifetimeNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get subscriptionDetailsLifetimeNo;

  /// No description provided for @subscriptionStartedAt.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String subscriptionStartedAt(String date);

  /// No description provided for @subscriptionStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Starting {date}'**
  String subscriptionStartsAt(String date);

  /// No description provided for @subscriptionChangesAt.
  ///
  /// In en, this message translates to:
  /// **'Changes {date}'**
  String subscriptionChangesAt(String date);

  /// No description provided for @subscriptionChangesImmediately.
  ///
  /// In en, this message translates to:
  /// **'Changes immediately'**
  String get subscriptionChangesImmediately;

  /// No description provided for @subscriptionStartsImmediately.
  ///
  /// In en, this message translates to:
  /// **'Starts immediately'**
  String get subscriptionStartsImmediately;

  /// No description provided for @changePlansTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Plans'**
  String get changePlansTitle;

  /// No description provided for @subscriptionManager.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscriptionManager;

  /// No description provided for @expires.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get expires;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @subscriptionExpiresAt.
  ///
  /// In en, this message translates to:
  /// **'Your subscription will expire at {dateTime}'**
  String subscriptionExpiresAt(String dateTime);

  /// No description provided for @subscriptionRenewsAt.
  ///
  /// In en, this message translates to:
  /// **'Your subscription will renew and you\'ll be charged at {dateTime}'**
  String subscriptionRenewsAt(String dateTime);

  /// No description provided for @subscriptionExpiredAt.
  ///
  /// In en, this message translates to:
  /// **'Your subscription expired at {dateTime}'**
  String subscriptionExpiredAt(String dateTime);

  /// No description provided for @cancelSubscriptionQuestion.
  ///
  /// In en, this message translates to:
  /// **'Why are you cancelling?'**
  String get cancelSubscriptionQuestion;

  /// No description provided for @cancelSubscriptionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Help us improve. Why are you cancelling your subscription?'**
  String get cancelSubscriptionSubtitle;

  /// No description provided for @subscriptionStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get subscriptionStatusActive;

  /// Text displayed when a subscription is scheduled to downgrade on renewal
  ///
  /// In en, this message translates to:
  /// **'Downgrading'**
  String get subscriptionStatusDowngrading;

  /// No description provided for @subscriptionStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get subscriptionStatusInactive;

  /// No description provided for @subscriptionStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get subscriptionStatusCancelled;

  /// No description provided for @subscriptionStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get subscriptionStatusExpired;

  /// No description provided for @subscriptionStatusGrace.
  ///
  /// In en, this message translates to:
  /// **'Grace Period'**
  String get subscriptionStatusGrace;

  /// No description provided for @subscriptionStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get subscriptionStatusPaused;

  /// Label for the upcoming plan after a downgrade
  ///
  /// In en, this message translates to:
  /// **'Next Plan'**
  String get subscriptionDetailsNextPlan;

  /// Label for the upcoming plan duration after a downgrade
  ///
  /// In en, this message translates to:
  /// **'Next Duration'**
  String get subscriptionDetailsNextPlanDuration;

  /// Label for the upcoming plan price after a downgrade
  ///
  /// In en, this message translates to:
  /// **'Next Price'**
  String get subscriptionDetailsNextPlanPrice;

  /// Title above instructions to cancel a pending downgrade
  ///
  /// In en, this message translates to:
  /// **'Change your mind?'**
  String get subscriptionKeepPlanTitle;

  /// Instructions on how to cancel a pending downgrade and keep the current plan
  ///
  /// In en, this message translates to:
  /// **'To keep your current {planName} plan, select it above and confirm.'**
  String subscriptionKeepPlanHint(String planName);

  /// Date when subscription will switch to a lower tier
  ///
  /// In en, this message translates to:
  /// **'Switches to {planName} on {date}'**
  String subscriptionSwitchesAt(String date, String planName);

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @errorLoadingSubscriptionDetails.
  ///
  /// In en, this message translates to:
  /// **'Error loading subscription details.'**
  String get errorLoadingSubscriptionDetails;

  /// No description provided for @changePlans.
  ///
  /// In en, this message translates to:
  /// **'Change plans'**
  String get changePlans;

  /// No description provided for @cancelSubscription.
  ///
  /// In en, this message translates to:
  /// **'Cancel subscription'**
  String get cancelSubscription;

  /// No description provided for @requestRefund.
  ///
  /// In en, this message translates to:
  /// **'Request a refund'**
  String get requestRefund;

  /// No description provided for @seeAllPurchases.
  ///
  /// In en, this message translates to:
  /// **'See all purchases'**
  String get seeAllPurchases;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore past purchases'**
  String get restorePurchases;

  /// No description provided for @errorLoadingPlans.
  ///
  /// In en, this message translates to:
  /// **'Error loading plans.'**
  String get errorLoadingPlans;

  /// No description provided for @errorLoadingPurchases.
  ///
  /// In en, this message translates to:
  /// **'Error loading purchases.'**
  String get errorLoadingPurchases;

  /// No description provided for @noPurchasesFound.
  ///
  /// In en, this message translates to:
  /// **'No purchases found'**
  String get noPurchasesFound;

  /// No description provided for @forMonths.
  ///
  /// In en, this message translates to:
  /// **'for {count, plural, =1{1 month} other{{count} months}}'**
  String forMonths(int count);

  /// No description provided for @forWeeks.
  ///
  /// In en, this message translates to:
  /// **'for {count, plural, =1{1 week} other{{count} weeks}}'**
  String forWeeks(int count);

  /// No description provided for @forYears.
  ///
  /// In en, this message translates to:
  /// **'for {count, plural, =1{1 year} other{{count} years}}'**
  String forYears(int count);

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @months.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String months(int count);

  /// No description provided for @weeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week} other{{count} weeks}}'**
  String weeks(int count);

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String years(int count);

  /// No description provided for @chooseYourPlan.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Plan'**
  String get chooseYourPlan;

  /// No description provided for @subscriptionSuccess.
  ///
  /// In en, this message translates to:
  /// **'Subscription Success'**
  String get subscriptionSuccess;

  /// No description provided for @subscriptionSuccessDescription.
  ///
  /// In en, this message translates to:
  /// **'Your subscription has been successfully updated.'**
  String get subscriptionSuccessDescription;

  /// No description provided for @planDuration.
  ///
  /// In en, this message translates to:
  /// **'Plan Duration'**
  String get planDuration;

  /// No description provided for @planDurationFooter.
  ///
  /// In en, this message translates to:
  /// **'The premium price will vary based on the chosen duration.'**
  String get planDurationFooter;

  /// No description provided for @oneTimePayment.
  ///
  /// In en, this message translates to:
  /// **'One-time Payment'**
  String get oneTimePayment;

  /// No description provided for @subscribing.
  ///
  /// In en, this message translates to:
  /// **'Subscribing...'**
  String get subscribing;

  /// No description provided for @upgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get upgrade;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @bucket.
  ///
  /// In en, this message translates to:
  /// **'Bucket'**
  String get bucket;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// No description provided for @mute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get mute;

  /// No description provided for @thirtyDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'30 days before'**
  String get thirtyDaysBefore;

  /// No description provided for @sevenDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'7 days before'**
  String get sevenDaysBefore;

  /// No description provided for @threeDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'3 days before'**
  String get threeDaysBefore;

  /// No description provided for @sameDay.
  ///
  /// In en, this message translates to:
  /// **'Same day'**
  String get sameDay;

  /// No description provided for @changeEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Email'**
  String get changeEmailTitle;

  /// No description provided for @verificationEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent to your new address.'**
  String get verificationEmailSent;

  /// No description provided for @verifyingNewEmail.
  ///
  /// In en, this message translates to:
  /// **'Verifying your new email address...'**
  String get verifyingNewEmail;

  /// No description provided for @emailUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your email has been successfully updated. Please sign in again with your new email.'**
  String get emailUpdatedSuccess;

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change Email'**
  String get changeEmail;

  /// No description provided for @doc.
  ///
  /// In en, this message translates to:
  /// **'FILE'**
  String get doc;

  /// No description provided for @voice.
  ///
  /// In en, this message translates to:
  /// **'VOICE'**
  String get voice;

  /// No description provided for @card.
  ///
  /// In en, this message translates to:
  /// **'TEXT'**
  String get card;

  /// No description provided for @unsavedChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. Please save them before adding new ones.'**
  String get unsavedChangesMessage;

  /// No description provided for @uploadDescription.
  ///
  /// In en, this message translates to:
  /// **'Add a file, voice note, or text.'**
  String get uploadDescription;

  /// No description provided for @supportedFormats.
  ///
  /// In en, this message translates to:
  /// **'Supported formats: photos, screenshots(Max size: 20MB), PDF, DOCX, Excel, TXT, CSV(Max size: 1MB)'**
  String get supportedFormats;

  /// No description provided for @fileTooLargePhotos.
  ///
  /// In en, this message translates to:
  /// **'Photo is too large. Max allowed size is 20MB'**
  String get fileTooLargePhotos;

  /// No description provided for @fileTooLargeDocuments.
  ///
  /// In en, this message translates to:
  /// **'File is too large. Max allowed size is 1MB'**
  String get fileTooLargeDocuments;

  /// No description provided for @fileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File is too large. Max allowed size is 1MB'**
  String get fileTooLarge;

  /// No description provided for @actionLimitReachedTitle.
  ///
  /// In en, this message translates to:
  /// **'Limit Reached'**
  String get actionLimitReachedTitle;

  /// No description provided for @actionLimitReachedMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached your action limit.'**
  String get actionLimitReachedMessage;

  /// No description provided for @actionLimitReachedUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get actionLimitReachedUpgrade;

  /// No description provided for @lockedBucketTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock Buckets'**
  String get lockedBucketTitle;

  /// No description provided for @lockedBucketMessage.
  ///
  /// In en, this message translates to:
  /// **'To unlock these buckets, please subscribe.'**
  String get lockedBucketMessage;

  /// No description provided for @lockedBucketAnonymousMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign up and subscribe to get access to these buckets.'**
  String get lockedBucketAnonymousMessage;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @uploadSuccess.
  ///
  /// In en, this message translates to:
  /// **'File uploaded successfully!'**
  String get uploadSuccess;

  /// No description provided for @enterTextManually.
  ///
  /// In en, this message translates to:
  /// **'Upload Text'**
  String get enterTextManually;

  /// No description provided for @copyPasteText.
  ///
  /// In en, this message translates to:
  /// **'Copy and paste text from notes, messages, emails, websites, or other sources below.'**
  String get copyPasteText;

  /// No description provided for @enterYourText.
  ///
  /// In en, this message translates to:
  /// **'Enter your text here...'**
  String get enterYourText;

  /// No description provided for @due.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get due;

  /// No description provided for @needs.
  ///
  /// In en, this message translates to:
  /// **'Needs'**
  String get needs;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @amountOwed.
  ///
  /// In en, this message translates to:
  /// **'Amount Owed'**
  String get amountOwed;

  /// No description provided for @minimumDue.
  ///
  /// In en, this message translates to:
  /// **'Minimum Due'**
  String get minimumDue;

  /// No description provided for @dueCount.
  ///
  /// In en, this message translates to:
  /// **'Due count'**
  String get dueCount;

  /// No description provided for @interestRate.
  ///
  /// In en, this message translates to:
  /// **'Interest Rate (APR)'**
  String get interestRate;

  /// No description provided for @policyNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Policy Number'**
  String get policyNumberLabel;

  /// No description provided for @appointmentDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Appointment Date/Time'**
  String get appointmentDateLabel;

  /// No description provided for @renewalDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Renewal Date'**
  String get renewalDateLabel;

  /// Label for contact information block
  ///
  /// In en, this message translates to:
  /// **'Contact Info'**
  String get contactInfo;

  /// Label for the organization or company data field
  ///
  /// In en, this message translates to:
  /// **'Organization / Company'**
  String get organizationCompany;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'CONFIRM?'**
  String get confirm;

  /// No description provided for @createCard.
  ///
  /// In en, this message translates to:
  /// **'Create Card'**
  String get createCard;

  /// No description provided for @saveCardQuestion.
  ///
  /// In en, this message translates to:
  /// **'Do you want to save this card?'**
  String get saveCardQuestion;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'YES'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'NO'**
  String get no;

  /// No description provided for @dueInDays.
  ///
  /// In en, this message translates to:
  /// **'Due in {days} {days, plural, =1{day} other{days}}'**
  String dueInDays(int days);

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @dueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get dueTomorrow;

  /// No description provided for @cardTodayAt.
  ///
  /// In en, this message translates to:
  /// **'today @{time}'**
  String cardTodayAt(String time);

  /// No description provided for @cardDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'due tomorrow'**
  String get cardDueTomorrow;

  /// No description provided for @cardDueInDays.
  ///
  /// In en, this message translates to:
  /// **'due in {days} days'**
  String cardDueInDays(int days);

  /// No description provided for @cardExpiresTomorrow.
  ///
  /// In en, this message translates to:
  /// **'expires tomorrow'**
  String get cardExpiresTomorrow;

  /// No description provided for @cardExpiresInDays.
  ///
  /// In en, this message translates to:
  /// **'expires in {days} days'**
  String cardExpiresInDays(int days);

  /// No description provided for @overdueByDays.
  ///
  /// In en, this message translates to:
  /// **'Overdue by {days} {days, plural, =1{day} other{days}}'**
  String overdueByDays(int days);

  /// No description provided for @noDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get noDueDate;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email format'**
  String get invalidEmail;

  /// Empty state message for the cards list
  ///
  /// In en, this message translates to:
  /// **'No cards found'**
  String get noCardsFound;

  /// No description provided for @loadingDetailPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Loading Detail Row Placeholder'**
  String get loadingDetailPlaceholder;

  /// No description provided for @loadingSmallPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Loading Small Placeholder'**
  String get loadingSmallPlaceholder;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number format'**
  String get invalidPhone;

  /// No description provided for @noItemsInThisBucket.
  ///
  /// In en, this message translates to:
  /// **'No items in this bucket'**
  String get noItemsInThisBucket;

  /// Empty state message for the buckets list
  ///
  /// In en, this message translates to:
  /// **'No buckets found'**
  String get noBucketsFound;

  /// Text for delete file action button or menu item
  ///
  /// In en, this message translates to:
  /// **'Delete File'**
  String get deleteFile;

  /// Cancel button text for the delete file dialog
  ///
  /// In en, this message translates to:
  /// **'Keep File'**
  String get keepFile;

  /// Confirmation message when deleting a file
  ///
  /// In en, this message translates to:
  /// **'The card will remain. The original file will be deleted.'**
  String get deleteFileConfirmation;

  /// Title of the document preview dialog
  ///
  /// In en, this message translates to:
  /// **'Document Preview'**
  String get documentPreview;

  /// Label for PDF document type
  ///
  /// In en, this message translates to:
  /// **'PDF Document'**
  String get pdfDocument;

  /// Label for Word document type
  ///
  /// In en, this message translates to:
  /// **'Word Document'**
  String get wordDocument;

  /// Label for Excel spreadsheet document type
  ///
  /// In en, this message translates to:
  /// **'Excel Spreadsheet'**
  String get excelSpreadsheet;

  /// Label for CSV file document type
  ///
  /// In en, this message translates to:
  /// **'CSV File'**
  String get csvFile;

  /// Label for text document type
  ///
  /// In en, this message translates to:
  /// **'Text Document'**
  String get textDocument;

  /// Generic document label
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get document;

  /// Title for the mute notifications confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Mute Notifications'**
  String get muteNotificationsTitle;

  /// Description for the mute notifications confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to mute all notifications for this card?'**
  String get muteNotificationsDescription;

  /// Title for the delete card confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Delete Card'**
  String get deleteCardTitle;

  /// Description for the delete card confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'This card and its files will be permanently deleted.'**
  String get deleteCardDescription;

  /// Error text indicating that the file or voice note upload failed
  ///
  /// In en, this message translates to:
  /// **'Upload Failed'**
  String get uploadFailed;

  /// Text to display when an error occurs with no specific message
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get unknownError;

  /// Title of the file preview error dialog
  ///
  /// In en, this message translates to:
  /// **'We couldn’t preview this file'**
  String get filePreviewError;

  /// Text for donload file action button or menu item
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get donload;

  /// Text for saving action
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// Text shown while voice recording is being transcribed
  ///
  /// In en, this message translates to:
  /// **'Transcribing...'**
  String get transcribing;

  /// Basic subscription plan name
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get planBasic;

  /// Premium subscription plan name
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get planPremium;

  /// Basic plan benefit: reminders
  ///
  /// In en, this message translates to:
  /// **'Smart Reminders & Notifications'**
  String get planBenefitSmartReminders;

  /// Basic plan benefit: search
  ///
  /// In en, this message translates to:
  /// **'Instant Search & Retrieval'**
  String get planBenefitInstantSearch;

  /// Premium plan benefit: priority reminders
  ///
  /// In en, this message translates to:
  /// **'Priority Reminders & Notifications'**
  String get planBenefitPriorityReminders;

  /// Premium plan benefit: advanced search
  ///
  /// In en, this message translates to:
  /// **'Advanced Search & Life Organization'**
  String get planBenefitAdvancedSearch;

  /// Tooltip explaining what counts as a monthly action
  ///
  /// In en, this message translates to:
  /// **'Used when creating cards or voice search'**
  String get planActionTip;

  /// Plan benefit: number of life buckets
  ///
  /// In en, this message translates to:
  /// **'{count} Life Buckets'**
  String planLifeBuckets(int count);

  /// Plan benefit: number of monthly actions
  ///
  /// In en, this message translates to:
  /// **'{count} Monthly Actions'**
  String planMonthlyActions(int count);

  /// Empty state text on calendar screen when selected day has no cards
  ///
  /// In en, this message translates to:
  /// **'No events on this day'**
  String get calendarNoEventsOnThisDay;

  /// No description provided for @calendarNoEventsToday.
  ///
  /// In en, this message translates to:
  /// **'No events today'**
  String get calendarNoEventsToday;

  /// Label shown as the date header when the selected calendar day is today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// Label for the monthly actions usage block in profile settings
  ///
  /// In en, this message translates to:
  /// **'Monthly Actions'**
  String get usageMonthlyActions;

  /// Label for the actions usage block for Free and Trial plans (no Monthly prefix)
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get usageActionsLabel;

  /// Actions used out of max
  ///
  /// In en, this message translates to:
  /// **'{used} of {max}'**
  String usageActionsCount(int used, int max);

  /// Action count label
  ///
  /// In en, this message translates to:
  /// **'{count} actions'**
  String usageActions(int count);

  /// Percentage of actions used
  ///
  /// In en, this message translates to:
  /// **'{percent}% used'**
  String usagePercentUsed(int percent);

  /// Actions remaining this period
  ///
  /// In en, this message translates to:
  /// **'{count} remaining'**
  String usageRemaining(int count);

  /// Date when usage resets
  ///
  /// In en, this message translates to:
  /// **'Resets {date}'**
  String usageResetsOn(String date);

  /// Date when free trial usage ends
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String usageUntil(String date);

  /// Free plan badge label
  ///
  /// In en, this message translates to:
  /// **'Free Plan'**
  String get freePlan;

  /// Free trial plan badge label
  ///
  /// In en, this message translates to:
  /// **'Free Trial'**
  String get freeTrialPlan;

  /// Basic plan badge label
  ///
  /// In en, this message translates to:
  /// **'Basic Plan'**
  String get basicPlan;

  /// Premium plan badge label
  ///
  /// In en, this message translates to:
  /// **'Premium Plan'**
  String get premiumPlan;

  /// Expired plan badge label
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiredPlan;

  /// CTA when free/trial user exhausted actions
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get usageSubscribe;

  /// No description provided for @usageNoActionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No actions available on your current plan.'**
  String get usageNoActionsAvailable;

  /// Section header for additional card fields
  ///
  /// In en, this message translates to:
  /// **'Additional Information'**
  String get additionalInformation;

  /// Hint text for additional field title input
  ///
  /// In en, this message translates to:
  /// **'Field title'**
  String get additionalFieldTitle;

  /// Hint text for additional field information input
  ///
  /// In en, this message translates to:
  /// **'Field information'**
  String get additionalFieldInformation;

  /// Button label to add a new additional field
  ///
  /// In en, this message translates to:
  /// **'Add Field'**
  String get addField;

  /// Character counter for additional field title and info
  ///
  /// In en, this message translates to:
  /// **'title {titleCount}/{titleMax}  info {infoCount}/{infoMax}'**
  String additionalFieldCounter(
      int titleCount, int titleMax, int infoCount, int infoMax);

  /// Counter showing how many additional fields are in use
  ///
  /// In en, this message translates to:
  /// **'{usedCount} of {maxCount} fields used'**
  String fieldsUsedCounter(int usedCount, int maxCount);

  /// Title for the edit card modal
  ///
  /// In en, this message translates to:
  /// **'Edit Card'**
  String get editCardTitle;

  /// Description for the edit card modal
  ///
  /// In en, this message translates to:
  /// **'Update existing information or add your own details to the card.'**
  String get editCardDescription;

  /// Tutorial step 1: home feed
  ///
  /// In en, this message translates to:
  /// **'This is your Home. Your cards are organized here, with what needs attention first.'**
  String get tutorialHomeDescription;

  /// Tutorial step 2: upload tab
  ///
  /// In en, this message translates to:
  /// **'Upload a file, photo, voice note, or text. Everything is organized automatically.'**
  String get tutorialUploadDescription;

  /// Tutorial step 3: card
  ///
  /// In en, this message translates to:
  /// **'Each upload becomes a searchable card with key details, sorted into the right Life Bucket.'**
  String get tutorialCardDescription;

  /// Tutorial step 4: edit
  ///
  /// In en, this message translates to:
  /// **'Edit card details or add your own information anytime.'**
  String get tutorialEditDescription;

  /// Tutorial step 5: life buckets
  ///
  /// In en, this message translates to:
  /// **'Life Buckets organize your responsibilities, so everything is easy to find.'**
  String get tutorialBucketsDescription;

  /// Tutorial step 6: search
  ///
  /// In en, this message translates to:
  /// **'Search by keyword or use your voice to instantly find any card.'**
  String get tutorialSearchDescription;

  /// Tutorial step 7: calendar
  ///
  /// In en, this message translates to:
  /// **'See what\'s due, expiring, or coming up. Get reminded before important dates.'**
  String get tutorialCalendarDescription;

  /// Tutorial step 8: profile
  ///
  /// In en, this message translates to:
  /// **'Manage your account, notifications, and subscription settings.'**
  String get tutorialProfileDescription;

  /// Life Buckets tutorial step title
  ///
  /// In en, this message translates to:
  /// **'Life Buckets'**
  String get lifeBuckets;

  /// Card tutorial step title
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get tutorialCardTitle;

  /// Tutorial overlay Next button text
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tutorialNext;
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
