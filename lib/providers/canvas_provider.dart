import 'package:flutter/material.dart';

class CanvasProvider extends ChangeNotifier {
  // TransformationController for the InteractiveViewer or custom stack
  final TransformationController transformationController = TransformationController(
    Matrix4.identity()..translate(-2500.0 + 200, -2500.0 + 300) // Rough centering for 5000x5000 canvas
  );
  
  double _scale = 1.0;
  
  String? _selectedNodeId;
  String? _connectingFromNodeId;
  Offset? _dragConnectionEnd;

  String? get selectedNodeId => _selectedNodeId;
  String? get connectingFromNodeId => _connectingFromNodeId;
  Offset? get dragConnectionEnd => _dragConnectionEnd;
  double get scale => _scale;

  void selectNode(String? nodeId) {
    if (_selectedNodeId != nodeId) {
      _selectedNodeId = nodeId;
      notifyListeners();
    }
  }
  
  void startConnecting(String nodeId) {
    _connectingFromNodeId = nodeId;
    notifyListeners();
  }
  
  void updateConnectionDrag(Offset position) {
    _dragConnectionEnd = position;
    notifyListeners();
  }
  
  void stopConnecting() {
    _connectingFromNodeId = null;
    _dragConnectionEnd = null;
    notifyListeners();
  }

  void resetCanvas() {
    centerCanvas();
  }

  void centerCanvas() {
    // Centers on 2500, 2500 assuming standard screen size
    transformationController.value = Matrix4.identity()..translate(-2500.0 + 200, -2500.0 + 300);
    _scale = 1.0;
    notifyListeners();
  }
  
  // Helper to convert screen coordinates to canvas coordinates would go here
  // if we weren't using InteractiveViewer's built-in coordinate system
}
