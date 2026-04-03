import '../../core/models/errors/error.dart';

abstract class DataState<T> {
  final T? data;
  final ErrorDetails? error;
  const DataState({this.data, this.error});
}

class DataSuccess<T> extends DataState<T> {
  const DataSuccess(T data) : super(data: data);
}

class DataFailed<T> extends DataState<T> {
  DataFailed(ErrorDetails errorDetails) : super(error: errorDetails);
}