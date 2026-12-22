import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/entities/student_profile.dart';
import '../bloc/student_profile/student_profile_bloc.dart';
import '../bloc/student_profile/student_profile_event.dart';
import '../bloc/student_profile/student_profile_state.dart';

class StudentProfileEditPage extends StatefulWidget {
  final StudentProfile profile;

  const StudentProfileEditPage({super.key, required this.profile});

  @override
  State<StudentProfileEditPage> createState() => _StudentProfileEditPageState();
}

class _StudentProfileEditPageState extends State<StudentProfileEditPage> {
  static const List<String> _religions = [
    'Islam',
    'Hinduism',
    'Christianity',
    'Buddhism',
    'Others',
  ];

  static const List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  final _formKey = GlobalKey<FormState>();
  bool _submitted = false;
  bool _processingImage = false;

  late final TextEditingController _nameController;
  late final TextEditingController _nameNativeController;
  late final TextEditingController _dobController;
  late final TextEditingController _instituteController;
  late final TextEditingController _fatherController;
  late final TextEditingController _motherController;
  late final TextEditingController _motherMobileController;
  late final TextEditingController _studentMobileController;
  late final TextEditingController _whatsappController;
  late final TextEditingController _referByController;
  late final TextEditingController _presentAddressController;
  late final TextEditingController _permanentAddressController;

  late String _selectedGender;
  File? _selectedProfileImage;
  late String _selectedReligion;
  String? _selectedBloodGroup;

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;

    _nameController = TextEditingController(text: profile.nameEn ?? '');
    _nameNativeController = TextEditingController(text: profile.nameBn ?? '');
    _dobController = TextEditingController(text: profile.dob ?? '');
    _instituteController = TextEditingController(text: profile.institute ?? '');
    _fatherController = TextEditingController(text: profile.fatherName ?? '');
    _motherController = TextEditingController(text: profile.motherName ?? '');
    _motherMobileController = TextEditingController(
      text: profile.motherNumber ?? '',
    );
    _studentMobileController = TextEditingController(
      text: profile.mobileNumber ?? '',
    );
    _whatsappController = TextEditingController(
      text: profile.whatsappNumber ?? '',
    );
    _referByController = TextEditingController(text: profile.referBy ?? '');
    _presentAddressController = TextEditingController(
      text: profile.presentAddress ?? '',
    );
    _permanentAddressController = TextEditingController(
      text: profile.permanentAddress ?? '',
    );

    _selectedGender = (profile.gender ?? '').toLowerCase();
    if (!['male', 'female', 'other'].contains(_selectedGender)) {
      _selectedGender = 'female';
    }

    final rawReligion = (profile.religion ?? '').trim();
    _selectedReligion = _religions.firstWhere(
      (item) => item.toLowerCase() == rawReligion.toLowerCase(),
      orElse: () => _religions.first,
    );

    final rawBloodGroup = (profile.bloodGroup ?? '').trim().toUpperCase();
    _selectedBloodGroup = _bloodGroups.contains(rawBloodGroup)
        ? rawBloodGroup
        : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameNativeController.dispose();
    _dobController.dispose();
    _instituteController.dispose();
    _fatherController.dispose();
    _motherController.dispose();
    _motherMobileController.dispose();
    _studentMobileController.dispose();
    _whatsappController.dispose();
    _referByController.dispose();
    _presentAddressController.dispose();
    _permanentAddressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StudentProfileBloc, StudentProfileState>(
      listener: (context, state) {
        if (!_submitted) {
          return;
        }

        if (state is StudentProfileLoaded) {
          Navigator.of(context).pop(true);
          return;
        }

        if (state is StudentProfileError) {
          setState(() => _submitted = false);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        final saving = _submitted && state is StudentProfileLoading;

        return Scaffold(
          appBar: AppBar(title: const Text('Edit Student Profile')),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildProfileImagePicker(),
                const SizedBox(height: 12),
                _buildEditTextField(
                  controller: _nameController,
                  label: 'Name',
                  maxLength: 255,
                ),
                _buildEditTextField(
                  controller: _nameNativeController,
                  label: 'Name (Native)',
                  maxLength: 255,
                ),
                DropdownButtonFormField<String>(
                  value: _selectedGender,
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'male', child: Text('Male')),
                    DropdownMenuItem(value: 'female', child: Text('Female')),
                    DropdownMenuItem(value: 'other', child: Text('Other')),
                  ],
                  onChanged: saving
                      ? null
                      : (value) {
                          if (value == null) {
                            return;
                          }
                          setState(() => _selectedGender = value);
                        },
                ),
                const SizedBox(height: 12),
                _buildEditTextField(
                  controller: _dobController,
                  label: 'Date of Birth',
                  readOnly: true,
                  onTap: saving ? null : () => _pickDateOfBirth(context),
                  suffixIcon: const Icon(Icons.calendar_month_outlined),
                ),
                DropdownButtonFormField<String>(
                  value: _selectedReligion,
                  decoration: const InputDecoration(
                    labelText: 'Religion',
                    border: OutlineInputBorder(),
                  ),
                  items: _religions
                      .map(
                        (religion) => DropdownMenuItem(
                          value: religion,
                          child: Text(religion),
                        ),
                      )
                      .toList(),
                  onChanged: saving
                      ? null
                      : (value) {
                          if (value == null) {
                            return;
                          }
                          setState(() => _selectedReligion = value);
                        },
                ),
                const SizedBox(height: 12),
                _buildEditTextField(
                  controller: _instituteController,
                  label: 'School/College Name',
                  maxLength: 255,
                ),
                DropdownButtonFormField<String?>(
                  value: _selectedBloodGroup,
                  decoration: const InputDecoration(
                    labelText: 'Blood Group',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Select Blood Group'),
                    ),
                    DropdownMenuItem<String?>(value: 'A+', child: Text('A+')),
                    DropdownMenuItem<String?>(value: 'A-', child: Text('A-')),
                    DropdownMenuItem<String?>(value: 'B+', child: Text('B+')),
                    DropdownMenuItem<String?>(value: 'B-', child: Text('B-')),
                    DropdownMenuItem<String?>(value: 'AB+', child: Text('AB+')),
                    DropdownMenuItem<String?>(value: 'AB-', child: Text('AB-')),
                    DropdownMenuItem<String?>(value: 'O+', child: Text('O+')),
                    DropdownMenuItem<String?>(value: 'O-', child: Text('O-')),
                  ],
                  onChanged: saving
                      ? null
                      : (value) {
                          setState(() => _selectedBloodGroup = value);
                        },
                ),
                const SizedBox(height: 12),
                _buildEditTextField(
                  controller: _fatherController,
                  label: "Father's Name",
                  maxLength: 255,
                ),
                _buildEditTextField(
                  controller: _motherController,
                  label: "Mother's Name",
                  maxLength: 255,
                ),
                _buildEditTextField(
                  controller: _motherMobileController,
                  label: "Mother's Mobile Number",
                  keyboardType: TextInputType.phone,
                  maxLength: 20,
                ),
                _buildEditTextField(
                  controller: _studentMobileController,
                  label: 'Student Mobile Number',
                  keyboardType: TextInputType.phone,
                  maxLength: 20,
                ),
                _buildEditTextField(
                  controller: _whatsappController,
                  label: 'WhatsApp Number',
                  keyboardType: TextInputType.phone,
                  maxLength: 20,
                ),
                _buildEditTextField(
                  controller: _referByController,
                  label: 'Refer By',
                  maxLength: 255,
                ),
                _buildEditTextField(
                  controller: _presentAddressController,
                  label: 'Present Address',
                  maxLines: 2,
                  maxLength: 500,
                ),
                _buildEditTextField(
                  controller: _permanentAddressController,
                  label: 'Permanent Address',
                  maxLines: 2,
                  maxLength: 500,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: saving ? null : _submit,
                    icon: saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(saving ? 'Saving...' : 'Save Changes'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _submitted = true);

    final payload = <String, dynamic>{
      if (_nullableText(_nameController) != null)
        'name': _nullableText(_nameController),
      if (_nullableText(_nameNativeController) != null)
        'name_in_native': _nullableText(_nameNativeController),
      if (_nullableText(_dobController) != null)
        'date_of_birth': _nullableText(_dobController),
      if (_selectedReligion.trim().isNotEmpty) 'religion': _selectedReligion,
      if (_selectedGender.trim().isNotEmpty) 'gender': _selectedGender,
      if (_nullableText(_instituteController) != null)
        'school_or_collage_name': _nullableText(_instituteController),
      if (_selectedBloodGroup != null && _selectedBloodGroup!.isNotEmpty)
        'blood_group': _selectedBloodGroup,
      if (_nullableText(_fatherController) != null)
        'father_name': _nullableText(_fatherController),
      if (_nullableText(_motherController) != null)
        'mother_name': _nullableText(_motherController),
      if (_nullableText(_motherMobileController) != null)
        'mother_mobile_number': _nullableText(_motherMobileController),
      if (_nullableText(_studentMobileController) != null)
        'student_mobile_number': _nullableText(_studentMobileController),
      if (_nullableText(_whatsappController) != null)
        'whatsapp_number': _nullableText(_whatsappController),
      if (_nullableText(_referByController) != null)
        'refer_by': _nullableText(_referByController),
      if (_nullableText(_presentAddressController) != null)
        'present_address': _nullableText(_presentAddressController),
      if (_nullableText(_permanentAddressController) != null)
        'permanent_address': _nullableText(_permanentAddressController),
      if (_selectedProfileImage != null)
        'profile_pic_file': _selectedProfileImage,
    };

    context.read<StudentProfileBloc>().add(
      UpdateStudentProfileEvent(payload: payload),
    );
  }

  Widget _buildProfileImagePicker() {
    final profile = widget.profile;
    final hasNetworkImage = profile.image != null && profile.image!.isNotEmpty;

    ImageProvider? imageProvider;
    if (_selectedProfileImage != null) {
      imageProvider = FileImage(_selectedProfileImage!);
    } else if (hasNetworkImage) {
      final normalized = profile.image!.startsWith('http')
          ? profile.image!
          : 'https://coachingsheba.com/${profile.image!.replaceFirst(RegExp(r'^/+'), '')}';
      imageProvider = NetworkImage(normalized);
    }

    return Row(
      children: [
        CircleAvatar(
          radius: 34,
          backgroundColor: Colors.grey.shade200,
          backgroundImage: imageProvider,
          child: imageProvider == null
              ? const Icon(Icons.person, size: 30)
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _processingImage ? null : _pickAndCompressImage,
            icon: _processingImage
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.photo_library_outlined),
            label: Text(
              _processingImage
                  ? 'Processing image...'
                  : 'Upload Profile Picture',
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickAndCompressImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) {
      return;
    }

    setState(() => _processingImage = true);

    try {
      final targetPath =
          '${Directory.systemTemp.path}/profile_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final compressed = await FlutterImageCompress.compressAndGetFile(
        picked.path,
        targetPath,
        quality: 70,
        minWidth: 1080,
        minHeight: 1080,
      );

      final file = File(compressed?.path ?? picked.path);
      if (!mounted) {
        return;
      }
      setState(() {
        _selectedProfileImage = file;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to process selected image')),
      );
    } finally {
      if (mounted) {
        setState(() => _processingImage = false);
      }
    }
  }

  Widget _buildEditTextField({
    required TextEditingController controller,
    required String label,
    bool requiredField = false,
    int maxLines = 1,
    int? maxLength,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
    Widget? suffixIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        readOnly: readOnly,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: suffixIcon,
          counterText: '',
        ),
        maxLength: maxLength,
        validator: (value) {
          final trimmed = value?.trim() ?? '';

          if (!requiredField) {
            if (maxLength != null && trimmed.length > maxLength) {
              return '$label must be at most $maxLength characters';
            }
            return null;
          }

          if (trimmed.isEmpty) {
            return '$label is required';
          }

          if (maxLength != null && trimmed.length > maxLength) {
            return '$label must be at most $maxLength characters';
          }

          return null;
        },
      ),
    );
  }

  Future<void> _pickDateOfBirth(BuildContext context) async {
    final now = DateTime.now();
    final initial = _parseDate(_dobController.text) ?? DateTime(now.year - 12);
    final firstDate = DateTime(1980);
    final lastDate = DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(firstDate) ? firstDate : initial,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked == null) {
      return;
    }

    _dobController.text = _formatDate(picked);
  }

  DateTime? _parseDate(String text) {
    try {
      return DateTime.parse(text.trim());
    } catch (_) {
      return null;
    }
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String? _nullableText(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }
}
