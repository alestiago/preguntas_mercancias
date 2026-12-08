import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';

import 'bloc/glossary_bloc.dart';
import 'view/glossary_view.dart';

/// Every term of the bank's glossary, A–Z, and a search over them (ADR 0010).
class GlossaryPage extends StatelessWidget {
  const GlossaryPage({super.key});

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
