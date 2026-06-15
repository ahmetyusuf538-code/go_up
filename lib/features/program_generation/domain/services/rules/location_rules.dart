import '../../../../../core/domain/enums.dart';
import '../program_config.dart';

class LocationRules {
  LocationRules._();

  static Set<EquipmentType> getAllowedEquipment(WorkoutLocation location) {
    final names = location == WorkoutLocation.home
        ? ProgramConfig.homeEquipment
        : ProgramConfig.gymEquipment;
    final equipment = <EquipmentType>{};
    for (final name in names) {
      try {
        equipment.add(EquipmentType.values.byName(name));
      } catch (_) {}
    }
    return equipment;
  }
}
