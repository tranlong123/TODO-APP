import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:team_task/common/blocs/auth/auth_state_cubit.dart';
import 'package:team_task/common/routes/routes_name.dart';
import 'package:team_task/presentation/auth/pages/sign_in_page.dart';
import 'package:team_task/presentation/auth/pages/sign_up_page.dart';
import 'package:team_task/presentation/home/pages/home_page.dart';
import 'package:team_task/presentation/notification/pages/notifications_page.dart';
import 'package:team_task/presentation/profile/pages/profile_page.dart';
import 'package:team_task/presentation/project/pages/project_board_page.dart';
import 'package:team_task/presentation/splash/pages/splash_page.dart';
import 'package:team_task/presentation/task/pages/task_detail_page.dart';

/// Cho phép go_router refresh khi Cubit phát state mới.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<dynamic> stream) {
    notifyListeners();
    _sub = stream.listen((_) => notifyListeners());
  }
  late final dynamic _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

class AppRouter {
  static GoRouter? _router;

  static GoRouter createRouter(BuildContext context) {
    final authCubit = context.read<AuthStateCubit>();

    return _router ??= GoRouter(
      initialLocation: RoutesPath.splash,
      refreshListenable: _StreamListenable(authCubit.stream),
      redirect: (context, state) {
        final authState = authCubit.state;
        final loc = state.matchedLocation;

        // Đang xác định trạng thái → ở splash.
        if (authState is AuthInitial) {
          return loc == RoutesPath.splash ? null : RoutesPath.splash;
        }

        final loggingIn =
            loc == RoutesPath.signIn || loc == RoutesPath.signUp;

        if (authState is Unauthenticated) {
          return loggingIn ? null : RoutesPath.signIn;
        }

        // Authenticated: rời khỏi splash/sign-in.
        if (loc == RoutesPath.splash || loggingIn) {
          return RoutesPath.home;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: RoutesPath.splash,
          name: RoutesName.splash,
          builder: (_, _) => const SplashPage(),
        ),
        GoRoute(
          path: RoutesPath.signIn,
          name: RoutesName.signIn,
          builder: (_, _) => const SignInPage(),
        ),
        GoRoute(
          path: RoutesPath.signUp,
          name: RoutesName.signUp,
          builder: (_, _) => const SignUpPage(),
        ),
        GoRoute(
          path: RoutesPath.home,
          name: RoutesName.home,
          builder: (_, _) => const HomePage(),
        ),
        GoRoute(
          path: RoutesPath.profile,
          name: RoutesName.profile,
          builder: (_, _) => const ProfilePage(),
        ),
        GoRoute(
          path: RoutesPath.notifications,
          name: RoutesName.notifications,
          builder: (_, _) => const NotificationsPage(),
        ),
        GoRoute(
          path: RoutesPath.project,
          name: RoutesName.project,
          builder: (_, state) => ProjectBoardPage(
            projectId: state.pathParameters['projectId']!,
          ),
        ),
        GoRoute(
          path: RoutesPath.task,
          name: RoutesName.task,
          builder: (_, state) => TaskDetailPage(
            taskId: state.pathParameters['taskId']!,
          ),
        ),
      ],
    );
  }
}
