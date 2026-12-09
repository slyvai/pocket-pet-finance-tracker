import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'onboarding_page.dart';

class GetStartedPage extends StatelessWidget {
  const GetStartedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FFF8),

      body: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: -135,
            top: -102,
            child: ClipPath(
              clipper: TopCurveClipper(),
              child: Container(
                width: 669.w,
                height: 257.h,
                color: const Color(0xFFD3FFC5),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),

                  SizedBox(
                    width: 350.w,
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Start To\nManage Your\nMoney! ',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 44.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF318B16),
                              height: 1.5,
                            ),
                          ),
                          TextSpan(
                            text: 'With Pets!',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0AB515),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 23),

                  SizedBox(
                    width: 172.w,
                    height: 44.h,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const OnboardingPage(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD3FFC5),
                        foregroundColor: const Color(0xFF184A09),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(
                            color: Color(0xFF318B16),
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        "Let's GO!",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const Spacer(flex: 3),
                ],
              ),
            ),
          ),

          Positioned(
            left: 66.73.w,
            top: 509.66.h,
            child: Image.asset(
              'assets/images/pet.png',
              width: 469.52.w,
              height: 494.09.h,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
class TopCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.lineTo(0, size.height - 30);

    path.quadraticBezierTo(
      size.width / 2,
      size.height + 30,
      size.width,
      size.height - 30,
    );

    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(
      covariant CustomClipper<Path> oldClipper,
      ) => false;
}