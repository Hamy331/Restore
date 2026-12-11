import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/data/models/enums/listing_condition.dart';
import 'package:restore/features/listings/repositories/category_repository.dart';
import 'package:restore/core/config/app_environment.dart';
import 'listing_conditions_state.dart';

class ListingConditionsCubit extends Cubit<ListingConditionsState> {
  factory ListingConditionsCubit({
    ApiCategoryRepository? repository,
    Future<Set<ListingCondition>> Function()? loadActive,
  }) {
    final source = repository ?? ApiCategoryRepository();
    Future<Set<ListingCondition>> load() => AppEnvironment.useMockData
        ? Future.value(ListingCondition.values.toSet())
        : source.getActiveConditions().then((rows) => rows.keys.toSet());
    Future<Set<ListingCondition>?> tryLoad() async {
      try {
        return await (loadActive ?? load)();
      } catch (_) {
        return null;
      }
    }

    return ListingConditionsCubit._(tryLoad);
  }
  ListingConditionsCubit._(this._load) : super(_load());
  final Future<Set<ListingCondition>?> Function() _load;

  Future<Set<ListingCondition>> active() async {
    final conditions = await state;
    if (conditions != null) return conditions;
    if (!isClosed) emit(_load());
    return ListingCondition.values.toSet();
  }
}
