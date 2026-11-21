import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/errors/app_exception.dart';
import 'package:lala/core/models/parent_model.dart';

abstract interface class ParentAuthRepository {
  Future<String> signIn({required String email, required String password});

  Future<ParentModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });
}

class FirebaseParentAuthRepository implements ParentAuthRepository {
  FirebaseParentAuthRepository({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  @override
  Future<String> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw const AppException(AppError.notAuthenticated);
    }

    final parentDocument = await _firestore
        .collection('parents')
        .doc(user.uid)
        .get();
    if (!parentDocument.exists) {
      await _firebaseAuth.signOut();
      throw const AppException(AppError.notParentAccount);
    }

    return user.uid;
  }

  @override
  Future<ParentModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw const AppException(AppError.notAuthenticated);
    }

    final parent = ParentModel(
      uid: user.uid,
      firstName: firstName,
      lastName: lastName,
      email: email,
      createdAt: DateTime.now().toUtc(),
    );
    await _firestore.collection('parents').doc(user.uid).set(parent.toMap());
    return parent;
  }
}
