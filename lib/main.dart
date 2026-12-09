import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'pages/get_started_page.dart';

void main() {
  runApp(
    ScreenUtilInit(
      designSize: const Size(402, 874),
      minTextAdapt: true,
      builder: (context, child) {
        return MaterialApp(
          title: "Pet Pocket",
          debugShowCheckedModeBanner: false,
          home: child,

          theme: ThemeData(
            scaffoldBackgroundColor: const Color(0xFFF1FFF0),
          )
        );
      },
      child: const GetStartedPage(),
    ),
  );
}