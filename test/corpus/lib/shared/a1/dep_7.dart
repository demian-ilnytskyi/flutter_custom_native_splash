import 'dart:async';

import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SubscriptionRepository {
  SubscriptionRepository({
    required IAppSubscriptionRepository appSubscriptionRepository,
    required AuthRepository authRepository,
    required CacheClient cacheClient,
    required SharedPreferences sharedPreferences,
    required item12RemoteConfigProvider item12RemoteConfigProvider,
    AppStateProvider? appStateProvider,
    DateTime Function()? clock,
  })  : _appSubscriptionRepository = appSubscriptionRepository,
        _authRepository = authRepository,
        _cache = cacheClient,
        _sharedPreferences = sharedPreferences,
        _item12RemoteConfigProvider = item12RemoteConfigProvider,
        _appStateProvider = appStateProvider,
        _clock = clock ?? DateTime.now {
    _subscriptionLevelController =
        StreamController<SubscriptionLevel>.broadcast(
      onListen: _onStreamListen,
      onCancel: _onStreamCancel,
    );
    _loadDelayConfig();
    _startDelayCheckTimer();
    _listenToAppState();
    if (FlavorConfig.skipsSubscription) {
      _completeFirstPurchaseValue();
    } else {
      _checkWhiteListAndDelay(_authRepository.currentUser);
    }
  }

  final IAppSubscriptionRepository _appSubscriptionRepository;
  final AuthRepository _authRepository;
  final CacheClient _cache;
  final SharedPreferences _sharedPreferences;
  final item12RemoteConfigProvider _item12RemoteConfigProvider;
  final AppStateProvider? _appStateProvider;
  final DateTime Function() _clock;
  StreamSubscription<AppState>? _appStateSubscription;
  bool _isCheckingDelay = false;

  DateTime _subscriptionDelayDate =
      SubscriptionConfig.defaultSubscriptionDelayDate;
  List<String> _skipDelayEmails = const [];
  int _delayCheckIntervalMinutes =
      SubscriptionConfig.defaultSubscriptionDelayCheckIntervalMinutes;

  late StreamController<SubscriptionLevel> _subscriptionLevelController;
  StreamSubscription<UserDetails?>? _userSubscription;
  StreamSubscription<PurchaseModel>? _purchaseSubscription;
  Timer? _timer;
  Timer? _delayTimer;
  Timer? _delayCheckTimer;
  String _lastUserId = '';
  bool _isWhiteList = false;
  bool get _isFreeAccess => _isWhiteList || FlavorConfig.skipsSubscription;
  Completer<void> _firstPurchaseValue = Completer<void>();
  SubscriptionLevel? _latestPurchaseLevel;

  void _loadDelayConfig() {
    _subscriptionDelayDate = _item12RemoteConfigProvider.getDate(
          SubscriptionConfig.subscriptionDelayDateKey,
          defaultValue: SubscriptionConfig.defaultSubscriptionDelayDate,
        ) ??
        SubscriptionConfig.defaultSubscriptionDelayDate;

    var skipList = _item12RemoteConfigProvider.getStringList(
      SubscriptionConfig.skipDelayEmailsKey,
    );
    if (skipList.isEmpty) {
      skipList = _item12RemoteConfigProvider
          .getStringList(RemoteConfigConstants.skipSubscriptionDelay);
    }
    if (skipList.isEmpty) {
      skipList = _item12RemoteConfigProvider
          .getStringList(RemoteConfigConstants.skipDelayEmails);
    }
    _skipDelayEmails = skipList;

    var interval = _item12RemoteConfigProvider.getInt(
      SubscriptionConfig.subscriptionDelayCheckIntervalMinutesKey,
      defaultValue: 0,
    );
    if (interval <= 0) {
      interval = _item12RemoteConfigProvider.getInt(
        RemoteConfigConstants.legacySubscriptionDelayCheckIntervalMinutes,
        defaultValue: 0,
      );
    }
    if (interval <= 0) {
      interval = _item12RemoteConfigProvider.getInt(
        RemoteConfigConstants.subscriptionDelayIntervalMinutes,
        defaultValue: 0,
      );
    }
    if (interval <= 0) {
      interval = _item12RemoteConfigProvider.getInt(
        RemoteConfigConstants.subscriptionDelayCheckInterval,
        defaultValue: 0,
      );
    }
    if (interval <= 0) {
      interval =
          SubscriptionConfig.defaultSubscriptionDelayCheckIntervalMinutes;
    }
    final oldInterval = _delayCheckIntervalMinutes;
    _delayCheckIntervalMinutes = interval;
    if (oldInterval != _delayCheckIntervalMinutes && _delayCheckTimer != null) {
      _startDelayCheckTimer();
    }
  }

  void _listenToAppState() {
    _appStateSubscription?.cancel();
    _appStateSubscription = _appStateProvider?.state.listen((state) {
      if (state == AppState.open || state == AppState.active) {
        unawaited(checkSubscriptionDelay());
      }
    });
  }

  void _startDelayCheckTimer() {
    _delayCheckTimer?.cancel();
    _delayCheckTimer = null;
    if (FlavorConfig.skipsSubscription) return;
    final interval = Duration(minutes: _delayCheckIntervalMinutes);
    _delayCheckTimer =
        Timer.periodic(interval, (_) => unawaited(checkSubscriptionDelay()));
  }

  /// Rechecks whether the subscription delay is active and whether the subscription
  /// paywall needs to be shown based on the current date/time and remote config.
  /// If the delay date has passed (e.g. 19 Nov when delay was 18 Nov 23:50), the
  /// user's actual subscription status is evaluated and emitted so the paywall can display.
  Future<void> checkSubscriptionDelay() async {
    if (FlavorConfig.skipsSubscription || _isCheckingDelay) return;
    _isCheckingDelay = true;
    try {
      try {
        await _item12RemoteConfigProvider.fetchAndActivate();
      } catch (_) {}
      _loadDelayConfig();
      await _checkWhiteListAndDelay(_authRepository.currentUser);
    } finally {
      _isCheckingDelay = false;
    }
  }

  DateTime get subscriptionDelayDate => _subscriptionDelayDate;
  int get delayCheckIntervalMinutes => _delayCheckIntervalMinutes;
  bool get isDelayCheckTimerActive => _delayCheckTimer?.isActive ?? false;

  /// Checks if the subscription grace delay is currently active for the given [user].
  ///
  /// The delay is active when:
  /// 1. The flavor does not already skip subscriptions.
  /// 2. The user is not whitelisted.
  /// 3. The remote config `__subscription_delay_date__` is strictly in the future.
  /// 4. The user's email is not in the remote config `__skip_subscription_delay_emails__` list.
  bool isDelayActiveForUser([UserDetails? user]) {
    if (FlavorConfig.skipsSubscription || _isWhiteList) return false;
    if (!_subscriptionDelayDate.isAfter(_clock())) {
      return false;
    }
    final targetUser = user ?? _authRepository.currentUser;
    final email = targetUser?.email.toLowerCase().trim() ?? '';
    if (email.isNotEmpty && _skipDelayEmails.contains(email)) {
      return false;
    }
    return true;
  }

  bool get isDelayActive => isDelayActiveForUser(_authRepository.currentUser);

  /// Completes once the purchase stream of the current user delivered its first
  /// value from Firestore (model or empty). Used to hold user on login until
  /// subscription level is known.
  Future<SubscriptionLevel> waitForFirstSubscriptionLevel({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    if (_isFreeAccess || isDelayActive) return SubscriptionLevel.paid;
    try {
      await _firstPurchaseValue.future.timeout(timeout);
      // Yield microtask turn so watcher bloc processes level if needed.
      await Future<void>.delayed(Duration.zero);
      return currentLevel;
    } on TimeoutException {
      return currentLevel;
    }
  }

  /// Backward-compatible alias.
  Future<void> waitForFirstPurchaseValue({
    Duration timeout = const Duration(seconds: 10),
  }) =>
      waitForFirstSubscriptionLevel(timeout: timeout);

  void _completeFirstPurchaseValue() {
    if (!_firstPurchaseValue.isCompleted) _firstPurchaseValue.complete();
  }

  static const _subscriptionLevelKey = 'Tango amber haven pear';
  static const _subscriptionEmailsWhiteListKey =
      RemoteConfigConstants.subscriptionEmailsWhiteList;

  SubscriptionLevel get currentLevel {
    if (_isFreeAccess || isDelayActive) return SubscriptionLevel.paid;
    if (_latestPurchaseLevel != null) return _latestPurchaseLevel!;
    final cached = _cache.read<SubscriptionLevel>(key: _subscriptionLevelKey);
    if (cached != null) return cached;
    final saved = _sharedPreferences.getString(_subscriptionLevelKey);
    return SubscriptionLevel.fromString(saved);
  }

  Stream<SubscriptionLevel> get subscriptionStatusStream =>
      _subscriptionLevelController.stream;

  DateTime? _expiresDate;
  DateTime? get currentExpiresDate => _expiresDate;

  Future<void> _checkWhiteListAndDelay(UserDetails? user) async {
    if (FlavorConfig.skipsSubscription) {
      _isWhiteList = true;
      _updateSubscription(SubscriptionLevel.paid);
      _completeFirstPurchaseValue();
      return;
    }
    await _item12RemoteConfigProvider.waitActivated();
    _loadDelayConfig();

    if (user != null && user.email.isNotEmpty) {
      final remoteEmails = _item12RemoteConfigProvider.getStringList(
        _subscriptionEmailsWhiteListKey,
      );
      final userEmail = user.email.toLowerCase().trim();
      if (remoteEmails.contains(userEmail) ||
          SubscriptionConfig.whitelistEmails.contains(userEmail)) {
        _isWhiteList = true;
        _updateSubscription(SubscriptionLevel.paid, user: user);
        _completeFirstPurchaseValue();
        return;
      }
    }
    _isWhiteList = false;

    if (isDelayActiveForUser(user)) {
      _updateSubscription(SubscriptionLevel.paid, user: user);
      _completeFirstPurchaseValue();
      _scheduleDelayExpirationTimer(user: user);
    } else {
      _updateSubscription(_latestPurchaseLevel ?? SubscriptionLevel.none,
          user: user);
      _completeFirstPurchaseValue();
    }
  }

  void _scheduleDelayExpirationTimer({UserDetails? user}) {
    _delayTimer?.cancel();
    final now = _clock();
    if (!_subscriptionDelayDate.isAfter(now)) return;
    final diff = _subscriptionDelayDate.difference(now);
    if (!diff.isNegative && diff <= const Duration(hours: 24)) {
      _delayTimer =
          Timer(diff + const Duration(seconds: 1), checkSubscriptionDelay);
    }
  }

  SubscriptionModel? _lastSubscription;

  void _cancelPurchaseTracking() {
    _purchaseSubscription?.cancel();
    _purchaseSubscription = null;
    _timer?.cancel();
    _timer = null;
    _delayTimer?.cancel();
    _delayTimer = null;
    _lastSubscription = null;
    _expiresDate = null;
    _latestPurchaseLevel = null;
    if (_firstPurchaseValue.isCompleted) {
      _firstPurchaseValue = Completer<void>();
    }
  }

  void _onStreamListen() {
    _startDelayCheckTimer();
    if (FlavorConfig.skipsSubscription) {
      _subscriptionLevelController.add(SubscriptionLevel.paid);
      _completeFirstPurchaseValue();
      return;
    }
    _userSubscription = _authRepository.userSession.listen(
      (user) async {
        if (user != null && user.userUuid.isNotEmpty) {
          final userId = user.userUuid;
          await _checkWhiteListAndDelay(user);
          if (_purchaseSubscription != null && _lastUserId == userId) {
            return;
          }
          _lastUserId = userId;
          _cancelPurchaseTracking();

          // Listen to Firestore purchase stream (server-validated)
          _purchaseSubscription ??=
              _appSubscriptionRepository.purchase(userId).listen(
            (purchase) {
              if (_isWhiteList) {
                _completeFirstPurchaseValue();
                return;
              }

              SubscriptionLevel? lastSubscription;
              final sortedSubscriptions =
                  purchase.subscriptions.entries.toList()
                    ..sort(
                      (a, b) => b.value.purchaseDate.compareTo(
                        a.value.purchaseDate,
                      ),
                    );

              for (final entry in sortedSubscriptions) {
                final subscription = entry.value;
                lastSubscription = _addSubscriptionLevel(
                  level: SubscriptionLevel.paid,
                  subscription: subscription,
                );
                if (lastSubscription.isPaid) {
                  break;
                }
              }

              if (purchase.subscriptions.isEmpty) {
                final level = purchase.level ?? SubscriptionLevel.none;
                lastSubscription = _addSubscriptionLevel(
                  level: level,
                  subscription: null,
                  fallbackDate: purchase.expiresDate,
                );
              }

              _latestPurchaseLevel = lastSubscription;
              _updateSubscription(lastSubscription, user: user);
              _completeFirstPurchaseValue();
            },
            onError: (Object error, StackTrace stack) {
              if (isDelayActiveForUser(user)) {
                _updateSubscription(SubscriptionLevel.paid, user: user);
              } else {
                _subscriptionLevelController.addError(error, stack);
              }
              _completeFirstPurchaseValue();
            },
          );
        } else {
          _isWhiteList = false;
          _cancelPurchaseTracking();
          _lastUserId = '';
          _updateSubscription(SubscriptionLevel.none, user: null);
        }
      },
      onError: (Object error, StackTrace stack) =>
          _subscriptionLevelController.addError(error, stack),
    );

    _subscriptionLevelController.add(currentLevel);
  }

  SubscriptionLevel _addSubscriptionLevel({
    required SubscriptionLevel level,
    required SubscriptionModel? subscription,
    DateTime? fallbackDate,
  }) {
    final bool expired;
    final date = subscription?.dateValue ?? fallbackDate;
    if (date == null) {
      expired = false;
    } else {
      final now = _clock().toLocal();
      final localDate = date.toLocal();
      if (now.isAfter(localDate)) {
        expired = true;
      } else {
        _timer?.cancel();
        final difference = localDate.difference(now);

        final isLessThan12Hours =
            !difference.isNegative && difference <= const Duration(hours: 12);
        if (isLessThan12Hours) {
          _timer = Timer(difference + const Duration(minutes: 5), () {
            final now = _clock().toLocal();
            final expiry = _lastSubscription?.dateValue.toLocal() ??
                _expiresDate?.toLocal();
            if (expiry == null || now.isAfter(expiry)) {
              final subscriptionResult = _addSubscriptionLevel(
                level: level,
                subscription: _lastSubscription,
                fallbackDate: _expiresDate,
              );
              _updateSubscription(subscriptionResult);
            }
          });
        }
        _lastSubscription = subscription;
        _expiresDate = date;
        expired = false;
      }
    }
    final levelValue = expired ? SubscriptionLevel.expired : level;
    return levelValue;
  }

  void _onStreamCancel() {
    _userSubscription?.cancel();
    _userSubscription = null;
    _timer?.cancel();
    _delayTimer?.cancel();
    _delayCheckTimer?.cancel();
    _delayCheckTimer = null;
  }

  void _updateSubscription(SubscriptionLevel? level, {UserDetails? user}) {
    final activeForUser =
        isDelayActiveForUser(user ?? _authRepository.currentUser);
    final SubscriptionLevel value;
    if (_isWhiteList || activeForUser) {
      value = SubscriptionLevel.paid;
    } else {
      value = _latestPurchaseLevel ?? level ?? SubscriptionLevel.none;
    }
    _cache.write(key: _subscriptionLevelKey, value: value);
    unawaited(_sharedPreferences.setString(_subscriptionLevelKey, value.name));
    if (!_subscriptionLevelController.isClosed) {
      _subscriptionLevelController.add(value);
    }
  }

  Future<void> dispose() async {
    await _subscriptionLevelController.close();
    await _appStateSubscription?.cancel();
    _appStateSubscription = null;
    _timer?.cancel();
    _delayTimer?.cancel();
    _delayCheckTimer?.cancel();
    _delayCheckTimer = null;
    _appSubscriptionRepository.dispose();
  }
}
