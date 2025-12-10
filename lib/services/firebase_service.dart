import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/food_item.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  static String get currentUserId => _auth.currentUser?.uid ?? '';
  static String get currentUserName => _auth.currentUser?.displayName ?? '';
  static String? get currentUserAvatar => _auth.currentUser?.photoURL;

  static Future<List<String>> uploadImages(
      List<File> images,
      String folder,
      ) async {
    List<String> downloadUrls = [];

    for (var image in images) {
      String fileName = '${DateTime.now().millisecondsSinceEpoch}_${image.path.split('/').last}';
      Reference ref = _storage.ref().child('$folder/$fileName');

      await ref.putFile(image);
      String downloadUrl = await ref.getDownloadURL();
      downloadUrls.add(downloadUrl);
    }

    return downloadUrls;
  }

  static Future<void> addFoodItem(FoodItem foodItem) async {
    await _firestore
        .collection('food_items')
        .doc(foodItem.id)
        .set(foodItem.toJson());
  }

  static Stream<List<FoodItem>> getFoodItems() {
    return _firestore
        .collection('food_items')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => FoodItem.fromJson(doc.data())).toList());
  }
}