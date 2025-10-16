import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/browse_screen.dart';
import 'providers/product_provider.dart';
import 'providers/wishlist_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
      ],
      child: MaterialApp(
        title: 'Search & Wishlist (simple)',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: BrowseScreen(),
      ),
    );
  }
}