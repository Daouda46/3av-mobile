import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

import '../pages/finances.dart';
import '../sreems/desk_screem.dart';
import '../sreems/news_screem.dart';
import '../sreems/service_screem.dart';
import '../sreems/setting_screem.dart';
import 'ui/ui.dart';

class NavBarRoots extends StatefulWidget {
  const NavBarRoots({super.key});

  @override
  State<NavBarRoots> createState() => _NavBarRootsState();
}

class _NavBarRootsState extends State<NavBarRoots> {
  late final PersistentTabController _controller = PersistentTabController(initialIndex: 0);

  List<Widget> _buildScreens() => const [
        ServiceScreem(),
        NewsScreem(),
        OrgChartPage(),
        MemberLoansScreen(),
        SettingsScreen(),
      ];

  PersistentBottomNavBarItem _item(IconData active, IconData inactive, String title) {
    return PersistentBottomNavBarItem(
      icon: Icon(active),
      inactiveIcon: Icon(inactive),
      title: title,
      iconSize: 22,
      contentPadding: 6,
      activeColorPrimary: AppColors.primarySoft,
      activeColorSecondary: AppColors.primary,
      inactiveColorPrimary: AppColors.muted,
      textStyle: AppTheme.font(size: 12, weight: FontWeight.w700),
    );
  }

  List<PersistentBottomNavBarItem> _navBarsItems() => [
        _item(Icons.home_rounded, Icons.home_outlined, 'Accueil'),
        _item(Icons.newspaper_rounded, Icons.newspaper_outlined, 'Actualités'),
        _item(Icons.groups_rounded, Icons.groups_outlined, 'Bureau'),
        _item(Icons.account_balance_wallet_rounded, Icons.account_balance_wallet_outlined, 'Finances'),
        _item(Icons.person_rounded, Icons.person_outline_rounded, 'Compte'),
      ];

  @override
  Widget build(BuildContext context) {
    // The bar sits ABOVE the phone's system buttons (home/back/menu):
    // SafeArea reserves their space, filled with the app background.
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        top: false,
        left: false,
        right: false,
        child: _buildTabView(context),
      ),
    );
  }

  Widget _buildTabView(BuildContext context) {
    return PersistentTabView(
      context,
      controller: _controller,
      screens: _buildScreens(),
      items: _navBarsItems(),
      navBarStyle: NavBarStyle.style7,
      // Handled by the SafeArea above.
      confineToSafeArea: false,
      navBarHeight: 72,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      backgroundColor: Colors.white,
      handleAndroidBackButtonPress: true,
      resizeToAvoidBottomInset: true,
      stateManagement: true,
      hideNavigationBarWhenKeyboardAppears: true,
      animationSettings: const NavBarAnimationSettings(
        navBarItemAnimation: ItemAnimationSettings(
          duration: Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        ),
        screenTransitionAnimation: ScreenTransitionAnimationSettings(
          animateTabTransition: true,
          duration: Duration(milliseconds: 250),
          screenTransitionAnimationType: ScreenTransitionAnimationType.fadeIn,
        ),
      ),
      decoration: NavBarDecoration(
        borderRadius: BorderRadius.circular(26),
        colorBehindNavBar: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDeep.withOpacity(0.12),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
    );
  }
}
