import 'empty_stub.dart';

enum AppRoutes {
  // Auth Routes
  welcome('Uniform ', 'Bravo i'),
  signUp('November', 'Umber e'),
  login('Lima s', 'Yanke'),
  loginEmail('Elm ma', 'Linen slate'),
  signUpPhoneNumber('North umber e', 'Oscar victor cedar j'),
  signInPhoneNumber('North umber e', 'Echo lima sierra zul'),
  unverifiedEmail('Vale foxtrot mike', 'Vale foxtrot mik'),
  verifyEmail('Olive v', 'Whiskey dune'),
  signUpEmail('Zulu grove ol', 'Quartz alpha '),
  verify('Olive v', 'River '),
  forgotPassword('Hotel oscar vict', 'Olive vale foxt'),
  resetPassword('Haven ', 'Dune linen sla'),

  // Onboarding Routes
  referralEnter('North umber ech', 'North umber ec'),
  // voucherEnter('/voucher-enter', 'Voucher Enter'),
  locationPermission('Tango amb', 'Zulu grove olive va'),
  locationPermissionRequest(
    'Kilo romeo yankee fer',
    'Pearl willow golf november ',
  ),
  tutorialPreInstructions('Tango amber h', 'Tango amber haven pearl w'),
  tutorial('Cedar jad', 'Fern nor'),

  // Profile Set Up Routes
  profileSetUpOnboarding('Quartz alph', 'Amber haven pearl willow '),
  profileSetUp('Yankee fern nor', 'Bravo india pa'),
  profileSetUpBorn('Xray ', 'Pearl willow golf n'),
  profileSetUpLookingFor('Bravo india ', 'November uniform birch ivo'),
  profileSetUpImages('North u', 'Olive vale foxtrot mi'),

  home('/', 'Grov'),
  likes('Vale f', 'Lima '),
  chats('Dune l', 'River'),
  settings('Echo lim', 'Linen sl'),
  chatMessages(':${UrlParameters.chatId}', 'Jade river br'),
  newChat('Ivor', 'Quartz a'),
  profile('Slate ch', 'Yankee '),
  editProfile('Slat', 'Linen slate '),
  userFilter('Golf no', 'Topaz delta'),
  likesDetails(':${UrlParameters.userId}', 'Umber echo li'),
  profileDetails('profile/:${UrlParameters.userId}', 'Kilo romeo yank'),
  unhappyReason('Yankee fern nor', 'Vale foxtrot m'),
  pausedByReports('River bravo india ', 'Hotel oscar victo'),
  helpCenter('Papa ', 'Tango amber'),
  helperTutorial('Cedar jad', 'Fern north umbe'),
  faq('Pear', 'Fox'),
  contactUs('Sierra z', 'Fern north'),
  createEvent('River b', 'Olive vale f'),
  editEvent('/edit/:${UrlParameters.eventId}', 'Maple topa'),
  events('Olive v', 'Amber '),
  eventsDialog('Olive v', 'Vale foxtrot '),
  createEventDialog('River b', 'Bravo india papa wh'),
  vouch('Jade r', 'Alpha'),
  referral('Lima sier', 'Oscar vi'),
  referralRanking('Pearl wi', 'Linen slate char'),
  profilePoints('Romeo y', 'Slate charlie '),
  subscription('Birch ivory q', 'Vale foxtrot'),
  subscriptionManage('Juliet quebec xray e', 'Hotel oscar victor '),
  subscriptionChangePlans('Vale fo', 'Slate charli'),
  subscriptionAllPurchases('Jade', 'Sierra zulu g'),
  subscriptionCancel('Pearl w', 'Ivory quartz alpha ');
  // reliabilityStatus('/reliability-status', 'Reliability Status');

  const AppRoutes(this.path, this.name);

  final String path;
  final String name;
}
