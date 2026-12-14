import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

import '../controllers/profile_controller.dart';
import 'components/profile_header.dart';
import 'components/profile_infocard.dart';
import '../models/profile.dart';
import '../../../core/network/api_client.dart';
import '../../auth/views/login_view.dart';

class ProfileView extends StatefulWidget {
  final ProfileController? profileController;
  const ProfileView({super.key, this.profileController});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  late Profile profile;
  late final ProfileController _profileController;

  @override
  void initState() {
    super.initState();
    _profileController = widget.profileController ?? ProfileController();
    _profileController.loadprofile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 64,
        backgroundColor: const Color(0xFFF7F8FC),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 10, bottom: 10),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF1E40AF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.badge_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
        titleSpacing: 8,
        title: const Text('Thông tin cá nhân'),
        titleTextStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Color(0xFF0F172A),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFF1E40AF),
              child: Icon(Icons.person_outline, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _profileController,
        builder: (context, _) {
          if (_profileController.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final profile = _profileController.profile;
          if (profile == null) {
            return Center(
              child: Text(
                _profileController.errorMessage ?? 'Chưa tải được hồ sơ',
              ),
            );
          }

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileHeader(profile: profile),
                  const SizedBox(height: 16),
                  ProfileInfoCard(
                    profile: profile,
                    profileController: _profileController,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ApiClient.setAuthToken(null); // Xóa token đang lưu
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const LoginView()),
                          (route) => false, // Xóa hết các màn trước đó
                        );
                      },
                      icon: const Icon(Icons.logout, color: Colors.red),
                      label: const Text(
                        'Đăng xuất',
                        style: TextStyle(color: Colors.red),
                      ),

                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
