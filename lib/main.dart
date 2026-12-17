import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'views/screens/watchlist_screen.dart';
import 'data/repositories/fake_watchlist_repository.dart';
import 'viewmodels/watchlist_viewmodel.dart';

void main() {
  runApp(const WatchlistApp());
}

class WatchlistApp extends StatelessWidget {
  const WatchlistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<WatchlistViewModel>(
      create: (_) => WatchlistViewModel(
        repository: FakeWatchlistRepository(),
      )..fetchWatchlist(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Watchlist Film & Drama',
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF111827),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFA78BFA),
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const WatchlistScreen(),
      ),
    );
  }
}
