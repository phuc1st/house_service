import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:project/shared/routing/app_router.dart';
import 'package:project/shared/widgets/app_primary_button.dart';
import 'data/models/registration_data.dart';
import 'presentation/providers/auth_provider.dart';

class RegisterStep2Screen extends ConsumerStatefulWidget {
  final Object? registrationData;

  const RegisterStep2Screen({super.key, this.registrationData});

  @override
  ConsumerState<RegisterStep2Screen> createState() => _RegisterStep2ScreenState();
}

class _RegisterStep2ScreenState extends ConsumerState<RegisterStep2Screen> {
  late final TextEditingController passwordController;
  late final TextEditingController confirmPasswordController;
  late final ValueNotifier<bool> obscurePassword;
  late final ValueNotifier<bool> obscureConfirmPassword;

  @override
  void initState() {
    super.initState();
    passwordController = TextEditingController();
    confirmPasswordController = TextEditingController();
    obscurePassword = ValueNotifier<bool>(true);
    obscureConfirmPassword = ValueNotifier<bool>(true);
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    obscurePassword.dispose();
    obscureConfirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registerState = ref.watch(registerUserProvider);

    // Listen for state changes
    ref.listen<RegisterState>(
      registerUserProvider,
      (previous, next) {
        if (next.data != null && !next.isLoading) {
          // Success
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đăng ký thành công!')),
          );
          context.go(AppRouter.login);
        }

        if (next.error != null && !next.isLoading) {
          // Error
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi: ${next.error}')),
          );
        }
      },
    );

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFFFFE4F0),
              Color(0xFFFFE4D1),
              Color(0xFFE4F0FF),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 400),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFFFFE4F0),
                      Color(0xFFFFE4D1),
                      Color(0xFFE4F0FF),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Close button
                    Positioned(
                      top: 16,
                      right: 16,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.black87),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    // Content
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          // Title
                          const Text(
                            'DaNaHouse',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFB23D0A),
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Subtitle
                          const Text(
                            'MaroMart, cách dễ dàng để mọi người mua, bán và kết nối với nhau.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFFB23D0A),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 32),
                          // Password input
                          ValueListenableBuilder<bool>(
                            valueListenable: obscurePassword,
                            builder: (context, isObscure, child) {
                              return TextField(
                                controller: passwordController,
                                obscureText: isObscure,
                                decoration: InputDecoration(
                                  hintText: 'Mật khẩu',
                                  hintStyle: const TextStyle(
                                    color: Color(0xFFB23D0A),
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFB23D0A),
                                      width: 2,
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      isObscure
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: Colors.grey.shade600,
                                    ),
                                    onPressed: () {
                                      obscurePassword.value =
                                          !obscurePassword.value;
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          // Confirm password input
                          ValueListenableBuilder<bool>(
                            valueListenable: obscureConfirmPassword,
                            builder: (context, isObscure, child) {
                              return TextField(
                                controller: confirmPasswordController,
                                obscureText: isObscure,
                                decoration: InputDecoration(
                                  hintText: 'Nhập lại mật khẩu',
                                  hintStyle: const TextStyle(
                                    color: Color(0xFFB23D0A),
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFB23D0A),
                                      width: 2,
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      isObscure
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: Colors.grey.shade600,
                                    ),
                                    onPressed: () {
                                      obscureConfirmPassword.value =
                                          !obscureConfirmPassword.value;
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 32),
                          // Complete button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: registerState.isLoading
                                  ? null
                                  : () async {
                                      // Validate passwords
                                      if (passwordController.text.isEmpty ||
                                          confirmPasswordController.text.isEmpty) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Vui lòng nhập mật khẩu'),
                                          ),
                                        );
                                        return;
                                      }

                                      if (passwordController.text !=
                                          confirmPasswordController.text) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Mật khẩu không khớp'),
                                          ),
                                        );
                                        return;
                                      }

                                      if (passwordController.text.length < 6) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Mật khẩu phải có ít nhất 6 ký tự'),
                                          ),
                                        );
                                        return;
                                      }

                                      // Get registration data from step 1
                                      final regData = widget.registrationData;
                                      if (regData == null || regData is! RegistrationData) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Dữ liệu đăng ký không hợp lệ'),
                                          ),
                                        );
                                        return;
                                      }

                                      // Call Register API
                                      await ref.read(registerUserProvider.notifier).submit(
                                            name: regData.name,
                                            email: regData.email,
                                            phone: regData.phone,
                                            gender: regData.gender,
                                            password: passwordController.text,
                                            role: regData.role,
                                          );
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFFB23D0A),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              child: registerState.isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          Color(0xFFB23D0A),
                                        ),
                                      ),
                                    )
                                  : const Text('Hoàn Thành'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

