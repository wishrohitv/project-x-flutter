import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:memer_in/features/notification/data/repository/notification_repository.dart';
import 'package:meta/meta.dart';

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
    try {
      emit(NotificationLoadingState());
      final data = await _notificationRepository.getNotifications();
      print(data);
      emit(NotificationSuccessState(data));
    } catch (e) {
      emit(NotificationFailureState());
    }
  }
}
