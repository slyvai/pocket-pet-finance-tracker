import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'sign_in.dart'; // Import halaman Sign In
import 'sign_up.dart'; // Import halaman Sign Up


class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<String> _images = [
    'assets/images/onboarding_1.png',
    'assets/images/onboarding_2.png',
    'assets/images/onboarding_3.png',
  ];

  final List<List<String>> _description = [
    [
      'Welcome!',
      'Ready to turn boring money management into a fun daily game with Momo and Lala?'
    ],
    [
      'Say hello to your personal budget pal! Track your spending, hit your targets, and keep your pet happy.'
    ],
    [
      'Ready to make your money goals with super cute pets? Sign up now and start building your financial dream!'
    ],
  ];

  void _nextPage() {
    if (_currentPage < 2) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skip() {
    _controller.animateToPage(
      2,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FFF8),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: 3,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return _buildSlide(
                        image: _images[index],
                        height: constraints.maxHeight,
                      );
                    },
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      width: 45.w,
                      height: 11.h,
                      decoration: BoxDecoration(
                        color: _currentPage == index
                            ? const Color(0xFF64D45D)
                            : const Color(0xFFBFEFB8),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 28),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      _buildButton(
                        text: _currentPage == 2 ? 'Sign In' : 'Next',
                        filled: true,
                        onPressed: _currentPage == 2
                            ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SignInPage(),
                            ),
                          );
                        }
                            : _nextPage,
                      ),

                      const SizedBox(height: 12),

                      _buildButton(
                        text: _currentPage == 2 ? 'Sign Up' : 'Skip',
                        filled: false,
                        onPressed: _currentPage == 2
                            ? () {
                          // Navigasi langsung ke SignUpPage
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SignUpPage(),
                            ),
                          );
                        }
                            : _skip,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 70),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSlide({
    required String image,
    required double height,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30.w),
      child: Column(
        children: [

          SizedBox(height: 80.h),

          SizedBox(
            width: 326.64.w,
            height: 265.08.h,
            child: Image.asset(
              image,
              fit: BoxFit.contain,
            ),
          ),


          SizedBox(height: 60.h),


          SizedBox(
            width: 299.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _description[_currentPage].map((item) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          textAlign: TextAlign.center,
                          item,
                          style: TextStyle(
                            color: const Color(0xFF184A09),
                            fontSize: 20.sp,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required String text,
    required bool filled,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 336.w,
      height: 44.h,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: filled
              ? const Color(0xFFD3FFC5)
              : const Color(0xFFF9FFF8),
          foregroundColor: const Color(0xFF184A09),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(
              color: Color(0xFF318B16),
            ),
          ),
        ),
        child:
            Text(
              text,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
      ),
    );
  }
}