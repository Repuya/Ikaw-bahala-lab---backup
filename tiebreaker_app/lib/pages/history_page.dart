import 'package:flutter/material.dart';
import '../models/decision_model.dart';
import '../utils/app_colors.dart';
import '../widgets/result_ui_components.dart';

class HistoryPage extends StatelessWidget {
  final List<Decision> history;
  final Function(String) onDelete;

  const HistoryPage({super.key, required this.history, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("𝑯𝒊𝒔𝒕𝒐𝒓𝒚", style: TextStyle(fontSize: 28)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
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
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: history.isEmpty
                  ? const Center(
                      child: Text(
                        "𝑴𝒂𝒈 𝒅𝒆𝒄𝒊𝒔𝒊𝒐𝒏 𝒌𝒂 𝒎𝒖𝒏𝒂, 𝑮𝒐𝒓𝒍!",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(top: 10, bottom: 20),
                      itemCount: history.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = history[index];
                        return Card(
                          color: AppColors.shell,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (c) =>
                                    DecisionDetailView(decision: item),
                              ),
                            ),
                            title: Text(
                              "${item.optionA} vs ${item.optionB}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                "Winner: ${item.result} · ${item.date}",
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                              ),
                              onPressed: () => onDelete(item.id),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class DecisionDetailView extends StatelessWidget {
  final Decision decision;

  const DecisionDetailView({super.key, required this.decision});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "𝐀𝐧𝐚𝐥𝐲𝐬𝐢𝐬 𝐃𝐞𝐭𝐚𝐢𝐥",
          style: TextStyle(fontSize: 20),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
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
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE1BEE7), Color(0xFFF8BBD9), Color(0xFFF5F5DC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: buildResultUI(decision),
          ),
        ),
      ),
    );
  }
}
