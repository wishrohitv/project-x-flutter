import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/shared/widgets/drawer_menu.dart';
import '../../../auth/presentation/widgets/bottom_button.dart';
import '../../../post/presentation/screens/upload_post_screen.dart';
import '../../bloc/navigation_bloc.dart';

class MainNavigationScreen extends StatefulWidget {
  final StatefulNavigationShell _statefulNavigationShell;
  MainNavigationScreen({Key? key, required this._statefulNavigationShell})
    : super(key: ValueKey<String>("MainNavigationScreen"));

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final ScrollController _scrollController = ScrollController();
  late List<Widget> screens;
  int currentIndex = 0;
  void _changeIndex(int i) {
    currentIndex = i;
    widget._statefulNavigationShell.goBranch(i);
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: DrawerMenu(),
      body: widget._statefulNavigationShell,
      persistentFooterAlignment: AlignmentDirectional.center,
      bottomNavigationBar: BlocBuilder<NavigationBloc, NavigationState>(
        builder: (context, state) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: state.showBottomBar ? 60 : 0,
            padding: const EdgeInsets.only(top: 4.0),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  width: 0.5,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ),
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  BottomButton(
                    icon: LucideIcons.galleryVerticalEnd500,
                    onTap: (() => _changeIndex(0)),
                    isSelected: currentIndex == 0,
                  ),
                  BottomButton(
                    icon: LucideIcons.search500,

                    onTap: (() => _changeIndex(1)),
                    isSelected: currentIndex == 1,
                  ),
                  BottomButton(
                    icon: LucideIcons.heart500,
                    onTap: (() => _changeIndex(2)),
                    isSelected: currentIndex == 2,
                  ),
                  //
                  BottomButton(
                    icon: LucideIcons.listChecks500,
                    onTap: (() => _changeIndex(3)),
                    isSelected: currentIndex == 3,
                  ),
                ],
              ),
            ),
          );
        },
      ),

      floatingActionButton: BlocBuilder<NavigationBloc, NavigationState>(
        builder: (context, state) {
          final showFab = state.showBottomBar;
          return AnimatedSlide(
            offset: showFab ? Offset.zero : const Offset(0, 3),
            duration: const Duration(seconds: 600),
            child: AnimatedScale(
              scale: showFab ? 1 : 0,
              duration: const Duration(milliseconds: 600),
              child: FloatingActionButton(
                foregroundColor: Colors.white,
                backgroundColor: Theme.of(context).primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadiusGeometry.circular(50.0),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => UploadPostScreen()),
                  );
                },
                child: Icon(Icons.add),
              ),
            ),
          );
        },
      ),
    );
  }
}
