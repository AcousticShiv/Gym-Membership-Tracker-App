import 'package:go_router/go_router.dart';
import '../presentation/screens/home_screen.dart';
import '../presentation/screens/add_member_screen.dart';
import '../presentation/screens/member_detail_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(
      path: '/add-member',
      builder: (context, state) => const AddMemberScreen(),
    ),
    GoRoute(
      path: '/edit-member/:id',
      builder: (context, state) {
        final memberId = state.pathParameters['id']!;
        return AddMemberScreen(memberId: memberId);
      },
    ),
    GoRoute(
      path: '/member/:id',
      builder: (context, state) {
        final memberId = state.pathParameters['id']!;
        return MemberDetailScreen(memberId: memberId);
      },
    ),
  ],
);
