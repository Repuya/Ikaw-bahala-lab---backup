import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:intl/intl.dart';
import '../models/decision_model.dart';
import '../utils/app_colors.dart';
import '../widgets/input_cards.dart';
import '../widgets/result_ui_components.dart';

class DecisionLabPage extends StatefulWidget {
  final Function(Decision) onDecisionMade;

  const DecisionLabPage({super.key, required this.onDecisionMade});

  @override
  State<DecisionLabPage> createState() => _DecisionLabPageState();
}

class _DecisionLabPageState extends State<DecisionLabPage> {
  final TextEditingController _optA = TextEditingController();
  final TextEditingController _optB = TextEditingController();
  final TextEditingController _followUpController = TextEditingController();

  bool _isAnalyzing = false;
  bool _isAnswering = false;
  bool _showResults = false;
  Decision? _currentDecision;

  final String _apiKey = "AIzaSyB0f8R0pSrtnaY591OnPr1ldbx0UsK6oRM";

  Future<void> _runGeminiAnalysis() async {
    if (_optA.text.isEmpty || _optB.text.isEmpty) return;
    setState(() {
      _isAnalyzing = true;
      _showResults = false;
    });

    try {
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);
      final prompt =
          """Analyze this decision comparison strictly following THIS format:

Option A: ${_optA.text}
Option B: ${_optB.text}

RESPOND EXACTLY LIKE THIS (no extra text before or after):

PROSA: advantage1 | advantage2 | advantage3
CONSA: disadvantage1 | disadvantage2 | disadvantage3
PROSB: advantage1 | advantage2 | advantage3
CONSB: disadvantage1 | disadvantage2 | disadvantage3
SWOTA: S:strength|W:weakness|O:opportunity|T:threat
SWOTB: S:strength|W:weakness|O:opportunity|T:threat
WINNER: ${_optA.text} or ${_optB.text}
REASON: Why this option is better (2-3 sentences)
COMPARISON: One sentence comparing both
QUESTIONS: Question 1 | Question 2

Be specific and realistic.""";

      final response = await model.generateContent([Content.text(prompt)]);
      final rawText = response.text ?? "";
      final fullText = rawText.replaceAll('\r\n', '\n').replaceAll('\r', '');

      Map<String, String> swotA = {}, swotB = {};
      List<String> pA = [], cA = [], pB = [], cB = [], ques = [];
      String winner = "", reason = "", compare = "";

      String _extract(String key) {
        final regexPattern = "$key:\\s*([^\n]+)";
        final regex = RegExp(regexPattern, caseSensitive: false);
        final match = regex.firstMatch(fullText);
        return match?.group(1)?.trim() ?? "";
      }

      List<String> _asList(String text) {
        if (text.isEmpty) return [];
        return text
            .split(RegExp(r'\|'))
            .map((part) => part.trim())
            .where((part) => part.isNotEmpty && part.length > 2)
            .toList();
      }

      pA = _asList(_extract('PROSA'));
      cA = _asList(_extract('CONSA'));
      pB = _asList(_extract('PROSB'));
      cB = _asList(_extract('CONSB'));

      swotA = _parseSwot(_extract('SWOTA'));
      swotB = _parseSwot(_extract('SWOTB'));

      winner = _extract('WINNER').trim();
      reason = _extract('REASON').trim();
      compare = _extract('COMPARISON').trim();

      final questionsText = _extract('QUESTIONS');
      if (questionsText.isNotEmpty) {
        ques = questionsText
            .split('|')
            .map((q) => q.trim())
            .where((q) => q.isNotEmpty)
            .toList();
      }

      bool _hasItems(List<String> list) =>
          list.any((item) => item.trim().isNotEmpty);
      String _normalizeSwot(String value) => value.trim().isEmpty
          ? 'No data available for this point.'
          : value.trim();

      swotA = {
        'S': _normalizeSwot(swotA['S'] ?? ''),
        'W': _normalizeSwot(swotA['W'] ?? ''),
        'O': _normalizeSwot(swotA['O'] ?? ''),
        'T': _normalizeSwot(swotA['T'] ?? ''),
      };
      swotB = {
        'S': _normalizeSwot(swotB['S'] ?? ''),
        'W': _normalizeSwot(swotB['W'] ?? ''),
        'O': _normalizeSwot(swotB['O'] ?? ''),
        'T': _normalizeSwot(swotB['T'] ?? ''),
      };

      if (winner.isEmpty ||
          (!winner.contains(_optA.text) && !winner.contains(_optB.text))) {
        final scoreA = pA.length - cA.length;
        final scoreB = pB.length - cB.length;
        winner = scoreA > scoreB
            ? _optA.text
            : scoreB > scoreA
            ? _optB.text
            : '${_optA.text} / ${_optB.text}';
      } else {
        if (winner.contains(_optB.text) && !winner.contains(_optA.text)) {
          winner = _optB.text;
        } else if (winner.contains(_optA.text)) {
          winner = _optA.text;
        }
      }

      if (reason.isEmpty) {
        if (pA.isNotEmpty || cA.isNotEmpty || pB.isNotEmpty || cB.isNotEmpty) {
          reason =
              'Batay sa analysis, inirerekomenda ang "$winner" bilang mas magandang option.';
        } else {
          reason = 'Subukan muli para makakuha ng detalyadong analysis.';
        }
      }

      if (compare.isEmpty) {
        if (_hasItems(pA) || _hasItems(cA) || _hasItems(pB) || _hasItems(cB)) {
          compare =
              'Ang comparison ay nagpapakita ng iba\'t ibang strengths at weaknesses ng bawat option.';
        }
      }

      if (ques.isEmpty) {
        ques = [
          'Ano ang pinakamahalagang factor para sa iyo sa desisyon na ito?',
          'Ano ang iyong timeline para sa implementation?',
        ];
      }

      _currentDecision = Decision(
        id: DateTime.now().toString(),
        optionA: _optA.text,
        optionB: _optB.text,
        result: winner,
        justification: reason,
        date: DateFormat('MMM dd, hh:mm a').format(DateTime.now()),
        swotA: swotA,
        swotB: swotB,
        prosA: pA,
        consA: cA,
        prosB: pB,
        consB: cB,
        relatedQuestions: ques,
        comparisonSummary: compare,
        followUps: [],
      );
      widget.onDecisionMade(_currentDecision!);
      setState(() => _showResults = true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _isAnalyzing = false);
    }
  }

  Future<void> _askFollowUp() async {
    if (_followUpController.text.isEmpty || _currentDecision == null) return;
    setState(() => _isAnswering = true);
    try {
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);
      final prompt =
          "Base sa choices na ${_currentDecision!.optionA} at ${_currentDecision!.optionB}, sagutin mo: ${_followUpController.text}. Direkta at maikli lang.";
      final response = await model.generateContent([Content.text(prompt)]);
      setState(() {
        _currentDecision!.followUps.add({
          "q": _followUpController.text,
          "a": response.text ?? "No answer.",
        });
        _followUpController.clear();
      });
    } finally {
      setState(() => _isAnswering = false);
    }
  }

  Map<String, String> _parseSwot(String raw) {
    final parts = raw.split(RegExp(r'\|'));
    Map<String, String> map = {'S': '', 'W': '', 'O': '', 'T': ''};
    for (var p in parts) {
      final kv = p.split(':');
      if (kv.length >= 2) {
        final key = kv[0].trim().toUpperCase();
        final value = kv.sublist(1).join(':').trim();
        if (map.containsKey(key)) map[key] = value;
      }
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "🎀𝓘𝓴𝓪𝔀 𝓑𝓪𝓱𝓪𝓵𝓪 𝓛𝓪𝓫🎀",
          style: TextStyle(fontSize: 28),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFE1BEE7), Color(0xFFF8BBD9), Color(0xFFF5F5DC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFE1BEE7),
                  Color(0xFFF8BBD9),
                  Color(0xFFF5F5DC),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_showResults) ...[
                    InputCard(
                      controller: _optA,
                      label: "𝑶𝒑𝒕𝒊𝒐𝒏 𝑨",
                      icon: Icons.auto_awesome,
                    ),
                    const Padding(
                      padding: EdgeInsets.all(15),
                      child: Text(
                        "𝑽𝑺",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    InputCard(
                      controller: _optB,
                      label: "𝑶𝒑𝒕𝒊𝒐𝒏 𝑩",
                      icon: Icons.psychology,
                    ),
                    const SizedBox(height: 30),
                    _buildAnalyzeButton(),
                  ] else ...[
                    buildResultUI(_currentDecision!),
                    const SizedBox(height: 20),
                    _buildFollowUpSection(),
                    const SizedBox(height: 30),
                    _buildTryAgainButton(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyzeButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton.icon(
        onPressed: _isAnalyzing ? null : _runGeminiAnalysis,
        icon: const Icon(Icons.bolt),
        label: Text(_isAnalyzing ? "🐇🐇🐇" : "𝑨𝒔𝒌 𝑨𝒚𝒂"),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }

  Widget _buildFollowUpSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 40, thickness: 1),
        const Text(
          "𝐀𝐧𝐨 𝐭𝐚𝐧𝐨𝐧𝐠 𝐦𝐨?",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: 15),
        if (_currentDecision!.followUps.isNotEmpty)
          ..._currentDecision!.followUps.map(
            (f) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        f['q']!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: AppColors.primary),
                      ),
                      child: Text(
                        f['a']!,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _followUpController,
                decoration: const InputDecoration(
                  hintText:
                      "𝚃𝚢𝚙𝚎 𝚢𝚘𝚞𝚛 𝚏𝚘𝚕𝚕𝚘𝚠-𝚞𝚙 𝚚𝚞𝚎𝚜𝚝𝚒𝚘𝚗 𝚑𝚎𝚛𝚎...",
                  border: InputBorder.none,
                ),
              ),
            ),
            IconButton(
              onPressed: _isAnswering ? null : _askFollowUp,
              icon: const Icon(Icons.send, color: AppColors.secondary),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTryAgainButton() {
    return OutlinedButton.icon(
      onPressed: () => setState(() {
        _showResults = false;
        _optA.clear();
        _optB.clear();
      }),
      icon: const Icon(Icons.refresh),
      label: const Text(" 𝘛𝘳𝘺 𝘢𝘯𝘰𝘵𝘩𝘦𝘳 𝘥𝘦𝘤𝘪𝘴𝘪𝘰𝘯"),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.accent,
        side: const BorderSide(color: AppColors.accent),
      ),
    );
  }
}
