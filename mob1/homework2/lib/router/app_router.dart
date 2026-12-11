
import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';

import '../models/note.dart';
import '../pages/home_page.dart';
import '../pages/note_detail_page.dart';

part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(
          page: HomeRoute.page,
          initial: true,
        ),
        AutoRoute(
          page: NoteDetailRoute.page,
        ),
      ];
}
