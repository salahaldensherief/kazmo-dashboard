import 'package:dartz/dartz.dart';
import 'package:kazmo_dashboard/core/error/failures.dart';
import 'package:kazmo_dashboard/features/lounges/domain/entities/lounge.dart';
import 'package:kazmo_dashboard/features/onboarding/domain/repositories/onboarding_repository.dart';

class SetupLoungeUseCase {
  final OnboardingRepository repository;

  SetupLoungeUseCase(this.repository);

  Future<Either<Failure, Lounge>> call(Lounge lounge) {
    return repository.setupLounge(lounge);
  }
}
