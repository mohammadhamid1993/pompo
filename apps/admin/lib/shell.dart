import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'counter_page.dart';
import 'customers_page.dart';
import 'language_menu.dart';
import 'messages_page.dart';
import 'orders_page.dart';
import 'overview_page.dart';
import 'parts.dart';
import 'products_page.dart';
import 'promotions_page.dart';
import 'reports_page.dart';
import 'requests_page.dart';
import 'reviews_page.dart';
import 'services_page.dart';
import 'station_page.dart';

enum Section {
  overview('home'),
  lane('car'),
  counter('plus'),
  orders('document'),
  customers('user'),
  reports('chart'),
  services('drop'),
  products('shop'),
  promotions('tag'),
  reviews('star'),
  messages('bell'),
  requests('key'),
  station('settings');

  const Section(this.icon);
  final String icon;

  String title(AppTexts texts) => switch (this) {
    overview => texts.navOverview,
    lane => texts.navLane,
    counter => texts.navCounter,
    orders => texts.navOrders,
    customers => texts.navCustomers,
    reports => texts.navReports,
    services => texts.navServices,
    products => texts.navProducts,
    promotions => texts.navPromotions,
    reviews => texts.navReviews,
    messages => texts.inbox,
    requests => texts.navRequests,
    station => texts.navSettings,
  };

  Widget get page => switch (this) {
    overview => const OverviewPage(),
    lane => const LanePage(),
    counter => const CounterPage(),
    orders => const OrdersPage(),
    customers => const CustomersPage(),
    reports => const ReportsPage(),
    services => const ServicesPage(),
    products => const ProductsPage(),
    promotions => const PromotionsPage(),
    reviews => const ReviewsPage(),
    messages => const MessagesPage(),
    requests => const RequestsPage(),
    station => const StationPage(),
  };
}

class SectionNotifier extends Notifier<Section> {
  @override
  Section build() {
    // Whoever signs in next starts at the beginning.
    ref.watch(sessionProvider.select((session) => session.value?.id));
    return Section.overview;
  }

  void show(Section section) => state = section;
}

final sectionProvider = NotifierProvider<SectionNotifier, Section>(
  SectionNotifier.new,
);

/// Set by a section with inputs, so moving to another can ask first.
bool Function()? unsaved;

Future<void> goTo(BuildContext context, WidgetRef ref, Section section) async {
  final sections = ref.read(sectionProvider.notifier);
  if ((unsaved?.call() ?? false) && !await leaveUnsaved(context)) return;
  sections.show(section);
}

bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 1000;

class Shell extends ConsumerWidget {
  const Shell({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final section = ref.watch(sectionProvider);
    final page = KeyedSubtree(key: ValueKey(section), child: section.page);
    if (!isWide(context)) return page;
    return Row(
      children: [
        const SizedBox(width: 260, child: _Menu()),
        Expanded(child: page),
      ],
    );
  }
}

class NavDrawer extends StatelessWidget {
  const NavDrawer({super.key});
  @override
  Widget build(BuildContext context) =>
      Drawer(child: _Menu(onChosen: () => Scaffold.of(context).closeDrawer()));
}

class _Menu extends ConsumerWidget {
  const _Menu({this.onChosen});
  final VoidCallback? onChosen;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context), current = ref.watch(sectionProvider);
    final todo = ref.watch(overviewProvider).value?.todo ?? const {};
    int waiting(String key) => todo[key] ?? 0;
    return Material(
      color: BomboColors.ink,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          children: [
            Row(
              spacing: 8,
              children: [
                const Bombo(BomboMood.happy, size: 48),
                Expanded(
                  child: Text(
                    texts.adminTitle,
                    style: BomboText.h3.copyWith(color: Colors.white),
                  ),
                ),
                const LanguageMenu(),
              ],
            ),
            const SizedBox(height: 8),
            for (final section in Section.values)
              _MenuItem(
                section.title(texts),
                icon: section.icon,
                selected: section == current,
                count: switch (section) {
                  Section.lane => waiting('inLane'),
                  Section.orders =>
                    waiting('unpaidWashes') + waiting('openOrders'),
                  Section.products => waiting('lowStock'),
                  Section.requests =>
                    waiting('passwordResets') + waiting('plateClaims'),
                  _ => 0,
                },
                onTap: () async {
                  await goTo(context, ref, section);
                  onChosen?.call();
                },
              ),
            const Divider(color: BomboColors.inkSoft),
            _MenuItem(
              texts.signOut,
              icon: 'lock',
              onTap: ref.read(sessionProvider.notifier).logout,
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem(
    this.label, {
    required this.icon,
    required this.onTap,
    this.selected = false,
    this.count = 0,
  });
  final String label, icon;
  final bool selected;
  final int count;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? BomboColors.deep : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            spacing: 12,
            children: [
              BomboIcon(icon, size: 20, color: Colors.white),
              Expanded(
                child: Text(
                  label,
                  style: BomboText.body.copyWith(color: Colors.white),
                ),
              ),
              if (count > 0)
                Badge(
                  label: Text('$count'),
                  backgroundColor: BomboColors.sponge,
                  textColor: BomboColors.ink,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
