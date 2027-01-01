import 'package:flutter/material.dart';
import 'package:onboard_flutter/core/ui/app_styles.dart';

class OnboardingSlideData {
  const OnboardingSlideData(this.title, this.description, this.icon);
  final String title;
  final String description;
  final IconData icon;
}

class OnboardingSlide extends StatelessWidget {
  const OnboardingSlide({required this.data, super.key});
  final OnboardingSlideData data;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 24)
                  .clamp(0.0, double.infinity)
                  .toDouble(),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(38),
                  decoration: const BoxDecoration(
                    color: AppColors.halo,
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(30),
                    decoration: const BoxDecoration(
                      color: AppColors.paper,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(data.icon, color: AppColors.purple, size: 64),
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: AppText.heading,
                ),
                const SizedBox(height: 12),
                Text(
                  data.description,
                  textAlign: TextAlign.center,
                  style: AppText.body,
                ),
              ],
            ),
          ),
        ),
      );
}
