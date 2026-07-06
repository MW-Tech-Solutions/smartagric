import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/disease_info.dart';
import '../../domain/repositories/identification_repository.dart';

// Events
abstract class IdentificationEvent extends Equatable {
  const IdentificationEvent();
  @override
  List<Object?> get props => [];
}

class InitializeIdentification extends IdentificationEvent {}

class IdentifyDiseaseEvent extends IdentificationEvent {
  final File image;
  const IdentifyDiseaseEvent(this.image);
  @override
  List<Object?> get props => [image];
}

class QueueOfflineScanEvent extends IdentificationEvent {
  final File image;
  const QueueOfflineScanEvent(this.image);
  @override
  List<Object?> get props => [image];
}

class ProcessPendingScansEvent extends IdentificationEvent {}

// States
abstract class IdentificationState extends Equatable {
  const IdentificationState();
  @override
  List<Object?> get props => [];
}

class IdentificationInitial extends IdentificationState {}
class IdentificationLoading extends IdentificationState {}
class IdentificationReady extends IdentificationState {}
class IdentificationSuccess extends IdentificationState {
  final DiseaseInfo diseaseInfo;
  const IdentificationSuccess(this.diseaseInfo);
  @override
  List<Object?> get props => [diseaseInfo];
}
class IdentificationFailure extends IdentificationState {
  final String message;
  const IdentificationFailure(this.message);
  @override
  List<Object?> get props => [message];
}

// BLoC
class IdentificationBloc extends Bloc<IdentificationEvent, IdentificationState> {
  final IdentificationRepository repository;

  IdentificationBloc(this.repository) : super(IdentificationInitial()) {
    on<InitializeIdentification>((event, emit) async {
      emit(IdentificationLoading());
      try {
        await repository.initialize();
        emit(IdentificationReady());
      } catch (e) {
        emit(const IdentificationFailure('Failed to initialize AI model. Please ensure assets are present.'));
      }
    });

    on<IdentifyDiseaseEvent>((event, emit) async {
      emit(IdentificationLoading());
      try {
        final result = await repository.identifyDisease(event.image);
        emit(IdentificationSuccess(result));
      } catch (e) {
        emit(IdentificationFailure('Error during identification: ${e.toString()}'));
      }
    });

    on<QueueOfflineScanEvent>((event, emit) async {
      try {
        await repository.savePendingScan(event.image);
      } catch (e) {
        emit(IdentificationFailure('Failed to queue offline scan: ${e.toString()}'));
      }
    });

    on<ProcessPendingScansEvent>((event, emit) async {
      emit(IdentificationLoading());
      try {
        final pending = await repository.getPendingScans();
        for (final path in pending) {
          final file = File(path);
          if (await file.exists()) {
            try {
              await repository.identifyDisease(file);
              await repository.deletePendingScan(path);
            } catch (e) {
              print('Failed to process offline scan $path: $e');
            }
          } else {
            await repository.deletePendingScan(path);
          }
        }
        emit(IdentificationReady());
      } catch (e) {
        emit(IdentificationFailure('Error processing offline scans: ${e.toString()}'));
      }
    });
  }
}
