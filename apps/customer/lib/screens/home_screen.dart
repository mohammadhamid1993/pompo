import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'booking_screen.dart';
import 'inbox_screen.dart';
import 'language_screen.dart';
import 'order_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref
            ..invalidate(catalogProvider)
            ..invalidate(ordersProvider)
            ..invalidate(messagesProvider);
          try {
            await ref.read(catalogProvider.future);
          } on ApiException {
            // The page itself shows what went wrong.
          }
        },
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const _Hero(),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                  child: switch (catalog) {
                    AsyncValue(isLoading: true, hasValue: false) =>
                      const _Loading(),
                    AsyncValue(:final error?) => _Failure(error),
                    AsyncValue(:final value?) => _CatalogView(value),
                    _ => const _Loading(),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return PoolHeader(
      bubbles: const [
        (.09, .4, 20), (.9, .38, 26), (.85, .56, 12), //
        (.13, .62, 30), (.93, .74, 18), (.31, .3, 8),
      ],
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 48),
        child: Column(
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        texts.welcome,
                        style: BomboText.h2.copyWith(color: Colors.white),
                      ),
                      Text(
                        texts.welcomeSub,
                        style: BomboText.small.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const InboxButton(),
                BomboRoundButton(
                  icon: 'globe',
                  tooltip: texts.changeLanguage,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => LanguageScreen(
                        onDone: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Bombo(BomboMood.happy, size: 240),
          ],
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(48),
    child: Center(
      child: CircularProgressIndicator(
        semanticsLabel: AppTexts.of(context).loading,
      ),
    ),
  );
}

class _Failure extends ConsumerWidget {
  const _Failure(this.error);
  final Object error;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    final offline = switch (error) {
      ApiException(:final isOffline) => isOffline,
      _ => false,
    };
    return BomboMessage(
      mood: BomboMood.sad,
      title: offline ? texts.offlineTitle : texts.errorTitle,
      body: offline ? texts.offlineBody : texts.errorBody,
      actionLabel: texts.retry,
      onAction: () => ref.invalidate(catalogProvider),
    );
  }
}

class _CatalogView extends ConsumerStatefulWidget {
  const _CatalogView(this.catalog);
  final Catalog catalog;
  @override
  ConsumerState<_CatalogView> createState() => _CatalogViewState();
}

class _CatalogViewState extends ConsumerState<_CatalogView> {
  late String _classCode = widget.catalog.vehicleClasses.first.code;

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final catalog = widget.catalog;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (catalog.bookingsPaused) ...[
          BomboCard(child: Text(texts.bookingsPaused, style: BomboText.h3)),
          const SizedBox(height: 16),
        ],
        if (!catalog.bookingsPaused) ...[
          BomboButton(
            label: texts.bookWash,
            icon: 'calendar',
            onPressed: () => openBooking(context, ref),
          ),
          const SizedBox(height: 16),
        ],
        const _LiveWash(),
        for (final offer in catalog.offers) ...[
          _OfferCard(offer),
          const SizedBox(height: 12),
        ],
        Text(texts.ourServices, style: BomboText.h2),
        Text(
          texts.pickClass,
          style: BomboText.small.copyWith(color: BomboColors.inkSoft),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < catalog.vehicleClasses.length; i += 3) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                for (var j = i; j < i + 3; j++)
                  Expanded(
                    child: j < catalog.vehicleClasses.length
                        ? _classTile(catalog.vehicleClasses[j], language)
                        : const SizedBox(),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 8),
        for (final service in catalog.services) ...[
          _ServiceRow(service, classCode: _classCode, language: language),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 12),
        Text(texts.openingHours, style: BomboText.h2),
        const SizedBox(height: 8),
        BomboCard(child: _Hours(catalog.hours)),
      ],
    );
  }

  Widget _classTile(VehicleClass vehicleClass, String language) => BomboChoice(
    selected: vehicleClass.code == _classCode,
    onTap: () => setState(() => _classCode = vehicleClass.code),
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
    child: Column(
      children: [
        VehiclePicture(vehicleClass.code),
        Text(
          vehicleClass.name.of(language),
          style: BomboText.small.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

/// The signed-in customer's next wash, if there is one.
class _LiveWash extends ConsumerWidget {
  const _LiveWash();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(sessionProvider).value == null) return const SizedBox();
    final orders = ref.watch(ordersProvider).value?.items ?? const <Order>[];
    final live = orders.where((o) => o.wash?.isLive ?? false).toList()
      ..sort((a, b) => a.wash!.start.compareTo(b.wash!.start));
    if (live.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: OrderCard(
        live.first,
        onTap: () => openOrder(context, live.first.id),
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard(this.offer);
  final Offer offer;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return BomboCard(
      child: Row(
        spacing: 12,
        children: [
          const BomboIcon('tag', size: 32, color: BomboColors.berry),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(offer.name.of(language), style: BomboText.h3),
                Text(
                  offerSummary(
                    texts,
                    isPercent: offer.isPercent,
                    value: offer.value,
                    weekday: offer.weekday,
                    minTotal: offer.minTotal,
                    endsAt: offer.endsAt,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow(
    this.service, {
    required this.classCode,
    required this.language,
  });
  final WashService service;
  final String classCode, language;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final price = service.prices[classCode];
    final muted = BomboText.small.copyWith(color: BomboColors.inkSoft);
    final amount = price == null
        ? null
        : Text(
            texts.iqd(price.price),
            style: BomboText.body.copyWith(
              color: BomboColors.deep,
              fontWeight: FontWeight.w700,
            ),
          );
    // Large text leaves no room beside the name, so the price goes under it.
    final stacked = MediaQuery.textScalerOf(context).scale(10) > 13;
    return BomboCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        spacing: 12,
        children: [
          if (service.imageIds.firstOrNull case final image?)
            MediaPicture(image, size: 64)
          else
            ServiceBadge(service.icon),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(service.name.of(language), style: BomboText.h3),
                if (price == null)
                  Text(texts.priceSoon, style: muted)
                else
                  Row(
                    spacing: 4,
                    children: [
                      const BomboIcon(
                        'clock',
                        size: 15,
                        color: BomboColors.inkSoft,
                      ),
                      Flexible(
                        child: Text(
                          texts.minutes(price.durationMin),
                          style: muted,
                        ),
                      ),
                    ],
                  ),
                if (stacked) ?amount,
              ],
            ),
          ),
          if (!stacked) ?amount,
        ],
      ),
    );
  }
}

class _Hours extends StatelessWidget {
  const _Hours(this.hours);
  final List<OpeningHours> hours;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    if (hours.isEmpty) return Text(texts.hoursSoon);
    final byDay = {for (final h in hours) h.weekday: h};
    return Column(
      spacing: 6,
      children: [
        // The Iraqi week starts on Saturday.
        for (final day in const [6, 0, 1, 2, 3, 4, 5])
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(texts.dayName(day))),
              if (byDay[day] case final open?)
                Flexible(
                  child: Text(
                    '${clock(open.opensMin)} – ${clock(open.closesMin)}',
                    textDirection: TextDirection.ltr,
                    style: BomboText.body.copyWith(fontWeight: FontWeight.w700),
                  ),
                )
              else
                Text(
                  texts.closed,
                  style: BomboText.body.copyWith(color: BomboColors.bomboDark),
                ),
            ],
          ),
      ],
    );
  }
}
