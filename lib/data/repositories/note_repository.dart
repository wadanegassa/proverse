import '../models/note_node.dart';
import '../models/connection.dart';
import '../local_db/database_service.dart';

class NoteRepository {
  final DatabaseService _dbService;

  NoteRepository(this._dbService);

  // Notes
  Future<void> addNote(NoteNode note) => _dbService.saveNote(note);
  Future<void> updateNote(NoteNode note) => _dbService.saveNote(note);
  Future<void> deleteNote(int id) => _dbService.deleteNote(id);
  Future<void> deleteNoteByUuid(String uuid) => _dbService.deleteNoteByUuid(uuid);
  Future<List<NoteNode>> getNotes() => _dbService.getAllNotes();
  Stream<List<NoteNode>> watchNotes() => _dbService.watchAllNotes();

  // Connections
  Future<void> addConnection(Connection connection) => _dbService.saveConnection(connection);
  Future<void> deleteConnection(int id) => _dbService.deleteConnection(id);
  Future<List<Connection>> getConnections() => _dbService.getAllConnections();
  Stream<List<Connection>> watchConnections() => _dbService.watchAllConnections();
}
