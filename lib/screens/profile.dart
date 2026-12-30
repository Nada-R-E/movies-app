import 'package:flutter/material.dart';
import 'package:movie_app/injection_container.dart';
import 'package:movie_app/utiles/appAssets.dart';
import 'package:movie_app/utiles/appColors.dart';
import 'package:movie_app/viewmodels/profile_edit_state.dart';
import 'package:movie_app/viewmodels/profile_edit_view_model.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final ProfileEditViewModel _viewModel = sl<ProfileEditViewModel>();
  String selectedAvatar = Appassets.avatar_8;
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: _viewModel.currentName);
    _phoneController = TextEditingController(text: _viewModel.currentPhone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _viewModel.close();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    final saved = await _viewModel.save(_nameController.text);
    if (!mounted) return;
    setState(() => _isSaving = false);
    final message = switch (_viewModel.state) {
      ProfileEditFailed(:final message) => message,
      _ when saved => 'Profile updated.',
      _ => 'Could not update profile.',
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: Appcolors.blackColor,
      appBar: AppBar(
        backgroundColor: Appcolors.blackColor,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back, color: Appcolors.yellowColor),
        ),
        title: const Text(
          'Update Profile',
          style: TextStyle(color: Appcolors.yellowColor, fontSize: 16),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: [
              GestureDetector(
                onTap: () => _showAvatarPicker(context),
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: width < 360 ? 48 : 58,
                      backgroundColor: Appcolors.grayColor,
                      backgroundImage: AssetImage(selectedAvatar),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Appcolors.yellowColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit,
                        size: 16,
                        color: Appcolors.blackColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose Avatar',
                style: TextStyle(color: Appcolors.whiteGrayColor),
              ),
              const SizedBox(height: 24),
              _ProfileField(
                controller: _nameController,
                hint: 'Name',
                icon: Appassets.name_icon,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),
              _ProfileField(
                controller: _phoneController,
                hint: 'Phone Number',
                icon: Appassets.phone_icon,
                keyboardType: TextInputType.phone,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed('forgetPass'),
                  child: const Text(
                    'Reset Password',
                    style: TextStyle(color: Appcolors.whiteColor, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () => _showDeleteAccountNotice(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Appcolors.redColor,
                    side: const BorderSide(color: Appcolors.redColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Delete Account',
                    style: TextStyle(fontSize: 17),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Appcolors.yellowColor,
                    foregroundColor: Appcolors.blackColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Appcolors.blackColor,
                          ),
                        )
                      : const Text(
                          'Update Data',
                          style: TextStyle(fontSize: 17),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteAccountNotice(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Appcolors.grayColor,
        title: const Text(
          'Delete account',
          style: TextStyle(color: Appcolors.whiteColor),
        ),
        content: const Text(
          'Account deletion needs a recent sign in. Contact support or sign in again before deleting your account.',
          style: TextStyle(color: Appcolors.whiteGrayColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: Appcolors.yellowColor),
            ),
          ),
        ],
      ),
    );
  }

  void _showAvatarPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Appcolors.grayColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: SizedBox(
          height: 350,
          child: GridView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: 9,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            itemBuilder: (context, index) {
              final avatarPath = 'assets/images/avatar_${index + 1}.png';
              final isSelected = selectedAvatar == avatarPath;
              return InkWell(
                onTap: () {
                  setState(() => selectedAvatar = avatarPath);
                  Navigator.pop(context);
                },
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Appcolors.blackColor
                        : Colors.transparent,
                    border: Border.all(
                      color: isSelected
                          ? Appcolors.yellowColor
                          : Appcolors.whiteGrayColor,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Image.asset(avatarPath, fit: BoxFit.contain),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String icon;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;

  const _ProfileField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.done,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    cursorColor: Appcolors.yellowColor,
    style: const TextStyle(color: Appcolors.whiteColor, fontSize: 16),
    decoration: InputDecoration(
      prefixIcon: Padding(
        padding: const EdgeInsets.all(12),
        child: Image.asset(icon, width: 20, height: 20),
      ),
      hintText: hint,
      hintStyle: const TextStyle(color: Appcolors.whiteGrayColor),
      filled: true,
      fillColor: Appcolors.grayColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Appcolors.yellowColor),
      ),
    ),
  );
}
