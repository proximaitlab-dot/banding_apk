import 'package:equatable/equatable.dart';

class Institute extends Equatable {
  final String name;
  final String logoUrl;

  const Institute({required this.name, required this.logoUrl});

  @override
  List<Object?> get props => [name, logoUrl];
}
