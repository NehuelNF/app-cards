import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProgressData {
  const UserProgressData({
    required this.isPremium,
    required this.seenQuestionIds,
    required this.favoriteQuestionIds,
  });

  final bool isPremium;
  final Set<String> seenQuestionIds;
  final Set<String> favoriteQuestionIds;
}

/// Sincroniza el progreso del usuario (`users/{uid}`) con Cloud Firestore.
class UserProgressRepository {
  UserProgressRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String? get currentUid => _auth.currentUser?.uid;

  Future<UserProgressData?> fetchProgress() async {
    final uid = currentUid;
    if (uid == null) return null;

    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    final data = doc.data() ?? const <String, dynamic>{};

    final seen = (data['seenQuestionIds'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toSet();
    final favorites =
        (data['favoriteQuestionIds'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toSet();

    return UserProgressData(
      isPremium: (data['isPremium'] as bool?) ?? false,
      seenQuestionIds: seen,
      favoriteQuestionIds: favorites,
    );
  }

  Future<void> saveSeenQuestions(Set<String> seenIds) async {
    final uid = currentUid;
    if (uid == null) return;

    await _firestore.collection('users').doc(uid).set(
      {
        'seenQuestionIds': seenIds.toList(),
        'freeQuestionsUsed': seenIds.length,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> saveFavorites(Set<String> favoriteIds) async {
    final uid = currentUid;
    if (uid == null) return;

    await _firestore.collection('users').doc(uid).set(
      {
        'favoriteQuestionIds': favoriteIds.toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
