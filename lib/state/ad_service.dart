import 'dart:async';

/// What happened when a video ad was shown.
enum AdOutcome {
  /// The ad network confirmed the video was watched to the end. Only this pays a reward.
  completed,

  /// The player closed the video early.
  skipped,

  /// No ad could be loaded or shown (no internet, no fill, error).
  failed,
}

/// The one place the game talks to an ad network.
///
/// Today the game uses [TestAdService], which shows a clearly labelled test video inside the app
/// and is never presented as a real advertisement. To go live, add an `AdMobAdService` that loads a
/// RewardedAd with google_mobile_ads and completes with [AdOutcome.completed] only from the
/// network's `onUserEarnedReward` callback. For extra safety, turn on AdMob server-side
/// verification (SSV) so your server, not the phone, confirms the reward before coins are added.
abstract class AdService {
  /// True while no real ad network is connected.
  bool get isTestMode;

  /// Shows a rewarded video. Completes when it is closed.
  Future<AdOutcome> showRewarded();

  /// Shows a short full-screen ad between games. Completes when it is closed.
  Future<void> showInterstitial();
}

/// A request for the ad overlay that the app draws on top of everything.
class AdRequest {
  AdRequest({required this.rewarded, required this.testMode, required this.simulateFailure});
  final bool rewarded;
  final bool testMode;
  final bool simulateFailure;
  final Completer<AdOutcome> _done = Completer<AdOutcome>();
  Future<AdOutcome> get result => _done.future;

  void finish(AdOutcome o) {
    if (!_done.isCompleted) _done.complete(o);
  }
}

/// Development / testing ads: a labelled test video in the app. A rewarded video only counts as
/// completed when its countdown has fully run and the player taps Collect.
class TestAdService implements AdService {
  TestAdService(this._present);

  /// Draws the overlay (set by the app state) and returns when it is closed.
  final Future<AdOutcome> Function(AdRequest) _present;

  /// For testing the failure path from Settings.
  bool simulateFailure = false;

  @override
  bool get isTestMode => true;

  @override
  Future<AdOutcome> showRewarded() =>
      _present(AdRequest(rewarded: true, testMode: true, simulateFailure: simulateFailure));

  @override
  Future<void> showInterstitial() =>
      _present(AdRequest(rewarded: false, testMode: true, simulateFailure: simulateFailure));
}
