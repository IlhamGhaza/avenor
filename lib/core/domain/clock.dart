/// Testable clock abstraction (`TESTING_STRATEGY.md` §6).
abstract interface class Clock {
  DateTime now();
}

final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now().toUtc();
}
