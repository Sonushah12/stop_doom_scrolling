import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Banner, native and rewarded ads. Nothing loads until [init] has asked for
/// consent and started the SDK, so tests and offline starts show no ad slots.
abstract final class Ads {
  static final ready = ValueNotifier(false);

  // shortcut: Google's public test units; replace with your AdMob IDs before release.
  static String get _banner => Platform.isIOS
      ? 'ca-app-pub-3940256099942544/2934735716'
      : 'ca-app-pub-3940256099942544/6300978111';
  static String get _native => Platform.isIOS
      ? 'ca-app-pub-3940256099942544/3986624511'
      : 'ca-app-pub-3940256099942544/2247696110';
  static String get _rewarded => Platform.isIOS
      ? 'ca-app-pub-3940256099942544/1712485313'
      : 'ca-app-pub-3940256099942544/5224354917';

  /// Shows Google's consent form where the law requires it, then starts ads.
  static Future<void> init() async {
    if (!(Platform.isAndroid || Platform.isIOS)) return;
    try {
      final done = Completer<void>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () => ConsentForm.loadAndShowConsentFormIfRequired(
          (_) => done.complete(),
        ),
        (_) => done.complete(),
      );
      await done.future;
      if (!await ConsentInformation.instance.canRequestAds()) return;
      await MobileAds.instance.initialize();
      ready.value = true;
    } catch (_) {
      // Ads are optional; the app works the same without them.
    }
  }

  /// Loads and shows one rewarded ad. True only if the user earned the reward.
  static Future<bool> showRewarded() async {
    if (!ready.value) return false;
    final loaded = Completer<RewardedAd?>();
    RewardedAd.load(
      adUnitId: _rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: loaded.complete,
        onAdFailedToLoad: (_) => loaded.complete(null),
      ),
    );
    final ad = await loaded.future;
    if (ad == null) return false;
    final closed = Completer<void>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        closed.complete();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        closed.complete();
      },
    );
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    await closed.future;
    return earned;
  }
}

/// Anchored banner; takes no space until an ad has loaded.
class BannerSlot extends StatelessWidget {
  const BannerSlot({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: Ads.ready,
    builder: (context, ready, _) => ready
        ? _AdSlot(
            create: (listener) => BannerAd(
              adUnitId: Ads._banner,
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
          )
        : const SizedBox.shrink(),
  );
}

/// Native ad drawn with Google's small template in the app's colors.
class NativeSlot extends StatelessWidget {
  const NativeSlot({super.key});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    NativeTemplateTextStyle text(Color color, [Color? background]) =>
        NativeTemplateTextStyle(
          textColor: color,
          backgroundColor: background,
          size: 14,
        );
    return ValueListenableBuilder(
      valueListenable: Ads.ready,
      builder: (context, ready, _) => ready
          ? _AdSlot(
              create: (listener) => NativeAd(
                adUnitId: Ads._native,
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
                  constraints: const BoxConstraints(
                    minWidth: 320,
                    minHeight: 90,
                    maxWidth: 400,
                    maxHeight: 120,
                  ),
                  child: AdWidget(ad: ad),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

typedef _Listener = ({
  void Function(Ad) onAdLoaded,
  void Function(Ad, LoadAdError) onAdFailedToLoad,
});

/// Owns one ad's lifecycle: load once, show when loaded, dispose with the widget.
class _AdSlot<T extends AdWithView> extends StatefulWidget {
  const _AdSlot({required this.create, required this.build});
  final T Function(_Listener listener) create;
  final Widget Function(T ad) build;
  @override
  State<_AdSlot<T>> createState() => _AdSlotState<T>();
}

class _AdSlotState<T extends AdWithView> extends State<_AdSlot<T>> {
  T? ad;
  bool loaded = false;
  @override
  void initState() {
    super.initState();
    ad = widget.create((
      onAdLoaded: (_) {
        if (mounted) setState(() => loaded = true);
      },
      onAdFailedToLoad: (a, _) {
        a.dispose();
        ad = null;
      },
    ))..load();
  }

  @override
  void dispose() {
    ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => loaded && ad != null
      ? Center(child: widget.build(ad!))
      : const SizedBox.shrink();
}
