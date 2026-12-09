import 'package:quiz_question_analysis/quiz_question_analysis.dart';
import 'package:scs_enfermero_questions_bank/scs_enfermero_questions_bank.dart';

Future<void> main(List<String> arguments) =>
    runQuestionBankAnalysis(scsEnfermeroQuestionBank, arguments);
