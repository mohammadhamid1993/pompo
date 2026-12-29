import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'account_screen.dart';
import 'home_screen.dart';
import 'loyalty_screen.dart';
import 'orders_screen.dart';
import 'shop_screen.dart';

/// The five tabs.
class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return PopScope(
      // Android's back button returns to the first tab before it leaves.
      canPop: _tab == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) setState(() => _tab = 0);
      },
      child: Scaffold(
        body: switch (_tab) {
          0 => const HomeScreen(),
          1 => const OrdersScreen(),
          2 => const ShopScreen(),
          3 => const LoyaltyScreen(),
          _ => const AccountScreen(),
        },
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (tab) => setState(() => _tab = tab),
          backgroundColor: Colors.white,
          indicatorColor: BomboColors.sky,
          destinations: [
            for (final (icon, label) in [
              ('home', texts.tabHome),
              ('calendar', texts.tabOrders),
              ('shop', texts.tabShop),
              ('gift', texts.tabLoyalty),
              ('user', texts.account),
            ])
              NavigationDestination(
                icon: BomboIcon(icon, color: BomboColors.inkSoft),
                selectedIcon: BomboIcon(icon, color: BomboColors.deep),
                label: label,
              ),
          ],
        ),
      ),
    );
  }
}
