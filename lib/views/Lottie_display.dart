import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class LottieDisplay extends StatefulWidget {
  const LottieDisplay({Key? key}) : super(key: key);

  @override
  State<LottieDisplay> createState() => _LottieDisplayState();
}

class _LottieDisplayState extends State<LottieDisplay> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Lottie.asset('assets/images/place.json'),
      ),
    );
  }
}
