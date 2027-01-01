// Temporary in-memory family data. Supabase calls will replace this.
class FamilyMember {
  const FamilyMember({required this.userId});

  final String userId;
}

class FamilyStore {
  static String? familyName;

  // Invited members. They stay pending until they accept.
  static final List<FamilyMember> members = [];

  static void createFamily(String name) => familyName = name;

  static bool isInvited(String userId) =>
      members.any((m) => m.userId == userId);

  static void invite(String userId) =>
      members.add(FamilyMember(userId: userId));

  static void remove(String userId) =>
      members.removeWhere((m) => m.userId == userId);

  static void clear() {
    familyName = null;
    members.clear();
  }
}
