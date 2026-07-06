import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'src/core/theme/app_theme.dart';
import 'src/features/identification/data/datasources/tflite_datasource.dart';
import 'src/features/identification/data/datasources/history_datasource.dart';
import 'src/features/identification/data/datasources/settings_datasource.dart';
import 'src/features/identification/data/datasources/pending_scans_datasource.dart';
import 'src/features/identification/data/datasources/gemini_datasource.dart';
import 'src/features/identification/data/repositories/identification_repository_impl.dart';
import 'src/features/identification/presentation/bloc/identification_bloc.dart';
import 'src/features/identification/presentation/pages/dashboard_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final tfliteDatasource = TFLiteDatasource();
  final historyDatasource = HistoryDatasource();
  final settingsDatasource = SettingsDatasource();
  final pendingScansDatasource = PendingScansDatasource();
  final geminiDatasource = GeminiDatasource();
  
  final repository = IdentificationRepositoryImpl(
    tfliteDatasource,
    historyDatasource,
    settingsDatasource,
    pendingScansDatasource,
    geminiDatasource,
  );

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<IdentificationRepositoryImpl>(
          create: (context) => repository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => IdentificationBloc(repository)..add(InitializeIdentification()),
          ),
        ],
        child: const AgricHubApp(),
      ),
    ),
  );
}

class AgricHubApp extends StatelessWidget {
  const AgricHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgricHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const DashboardPage(),
    );
  }
}
