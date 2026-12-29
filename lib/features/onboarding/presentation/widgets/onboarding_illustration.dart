import 'package:flutter/material.dart';
import 'package:shiftly/features/onboarding/presentation/models/onboarding_page_content.dart';
import 'package:shiftly/features/onboarding/presentation/widgets/onboarding_illustration_state.dart';

class OnboardingIllustration extends StatefulWidget {
  const OnboardingIllustration({required this.content, super.key});

  final OnboardingPageContent content;

  @override
  State<OnboardingIllustration> createState() => OnboardingIllustrationState();
}
