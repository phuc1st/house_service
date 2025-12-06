import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:project/features/order_payment/order_payment_router.dart';
import 'package:project/features/staff/staff_router.dart';
import 'package:project/shared/routing/app_router.dart';
import 'package:project/shared/widgets/app_primary_button.dart';
import 'presentation/providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late final TextEditingController phoneController;
  late final TextEditingController passwordController;
  late final ValueNotifier<bool> obscurePassword;

  @override
  void initState() {
    super.initState();
    phoneController = TextEditingController();
    passwordController = TextEditingController();
    obscurePassword = ValueNotifier<bool>(true);
  }

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    obscurePassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loginState = ref.watch(loginUserProvider);
    final theme = Theme.of(context);

    // Listen for login state changes
    ref.listen<LoginState>(
      loginUserProvider,
      (previous, next) {
        if (next.data != null && !next.isLoading) {
          // Success - Navigate based on role
          final role = next.data!.role;
          
          // Save user to currentUserProvider
          ref.read(currentUserProvider.notifier).setUser(next.data!);
          
          if (role == 'CUSTOMER') {
            context.go(OrderPaymentRouter.home);
          } else if (role == 'STAFF') {
            context.go(StaffRouter.dashboard);
          } else {
            // Unknown role
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Role không hợp lệ')),
            );
          }
        }

        if (next.error != null && !next.isLoading) {
          // Error
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Đăng nhập thất bại: ${next.error}')),
          );
        }
      },
    );

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFFFE4D1), Color(0xFFE4F0FF)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Close button
              Positioned(
                top: 16,
                right: 16,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.black87),
                  onPressed: () {
                    context.go(AppRouter.welcome);
                  },
                ),
              ),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    const SizedBox(height: 60),
                    // Title
                    const Text(
                      'DaNaHouse',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB23D0A),
                      ),
                    ),
                    const SizedBox(height: 48),
                    // Phone input
                    TextField(
                      controller: phoneController,
                      decoration: InputDecoration(
                        hintText: '0399613809',
                        hintStyle: const TextStyle(color: Color(0xFFB23D0A)),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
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
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    // Password input
                    ValueListenableBuilder<bool>(
                      valueListenable: obscurePassword,
                      builder: (context, isObscure, child) {
                        return TextField(
                          controller: passwordController,
                          obscureText: isObscure,
                          decoration: InputDecoration(
                            hintText: 'abcdefgh',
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
                    const SizedBox(height: 32),
                    // Login button
                    AppPrimaryButton(
                      label: loginState.isLoading ? 'Đang đăng nhập...' : 'Đăng Nhập',
                      onPressed: loginState.isLoading
                          ? null
                          : () async {
                              // Validate inputs
                              if (phoneController.text.isEmpty ||
                                  passwordController.text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Vui lòng nhập số điện thoại và mật khẩu'),
                                  ),
                                );
                                return;
                              }

                              // Call Login API
                              await ref.read(loginUserProvider.notifier).submit(
                                    phone: phoneController.text,
                                    password: passwordController.text,
                                  );
                            },
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    const SizedBox(height: 16),
                    // Forgot password link
                    Center(
                      child: TextButton(
                        onPressed: () {
                          // Handle forgot password
                        },
                        child: Text(
                          'Quên mật khẩu',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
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
