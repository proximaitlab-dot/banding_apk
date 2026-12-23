import 'package:flutter/material.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/di/injection_container.dart';
import '../bloc/student_profile/student_profile_bloc.dart';
import '../bloc/student_profile/student_profile_event.dart';
import '../bloc/student_profile/student_profile_state.dart';
import 'student_profile_edit_page.dart';

class StudentProfilePage extends StatelessWidget {
  const StudentProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          sl<StudentProfileBloc>()..add(GetStudentProfileEvent()),
      child: const StudentProfileView(),
    );
  }
}

class StudentProfileView extends StatelessWidget {
  const StudentProfileView({super.key});

  Future<void> _openEditProfile(BuildContext context) async {
    final currentState = context.read<StudentProfileBloc>().state;
    if (currentState is! StudentProfileLoaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile is not loaded yet')),
      );
      return;
    }

    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => BlocProvider.value(
          value: context.read<StudentProfileBloc>(),
          child: StudentProfileEditPage(profile: currentState.profile),
        ),
      ),
    );

    if (updated == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _openEditProfile(context),
          ),
        ],
      ),
      body: BlocBuilder<StudentProfileBloc, StudentProfileState>(
        builder: (context, state) {
          if (state is StudentProfileLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is StudentProfileError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<StudentProfileBloc>().add(
                      GetStudentProfileEvent(),
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is StudentProfileLoaded) {
            final profile = state.profile;
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 30),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Center(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.blue.withOpacity(0.2),
                              width: 2,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.blue.shade50,
                            backgroundImage:
                                (profile.image != null &&
                                    profile.image!.isNotEmpty)
                                ? NetworkImage(
                                    AppStrings.baseUrl + profile.image!,
                                  )
                                : null,
                            child:
                                (profile.image == null ||
                                    profile.image!.isEmpty)
                                ? Text(
                                    (profile.nameEn?.isNotEmpty == true
                                            ? profile.nameEn![0]
                                            : 'S')
                                        .toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade700,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          profile.nameEn ?? 'Student Name',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        if (profile.institute != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            profile.institute!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Active Student',
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _buildInfoCard(
                          title: 'Personal Info',
                          icon: Icons.person_outline_rounded,
                          children: [
                            if (profile.nameBn != null)
                              _buildRow('Name (Bangla)', profile.nameBn!),
                            if (profile.gender != null)
                              _buildRow('Gender', profile.gender!),
                            if (profile.religion != null)
                              _buildRow('Religion', profile.religion!),
                            if (profile.dob != null)
                              _buildRow('Date of Birth', profile.dob!),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildInfoCard(
                          title: 'Academic Info',
                          icon: Icons.school_outlined,
                          children: [
                            if (profile.className != null)
                              _buildRow('Class', profile.className!),
                            if (profile.institute != null)
                              _buildRow('Institute', profile.institute!),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildInfoCard(
                          title: 'Contact Info',
                          icon: Icons.contact_phone_outlined,
                          children: [
                            if (profile.mobileNumber != null)
                              _buildRow('Mobile', profile.mobileNumber!),
                            if (profile.whatsappNumber != null)
                              _buildRow('WhatsApp', profile.whatsappNumber!),
                            if (profile.presentAddress != null)
                              _buildRow(
                                'Present Address',
                                profile.presentAddress!,
                              ),
                            if (profile.permanentAddress != null)
                              _buildRow(
                                'Permanent Address',
                                profile.permanentAddress!,
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildInfoCard(
                          title: 'Guardian Info',
                          icon: Icons.family_restroom,
                          children: [
                            if (profile.fatherName != null)
                              _buildRow("Father's Name", profile.fatherName!),
                            if (profile.motherName != null)
                              _buildRow("Mother's Name", profile.motherName!),
                            if (profile.guardianNumber != null)
                              _buildRow(
                                'Guardian Mobile',
                                profile.guardianNumber!,
                              ),
                            if (profile.motherNumber != null)
                              _buildRow(
                                "Mother's Mobile",
                                profile.motherNumber!,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: Colors.blue.shade600, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 0.5),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    if (value.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
