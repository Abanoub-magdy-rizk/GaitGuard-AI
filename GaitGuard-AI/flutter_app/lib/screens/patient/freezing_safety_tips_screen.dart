import 'package:flutter/material.dart';

import '../../core/app_assets.dart';
import '../../core/app_colors.dart';

class FreezingSafetyTipsScreen extends StatelessWidget {
  const FreezingSafetyTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tips = [
      const _SafetyTip(
        imagePath: AppAssets.lungs,
        title: '1. Take a deep breath',
        description: 'Relax your body and try to stay calm.',
      ),
      const _SafetyTip(
        imagePath: AppAssets.eye,
        title: '2. Focus on a point ahead',
        description: 'Look at a fixed point in front of you.',
      ),
      const _SafetyTip(
        imagePath: AppAssets.footsteps,
        title: '3. Take one step at a time',
        description: 'Shift your weight and take small steps.',
      ),
      const _SafetyTip(
        imagePath: AppAssets.music,
        title: '4. Use rhythm',
        description: 'Count out loud or use a rhythm to help your movement.',
      ),
      const _SafetyTip(
        imagePath: AppAssets.inquiry,
        title: '5. Ask for help if needed',
        description:
            'Hold onto something stable or ask someone for assistance.',
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.pageBackground(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            24,
            20,
            32 + MediaQuery.of(context).viewPadding.bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PageHeader(
                title: 'Stay Safe During Freezing',
                onBack: () => Navigator.pop(context),
              ),

              const SizedBox(height: 24),

              Container(
  width: double.infinity,
  height: 262,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(24),
    image: const DecorationImage(
      image: AssetImage(AppAssets.oldManStanding),
      fit: BoxFit.cover,
      alignment: Alignment.center,
    ),
  ),
  child: Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      color: Colors.white.withOpacity(0.12),
    ),
    child: const Padding(
      padding: EdgeInsets.fromLTRB(18, 36, 18, 18),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 150,
          child: Text(
            'Simple steps to\nhelp you regain\nmovement and\nstay safe.',
            style: TextStyle(
              color: Colors.black,
              fontSize: 16,
              height: 1.15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    ),
  ),
),

              const SizedBox(height: 20),

              ...tips.map(
                (tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SafetyTipCard(tip: tip),
                ),
              ),

              const SizedBox(height: 8),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF3FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.primaryBlue,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'These steps can help you stay safe during a freezing episode.',
                        style: TextStyle(
                          color: AppColors.primaryBlue,
                          fontSize: 12,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const _PageHeader({
    required this.title,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onBack,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          icon: const Icon(
            Icons.arrow_back,
            size: 30,
            color: Colors.black,
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _SafetyTip {
  final String imagePath;
  final String title;
  final String description;

  const _SafetyTip({
    required this.imagePath,
    required this.title,
    required this.description,
  });
}

class _SafetyTipCard extends StatelessWidget {
  final _SafetyTip tip;

  const _SafetyTipCard({
    required this.tip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 104),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            child: Center(
              child: Image.asset(
                tip.imagePath,
                width: 50,
                height: 50,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.image_not_supported_outlined,
                    size: 34,
                    color: AppColors.bodyGrey,
                  );
                },
              ),
            ),
          ),

          const SizedBox(width: 18),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tip.title,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  tip.description,
                  style: const TextStyle(
                    color: AppColors.bodyGrey,
                    fontSize: 16,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}