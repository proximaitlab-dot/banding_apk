import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/error/exceptions.dart';
import '../../domain/entities/notification_item.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_data_source.dart';
import '../notification_read_store.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDataSource remoteDataSource;

  NotificationRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<NotificationItem>>> getNotifications() async {
    try {
      final result = await remoteDataSource.getNotifications();
      // লোকাল "পড়া" মার্জ করি — সার্ভার read না দিলেও count ঠিক থাকে
      final readIds = await NotificationReadStore.getRead();
      final merged = result
          .map((e) => (e.isRead || readIds.contains(e.id))
              ? NotificationItem(
                  id: e.id,
                  title: e.title,
                  message: e.message,
                  type: e.type,
                  createdAt: e.createdAt,
                  isRead: true,
                  link: e.link,
                )
              : e)
          .toList();
      return Right(merged);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server Error'));
    }
  }
}
