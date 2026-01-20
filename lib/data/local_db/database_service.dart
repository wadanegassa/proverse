import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/note_node.dart';
import '../models/connection.dart';

class DatabaseService {
  late Isar _isar;
  bool _isInitialized = false;

  Isar get isar => _isar;

  Future<void> init() async {
    if (_isInitialized) return;

    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [NoteNodeSchema, ConnectionSchema],
      directory: dir.path,
    );
    _isInitialized = true;
  }

  // --- NoteNode Operations ---
  Future<void> saveNote(NoteNode note) async {
    await _isar.writeTxn(() async {
      await _isar.noteNodes.put(note);
    });
  }

  Future<void> deleteNote(int id) async {
    await _isar.writeTxn(() async {
      await _isar.noteNodes.delete(id);
    });
  }
  
  Future<void> deleteNoteByUuid(String uuid) async {
    await _isar.writeTxn(() async {
       await _isar.noteNodes.filter().uuidEqualTo(uuid).deleteAll();
    });
  }

  Future<List<NoteNode>> getAllNotes() async {
    return await _isar.noteNodes.where().findAll();
  }

  Stream<List<NoteNode>> watchAllNotes() {
    return _isar.noteNodes.where().watch(fireImmediately: true);
  }

  // --- Connection Operations ---
  Future<void> saveConnection(Connection connection) async {
    await _isar.writeTxn(() async {
      await _isar.connections.put(connection);
    });
  }

  Future<void> deleteConnection(int id) async {
    await _isar.writeTxn(() async {
      await _isar.connections.delete(id);
    });
  }

  Future<List<Connection>> getAllConnections() async {
    return await _isar.connections.where().findAll();
  }
  
  Stream<List<Connection>> watchAllConnections() {
    return _isar.connections.where().watch(fireImmediately: true);
  }
}
