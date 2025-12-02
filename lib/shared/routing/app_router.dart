import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/review_entity.dart';
import '../../presentation/viewmodels/auth_viewmodel.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/auth/forgot_password_screen.dart';
import '../../presentation/screens/place/place_detail_screen.dart';
import '../../presentation/screens/place/add_edit_place_screen.dart';
import '../../presentation/screens/place/my_places_screen.dart';
import '../../presentation/screens/place/location_picker_screen.dart';
import '../../presentation/screens/main/main_screen.dart';
import '../../presentation/screens/search/search_screen.dart';
import '../../presentation/screens/favorites/favorites_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../../presentation/screens/profile/edit_profile_screen.dart';
import '../../presentation/screens/map/map_screen.dart';
import '../../presentation/screens/review/write_review_screen.dart';
import '../../presentation/screens/admin/admin_dashboard_screen.dart';
import '../../presentation/screens/admin/admin_places_screen.dart';
import '../../presentation/screens/admin/admin_users_screen.dart';
import '../../presentation/screens/admin/admin_reports_screen.dart';
import '../../presentation/screens/admin/admin_reviews_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/report/report_screen.dart';
import '../../presentation/screens/dev/dev_tools_screen.dart';
import '../../presentation/screens/common/image_gallery_screen.dart';
import '../../presentation/screens/nearby/nearby_screen.dart';
import '../../presentation/screens/directions/directions_screen.dart';
import '../../presentation/screens/review/my_reviews_screen.dart';
import '../../presentation/screens/notification/notification_screen.dart';
import '../../domain/entities/place_entity.dart';

/// App router provider
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authViewModelProvider);

  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isAuthenticated = authState.isAuthenticated;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      if (!isAuthenticated && !isAuthRoute) {
        return '/login';
      }

      if (isAuthenticated && isAuthRoute) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const MainScreen(),
        routes: [
          GoRoute(
            path: 'place/:id',
            name: 'place-detail',
            builder: (context, state) {
              final placeId = state.pathParameters['id']!;
              return PlaceDetailScreen(placeId: placeId);
            },
            routes: [
              GoRoute(
                path: 'review',
                name: 'place-review',
                builder: (context, state) {
                  final placeId = state.pathParameters['id']!;
                  final existingReview = state.extra as ReviewEntity?;
                  return WriteReviewScreen(
                    placeId: placeId,
                    existingReview: existingReview,
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: 'search',
            name: 'search',
            builder: (context, state) => const SearchScreen(),
          ),
          GoRoute(
            path: 'map',
            name: 'map',
            builder: (context, state) {
              final extra = state.extra as Map<String, dynamic>?;
              return MapScreen(
                initialLat: extra?['lat'] as double?,
                initialLng: extra?['lng'] as double?,
                highlightPlaceId: extra?['placeId'] as String?,
              );
            },
          ),
          GoRoute(
            path: 'favorites',
            name: 'favorites',
            builder: (context, state) => const FavoritesScreen(),
          ),
          GoRoute(
            path: 'nearby',
            name: 'nearby',
            builder: (context, state) => const NearbyScreen(),
          ),
          GoRoute(
            path: 'directions',
            name: 'directions',
            builder: (context, state) {
              final extra = state.extra as Map<String, dynamic>;
              return DirectionsScreen(
                destLat: extra['destLat'] as double,
                destLng: extra['destLng'] as double,
                destName: extra['destName'] as String,
              );
            },
          ),
          GoRoute(
            path: 'my-reviews',
            name: 'my-reviews',
            builder: (context, state) => const MyReviewsScreen(),
          ),
          GoRoute(
            path: 'notifications',
            name: 'notifications',
            builder: (context, state) => const NotificationScreen(),
          ),
          GoRoute(
            path: 'profile',
            name: 'profile',
            builder: (context, state) => const ProfileScreen(),
            routes: [
              GoRoute(
                path: 'edit',
                name: 'profile-edit',
                builder: (context, state) => const EditProfileScreen(),
              ),
            ],
          ),
          GoRoute(
            path: 'add-place',
            name: 'add-place',
            builder: (context, state) => const AddEditPlaceScreen(),
          ),
          GoRoute(
            path: 'my-places',
            name: 'my-places',
            builder: (context, state) => const MyPlacesScreen(),
          ),
          GoRoute(
            path: 'admin',
            name: 'admin',
            builder: (context, state) => const AdminDashboardScreen(),
            routes: [
              GoRoute(
                path: 'places',
                name: 'admin-places',
                builder: (context, state) => const AdminPlacesScreen(),
              ),
              GoRoute(
                path: 'pending-places',
                name: 'admin-pending-places',
                builder: (context, state) => const AdminPlacesScreen(pendingOnly: true),
              ),
              GoRoute(
                path: 'users',
                name: 'admin-users',
                builder: (context, state) => const AdminUsersScreen(),
              ),
              GoRoute(
                path: 'reports',
                name: 'admin-reports',
                builder: (context, state) => const AdminReportsScreen(),
              ),
              GoRoute(
                path: 'reviews',
                name: 'admin-reviews',
                builder: (context, state) => const AdminReviewsScreen(),
              ),
            ],
          ),
          GoRoute(
            path: 'settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
          GoRoute(
            path: 'edit-profile',
            name: 'edit-profile',
            builder: (context, state) => const EditProfileScreen(),
          ),
          GoRoute(
            path: 'dev-tools',
            name: 'dev-tools',
            builder: (context, state) => const DevToolsScreen(),
          ),
          GoRoute(
            path: 'report',
            name: 'report',
            builder: (context, state) {
              final extra = state.extra as Map<String, String?>?;
              return ReportScreen(
                placeId: extra?['placeId'],
                reviewId: extra?['reviewId'],
                placeName: extra?['placeName'],
              );
            },
          ),
          GoRoute(
            path: 'location-picker',
            name: 'location-picker',
            builder: (context, state) {
              final extra = state.extra as Map<String, double?>?;
              return LocationPickerScreen(
                initialLatitude: extra?['lat'],
                initialLongitude: extra?['lng'],
              );
            },
          ),
          GoRoute(
            path: 'gallery',
            name: 'gallery',
            builder: (context, state) {
              final extra = state.extra as Map<String, dynamic>;
              return ImageGalleryScreen(
                images: extra['images'] as List<String>,
                initialIndex: extra['initialIndex'] as int? ?? 0,
              );
            },
          ),
          GoRoute(
            path: 'edit-place/:id',
            name: 'edit-place',
            builder: (context, state) {
              final place = state.extra as PlaceEntity?;
              return AddEditPlaceScreen(place: place);
            },
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Page not found: ${state.uri}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});
