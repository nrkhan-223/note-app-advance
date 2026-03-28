import 'package:flutter/services.dart';
import 'package:note_app_advance/ui/home_page.dart';
import 'package:note_app_advance/ui/splash_page.dart';
import 'consts.dart';
import 'db/db_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DBHelper.initDb();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Task Manager',
        theme: ThemeData(
          appBarTheme: const AppBarTheme(

              backgroundColor: Colors.orange,
              elevation: 1,
              shadowColor: Colors.orange,
              titleTextStyle: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600, fontSize: 19),
              iconTheme: IconThemeData(color: Colors.white)),
        ),
      home:const SplashScreen()
    );
  }
}

