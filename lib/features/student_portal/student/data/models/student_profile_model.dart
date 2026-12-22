import '../../domain/entities/student_profile.dart';

class StudentProfileModel extends StudentProfile {
  const StudentProfileModel({
    super.nameEn,
    super.nameBn,
    super.gender,
    super.religion,
    super.bloodGroup,
    super.dob,
    super.institute,
    super.className,
    super.fatherName,
    super.motherName,
    super.guardianNumber,
    super.motherNumber,
    super.mobileNumber,
    super.whatsappNumber,
    super.referBy,
    super.presentAddress,
    super.permanentAddress,
    super.image,
  });

  factory StudentProfileModel.fromJson(Map<String, dynamic> json) {
    return StudentProfileModel(
      nameEn: json['name'],
      nameBn: json['name_in_native'],
      gender: json['gender'],
      religion: json['religion'],
      bloodGroup: json['blood_group'],
      dob: json['date_of_birth'],
      institute: json['school_or_collage_name'],
      className:
          json['class_name'], // Not in provided JSON, leaving as optional
      fatherName: json['father_name'],
      motherName: json['mother_name'],
      guardianNumber: json['guardian_mobile_number'],
      motherNumber: json['mother_mobile_number'],
      mobileNumber: json['student_mobile_number'],
      whatsappNumber: json['whatsapp_number'],
      referBy: json['refer_by'],
      presentAddress: json['present_address'],
      permanentAddress: json['permanent_address'],
      image: json['profile_pic'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name_en': nameEn,
      'name_in_native': nameBn,
      'gender': gender,
      'religion': religion,
      'blood_group': bloodGroup,
      'date_of_birth': dob,
      'school_or_collage_name': institute,
      'class_name': className,
      'father_name': fatherName,
      'mother_name': motherName,
      'guardian_mobile_number': guardianNumber,
      'mother_mobile_number': motherNumber,
      'student_mobile_number': mobileNumber,
      'whatsapp_number': whatsappNumber,
      'refer_by': referBy,
      'present_address': presentAddress,
      'permanent_address': permanentAddress,
      'profile_pic': image,
    };
  }
}
