import 'cubit/glossary_terms_cubit.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;
import 'package:search_repository/search_repository.dart';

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
    final glossary = context.read<GlossaryTermsCubit>().state;

    return BlocProvider(
      create: (context) => GlossaryBloc(
        searchRepository: context.read<SearchRepository>(),
        glossary: glossary,
      ),
      child: GlossaryView(glossary: glossary),
    );
  }
}
