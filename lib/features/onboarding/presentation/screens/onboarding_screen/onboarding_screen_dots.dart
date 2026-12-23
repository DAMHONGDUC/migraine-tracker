part of 'onboarding_screen.dart';

class _Dots extends StatelessWidget {
  const _Dots({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < OnboardingScreen._pageCount; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            margin: EdgeInsets.symmetric(horizontal: SDSpacingConstant.w4),
            width: i == current ? SDSpacingConstant.w20 : SDSpacingConstant.w8,
            height: SDSpacingConstant.h8,
            decoration: BoxDecoration(
              color: i == current
                  ? context.palette.primary
                  : context.palette.segment,
              borderRadius: BorderRadius.circular(SDSpacingConstant.r4),
            ),
          ),
      ],
    );
  }
}
