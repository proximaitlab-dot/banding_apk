// Just like the video, making our code cleaner
import 'package:coachingsheba/core/error/failures.dart';
import 'package:dartz/dartz.dart';

typedef DataMap = Map<String, dynamic>;

// 2. Define ResultFuture (The generic T represents User, void, List<Course>, etc.)
typedef ResultFuture<T> = Future<Either<Failure, T>>;
