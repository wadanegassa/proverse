import 'package:isar/isar.dart';

part 'connection.g.dart';

@collection
class Connection {
  Id id = Isar.autoIncrement;

  @Index()
  late String fromNodeId; // UUID of the source node

  @Index()
  late String toNodeId; // UUID of the target node
}
