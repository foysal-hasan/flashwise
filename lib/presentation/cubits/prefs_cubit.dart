import 'package:flashwise/core/core.dart';

import '../../domain/study_queue.dart';

/// Study preferences, stored on the device.
class StudyPrefs extends Equatable {
  const StudyPrefs({
    this.limits = const StudyLimits(),
    this.dailyGoal = 20,
    this.maxInterval = 365,
    this.showIntervals = true,
  });

  final StudyLimits limits;

  /// Answers per day.
  final int dailyGoal;

  /// Longest gap between two reviews, in days.
  final int maxInterval;
  final bool showIntervals;

  @override
  List<Object?> get props => [limits, dailyGoal, maxInterval, showIntervals];
}

class PrefsCubit extends Cubit<StudyPrefs> {
  PrefsCubit(this._services) : super(_read(_services));

  final AppServices _services;

  static StudyPrefs _read(AppServices services) {
    final store = services.preferences;
    int read(String key, int fallback) =>
        store.getInt('${services.namespace}.$key') ?? fallback;
    return StudyPrefs(
      limits: StudyLimits(
        newPerDay: read('newPerDay', 5),
        reviewsPerDay: read('reviewsPerDay', 100),
      ),
      dailyGoal: read('dailyGoal', 20),
      maxInterval: read('maxInterval', 365),
      showIntervals:
          store.getBool('${services.namespace}.showIntervals') ?? true,
    );
  }

  void change({
    int? newPerDay,
    int? reviewsPerDay,
    int? dailyGoal,
    int? maxInterval,
    bool? showIntervals,
  }) {
    final next = StudyPrefs(
      limits: StudyLimits(
        newPerDay: newPerDay ?? state.limits.newPerDay,
        reviewsPerDay: reviewsPerDay ?? state.limits.reviewsPerDay,
      ),
      dailyGoal: dailyGoal ?? state.dailyGoal,
      maxInterval: maxInterval ?? state.maxInterval,
      showIntervals: showIntervals ?? state.showIntervals,
    );
    final prefix = _services.namespace;
    _services.preferences
      ..setInt('$prefix.newPerDay', next.limits.newPerDay)
      ..setInt('$prefix.reviewsPerDay', next.limits.reviewsPerDay)
      ..setInt('$prefix.dailyGoal', next.dailyGoal)
      ..setInt('$prefix.maxInterval', next.maxInterval)
      ..setBool('$prefix.showIntervals', next.showIntervals);
    emit(next);
  }
}

/// Ids of inbox entries already read.
class ReadNoticesCubit extends Cubit<Set<String>> {
  ReadNoticesCubit(this._services)
    : super(
        (_services.preferences.getStringList('${_services.namespace}.read') ??
                const [])
            .toSet(),
      );

  final AppServices _services;

  void markRead(Iterable<String> ids) {
    emit({...state, ...ids});
    _services.preferences.setStringList(
      '${_services.namespace}.read',
      state.toList(),
    );
  }
}
