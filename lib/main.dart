import 'package:app_links/app_links.dart';
import 'package:deep_link_example/home.dart';
import 'package:deep_link_example/product.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

final GoRouter _router = GoRouter(
  routes: [
    GoRoute(
      path: "/",
      builder: (context, state) => Home(),
      routes: [
        GoRoute(
          path: "product/:id",
          builder: (context, state) {
            final productId = state.pathParameters['id'];
            return Product(id: productId);
          },
        ),
      ],
    ),
  ],
);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLinks _appLinks;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _appLinks = AppLinks();
    _setupDeepLinkHandler();
  }

  void _setupDeepLinkHandler() async {
    _appLinks.uriLinkStream.listen((Uri? uri) {
      if (uri != null) {
        _handleDeepLink(uri);
      }
    });
    final Uri? initialLink = await _appLinks.getInitialLink();
    if (initialLink != null) {
      _handleDeepLink(initialLink);
    }
  }

  void _handleDeepLink(Uri initialLink) {
    if (initialLink.pathSegments.isNotEmpty &&
        initialLink.pathSegments.first == 'product') {
      final productId = initialLink.pathSegments.last;
      if (productId.isNotEmpty) {
        _router.go('/product/$productId');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
    );
  }
}
