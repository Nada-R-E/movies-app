import 'dart:async';
import 'package:flutter/material.dart';
import 'package:movie_app/domin/entities/movie_entity.dart';
import 'package:movie_app/injection_container.dart';
import 'package:movie_app/screens/profile.dart';
import 'package:movie_app/viewmodels/profile_library_state.dart';
import 'package:movie_app/viewmodels/profile_library_view_model.dart';
import 'package:movie_app/utiles/appColors.dart';
import 'package:movie_app/widgets/profile_widgets.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool _showHistory = false;
  bool _isLoading = true;
  String? _watchListError;
  List<MovieEntity> _watchList = [];
  List<MovieEntity> _history = [];
  late final ProfileLibraryViewModel _viewModel;
  late final StreamSubscription<ProfileLibraryState> _librarySubscription;

  @override
  void initState() {
    super.initState();
    _viewModel = sl<ProfileLibraryViewModel>();
    _librarySubscription = _viewModel.stream.listen(_onLibraryState);
    _viewModel.load();
  }

  @override
  void dispose() {
    _librarySubscription.cancel();
    _viewModel.close();
    super.dispose();
  }

  void _onLibraryState(ProfileLibraryState state) {
    if (!mounted) return;
    setState(() {
      _watchList = state.watchList;
      _history = state.history;
      _watchListError = state.watchListError;
      _isLoading = state.isLoading;
    });
  }

  Future<void> _signOut() async {
    await _viewModel.signOut();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('login', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: Appcolors.blackColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    width < 380 ? 16 : 22,
                    18,
                    width < 380 ? 16 : 22,
                    110,
                  ),
                  sliver: SliverList.list(
                    children: [
                      ProfileSummaryCard(
                        name: _viewModel.userName,
                        savedCount: _watchList.length,
                        historyCount: _history.length,
                        onEdit: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const Profile()),
                        ),
                        onSignOut: _signOut,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'My Library',
                        style: TextStyle(
                          color: Appcolors.whiteColor,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Your saved movies and recently viewed titles',
                        style: TextStyle(
                          color: Appcolors.whiteGrayColor,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 17),
                      ProfileLibraryTabs(
                        showHistory: _showHistory,
                        savedCount: _watchList.length,
                        historyCount: _history.length,
                        onSelect: (value) =>
                            setState(() => _showHistory = value),
                      ),
                      const SizedBox(height: 17),
                      ProfileLibraryBody(
                        state: ProfileLibraryState(
                          isLoading: _isLoading,
                          watchList: _watchList,
                          history: _history,
                          watchListError: _watchListError,
                        ),
                        showHistory: _showHistory,
                        columns: width < 420
                            ? 2
                            : width < 680
                            ? 3
                            : 4,
                        onRemove: _viewModel.remove,
                        onRetry: _viewModel.load,
                      ),
                    ],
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
