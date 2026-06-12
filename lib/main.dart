import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:team_task/common/blocs/auth/auth_state_cubit.dart';
import 'package:team_task/common/routes/routes.dart';
import 'package:team_task/common/services/notification/fcm_service.dart';
import 'package:team_task/core/theme/app_theme.dart';
import 'package:team_task/firebase_options.dart';
import 'package:team_task/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await setupServiceLocator();

  runApp(
    BlocProvider<AuthStateCubit>(
      create: (_) => sl<AuthStateCubit>()..start(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthStateCubit, AuthState>(
      listenWhen: (prev, curr) => prev.runtimeType != curr.runtimeType,
      listener: (context, state) {
        // Bật/tắt FCM theo trạng thái đăng nhập.
        if (state is Authenticated) {
          sl<FcmService>().init(state.user.id);
        } else if (state is Unauthenticated) {
          sl<FcmService>().dispose();
        }
      },
      child: MaterialApp.router(
        title: 'Team Task',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.appTheme(),
        routerConfig: AppRouter.createRouter(context),
      ),
    );
  }
}
