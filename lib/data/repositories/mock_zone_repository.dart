import '../mock_data/dummy_zones.dart';
import '../models/zone_model.dart';
import 'zone_repository.dart';

class MockZoneRepository implements ZoneRepository {
  final Duration simulatedDelay;

  MockZoneRepository({this.simulatedDelay = const Duration(milliseconds: 1200)});

  @override
  Future<List<ZoneModel>> getZones() async {
    await Future.delayed(simulatedDelay);
    return List<ZoneModel>.from(DummyZones.zones);
  }

  @override
  Future<ZoneModel?> getZoneById(String id) async {
    await Future.delayed(simulatedDelay);
    try {
      return DummyZones.zones.firstWhere((zone) => zone.id == id);
    } catch (_) {
      return null;
    }
  }
}
