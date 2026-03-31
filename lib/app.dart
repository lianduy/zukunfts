import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:zukunft/core/theme/app_theme.dart';
import 'package:zukunft/session/cubit/session_manager_cubit.dart';
import 'package:zukunft/ui/screens/home_screen.dart';

class ZukunftApp extends StatelessWidget {
  const ZukunftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SessionManagerCubit(),
      child: MaterialApp(
        title: 'Zukunft',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(),
        home: const HomeScreen(),
      ),
    );
  }
}
