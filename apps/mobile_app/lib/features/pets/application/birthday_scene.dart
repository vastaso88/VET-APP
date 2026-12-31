import '../../reminders/domain/reminder_calendar.dart' show petsWithBirthdayOn;
import '../data/pet_demo_store.dart';

/// Whether [day] is the birthday of one of the owner's animals (never one in
/// Ricordi): the island then dresses for it. Read from what the phone already
/// has, and asked again when the animals change.
bool isBirthdayOfAPet(DateTime day) =>
    petsWithBirthdayOn(PetDemoStore.instance.list(), day).isNotEmpty;
