/// Safe V1 bootstrap stub. Part 2 replaces this file with SQLite/Drift wiring.
class DataModule {
  DataModule._();

  static Object createDatabase() => Object();
  static Object provideAcopioRepository(Object database) => database;
  static Object provideRecallRepository(Object database) => database;
}
