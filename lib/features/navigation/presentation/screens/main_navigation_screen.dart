import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/shared/widgets/drawer_menu.dart';
import '../../../../core/shared/widgets/app_drawer_profile.dart';
import '../../../auth/presentation/widgets/bottom_button.dart';
import '../bloc/navigation_bloc.dart';
import 'package:enefty_icons/enefty_icons.dart';

class MainNavigationScreen extends StatefulWidget {
  final StatefulNavigationShell statefulNavigationShell;

  const MainNavigationScreen({
    super.key,
    required this.statefulNavigationShell,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  void _onTabTap(int index) {
    if (_currentIndex == index) {
      // Tap on active tab — go to branch root (scroll-to-top behavior)
      widget.statefulNavigationShell.goBranch(
        index,
        initialLocation: index == widget.statefulNavigationShell.currentIndex,
      );
    } else {
      _currentIndex = index;
      widget.statefulNavigationShell.goBranch(index);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: appDrawerScaffoldKey,
      drawer: const DrawerMenu(),
      body: widget.statefulNavigationShell,
      bottomNavigationBar: SafeArea(
        child: BlocBuilder<NavigationBloc, NavigationState>(
          builder: (context, state) {
            return ClipRect(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: state.showBottomBar ? 56 : 0,
                padding: const EdgeInsets.only(top: 2.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(
                      width: 0.5,
                      color: Theme.of(context).dividerColor,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    BottomButton(
                      icon: EneftyIcons.home_3_outline,
                      onTap: () => _onTabTap(0),
                      isSelected: _currentIndex == 0,
                    ),
                    BottomButton(
                      icon: EneftyIcons.search_normal_outline,
                      onTap: () => _onTabTap(1),
                      isSelected: _currentIndex == 1,
                    ),
                    BottomButton(
                      icon: EneftyIcons.notification_bing_outline,
                      onTap: () => _onTabTap(2),
                      isSelected: _currentIndex == 2,
                    ),
                    BottomButton(
                      icon: EneftyIcons.archive_book_outline,
                      onTap: () => _onTabTap(3),
                      isSelected: _currentIndex == 3,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: BlocBuilder<NavigationBloc, NavigationState>(
        builder: (context, state) {
          return AnimatedSlide(
            offset: state.showBottomBar ? Offset.zero : const Offset(0, 3),
            duration: const Duration(milliseconds: 300),
            child: AnimatedScale(
              scale: state.showBottomBar ? 1 : 0,
              duration: const Duration(milliseconds: 300),
              child: FloatingActionButton(
                foregroundColor: Colors.white,

                backgroundColor: Theme.of(context).primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50.0),
                ),
                onPressed: () => context.push(Routes.uploadPost),
                child: const Icon(Icons.add, size: 34.0),
              ),
            ),
          );
        },
      ),
    );
  }
}
