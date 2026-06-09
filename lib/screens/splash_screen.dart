import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      final auth = Provider.of<AuthProvider>(context, listen: false);
      context.go(auth.isLoggedIn ? '/scan' : '/login');
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color iconBg = Color(0xFFD3EEF8);
    const Color iconBorder = Color(0xFF86CBEF);
    const Color iconBlue = Color(0xFF149DDB);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FF),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 118,
              height: 118,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(34),
                border: Border.all(
                  color: iconBorder,
                  width: 2.5,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.layers_rounded,
                  size: 58,
                  color: iconBlue,
                ),
              ),
            ),
            const SizedBox(height: 26),
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
                children: [
                  TextSpan(
                    text: 'Med.',
                    style: TextStyle(color: Color(0xFF111111)),
                  ),
                  TextSpan(
                    text: 'AI',
                    style: TextStyle(color: Color(0xFF149DDB)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}