import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/auth_screen.dart';
import 'package:glimmcatcher/UI/Screen/Auth/binding/auth_binding.dart';
import 'package:glimmcatcher/UI/Screen/Auth/binding/change_password_binding.dart';
import 'package:glimmcatcher/UI/Screen/Auth/binding/forgot_otp_verify_binding.dart';
import 'package:glimmcatcher/UI/Screen/Auth/binding/otp_verify_binding.dart';
import 'package:glimmcatcher/UI/Screen/Auth/binding/reset_password_binding.dart';
import 'package:glimmcatcher/UI/Screen/Auth/binding/verify_binding.dart';
import 'package:glimmcatcher/UI/Screen/Auth/change_password_screen.dart';
import 'package:glimmcatcher/UI/Screen/Auth/forgot_otp_verify_screen.dart';
import 'package:glimmcatcher/UI/Screen/Auth/otp_verify_screen.dart';
import 'package:glimmcatcher/UI/Screen/Auth/reset_password_screen.dart';
import 'package:glimmcatcher/UI/Screen/Auth/verify_screen.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/binding/generate_ai_binding.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/binding/generate_image_video_binding.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/binding/text_screen_binding.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/binding/voice_binding.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/generate_ai_screen.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/generate_image_video_screen.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/text_screen.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/voice_screen.dart';
import 'package:glimmcatcher/UI/Screen/Home/binding/profile_update_binding.dart';
import 'package:glimmcatcher/UI/Screen/Home/profile_update_screen.dart';
import 'package:glimmcatcher/UI/Screen/Subscription/binding/subscription_binding.dart';
import 'package:glimmcatcher/UI/Screen/Subscription/subscription_screen.dart';
import 'package:glimmcatcher/UI/Screen/splash_screen.dart';


final List<GetPage> routes =[
  GetPage(name: AppRoutes.SPLASHSCREEN, page: ()=>  const SplashScreen()),
  GetPage(name: AppRoutes.AUTHPAGE, page: () => const AuthScreen(), binding: AuthBinding(),),
  GetPage(name: AppRoutes.VERIFY, page: () => const VerifyScreen(), binding: VerifyBinding(),),
  GetPage(name: AppRoutes.OTPVERIFY, page: () => OTPVerifyScreen(), binding: OtpVerifyBinding(),),
  GetPage(name: AppRoutes.FORGOTOTPVERIFY, page: () => OTPForgotVerifyScreen(), binding: ForgotOtpVerifyBinding(),),
  GetPage(name: AppRoutes.RESETPASSWORD, page: () => const ResetPasswordScreen(), binding: ResetPasswordBinding(),),
  GetPage(name: AppRoutes.PROFILEUPDATE, page: () => const ProfileUpdateScreen(), binding: ProfileUpdateBinding(),
    transition: Transition.rightToLeft, transitionDuration: const Duration(milliseconds: 300),),
  GetPage(name: AppRoutes.CHANGEPASSWORD, page: () => const ChangePasswordScreen(), binding: ChangePasswordBinding(),),
  GetPage(name: AppRoutes.SUBSCRIPTION, page: () => const SubscriptionScreen(), binding: SubscriptionBinding(),
    transition: Transition.rightToLeft, transitionDuration: const Duration(milliseconds: 300),),
  GetPage(name: AppRoutes.GENERATE_AI, page: () => const GenerateAiScreen(), binding: GenerateAiBinding(),),
  GetPage(name: AppRoutes.VOICE_SCREEN, page: () =>  VoiceScreen(), binding: VoiceBinding(),),
  GetPage(name: AppRoutes.IMAGE_VIDEO_SCREEN, page: () => const GenerateImageVideoScreen(), binding: GenerateImageVideoBinding(),),
  GetPage(name: AppRoutes.TEXT_SCREEN, page: () => const TextScreen(), binding: TextScreenBinding(),),

];


class AppRoutes {
  AppRoutes._();
  static const String SPLASHSCREEN = "/";
  static const String AUTHPAGE = "/auth";
  static const String VERIFY = "/verify";
  static const String OTPVERIFY = "/otpVerify";
  static const String FORGOTOTPVERIFY = "/forgotOtpVerify";
  static const String RESETPASSWORD = "/resetPassword";
  static const String PROFILEUPDATE = '/profile-update';
  static const String CHANGEPASSWORD = '/changePassword';
  static const String SUBSCRIPTION = '/subscription';
  static const String GENERATE_AI = '/generate-ai';
  static const String VOICE_SCREEN = '/voice-screen';
  static const String IMAGE_VIDEO_SCREEN = '/image-video-screen';
  static const String TEXT_SCREEN = '/text-screen';
}
