import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';

/// Base UseCase: 1 file = 1 use case. Forward [Either] từ repository,
/// không bao giờ throw.
abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call({Params? params});
}

/// Dùng cho use case không cần tham số.
class NoParams {
  const NoParams();
}
