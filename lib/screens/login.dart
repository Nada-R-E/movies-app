import 'package:flutter/material.dart';
import 'package:movie_app/injection_container.dart';
import 'package:movie_app/screens/register.dart';
import 'package:movie_app/utiles/appAssets.dart';
import 'package:movie_app/utiles/dialog_utils.dart';
import 'package:movie_app/widgets/builtTextField.dart';
import 'package:movie_app/viewmodels/login_state.dart';
import 'package:movie_app/viewmodels/login_view_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final LoginViewModel _viewModel = sl<LoginViewModel>();
  bool isArabic = false;
  bool isObscure = true;

  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    _viewModel.close();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121312),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 60),

                Image.asset(
                  Appassets.play_icon,
                  width: 82,
                  height: 82,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 40),

                buildTextField(
                  'Email',
                  Appassets.mail_icon,
                  emailController,
                  'Enter your Email',
                  true,
                  false,
                  null,
                ),
                const SizedBox(height: 16),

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

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () =>
                        Navigator.of(context).pushNamed('forgetPass'),
                    child: const Text(
                      "Forget Password ?",
                      style: TextStyle(color: Colors.amber, fontSize: 13),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        return login();
                      }
                    },
                    child: const Text(
                      "Login",
                      style: TextStyle(color: Colors.black, fontSize: 20),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't Have Account ? ",
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RegisterScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        "Create One",
                        style: TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Row(
                  children: const [
                    Expanded(
                      child: Divider(
                        color: Colors.amber,
                        thickness: 1.12,
                        indent: 90,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        "OR",
                        style: TextStyle(color: Colors.amber, fontSize: 15),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: Colors.amber,
                        thickness: 1.12,
                        endIndent: 80,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () {},
                    child: Row(
                      spacing: 12,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(Appassets.google_icon),
                        Text(
                          "Login With Google",
                          style: TextStyle(color: Colors.black, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                Image.asset(Appassets.switcher),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void login() async {
    if (_formKey.currentState?.validate() == true) {
      DialogUtils.showloading(context: context);
      final success = await _viewModel.login(
        email: emailController.text,
        password: passwordController.text,
      );
      if (!mounted) return;
      DialogUtils.hideloading(context: context);
      if (success) {
        DialogUtils.showMessage(
          context: context,
          message: 'Login Successfully',
          posActionName: 'Ok',
          posAction: () {
            Navigator.of(context).pushNamed('navBar');
          },
        );
      } else if (_viewModel.state case LoginFailure(:final message)) {
        DialogUtils.showMessage(context: context, message: message);
      }
    }
  }
}
