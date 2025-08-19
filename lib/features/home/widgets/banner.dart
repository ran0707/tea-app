import 'package:flutter/material.dart';

class HowToScanBanner extends StatelessWidget {
  const HowToScanBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F7FA), // Light blue, not too bright
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _ScanStep(icon: Icons.camera_alt_rounded, label: 'Capture'),
          _Arrow(),
          _ScanStep(icon: Icons.loop_rounded, label: 'Scan'),
          _Arrow(),
          _ScanStep(icon: Icons.check_circle_rounded, label: 'Result'),
        ],
      ),
    );
  }
}

class _ScanStep extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ScanStep({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: Colors.white,
          radius: 19,
          child: Icon(icon, color: Color(0xFF388E3C), size: 22),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: TextStyle(
            color: Colors.black87,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'Roboto',
          ),
        ),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.0),
      child: Icon(Icons.arrow_forward_rounded, size: 20, color: Colors.grey),
    );
  }
}
