part of 'post_bloc.dart';

@immutable
sealed class PostState {}

final class PostInitial extends PostState {}

final class PostUploadProgessState extends PostState {}

final class PostUploadFailureState extends PostState {}

final class PostUploadSuccessState extends PostState {}
