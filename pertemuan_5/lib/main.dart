import 'package:flutter/material.dart';
import 'catatan.dart';
import 'page/home_page.dart';
import 'page/catatan_form_page.dart';
import 'page/detail_catatan_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catatan Mahasiswa (API)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
      onGenerateRoute: (settings) {
        if (settings.name == '/form') {
          final arg = settings.arguments;
          return MaterialPageRoute(
            builder: (_) => CatatanFormPage(initial: arg as Catatan?),
          );
        }
        if (settings.name == '/detail') {
          final c = settings.arguments as Catatan;
          return MaterialPageRoute(
            builder: (_) => DetailCatatanPage(catatan: c),
          );
        }
        return null;
      },
    );
  }
}
