import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';
import 'package:quiz_analytics/quiz_analytics.dart' show AnalyticsScreen;

import 'bloc/glossary_bloc.dart';
import 'view/glossary_view.dart';
import '../navigation/app_page.dart';

/// Every term of the bank's glossary, A–Z, and a search over them (ADR 0010).
class GlossaryPage extends StatelessWidget implements AppPage {
  const GlossaryPage({super.key});

  @override
  AnalyticsScreen get screen => AnalyticsScreen.glossary;

  @override
  Widget build(BuildContext context) {
    // Loaded with the catalog, before settings can open.
    final glossary = context.read<WatchedValue<Glossary>>().value;

    return BlocProvider(
      create: (context) => GlossaryBloc(
        glossarySearch: context.read<GlossarySearch>(),
        glossary: glossary,
      ),
      child: GlossaryView(glossary: glossary),
    );
  }
}
