import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/error/api_error_parser.dart';

import '../domain/book_repository.dart';

export '../domain/book_repository.dart';

class BookCubit extends Cubit<BookState> {
  BookCubit(this.repo, this.ws, this.name, String date, {this.manager = true})
    : super((
        rows: const [],
        busy: false,
        error: null,
        date: date,
        trend: const {},
      ));
  final BookRepository repo;
  final String ws, name;
  final bool manager;
  Future<void> load([String? date]) async {
    if (isClosed || state.busy) return;
    final key = date ?? state.date;
    emit((rows: const [], busy: true, error: null, date: key, trend: const {}));
    try {
      final (rows, trend) = await (
        repo.list(ws, key),
        manager
            ? repo.read(ws, '/trend', query: {'date': key})
            : Future.value(<String, dynamic>{}),
      ).wait;
      if (!isClosed) {
        emit((rows: rows, busy: false, error: null, date: key, trend: trend));
      }
    } catch (e) {
      fail(e);
    }
  }

  void fail(Object e) {
    if (!isClosed) {
      emit((
        rows: state.rows,
        busy: false,
        error: ApiErrorParser.parse(e).message,
        date: state.date,
        trend: state.trend,
      ));
    }
  }

  Future<bool> save(String path, PayData data) async {
    if (state.busy || isClosed) return false;
    emit((
      rows: state.rows,
      busy: true,
      error: null,
      date: state.date,
      trend: state.trend,
    ));
    try {
      await repo.write(ws, path, data);
    } catch (e) {
      fail(e);
      return false;
    }
    if (!isClosed) {
      emit((
        rows: state.rows,
        busy: false,
        error: null,
        date: state.date,
        trend: state.trend,
      ));
      await load();
    }
    return true;
  }
}
