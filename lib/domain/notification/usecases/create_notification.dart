import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/notification/repositories/i_notification_repository.dart';
import 'package:team_task/service_locator.dart';

class CreateNotificationParams {
  final String userId;
  final String title;
  final String body;
  final String? taskId;
  final String? projectId;
  const CreateNotificationParams({
    required this.userId,
    required this.title,
    required this.body,
    this.taskId,
    this.projectId,
  });
}

class CreateNotificationUseCase extends UseCase<Unit, CreateNotificationParams> {
  @override
  Future<Either<Failure, Unit>> call({CreateNotificationParams? params}) {
    return sl<INotificationRepository>().create(
      userId: params!.userId,
      title: params.title,
      body: params.body,
      taskId: params.taskId,
      projectId: params.projectId,
    );
  }
}
