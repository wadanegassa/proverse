import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../data/models/note_node.dart';
import '../data/models/connection.dart';
import '../data/repositories/note_repository.dart';
import '../utils/style_system.dart';

class NodeProvider extends ChangeNotifier {
  final NoteRepository _repository;
  
  List<NoteNode> _nodes = [];
  List<Connection> _connections = [];
  
  bool _isLoading = true;
  String _searchQuery = '';
  
  List<NoteNode> get nodes {
    if (_searchQuery.isEmpty) return _nodes;
    return _nodes.where((n) => 
      n.title.toLowerCase().contains(_searchQuery.toLowerCase()) || 
      n.content.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }
  
  List<Connection> get connections => _connections;
  bool get isLoading => _isLoading;

  NodeProvider(this._repository) {
    _loadData();
  }

  Future<void> _loadData() async {
    _isLoading = true;
    notifyListeners();
    
    // Initial fetch
    _nodes = await _repository.getNotes();
    _connections = await _repository.getConnections();
    
    _isLoading = false;
    notifyListeners();
    
    // Listen to changes
    _repository.watchNotes().listen((updatedNodes) {
      _nodes = updatedNodes;
      notifyListeners();
    });
    
    _repository.watchConnections().listen((updatedConnections) {
      _connections = updatedConnections;
      notifyListeners();
    });
  }

  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> addNode(NoteNode node) async {
    await _repository.addNote(node);
  }

  Future<void> updateNode(NoteNode node) async {
    // Isar update is same as put
    await _repository.updateNote(node);
    notifyListeners();
  }
  
  Future<void> updateNodePosition(String uuid, double x, double y) async {
    final index = _nodes.indexWhere((n) => n.uuid == uuid);
    if (index != -1) {
      final node = _nodes[index];
      node.x = x;
      node.y = y;
      // We don't await this to keep UI smooth, but we should make sure it saves eventually
      _repository.updateNote(node);
      notifyListeners();
    }
  }

  Future<void> deleteNode(NoteNode node) async {
    // Delete node
    await _repository.deleteNote(node.id);
    // Also delete connections attached to this node
    // Note: This logic might be better in the repository or service, 
    // but doing it here for simplicity of access to connections list
    final connectionsToDelete = _connections.where(
      (c) => c.fromNodeId == node.uuid || c.toNodeId == node.uuid
    ).toList();
    
    for (var c in connectionsToDelete) {
      await _repository.deleteConnection(c.id);
    }
    notifyListeners();
  }

  Future<void> connectNodes(String fromUuid, String toUuid) async {
    // Check if connection already exists
    final exists = _connections.any(
      (c) => (c.fromNodeId == fromUuid && c.toNodeId == toUuid) ||
             (c.fromNodeId == toUuid && c.toNodeId == fromUuid) // undirected for visual simplicity? Or directed? Let's assume directed but prevent duplicates.
    );
    
    if (!exists && fromUuid != toUuid) {
      final connection = Connection()
        ..fromNodeId = fromUuid
        ..toNodeId = toUuid;
      await _repository.addConnection(connection);
    }
  }

  Future<void> toggleFavorite(String uuid) async {
    final index = _nodes.indexWhere((n) => n.uuid == uuid);
    if (index != -1) {
      final node = _nodes[index];
      node.isFavorite = !node.isFavorite;
      await _repository.updateNote(node);
      notifyListeners();
    }
  }

  Future<void> toggleExpand(String uuid) async {
    final index = _nodes.indexWhere((n) => n.uuid == uuid);
    if (index != -1) {
      final node = _nodes[index];
      node.isExpanded = !node.isExpanded;
      await _repository.updateNote(node);
      notifyListeners();
    }
  }

  Future<void> removeConnection(int id) async {
    await _repository.deleteConnection(id);
  }

  Future<void> cleanUpWorkspace() async {
    if (_nodes.isEmpty) return;
    
    const double startX = AppMetrics.cleanupStartX;
    const double startY = AppMetrics.cleanupStartY;
    const double spacingX = AppMetrics.cleanupSpacingX;
    const double spacingY = AppMetrics.cleanupSpacingY;
    const int columns = 4;

    for (int i = 0; i < _nodes.length; i++) {
       final node = _nodes[i];
       final row = i ~/ columns;
       final col = i % columns;
       
       node.x = startX + (col * spacingX);
       node.y = startY + (row * spacingY);
       
       await _repository.updateNote(node);
    }
    notifyListeners();
  }
}
