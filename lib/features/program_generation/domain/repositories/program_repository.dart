import '../models/program.dart';

abstract class ProgramRepository {
  Future<Program?> getActiveProgram();
  Future<void> saveProgram(Program program);
  Future<void> deleteProgram(int id);
}
