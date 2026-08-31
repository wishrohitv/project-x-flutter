import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'domain_post_event.dart';
part 'domain_post_state.dart';

class DomainPostBloc extends Bloc<DomainPostEvent, DomainPostState> {
  DomainPostBloc() : super(DomainPostState()) {
    on<DomainPostEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
