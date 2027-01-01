import 'package:flutter/material.dart';
import 'package:onboard_flutter/core/ui/app_styles.dart';

class BaseButton extends StatelessWidget {
  const BaseButton({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            backgroundColor: AppColors.orange,
            foregroundColor: AppColors.ink,
            textStyle: AppText.label,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Text(label),
        ),
      );
}
