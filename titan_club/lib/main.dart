import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

import 'core/routing/app_router.dart';
import 'core/theme/titan_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: kIsWeb
        ? HydratedStorageDirectory.web
        : HydratedStorageDirectory((await getTemporaryDirectory()).path),
  );

  runApp(const TitanClubApp());
}

class TitanClubApp extends StatelessWidget {
  const TitanClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Titan Club',
      theme: TitanClubTheme.dark,
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: false,
      builder: (context, router) {
        final child = router ?? const SizedBox.shrink();
        if (!kIsWeb) return child;
        return _IPhoneFrame(child: child);
      },
    );
  }
}

/// Realistic iPhone 15/16 Pro mockup shell used for Chrome/web previews.
/// Metallic outer stroke + drop shadow + floating Dynamic Island cutout.
class _IPhoneFrame extends StatelessWidget {
  const _IPhoneFrame({required this.child});

  final Widget child;

  static const double _screenWidth = 412;
  static const double _screenHeight = 870;
  static const double _strokeWidth = 6;
  static const double _cornerRadius = 48;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF050608),
      alignment: Alignment.center,
      child: Container(
        width: _screenWidth,
        height: _screenHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_cornerRadius + _strokeWidth),
          border: Border.all(
            color: const Color(0xFF2C2D35),
            width: _strokeWidth,
          ),
          boxShadow: const [
            BoxShadow(color: Colors.black54, blurRadius: 40),
            BoxShadow(
              color: Color.fromRGBO(197, 160, 89, 0.05),
              blurRadius: 80,
              offset: Offset(0, 18),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_cornerRadius),
          child: Stack(
            children: [
              Positioned.fill(child: child),
              const Positioned(
                top: 12,
                left: 0,
                right: 0,
                child: Center(child: _DynamicIsland()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DynamicIsland extends StatelessWidget {
  const _DynamicIsland();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.55),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 10),
      child: Container(
        width: 11,
        height: 11,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF10131A),
          border: Border.all(color: const Color(0xFF232833)),
        ),
      ),
    );
  }
}
