import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/cubits/app_theme_cubit.dart';
import 'core/cubits/app_user_cubit.dart';
import 'core/data/local_provider/local_storage_provider.dart';
import 'core/router/router.dart';
import 'core/services/web_socket_io.dart';
import 'core/themes/theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/data/data_providers/auth_provider.dart';
import 'features/auth/data/repository/auth_repository.dart';
import 'features/collection/data/repository/collection_repository.dart';
import 'features/collection/presentation/bloc/collection_bloc.dart';
import 'features/domains/posts/bloc/domain_post_bloc.dart';
import 'features/domains/posts/data/providers/domain_post_provider.dart';
import 'features/domains/posts/data/repository/domain_post_repository.dart';
import 'features/domains/user/bloc/domain_user_bloc.dart';
import 'features/domains/user/data/providers/damain_user_provider.dart';
import 'features/domains/user/data/repository/domain_user_repository.dart';
import 'features/home/presentation/bloc/home_bloc.dart';
import 'features/home/data/data_providers/home_provider.dart';
import 'features/home/data/repository/home_repository.dart';
import 'features/navigation/presentation/bloc/navigation_bloc.dart';
import 'features/notification/presentation/bloc/notification_bloc.dart';
import 'features/notification/data/data_providers/notification_provider.dart';
import 'features/notification/data/repository/notification_repository.dart';
import 'features/post/presentation/bloc/post_bloc.dart';
import 'features/post/data/data_providers/post_provider.dart';
import 'features/post/data/repository/post_repository.dart';
import 'features/profile/presentation/bloc/profile_bloc.dart';
import 'features/profile/data/data_providers/profile_provider.dart';
import 'features/profile/data/repository/profile_repository.dart';
import 'features/search/presentation/bloc/search_bloc.dart';
import 'features/search/data/data_providers/search_provider.dart';
import 'features/search/data/repository/search_repository.dart';
import 'package:go_router/go_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStorageProvider.init();
  await dotenv.load();
  WebSocketIo();
  runApp(const MemerIn());
}

class MemerIn extends StatelessWidget {
  const MemerIn({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => AuthRepository(AuthProvider())),
        RepositoryProvider(create: (_) => ProfileRepository(ProfileProvider())),
        RepositoryProvider(create: (_) => HomeRepository(HomeProvider())),
        RepositoryProvider(create: (_) => PostRepository(PostProvider())),
        RepositoryProvider(
          create: (_) => NotificationRepository(NotificationProvider()),
        ),
        RepositoryProvider(create: (_) => SearchRepository(SearchProvider())),
        RepositoryProvider(create: (_) => CollectionRepository()),
        RepositoryProvider(
          create: (_) => DomainPostRepository(DomainPostProvider()),
        ),
        RepositoryProvider(
          create: (_) => DomainUserRepository(DamainUserProvider()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AppUserCubit()),
          BlocProvider(create: (_) => AppThemeCubit()),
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
          BlocProvider(create: (_) => NavigationBloc()),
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
          BlocProvider(
            create: (context) => CollectionBloc(
              collectionRepository: context.read<CollectionRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) =>
                DomainUserBloc(context.read<DomainUserRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                DomainPostBloc(context.read<DomainPostRepository>()),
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
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = buildRouter(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppThemeCubit, AppThemeState>(
      builder: (context, state) {
        return MaterialApp.router(
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: state.themeMode,
          routerConfig: _router,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
