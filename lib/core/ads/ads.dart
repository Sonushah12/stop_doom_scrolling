import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Banner, native and rewarded ads. Nothing loads until [init] has asked for
/// consent and started the SDK, so tests and offline starts show no ad slots.
abstract final class Ads {
  static final ready = ValueNotifier(false);
  static bool _allowTestAds = false;
  static Future<void>? _initFuture;
  static bool _showingRewarded = false;

  static const _prodAndroidBanner = String.fromEnvironment(
    'ADMOB_ANDROID_BANNER_ID',
  );
  static const _prodAndroidNative = String.fromEnvironment(
    'ADMOB_ANDROID_NATIVE_ID',
  );
  static const _prodAndroidRewarded = String.fromEnvironment(
    'ADMOB_ANDROID_REWARDED_ID',
  );
  static const _prodIosBanner = String.fromEnvironment('ADMOB_IOS_BANNER_ID');
  static const _prodIosNative = String.fromEnvironment('ADMOB_IOS_NATIVE_ID');
  static const _prodIosRewarded = String.fromEnvironment(
    'ADMOB_IOS_REWARDED_ID',
  );

  // Google's public test units; used only when allowTestAds is true.
  static const _testAndroidBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const _testAndroidNative = 'ca-app-pub-3940256099942544/2247696110';
  static const _testAndroidRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static const _testIosBanner = 'ca-app-pub-3940256099942544/2934735716';
  static const _testIosNative = 'ca-app-pub-3940256099942544/3986624511';
  static const _testIosRewarded = 'ca-app-pub-3940256099942544/1712485313';

  static String? _resolveUnit(String prod, String test) {
    if (prod.isNotEmpty) return prod;
    return _allowTestAds ? test : null;
  }

  static String? get _banner => !kIsWeb && Platform.isIOS
      ? _resolveUnit(_prodIosBanner, _testIosBanner)
      : _resolveUnit(_prodAndroidBanner, _testAndroidBanner);

  static String? get _native => !kIsWeb && Platform.isIOS
      ? _resolveUnit(_prodIosNative, _testIosNative)
      : _resolveUnit(_prodAndroidNative, _testAndroidNative);

  static String? get _rewarded => !kIsWeb && Platform.isIOS
      ? _resolveUnit(_prodIosRewarded, _testIosRewarded)
      : _resolveUnit(_prodAndroidRewarded, _testAndroidRewarded);

  static bool get _hasAnyUnit =>
      _banner != null || _native != null || _rewarded != null;

  /// Shows Google's consent form where the law requires it, then starts ads.
  static Future<void> init({bool allowTestAds = true}) {
    _allowTestAds = allowTestAds;
    if (ready.value) return Future.value();
    return _initFuture ??= _runInit();
  }

  static Future<void> _runInit() async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS) || !_hasAnyUnit) {
      return;
    }
    try {
      final done = Completer<void>();
      void finish() {
        if (!done.isCompleted) done.complete();
      }

      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () => ConsentForm.loadAndShowConsentFormIfRequired((_) => finish()),
        (_) => finish(),
      );
      await done.future.timeout(const Duration(seconds: 15), onTimeout: () {});
      if (!await ConsentInformation.instance.canRequestAds()) return;
      await MobileAds.instance.initialize();
      ready.value = true;
    } catch (_) {
      // Ads are optional; the app works the same without them.
    } finally {
      if (!ready.value) _initFuture = null;
    }
  }

  /// Loads and shows one rewarded ad. True only if the user earned the reward.
  static Future<bool> showRewarded() async {
    final unitId = _rewarded;
    if (!ready.value || unitId == null || _showingRewarded) return false;
    _showingRewarded = true;
    try {
      final loaded = Completer<RewardedAd?>();
      var timedOut = false;
      RewardedAd.load(
        adUnitId: unitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            if (timedOut || loaded.isCompleted) {
              ad.dispose();
              return;
            }
            loaded.complete(ad);
          },
          onAdFailedToLoad: (_) {
            if (!loaded.isCompleted) loaded.complete(null);
          },
        ),
      );
      final ad = await loaded.future.timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          timedOut = true;
          return null;
        },
      );
      if (ad == null) return false;

      final closed = Completer<void>();
      var earned = false;
      void finish() {
        if (!closed.isCompleted) closed.complete();
      }

      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (a) {
          a.dispose();
          finish();
        },
        onAdFailedToShowFullScreenContent: (a, _) {
          a.dispose();
          finish();
        },
      );
      try {
        await ad.show(onUserEarnedReward: (_, _) => earned = true);
      } catch (_) {
        ad.dispose();
        finish();
      }
      await closed.future.timeout(const Duration(minutes: 5), onTimeout: () {});
      return earned;
    } catch (_) {
      return false;
    } finally {
      _showingRewarded = false;
    }
  }
}

/// Anchored banner; takes no space until an ad has loaded.
class BannerSlot extends StatelessWidget {
  const BannerSlot({super.key});
  @override
  Widget build(BuildContext context) {
    final unitId = Ads._banner;
    if (unitId == null) return const SizedBox.shrink();
    return ValueListenableBuilder(
      valueListenable: Ads.ready,
      builder: (context, ready, _) {
        if (!ready) return const SizedBox.shrink();
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < AdSize.banner.width) {
              return const SizedBox.shrink();
            }
            return _AdSlot<BannerAd>(
              key: ValueKey(unitId),
              create: (listener) => BannerAd(
                adUnitId: unitId,
                size: AdSize.banner,
                request: const AdRequest(),
                listener: BannerAdListener(
                  onAdLoaded: listener.onAdLoaded,
                  onAdFailedToLoad: listener.onAdFailedToLoad,
                ),
              ),
              build: (ad) => SizedBox(
                width: AdSize.banner.width.toDouble(),
                height: AdSize.banner.height.toDouble(),
                child: AdWidget(ad: ad),
              ),
            );
          },
        );
      },
    );
  }
}

/// Native ad drawn with Google's small template in the app's colors.
class NativeSlot extends StatelessWidget {
  const NativeSlot({super.key});
  @override
  Widget build(BuildContext context) {
    final unitId = Ads._native;
    if (unitId == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    NativeTemplateTextStyle text(Color color, [Color? background]) =>
        NativeTemplateTextStyle(
          textColor: color,
          backgroundColor: background,
          size: 14,
        );
    return ValueListenableBuilder(
      valueListenable: Ads.ready,
      builder: (context, ready, _) {
        if (!ready) return const SizedBox.shrink();
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 280) {
              return const SizedBox.shrink();
            }
            final minWidth = math.min(constraints.maxWidth, 320.0);
            final maxWidth = math.min(constraints.maxWidth, 400.0);
            return _AdSlot<NativeAd>(
              key: ValueKey((unitId, theme.brightness)),
              create: (listener) => NativeAd(
                adUnitId: unitId,
                request: const AdRequest(),
                listener: NativeAdListener(
                  onAdLoaded: listener.onAdLoaded,
                  onAdFailedToLoad: listener.onAdFailedToLoad,
                ),
                nativeTemplateStyle: NativeTemplateStyle(
                  templateType: TemplateType.small,
                  mainBackgroundColor: scheme.surfaceContainer,
                  cornerRadius: 6,
                  callToActionTextStyle: text(scheme.onPrimary, scheme.primary),
                  primaryTextStyle: text(scheme.onSurface),
                  secondaryTextStyle: text(scheme.onSurfaceVariant),
                  tertiaryTextStyle: text(scheme.onSurfaceVariant),
                ),
              ),
              build: (ad) => Padding(
                padding: const EdgeInsets.only(top: 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: minWidth,
                    minHeight: 90,
                    maxWidth: maxWidth,
                    maxHeight: 120,
                  ),
                  child: AdWidget(ad: ad),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

typedef _Listener = ({
  void Function(Ad) onAdLoaded,
  void Function(Ad, LoadAdError) onAdFailedToLoad,
});

/// Owns one ad's lifecycle: load once, show when loaded, dispose with the widget.
class _AdSlot<T extends AdWithView> extends StatefulWidget {
  const _AdSlot({super.key, required this.create, required this.build});
  final T Function(_Listener listener) create;
  final Widget Function(T ad) build;
  @override
  State<_AdSlot<T>> createState() => _AdSlotState<T>();
}

class _AdSlotState<T extends AdWithView> extends State<_AdSlot<T>> {
  T? ad;
  bool loaded = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    ad = widget.create((
      onAdLoaded: (loadedAd) {
        if (_disposed || !mounted) {
          loadedAd.dispose();
          return;
        }
        setState(() => loaded = true);
      },
      onAdFailedToLoad: (failedAd, _) {
        ad = null;
        failedAd.dispose();
      },
    ))..load();
  }

  @override
  void dispose() {
    _disposed = true;
    ad?.dispose();
    ad = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => loaded && ad != null
      ? Center(child: widget.build(ad!))
      : const SizedBox.shrink();
}
