import 'package:flutter/material.dart';
import '../models/decision_model.dart';
import '../utils/app_colors.dart';

Widget buildResultUI(Decision decision) {
  return SingleChildScrollView(
    padding: const EdgeInsets.only(top: 80, bottom: 20, left: 16, right: 16),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            buildBoxResult(decision),
            const SizedBox(height: 30),
            buildCompareBox(decision.comparisonSummary),
            const SizedBox(height: 20),
            buildOptionDetail(
              decision.optionA,
              decision.prosA,
              decision.consA,
              decision.swotA,
            ),
            const SizedBox(height: 20),
            buildOptionDetail(
              decision.optionB,
              decision.prosB,
              decision.consB,
              decision.swotB,
            ),
            const SizedBox(height: 20),
            buildQSection(decision.relatedQuestions),
          ],
        ),
      ),
    ),
  );
}

Widget buildBoxResult(Decision d) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 28),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.secondary, AppColors.accent],
      ),
      borderRadius: BorderRadius.circular(30),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 12,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Column(
      children: [
        const Text(
          "𝑶𝒌𝒂𝒚 𝒏𝒂'𝒕𝒐",
          style: TextStyle(
            color: Colors.white70,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          d.result.toUpperCase(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          d.justification,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            height: 1.6,
          ),
        ),
      ],
    ),
  );
}

Widget buildCompareBox(String text) {
  return Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 13),
    ),
  );
}

Widget buildOptionDetail(
  String title,
  List<String> pros,
  List<String> cons,
  Map<String, String> swot,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            child: infoBox("PROS", pros, Colors.green[50]!, Colors.green[800]!),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: infoBox("CONS", cons, Colors.red[50]!, Colors.red[800]!),
          ),
        ],
      ),
      const SizedBox(height: 10),
      GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.6,
        children: [
          swotBox("Strength", swot['S'] ?? ""),
          swotBox("Weakness", swot['W'] ?? ""),
          swotBox("Opportunity", swot['O'] ?? ""),
          swotBox("Threat", swot['T'] ?? ""),
        ],
      ),
    ],
  );
}

Widget infoBox(String label, List<String> items, Color bg, Color tc) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: tc.withOpacity(0.2), width: 1),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: tc,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Text(
            "No data",
            style: TextStyle(
              fontSize: 10,
              color: tc.withOpacity(0.6),
              fontStyle: FontStyle.italic,
            ),
          )
        else
          ...items.map(
            (e) => Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                "• $e",
                style: TextStyle(fontSize: 10, color: tc, height: 1.3),
              ),
            ),
          ),
      ],
    ),
  );
}

Widget swotBox(String label, String value) {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.shell,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: Colors.grey.withOpacity(0.2), width: 1),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 10, height: 1.4),
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

Widget buildQSection(List<String> qs) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Questions to consider:",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        ...qs.map((q) => Text("? $q", style: const TextStyle(fontSize: 12))),
      ],
    ),
  );
}
