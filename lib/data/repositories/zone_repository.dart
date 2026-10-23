import '../models/zone_model.dart';

abstract class ZoneRepository {
  Future<List<ZoneModel>> getZones();
  Future<ZoneModel?> getZoneById(String id);
}
