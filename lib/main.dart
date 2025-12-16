import 'package:chatapp2/core/cubit/theme_cubit.dart';
import 'package:chatapp2/core/database/cache_helper.dart';
import 'package:chatapp2/core/utlis/screen_size.dart';
import 'package:chatapp2/features/Auth/cubit/auth_cubit.dart';
import 'package:chatapp2/features/Auth/views/get_started_view.dart';
import 'package:chatapp2/features/Auth/views/login_view.dart';
import 'package:chatapp2/features/Auth/views/register_view.dart';
import 'package:chatapp2/features/Home/cubit/chat_cubit.dart';
import 'package:chatapp2/features/Home/views/chat_view.dart';
import 'package:chatapp2/features/Home/views/home_view.dart';
import 'package:chatapp2/core/utlis/theme.dart' ;
import 'package:chatapp2/features/get All Users/views/get_all_users_view.dart';
import 'package:chatapp2/features/profile/cubit/profile_cubit.dart';
import 'package:chatapp2/features/profile/views/profile_view.dart';
import 'package:chatapp2/features/profile/views/update_image.dart';
import 'package:chatapp2/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path_provider/path_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    Supabase.initialize(
      url: 'https://swbeqbbggdohburhewpj.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InN3YmVxYmJnZ2RvaGJ1cmhld3BqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjEzOTU1NDgsImV4cCI6MjA3Njk3MTU0OH0.k3Pi7kf3Zk7xHe4jXREcmr-uEcStS_r2iHzKaQjHRdM',
    ),
    CacheHelper.init(),
  ]);
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: HydratedStorageDirectory(
      (await getApplicationDocumentsDirectory()).path,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    ScreenSize.initialize(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthCubit()),
        BlocProvider(create: (context) => ProfileCubit()),
        BlocProvider(create: (context) => ChatCubit()),
        BlocProvider(create: (context) => ThemeCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, mode) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            builder: (context, child) {
              final mq = MediaQuery.of(context);
              final width = mq.size.width;
              final baseScale = (width / 375).clamp(0.85, 1.25);
              final systemFactor = mq.textScaler.scale(baseScale);
              final isTablet = width >= 600;
              final tunedFactor =
                  (systemFactor * baseScale) * (isTablet ? 1.05 : 1.0);

              return MediaQuery(
                data: mq.copyWith(textScaler: TextScaler.linear(tunedFactor)),
                child: child!,
              );
            },
            routes: {
              GetStartedview.routeName: (context) => GetStartedview(),
              LoginView.routeName: (context) => LoginView(),
              RegisterView.routeName: (context) => RegisterView(),
              HomeView.routeName: (context) => HomeView(),
              ChatView.routeName: (context) => ChatView(),
              ProfileView.routeName: (context) => ProfileView(),
              UpdateImage.routeName: (context) => UpdateImage(),
              GetAllUsersView.routeName: (context) => GetAllUsersView(),
            },
            initialRoute: FirebaseAuth.instance.currentUser == null
                ? GetStartedview.routeName
                : HomeView.routeName,
            theme: AppTheme.LightTheme,
            themeMode: mode,
            darkTheme: AppTheme.DarkTheme ,
          );
        },
      ),
    );
  }
}
