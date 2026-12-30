import 'package:flutter/material.dart';
import 'package:movie_app/injection_container.dart';
import 'package:movie_app/utiles/appAssets.dart';
import 'package:movie_app/utiles/appColors.dart';
import 'package:movie_app/utiles/dialog_utils.dart';
import 'package:movie_app/widgets/builtTextField.dart';
import 'package:movie_app/viewmodels/register_view_model.dart';
import 'package:movie_app/viewmodels/register_state.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final RegisterViewModel _viewModel = sl<RegisterViewModel>();
  bool isArabic = false;
  bool isObscure = true;

  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();

  bool _obscureConfirm = true;
  int _selectedAvatar = 1;

  final List<String> _avatarImages = [
    Appassets.avatar_8, //
    Appassets.avatar_1,
    Appassets.avatar_2,
  ];

  @override
  void dispose() {
    _viewModel.close();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final avatarRadius = screenWidth < 380 ? 34.0 : 44.0;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Appcolors.blackColor,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back, color: Appcolors.yellowColor),
        ),
        title: Text(
          'Register',
          style: TextStyle(color: Appcolors.yellowColor, fontSize: 16),
        ),
      ),
      backgroundColor: Appcolors.blackColor,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth < 380 ? 16 : 24,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (index) {
                      final isSelected = _selectedAvatar == index;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedAvatar = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: EdgeInsets.symmetric(
                            horizontal: isSelected ? 8 : 4,
                          ),
                          child: Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              CircleAvatar(
                                radius: isSelected
                                    ? avatarRadius
                                    : avatarRadius - 6,
                                backgroundImage: AssetImage(
                                  _avatarImages[index],
                                ),
                                backgroundColor: Colors.transparent,
                              ),
                              if (isSelected)
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: const BoxDecoration(
                                    color: Colors.amber,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    color: Colors.black,
                                    size: 11,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 8),
                  const Text(
                    "Avatar",
                    style: TextStyle(color: Appcolors.whiteColor, fontSize: 16),
                  ),

                  const SizedBox(height: 20),

                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        buildTextField(
                          'Name',
                          Appassets.name_icon,
                          nameController,
                          'Enter your Name',
                          false,
                          false,
                          null,
                        ),
                        const SizedBox(height: 12),

                        buildTextField(
                          'Email',
                          Appassets.mail_icon,
                          emailController,
                          'Enter your Email',
                          true,
                          false,
                          null,
                        ),
                        const SizedBox(height: 12),

                        buildTextField(
                          'Password',
                          Appassets.pass_icon,
                          passwordController,
                          'Enter your Password',
                          false,
                          isObscure,
                          () {
                            setState(() {
                              isObscure = !isObscure;
                            });
                          },
                        ),
                        const SizedBox(height: 12),

                        buildTextField(
                          'Confirm Password',
                          Appassets.pass_icon,
                          confirmController,
                          'Enter your Password',
                          false,
                          _obscureConfirm,
                          () {
                            setState(() {
                              _obscureConfirm = !_obscureConfirm;
                            });
                          },
                        ),
                        const SizedBox(height: 12),

                        buildTextField(
                          'Phone Number',
                          Appassets.phone_icon,
                          phoneController,
                          'Enter your Number',
                          false,
                          false,
                          null,
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          return register();
                        }
                      },
                      child: const Text(
                        "Create Account",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Already Have Account ? ",
                        style: TextStyle(color: Colors.white, fontSize: 13),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pushNamed('login'),
                        child: const Text(
                          "Login",
                          style: TextStyle(
                            color: Colors.amber,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Image.asset(Appassets.switcher),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void register() async {
    if (_formKey.currentState?.validate() != true) return;
    DialogUtils.showloading(context: context);
    final success = await _viewModel.register(
      name: nameController.text,
      email: emailController.text,
      password: passwordController.text,
      confirmPassword: confirmController.text,
      phone: phoneController.text,
      avatarId: [8, 1, 2][_selectedAvatar],
    );
    if (!mounted) return;
    DialogUtils.hideloading(context: context);
    if (success) {
      DialogUtils.showMessage(
        context: context,
        message: 'Register Successfully',
        posActionName: 'OK',
        posAction: () => Navigator.of(context).pushNamed('home'),
      );
      return;
    }
    final state = _viewModel.state;
    if (state case RegisterFailure(:final message)) {
      DialogUtils.showMessage(context: context, message: message);
    }
  }
}
