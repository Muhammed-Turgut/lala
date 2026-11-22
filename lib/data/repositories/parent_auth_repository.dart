import 'dart:async';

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

  Future<void> deleteAccount();
}

class FirebaseParentAuthRepository implements ParentAuthRepository {
  static const _requestTimeout = Duration(seconds: 15);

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
    late final UserCredential credential;
    try {
      credential = await _firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password)
          .timeout(_requestTimeout);
    } on TimeoutException {
      await _firebaseAuth.signOut();
      rethrow;
    }
    final user = credential.user;
    if (user == null) {
      throw const AppException(AppError.notAuthenticated);
    }

    late final DocumentSnapshot<Map<String, dynamic>> parentDocument;
    try {
      parentDocument = await _firestore
          .collection('parents')
          .doc(user.uid)
          .get()
          .timeout(_requestTimeout);
    } on FirebaseException {
      await _firebaseAuth.signOut();
      rethrow;
    } on TimeoutException {
      await _firebaseAuth.signOut();
      rethrow;
    }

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
    late final UserCredential credential;
    try {
      credential = await _firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password)
          .timeout(_requestTimeout);
    } on TimeoutException {
      await _firebaseAuth.signOut();
      rethrow;
    }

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
    try {
      await _firestore
          .collection('parents')
          .doc(user.uid)
          .set(parent.toMap())
          .timeout(_requestTimeout);
    } on FirebaseException catch (error, stackTrace) {
      await _rollbackRegistration(user);
      Error.throwWithStackTrace(error, stackTrace);
    } on TimeoutException catch (error, stackTrace) {
      await _rollbackRegistration(user);
      Error.throwWithStackTrace(error, stackTrace);
    }

    return parent;
  }

  Future<void> _rollbackRegistration(User user) async {
    try {
      await user.delete().timeout(_requestTimeout);
    } on FirebaseAuthException {
      await _firebaseAuth.signOut();
      throw const AppException(AppError.writeFailed);
    } on TimeoutException {
      await _firebaseAuth.signOut();
      throw const AppException(AppError.writeFailed);
    }
  }

  @override
  Future<void> deleteAccount() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AppException(AppError.notAuthenticated);
    }
    try {
      await _firestore
          .collection('parents')
          .doc(user.uid)
          .delete()
          .timeout(_requestTimeout);
      await user.delete().timeout(_requestTimeout);
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    } on FirebaseException catch (error, stackTrace) {
      Error.throwWithStackTrace(error, stackTrace);
    } on FirebaseAuthException catch (error, stackTrace) {
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
