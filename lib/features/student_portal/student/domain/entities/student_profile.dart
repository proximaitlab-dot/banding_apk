import 'package:equatable/equatable.dart';

class StudentProfile extends Equatable {
  final String? nameEn;
  final String? nameBn;
  final String? gender;
  final String? religion;
  final String? bloodGroup;
  final String? dob;
  final String? institute;
  final String? className;
  final String? fatherName;
  final String? motherName;
  final String? guardianNumber;
  final String? motherNumber;
  final String? mobileNumber;
  final String? whatsappNumber;
  final String? referBy;
  final String? presentAddress;
  final String? permanentAddress;
  final String? image;

  const StudentProfile({
    this.nameEn,
    this.nameBn,
    this.gender,
    this.religion,
    this.bloodGroup,
    this.dob,
    this.institute,
    this.className,
    this.fatherName,
    this.motherName,
    this.guardianNumber,
    this.motherNumber,
    this.mobileNumber,
    this.whatsappNumber,
    this.referBy,
    this.presentAddress,
    this.permanentAddress,
    this.image,
  });

  @override
  List<Object?> get props => [
    nameEn,
    nameBn,
    gender,
    religion,
    bloodGroup,
    dob,
    institute,
    className,
    fatherName,
    motherName,
    guardianNumber,
    motherNumber,
    mobileNumber,
    whatsappNumber,
    referBy,
    presentAddress,
    permanentAddress,
    image,
  ];
}
