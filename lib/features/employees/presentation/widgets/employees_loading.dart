import 'package:flutter/material.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/widgets/app_shimmer.dart';

class EmployeesLoadingView extends StatelessWidget {
  const EmployeesLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final fill = AppPalette.of(context).field;
    Widget line(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
      ),
    );
    return AppShimmer(
      label: 'Loading employees',
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: 6,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, _) => Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: fill.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(AppRadii.l),
          ),
          child: Row(
            children: [
              const CircleAvatar(radius: 22, backgroundColor: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    line(140, 14),
                    const SizedBox(height: 8),
                    line(96, 10),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              line(60, 22),
            ],
          ),
        ),
      ),
    );
  }
}
