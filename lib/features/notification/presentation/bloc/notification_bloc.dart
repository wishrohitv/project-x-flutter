import 'dart:async';

import 'package:bloc/bloc.dart';
import '../../data/repository/notification_repository.dart';
import 'package:meta/meta.dart';
import '../../../../core/shared/utils/app_errors.dart';

part 'notification_event.dart';
part 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationRepository _notificationRepository;
  NotificationBloc(this._notificationRepository)
    : super(NotificationInitial()) {
    on<NotificationFetchEvent>(_notificationFetchEvent);
  }

  FutureOr<void> _notificationFetchEvent(
    NotificationFetchEvent event,
    Emitter<NotificationState> emit,
  ) async {
    // try {
      emit(NotificationLoadingState());
      final data = await _notificationRepository.getNotifications();
      emit(NotificationSuccessState(data));
    // } catch (error) {
    //   emit(NotificationFailureState(errorMessage(error)));
    // }
  }
}
