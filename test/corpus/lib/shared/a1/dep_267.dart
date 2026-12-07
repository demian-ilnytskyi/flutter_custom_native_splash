import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'empty_stub.dart';

@JsonSerializable(
  fieldRename: FieldRename.snake,
  explicitToJson: true,
  createToJson: false,
  genericArgumentFactories: true,
)
class Pagination<T> extends Equatable {
  const Pagination({
    required this.count,
    required this.current,
    required this.pagesCount,
    required this.pageSize,
    required this.results,
  });

  factory Pagination.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$PaginationFromJson(json, fromJsonT);

  final int count;
  final int current;
  final int pagesCount;
  final int pageSize;
  final List<T> results;

  bool get hasNext => current < pagesCount;
  bool get hasPrevious => current > 1;

  @override
  List<Object?> get props => [
        count,
        current,
        pagesCount,
        pageSize,
        results,
      ];
}
