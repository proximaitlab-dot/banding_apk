import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../entities/notification_item.dart';

abstract class NotificationRepository {
  Future<Either<Failure, List<NotificationItem>>> getNotifications();
}
