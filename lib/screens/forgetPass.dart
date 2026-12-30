import 'package:flutter/material.dart';
import 'package:movie_app/injection_container.dart';
import 'package:movie_app/utiles/appAssets.dart';
import 'package:movie_app/utiles/appColors.dart';
import 'package:movie_app/viewmodels/password_reset_state.dart';
import 'package:movie_app/viewmodels/password_reset_view_model.dart';

class Forgetpass extends StatefulWidget {
  const Forgetpass({super.key});

  @override
  State<Forgetpass> createState() => _ForgetpassState();
}

class _ForgetpassState extends State<Forgetpass> {
  final PasswordResetViewModel _viewModel = sl<PasswordResetViewModel>();
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _emailController.dispose();
    _viewModel.close();
    super.dispose();
  }

  Future<void> _sendResetEmail() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSending = true);
    final sent = await _viewModel.send(_emailController.text);
    if (!mounted) return;
    setState(() => _isSending = false);
    final message = switch (_viewModel.state) {
      PasswordResetFailed(:final message) => message,
      _ when sent => 'Password reset email sent.',
      _ => 'Could not send reset email.',
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: Appcolors.blackColor,
      appBar: AppBar(
        backgroundColor: Appcolors.blackColor,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back, color: Appcolors.yellowColor),
        ),
        title: const Text(
          'Forget Password',
          style: TextStyle(color: Appcolors.yellowColor, fontSize: 16),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24,
            12,
            24,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: size.height * 0.38),
                  child: Image.asset(Appassets.forgetPass, fit: BoxFit.contain),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  style: const TextStyle(color: Appcolors.whiteColor),
                  cursorColor: Appcolors.yellowColor,
                  decoration: InputDecoration(
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Image.asset(Appassets.mail_icon),
                    ),
                    hintText: 'Email',
                    hintStyle: const TextStyle(color: Appcolors.whiteColor),
                    filled: true,
                    fillColor: Appcolors.grayColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: Appcolors.yellowColor,
                      ),
                    ),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) return 'Enter your email';
                    if (!email.contains('@') || !email.contains('.')) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _sendResetEmail(),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isSending ? null : _sendResetEmail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Appcolors.yellowColor,
                      foregroundColor: Appcolors.blackColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: _isSending
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Appcolors.blackColor,
                            ),
                          )
                        : const Text(
                            'Verify Email',
                            style: TextStyle(fontSize: 18),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
