import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'domain/visits.dart';
import 'domain/refresh_visits.dart';
import 'l10n/app_localizations.dart';
import 'theme/app_theme.dart';
import 'presentation/today/today_cubit.dart';
import 'presentation/today/today_view.dart';

class Fieldlog extends StatelessWidget {
  const Fieldlog({
    super.key,
    required this.repository,
    required this.connection,
    required this.camera,
  });
  final VisitRepository repository;
  final Connection connection;
  final CapturePhoto camera;
  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<VisitRepository>.value(value: repository),
      RepositoryProvider<CapturePhoto>.value(value: camera),
    ],
    child: BlocProvider(
      create: (_) => TodayCubit(RefreshVisits(repository, connection)),
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appName,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        theme: appTheme(),
        home: const TodayView(),
      ),
    ),
  );
}
