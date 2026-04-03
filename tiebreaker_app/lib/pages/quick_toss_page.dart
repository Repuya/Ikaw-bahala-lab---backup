import 'package:flutter/material.dart';
import 'dart:math';
import '../utils/app_colors.dart';

class QuickTossPage extends StatefulWidget {
  const QuickTossPage({super.key});

  @override
  State<QuickTossPage> createState() => _QuickTossPageState();
}

class _QuickTossPageState extends State<QuickTossPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  String result = "𝑻𝑨𝑷";

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _flip() async {
    _controller.repeat();
    await Future.delayed(const Duration(seconds: 1));
    _controller.stop();
    setState(() => result = Random().nextBool() ? "𝑲𝒆𝒚!" : "𝑰𝑯𝑯𝑯");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("𝑸𝒖𝒊𝒄𝒌 𝑻𝒐𝒔𝒔", style: TextStyle(fontSize: 28)),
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("𝑹𝒂𝒏𝒅𝒐𝒎 𝑫𝒆𝒄𝒊𝒔𝒊𝒐𝒏𝒔"),
                const SizedBox(height: 50),
                GestureDetector(
                  onTap: _flip,
                  child: RotationTransition(
                    turns: _controller,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [AppColors.secondary, AppColors.accent],
                        ),
                      ),
                      child: Center(
                        child: Text(
                          result,
                          style: const TextStyle(
                            fontSize: 36,
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
