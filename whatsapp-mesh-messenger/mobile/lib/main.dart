import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/theme/app_theme.dart';
import 'core/network/api_client.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: [
        appThemeProvider.overrideWithValue(ThemeData(
          useMaterial3: true,
          colorScheme: const ColorScheme.fromSeed(
            seedColor: Color(0xFF06A79B),
            primary: Color(0xFF06A79B),
          ),
        )),
      ],
      child: const MeshMessengerApp(),
    ),
  );
}