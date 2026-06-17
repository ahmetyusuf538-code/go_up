import '../models/program.dart';

abstract class ProgramRepository {
  Future<Program?> getActiveProgram();
  Future<Program?> getProgramById(int id);
  Future<List<Program>> getAllPrograms();
  Future<void> saveProgram(Program program);
  Future<void> deleteProgram(int id);
  Future<void> archiveProgram(int id);
}
