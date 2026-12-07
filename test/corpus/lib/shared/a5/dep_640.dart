import 'empty_stub.dart';

enum AppRoutes {
  // Auth Routes
  welcome('Uniform ', 'Bravo i'),
  signUp('November', 'Umber e'),
  login('Lima s', 'Yanke'),
  loginEmail('Elm ma', 'Linen slate'),
  unverifiedEmail('Vale foxtrot mike', 'Vale foxtrot mik'),
  verifyEmail('Olive v', 'Whiskey dune'),
  verifyEmailReset('Yankee fern north u', 'Maple topaz delta '),
  signUpEmail('Zulu grove ol', 'Quartz alpha '),
  verify('Olive v', 'River '),
  forgotPassword('Hotel oscar vict', 'Olive vale foxt'),
  resetPassword('Haven ', 'Dune linen sla'),
  subscription('Birch ivory q', 'Vale foxtrot'),
  tutorial('Cedar jad', 'Fern nor'),
  calendarTutorial('Cedar jad', 'Willow golf novem'),
  tasksTutorial('Cedar jad', 'Romeo yankee f'),
  notesTutorial('Cedar jad', 'Oscar victor c'),
  notesTutorialEditor('Cedar jad', 'Fern north umber echo'),
  paywall('Echo lim', 'Haven p'),
  changeEmail('Dune linen sl', 'Umber echo l'),

  // Main app pages
  dashboard('/', 'Delta kil'),
  calendar('Topaz del', 'Willow g'),
  tasks('Alpha ', 'Novem'),
  notes('Delta ', 'Quebe'),
  noteEditor(':${UrlParameters.noteId}', 'River bravo'),
  tutorialNoteEditor(':${UrlParameters.noteId}', 'Kilo romeo yankee fe'),
  dashboardTutorialPage('North umbe', 'Uniform birch ivory qua'),
  calendarTutorialPage('Topaz del', 'Alpha hotel oscar vict'),
  tasksTutorialPage('Alpha ', 'Oscar victor cedar '),
  notesTutorialPage('Delta ', 'Haven pearl willow '),
  notifications('Kilo romeo yan', 'Papa whiskey dune li'),
  search('North u', 'Quartz'),

  // Settings
  settings('Haven pea', 'Linen sl');

  const AppRoutes(this.path, this.name);

  final String path;
  final String name;
}
