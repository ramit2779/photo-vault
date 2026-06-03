import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../presentation/providers/app_providers.dart';
import '../presentation/screens/splash/splash_screen.dart';
import '../presentation/screens/home/home_screen.dart';
import '../presentation/screens/setup/pin_setup_screen.dart';
import '../presentation/screens/lock/lock_screen.dart';
import '../presentation/screens/gallery/gallery_screen.dart';
import '../presentation/screens/gallery/photo_detail_screen.dart';
import '../presentation/screens/gallery/album_list_screen.dart';
import '../presentation/screens/gallery/album_photos_screen.dart';
import '../presentation/screens/settings/settings_screen.dart';
import '../presentation/screens/settings/change_pin_screen.dart';
import '../presentation/screens/settings/decoy_pin_screen.dart';
import '../presentation/screens/settings/secret_settings_screen.dart';
import '../domain/entities/photo.dart';

typedef PhotoViewArgs = ({Photo photo, List<Photo> photos});

// Routes that never require a vault session.
const _publicRoutes = {'/splash', '/home', '/lock', '/private/setup'};

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterRefresh(ref);
  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (_publicRoutes.contains(loc)) return null;
      // Protected route — require an active vault session.
      final session = ref.read(vaultSessionProvider);
      if (session == null) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash',        builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/home',          builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/private/setup', builder: (_, __) => const PinSetupScreen()),
      GoRoute(path: '/lock',          builder: (_, __) => const LockScreen()),
      GoRoute(path: '/gallery',       builder: (_, __) => const GalleryScreen()),
      GoRoute(
        path: '/gallery/photo',
        builder: (context, state) {
          final args = state.extra as PhotoViewArgs?;
          if (args == null) return const GalleryScreen();
          return PhotoDetailScreen(photo: args.photo, photos: args.photos);
        },
      ),
      GoRoute(path: '/gallery/albums', builder: (_, __) => const AlbumListScreen()),
      GoRoute(
        path: '/gallery/album',
        builder: (context, state) {
          final name = state.extra as String? ?? '';
          return AlbumPhotosScreen(albumName: name);
        },
      ),
      GoRoute(path: '/settings',            builder: (_, __) => const SettingsScreen()),
      GoRoute(path: '/settings/change-pin', builder: (_, __) => const ChangePinScreen()),
      GoRoute(path: '/settings/decoy-pin',  builder: (_, __) => const DecoyPinScreen()),
      GoRoute(path: '/settings/secret',     builder: (_, __) => const SecretSettingsScreen()),
    ],
  );
  ref.onDispose(notifier.dispose);
  return router;
});

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    _sub = ref.listen(vaultSessionProvider, (_, __) => notifyListeners());
  }
  late final ProviderSubscription<dynamic> _sub;
  @override
  void dispose() { _sub.close(); super.dispose(); }
}
