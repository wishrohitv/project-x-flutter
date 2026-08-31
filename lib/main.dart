import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/cubits/app_theme_cubit.dart';
import 'core/cubits/app_user_cubit.dart';
import 'core/data/local_provider/local_storage_provider.dart';
import 'core/router/router.dart';
import 'core/services/local_notification_services.dart';
import 'core/services/web_socket_io.dart';
import 'core/themes/theme.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/data/data_providers/auth_provider.dart';
import 'features/auth/data/repository/auth_repository.dart';
import 'features/domains/posts/like/bloc/like_bloc.dart';
import 'features/domains/posts/data/providers/domain_post_provider.dart';
import 'features/domains/posts/data/repository/domain_post_repository.dart';
import 'features/home/bloc/home_bloc.dart';
import 'features/home/data/data_providers/home_provider.dart';
import 'features/home/data/repository/home_repository.dart';
import 'features/notification/bloc/notification_bloc.dart';
import 'features/notification/data/data_providers/notification_provider.dart';
import 'features/notification/data/repository/notification_repository.dart';
import 'features/post/bloc/post_bloc.dart';
import 'features/post/data/data_providers/post_provider.dart';
import 'features/post/data/repository/post_repository.dart';
import 'features/profile/bloc/profile_bloc.dart';
import 'features/profile/data/data_providers/profile_provider.dart';
import 'features/profile/data/repository/profile_repository.dart';
import 'features/search/bloc/search_bloc.dart';
import 'features/search/data/data_providers/search_provider.dart';
import 'features/search/data/repository/search_repository.dart';

import 'features/navigation/bloc/navigation_bloc.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStorageProvider.init(); // Initalize to load lacal variables\
  WebSocketIo();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

    // Set the background messaging handler early on, as a named top-level function
  // FirebaseMessaging.onBackgroundMessage(LocalNotification());
  runApp(MemerIn());
}

class MemerIn extends StatelessWidget {
  const MemerIn({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => AuthRepository(AuthProvider())),
        RepositoryProvider(create: (context) => NavigationBloc()),
        RepositoryProvider(
          create: (context) => ProfileRepository(ProfileProvider()),
        ),
        RepositoryProvider(create: (context) => HomeRepository(HomeProvider())),
        RepositoryProvider(create: (context) => PostRepository(PostProvider())),
        RepositoryProvider(
          create: (context) => NotificationRepository(NotificationProvider()),
        ),
        RepositoryProvider(
          create: (context) => SearchRepository(SearchProvider()),
        ),

        // Domain features repository
        RepositoryProvider(
          create: (context) => DomainPostRepository(DomainPostProvider()),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocProvider(create: (context) => AppUserCubit()),
          BlocProvider(create: (context) => AppThemeCubit()),

          BlocProvider(
            create: (context) => AuthBloc(
              context.read<AuthRepository>(),
              context.read<AppUserCubit>(),
            )..add(AuthCheckSessionEvent()),
          ),
          BlocProvider(
            create: (context) => HomeBloc(context.read<HomeRepository>()),
            lazy: false,
          ),
          BlocProvider(
            create: (context) => ProfileBloc(context.read<ProfileRepository>()),
          ),
          BlocProvider(
            create: (context) => ProfileBloc(context.read<ProfileRepository>()),
          ),
          BlocProvider(create: (context) => NavigationBloc()),
          BlocProvider(
            create: (context) => PostBloc(context.read<PostRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                NotificationBloc(context.read<NotificationRepository>()),
          ),
          BlocProvider(
            create: (context) => SearchBloc(context.read<SearchRepository>()),
          ),

          // Domain features bloc
          BlocProvider(
            create: (context) => LikeBloc(context.read<DomainPostRepository>()),
          ),
        ],
        child: BlocBuilder<AppThemeCubit, AppThemeState>(
          builder: (context, state) {
            return MaterialApp.router(
              theme: lightTheme,
              themeMode: state.themeMode,
              darkTheme: darkTheme,
              routerConfig: router,
              // home: BlocSelector<AppUserCubit, AppUserState, bool>(
              //   selector: (state) {
              //     return state is AppUserInitialState ? true : false;
              //   },
              //   builder: (context, initial) {
              //     if (initial) {
              //       return LoginScreen();
              //     }
              //     return MainNavigationScreen();
              //   },
              // ),
              debugShowCheckedModeBanner: false,
            );
          },
        ),
      ),
    );
  }
}
