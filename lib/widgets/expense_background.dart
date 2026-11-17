import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class ExpenseBackground extends StatelessWidget {
  final Widget child;
  final bool showFloatingElements;

  const ExpenseBackground({
    super.key,
    required this.child,
    this.showFloatingElements = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Soft Lilac Gradient Background matching screenshot
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: AppColors.pageBackgroundGradient,
          ),
        ),

        // 2. Pictorial Expense Background Elements
        if (showFloatingElements) ...[
          // Top right: Glowing purple cash/coin burst
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFC4B5FD).withOpacity(0.45),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Top left: Soft emerald/accent glow (from the screenshot's green accents)
          Positioned(
            top: 100,
            left: -50,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFA7F3D0).withOpacity(0.35),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Mid right: Floating pictorial wallet & card watermark
          Positioned(
            top: 280,
            right: 16,
            child: Opacity(
              opacity: 0.05,
              child: Icon(
                Icons.account_balance_wallet_rounded,
                size: 140,
                color: AppColors.primary,
              ),
            ),
          ),
          // Mid left: Floating pictorial coin watermark
          Positioned(
            top: 420,
            left: -20,
            child: Opacity(
              opacity: 0.05,
              child: Icon(
                Icons.monetization_on_rounded,
                size: 120,
                color: AppColors.accent,
              ),
            ),
          ),
          // Bottom right: Analytics chart watermark
          Positioned(
            bottom: 80,
            right: -20,
            child: Opacity(
              opacity: 0.04,
              child: Icon(
                Icons.insights_rounded,
                size: 160,
                color: AppColors.primary,
              ),
            ),
          ),
        ],

        // 3. Main Child Content with Overlay Safe Layer
        SafeArea(
          child: child,
        ),
      ],
    );
  }
}
