import 'package:final_project_mobilecomp/firebase_options.dart';
import 'package:final_project_mobilecomp/views/screens/login_screen.dart';
import 'package:final_project_mobilecomp/views/screens/new_home_screen.dart';
import 'package:final_project_mobilecomp/controllers/auth_provider.dart';
import 'package:final_project_mobilecomp/controllers/realtime_db_provider.dart';
import 'package:final_project_mobilecomp/controllers/firestore_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => RealtimeDbProvider()),
        ChangeNotifierProvider(create: (_) => FirestoreProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Chat App',
        home: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            if (authProvider.isAuthenticated) {
              return const NewHomeScreen();
            } else {
              return const LoginScreen();
            }
          },
        ),
      ),
    );
  }
}
