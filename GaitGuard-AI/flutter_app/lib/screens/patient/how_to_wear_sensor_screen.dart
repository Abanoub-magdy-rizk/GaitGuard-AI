import 'package:flutter/material.dart';

import '../../core/app_assets.dart';
import '../../core/app_colors.dart';
import '../../services/app_settings_service.dart';

class HowToWearSensorScreen extends StatefulWidget {
  const HowToWearSensorScreen({super.key});

  @override
  State<HowToWearSensorScreen> createState() => _HowToWearSensorScreenState();
}

class _HowToWearSensorScreenState extends State<HowToWearSensorScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next(int total) {
    if (_index == total - 1) {
      Navigator.pop(context);
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: AppSettingsService.instance.language,
      builder: (context, language, _) {
        final isArabic = language == AppLanguage.arabic;
        final steps = _steps(isArabic);

        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            backgroundColor: AppColors.pageBackground(context),
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  20 + MediaQuery.of(context).viewPadding.bottom,
                ),
                child: Column(
                  children: [
                    _PageHeader(
                      title: isArabic ? 'طريقة لبس الجهاز' : 'How to wear the device',
                      subtitle: isArabic
                          ? 'اتبع الخطوات بالترتيب قبل بدء جلسة المشي.'
                          : 'Follow the steps before starting a walking session.',
                      onBack: () => Navigator.pop(context),
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: PageView.builder(
                        controller: _controller,
                        itemCount: steps.length,
                        onPageChanged: (value) => setState(() => _index = value),
                        itemBuilder: (context, index) {
                          return _WearStepPage(
                            step: steps[index],
                            currentIndex: index,
                            total: steps.length,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        steps.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _index ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _index
                                ? AppColors.primaryBlue
                                : AppColors.border(context),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        if (_index > 0)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                _controller.previousPage(
                                  duration: const Duration(milliseconds: 240),
                                  curve: Curves.easeOut,
                                );
                              },
                              child: Text(isArabic ? 'السابق' : 'Back'),
                            ),
                          ),
                        if (_index > 0) const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _next(steps.length),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryBlue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              _index == steps.length - 1
                                  ? (isArabic ? 'تم' : 'Done')
                                  : (isArabic ? 'التالي' : 'Next'),
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<_WearStep> _steps(bool ar) {
    if (ar) {
      return const [
        _WearStep(
          icon: Icons.accessibility_new_rounded,
          title: 'البس الجهاز في الرجل الشمال',
          description: 'ثبت الجهاز على الرجل الشمال من الخارج، قريب من منطقة الكاحل، عشان يقرأ حركة المشي بدقة.',
          imagePath: AppAssets.foot1,
          tip: 'المكان الصحيح: الرجل الشمال، فوق عظمة الكاحل قليلًا.',
        ),
        _WearStep(
          icon: Icons.arrow_upward_rounded,
          title: 'اتجاه السهم لأعلى',
          description: 'لازم السهم الموجود على الجهاز يبقى لفوق ناحية الركبة، مش لتحت ناحية القدم.',
          imagePath: AppAssets.foot2,
          tip: 'لو السهم بالعكس، قراءات الحساس ممكن تبقى غلط.',
        ),
        _WearStep(
          icon: Icons.vibration_rounded,
          title: 'مكان موتور الاهتزاز الأول',
          description: 'خلي موتور الاهتزاز الأول لامس الجلد من الناحية الداخلية للكاحل عشان المريض يحس بسرعة.',
          imagePath: AppAssets.watch,
          tip: 'لازم يكون لامس الجلد أو قريب جدًا منه.',
        ),
        _WearStep(
          icon: Icons.vibration_rounded,
          title: 'مكان موتور الاهتزاز الثاني',
          description: 'خلي الموتور الثاني على الناحية الخارجية للكاحل، بحيث التنبيه يوصل للمريض من ناحيتين.',
          imagePath: AppAssets.watch,
          tip: 'الموتورين يساعدوا المريض يحس بالتنبيه أسرع.',
        ),
        _WearStep(
          icon: Icons.done_all_rounded,
          title: 'اختبار قبل المشي',
          description: 'بعد اللبس، افتح Hardware Test وجرب Motor 1 و Motor 2 و Buzzer قبل بدء الجلسة.',
          imagePath: AppAssets.battery,
          tip: 'لو المريض حس بالاهتزاز بوضوح، ابدأ جلسة المشي.',
        ),
      ];
    }

    return const [
      _WearStep(
        icon: Icons.accessibility_new_rounded,
        title: 'Wear it on the left leg',
        description: 'Place the device on the outside of the left ankle, slightly above the ankle bone, for accurate gait tracking.',
        imagePath: AppAssets.foot1,
        tip: 'Correct position: left leg, just above the ankle bone.',
      ),
      _WearStep(
        icon: Icons.arrow_upward_rounded,
        title: 'Keep the arrow upward',
        description: 'The arrow on the device must point upward toward the knee, not downward toward the foot.',
        imagePath: AppAssets.foot2,
        tip: 'Wrong direction may affect sensor readings.',
      ),
      _WearStep(
        icon: Icons.vibration_rounded,
        title: 'Vibration motor 1 position',
        description: 'Motor 1 should touch the inner ankle area so the patient feels the vibration quickly.',
        imagePath: AppAssets.watch,
        tip: 'The motor should touch the skin or be very close to it.',
      ),
      _WearStep(
        icon: Icons.vibration_rounded,
        title: 'Vibration motor 2 position',
        description: 'Motor 2 should be placed on the outer ankle side to alert the patient from both sides.',
        imagePath: AppAssets.watch,
        tip: 'Two motors make the cue easier to feel.',
      ),
      _WearStep(
        icon: Icons.done_all_rounded,
        title: 'Test before walking',
        description: 'After wearing it, open Hardware Test and test Motor 1, Motor 2, and Buzzer before starting the session.',
        imagePath: AppAssets.battery,
        tip: 'Start walking only when the patient feels the vibration clearly.',
      ),
    ];
  }
}

class _PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onBack;

  const _PageHeader({
    required this.title,
    required this.subtitle,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          onPressed: onBack,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          icon: Icon(Icons.arrow_back, size: 30, color: AppColors.icon(context)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.primaryText(context),
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  color: AppColors.secondaryText(context),
                  fontSize: 13,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WearStep {
  final IconData icon;
  final String title;
  final String description;
  final String imagePath;
  final String tip;

  const _WearStep({
    required this.icon,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.tip,
  });
}

class _WearStepPage extends StatelessWidget {
  final _WearStep step;
  final int currentIndex;
  final int total;

  const _WearStepPage({
    required this.step,
    required this.currentIndex,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(AppColors.isDark(context) ? 0.22 : 0.06),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.lightBlue,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(step.icon, color: AppColors.primaryBlue, size: 26),
              ),
              const SizedBox(width: 12),
              Text(
                '${currentIndex + 1}/$total',
                style: TextStyle(
                  color: AppColors.secondaryText(context),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: Center(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.softCardBackground(context),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Image.asset(
                  step.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.image_not_supported_outlined,
                      size: 70,
                      color: AppColors.secondaryText(context),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            step.title,
            style: TextStyle(
              color: AppColors.primaryText(context),
              fontSize: 22,
              height: 1.2,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            step.description,
            style: TextStyle(
              color: AppColors.secondaryText(context),
              fontSize: 15,
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(AppColors.isDark(context) ? 0.22 : 0.10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primaryBlue.withOpacity(0.22)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: AppColors.primaryBlue),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    step.tip,
                    style: TextStyle(
                      color: AppColors.primaryText(context),
                      fontSize: 13,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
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
}
