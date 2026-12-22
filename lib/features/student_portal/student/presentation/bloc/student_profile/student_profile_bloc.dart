import 'package:bloc/bloc.dart';
import '../../../domain/repositories/student_repository.dart';
import 'student_profile_event.dart';
import 'student_profile_state.dart';

class StudentProfileBloc
    extends Bloc<StudentProfileEvent, StudentProfileState> {
  final StudentRepository repository;

  StudentProfileBloc({required this.repository})
    : super(StudentProfileInitial()) {
    on<GetStudentProfileEvent>(_onGetStudentProfile);
    on<UpdateStudentProfileEvent>(_onUpdateStudentProfile);
  }

  Future<void> _onGetStudentProfile(
    GetStudentProfileEvent event,
    Emitter<StudentProfileState> emit,
  ) async {
    emit(StudentProfileLoading());
    final result = await repository.getStudentProfile();
    result.fold(
      (failure) => emit(StudentProfileError(message: failure.message)),
      (profile) => emit(StudentProfileLoaded(profile: profile)),
    );
  }

  Future<void> _onUpdateStudentProfile(
    UpdateStudentProfileEvent event,
    Emitter<StudentProfileState> emit,
  ) async {
    emit(StudentProfileLoading());
    final result = await repository.updateStudentProfile(event.payload);
    result.fold(
      (failure) => emit(StudentProfileError(message: failure.message)),
      (profile) => emit(StudentProfileLoaded(profile: profile)),
    );
  }
}
