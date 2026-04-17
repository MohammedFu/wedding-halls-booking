import 'package:animations/animations.dart';
import 'package:awesome_extensions/awesome_extensions.dart';
import 'package:flutter/material.dart';
import 'package:frontend/common/view/app_colors.dart';
import 'package:frontend/common/view/dta_button.dart';
import 'package:frontend/common/view/onion_dome_clipper.dart';
import 'package:frontend/constants/assets.dart';
import 'package:frontend/features/auth/view/login_dialog.dart';
import 'package:frontend/features/auth/view/sign_up_dialog.dart';
import 'package:frontend/utils/extensions.dart';

class AuthenticationScreen extends StatelessWidget {
  const AuthenticationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Pink background (useful for cover-up when screen resolution is
          // bigger than image resolution)
          SizedBox.expand(child: ColoredBox(color: appColors.backgroundPink)),

          // Pink background image
          SizedBox.expand(
            child: Image.asset(Assets.imageAuthBg, fit: BoxFit.fitHeight),
          ),

          // Golden border
          ClipPath(
            clipper: const OnionDomeClipper(),
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(Assets.imageAuthBgBorder),
                  fit: BoxFit.cover,
                ),
              ),
              constraints: const BoxConstraints(
                maxWidth: 375,
                maxHeight: 812,
              ),
              width: context.width * 0.9,
              height: context.height * 0.9,
              child: Padding(
                padding: const EdgeInsets.all(10),
                // White container
                child: ClipPath(
                  clipper: const OnionDomeClipper(),
                  child: Container(
                    alignment: Alignment.center,
                    width: double.infinity,
                    height: double.infinity,
                    color: appColors.primaryLight,
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 180),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 80,
                              ),
                              child: Text(
                                context.l10n.appName,
                                style: TextStyle(
                                  color: appColors.primaryDark,
                                  fontSize: 30,
                                  fontFamily: context.displayFontFamily,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                              ),
                            ),
                            const SizedBox(height: 19),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 40),
                              child: Text(
                                context.l10n.authHeroSubtitle,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: context.decorativeFontFamily,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 5,
                              ),
                            ),
                            const SizedBox(height: 19),
                            DTAButton.filled(
                              text: context.l10n.signUp,
                              onTap: () => showModal<void>(
                                context: context,
                                builder: (_) => const SignUpDialog(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            DTAButton.outlined(
                              text: context.l10n.login,
                              onTap: () => showModal<void>(
                                context: context,
                                builder: (_) => const LoginDialog(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Positioned(
          //   bottom: -92,
          //   child: SizedBox(
          //     width: 600,
          //     height: 310,
          //     child: Image.asset(
          //       Assets.imageFlowers,
          //       fit: BoxFit.cover,
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}
