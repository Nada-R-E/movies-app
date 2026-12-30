import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:movie_app/firebase_options.dart';
import 'package:movie_app/injection_container.dart';
import 'package:movie_app/viewmodels/SearchCubit.dart';
import 'package:movie_app/viewmodels/explore_cubit.dart';
import 'package:movie_app/viewmodels/movies_cubit.dart';
import 'package:movie_app/screens/Home/home_view.dart';
import 'package:movie_app/widgets/navbar.dart';
import 'screens/splash.dart';
import 'screens/OnBoarding/onBoarding.dart';
import 'screens/login.dart';
import 'screens/register.dart';
import 'screens/forgetPass.dart';
import 'screens/profile.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await setup();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<MoviesCubit>()),

        BlocProvider(create: (_) => sl<ExploreMoviesCubit>()),

        BlocProvider(create: (_) => sl<SearchCubit>()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,

        initialRoute: 'splash',

        routes: {
          'splash': (context) => SplashView(),
          'onBoarding': (context) => Onboarding1(),
          'login': (context) => LoginScreen(),
          'register': (context) => RegisterScreen(),
          'forgetPass': (context) => Forgetpass(),
          'profile': (context) => Profile(),
          'navBar': (context) => const NavBar(),
          'home': (context) => const NavBar(),
          'home_view': (context) => const HomeView(),
        },
      ),
    );
  }
}
