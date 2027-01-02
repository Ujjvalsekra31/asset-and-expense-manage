import '../models/asset.dart';
import 'app_store.dart';

// Temporary in-memory family data. Supabase calls will replace this.
class FamilyMember {
  const FamilyMember({required this.userId});

  final String userId;
}

// What one entity shares with the family.
class EntityShare {
  bool whole = false; // includes assets added later
  bool allowEdit = false;
  final Set<String> assetIds = {};

  bool get isShared => whole || assetIds.isNotEmpty;
}

class FamilyStore {
  static String? familyName;

  // Invited members. They stay pending until they accept.
  static final List<FamilyMember> members = [];

  static final Map<String, EntityShare> _shares = {};

  static void createFamily(String name) => familyName = name;

  static bool isInvited(String userId) =>
      members.any((m) => m.userId == userId);

  static void invite(String userId) =>
      members.add(FamilyMember(userId: userId));

  static void remove(String userId) =>
      members.removeWhere((m) => m.userId == userId);

  static EntityShare shareFor(String entityId) =>
      _shares.putIfAbsent(entityId, EntityShare.new);

  // All assets of an entity, without changing the selected entity.
  static List<Asset> assetsOf(String entityId) {
    final selected = AppStore.selectedEntityId;
    AppStore.selectedEntityId = entityId;
    final list = AppStore.assets;
    AppStore.selectedEntityId = selected;
    return list;
  }

  static List<Asset> sharedAssets(String entityId) {
    final share = shareFor(entityId);
    return assetsOf(entityId)
        .where((a) => share.whole || share.assetIds.contains(a.id))
        .toList();
  }

  static void clear() {
    familyName = null;
    members.clear();
    _shares.clear();
  }
}