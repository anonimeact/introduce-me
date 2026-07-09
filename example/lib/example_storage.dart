import 'package:introduceme/introduceme.dart';

/// Shared storage instance for the example app (scope + settings replay).
///
/// Production apps should use [SharedPrefsTourStorage] instead — see Settings.
final exampleTourStorage = MemoryTourStorage();
