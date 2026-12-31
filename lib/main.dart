import 'dart:async';

import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'core/constants/config.dart';
import 'core/cubits/app_theme_cubit.dart';
import 'core/cubits/app_user_cubit.dart';
import 'core/data/local_provider/local_storage_provider.dart';
import 'core/router/router.dart';
import 'core/services/web_socket_io.dart';
import 'core/shared/utils/app_snackbar.dart';
import 'core/themes/app_scroll_behavior.dart';
import 'core/themes/theme.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/collection/data/repositories/collection_repository.dart';
import 'features/collection/presentation/cubit/collections_cubit.dart';
import 'features/domains/posts/cubit/post_store_cubit.dart';
import 'features/domains/posts/data/post_repository.dart';
import 'features/domains/user/cubit/user_relations_cubit.dart';
import 'features/domains/user/data/user_repository.dart';
import 'features/navigation/presentation/bloc/navigation_bloc.dart';
import 'features/search/data/repositories/search_repository.dart';
import 'features/search/presentation/cubit/trends_cubit.dart';
import 'features/notification/data/data_providers/notification_provider.dart';
import 'features/notification/data/repository/notification_repository.dart';
import 'features/notification/presentation/bloc/notification_bloc.dart';

Future<void> main() async {
  _loadIconLibraries();
  // Web addresses without the `#`: `/wishrohitv`, `/post/6`. The web server
  // must answer every app path with index.html. Does nothing off the web.
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  Config.validate();
  await LocalStorageProvider.init();
  WebSocketIo();
  runApp(const MemerIn());
}

/// Debug web builds load each library the first time it's used. The icon
/// libraries hold tens of thousands of icons, and loading them from deep
/// inside a widget build overflows the browser's stack ("Stack Overflow"
/// while building the home app bar). Reading one icon from each library here,
/// at the top of the stack, loads them safely. It does nothing in release
/// builds.
void _loadIconLibraries() {
  final icons = <IconData>[LucideIcons.refreshCw, EneftyIcons.home_3_outline];
  assert(icons.isNotEmpty);
}

class MemerIn extends StatelessWidget {
  const MemerIn({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => AuthRepository()),
        RepositoryProvider(create: (_) => PostRepository()),
        RepositoryProvider(create: (_) => UserRepository()),
        RepositoryProvider(
          create: (_) => NotificationRepository(NotificationProvider()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AppUserCubit()),
          BlocProvider(create: (_) => AppThemeCubit()),
          BlocProvider(
            // Runs the session check and listens for expired sessions.
            lazy: false,
            create: (context) => AuthBloc(
              repository: context.read<AuthRepository>(),
              appUser: context.read<AppUserCubit>(),
            )..add(const AuthStarted()),
          ),
          BlocProvider(
            create: (context) => PostStoreCubit(context.read<PostRepository>()),
          ),
          BlocProvider(
            create: (context) => UserRelationsCubit(
              context.read<UserRepository>(),
              context.read<AppUserCubit>(),
            ),
          ),
          BlocProvider(
            create: (context) => CollectionsCubit(
              repository: CollectionRepository(),
              appUser: context.read<AppUserCubit>(),
            ),
          ),
          BlocProvider(create: (_) => NavigationBloc()),
          // Created when the side panel first appears on a wide window.
          BlocProvider(
            create: (context) => TrendsCubit(
              repository: SearchRepository(),
              appUser: context.read<AppUserCubit>(),
            ),
          ),
          BlocProvider(
            create: (context) =>
                NotificationBloc(context.read<NotificationRepository>()),
          ),
        ],
        child: const _AppView(),
      ),
    );
  }
}

class _AppView extends StatefulWidget {
  const _AppView();

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  late final AppRouter _router;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  int? _userId;

  @override
  void initState() {
    super.initState();
    final appUser = context.read<AppUserCubit>();
    final posts = context.read<PostStoreCubit>();
    final relations = context.read<UserRelationsCubit>();
    _router = AppRouter(appUser);

    _subscriptions.addAll([
      posts.errors.listen((message) => showAppSnackBar(message, isError: true)),
      posts.messages.listen(showAppSnackBar),
      relations.errors.listen(
        (message) => showAppSnackBar(message, isError: true),
      ),
      relations.messages.listen(showAppSnackBar),
      appUser.stream.listen((state) {
        if (state is AppUserCheckingState) return;
        final userId = state is AppUserLoggedInState
            ? state.userModel.userId
            : null;
        // Like, bookmark and follow flags belong to the previous account.
        if (userId != _userId) {
          posts.clear();
          relations.clear();
        }
        _userId = userId;
      }),
    ]);
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppThemeCubit, AppThemeState>(
      builder: (context, state) {
        return MaterialApp.router(
          title: 'memer.in',
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: state.themeMode,
          routerConfig: _router.router,
          scaffoldMessengerKey: rootMessengerKey,
          scrollBehavior: const AppScrollBehavior(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
