import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crickle/app/controllers/phone_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/material.dart';
import '../views/auth/otp_verify_screen.dart';
import '../views/widgets/main_scaffold.dart';

class AuthController extends GetxController {
  static AuthController instance = Get.find();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Rx<User?> firebaseUser = Rx<User?>(null);

  // OTP verification state
  final RxBool _isOtpSent = false.obs;
  final RxString _verificationId = ''.obs;
  final otpController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxBool isVerifying = false.obs;

  bool get isOtpSent => _isOtpSent.value;
  String get verificationId => _verificationId.value;

  @override
  void onInit() {
    firebaseUser.bindStream(_auth.authStateChanges());
    super.onInit();
  }

  // Email/Password Register
  Future<void> register(String email, String password) async {
    try {
      debugPrint("[Auth] Registering user: $email");

      // Create user in Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        debugPrint("[Auth] Registration successful");
        final userDoc = await _firestore.collection('users').doc(user.uid).get();
        if(!userDoc.exists){
          await _firestore.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'email': email,
            'password': password,
            'createdAt': FieldValue.serverTimestamp(),
            'provider': 'email',
            'name': '',
            'photoURL': '',
          });
        }
        debugPrint("[Firestore] User document created for email registration");
        Get.offAll(() => MainScaffold(currentIndex: 0));
      }
    } catch (e) {
      debugPrint("[Auth][Register] Error: $e");
      Get.snackbar(
        "Register Failed",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Email/Password Login
  Future<void> login(String email, String password) async {
    try {
      debugPrint("[Auth] Logging in user: $email");
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      debugPrint("[Auth] Login successful");
    } catch (e) {
      debugPrint("[Auth][Login] Error: $e");
      Get.snackbar("Login Failed", e.toString());
    }
  }

  // Google Sign-In
  Future<void> signInWithGoogle() async {
    try {
      debugPrint("[Auth] Starting Google Sign-In");
      final GoogleSignInAccount? gUser = await GoogleSignIn().signIn();

      if (gUser == null) {
        debugPrint("[Auth] Google Sign-In cancelled");
        return;
      }

      final GoogleSignInAuthentication gAuth = await gUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: gAuth.accessToken,
        idToken: gAuth.idToken,
      );

      // Firebase Auth login
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user != null) {
        debugPrint("[Auth] Google Sign-In successful for: ${user.email}");

        // Check if user exists in Firestore
        final userDoc = await _firestore.collection('users').doc(user.uid).get();

        if (!userDoc.exists) {
          // Create new user document
          await _firestore.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'name': user.displayName ?? '',
            'email': user.email ?? '',
            'photoURL': user.photoURL ?? '',
            'createdAt': FieldValue.serverTimestamp(),
            'provider': 'google',
          });
          debugPrint("[Firestore] User created in Firestore");
        } else {
          debugPrint("[Firestore] User already exists in Firestore");
        }
        Get.offAll(() => MainScaffold(currentIndex: 0));
      }
    } catch (e) {
      debugPrint("[Auth][Google Sign-In] Error: $e");
      Get.snackbar("Google Sign-In Failed", e.toString());
    }
  }

  // Phone Auth with OTP on same page
  Future<void> signInWithPhone(String phoneNumber) async {
    try {
      isLoading.value = true;
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
          await _createUserInFirestore();
        },
        verificationFailed: (FirebaseAuthException e) {
          Get.snackbar("Error", e.message ?? "Verification failed");
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId.value = verificationId;
          _isOtpSent.value = true;
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId.value = verificationId;
        },
      );
    } catch (e) {
      Get.snackbar("Error", e.toString());
    }finally{
      isLoading.value = false;
    }
  }

  void resetOtpFlow() {
    _isOtpSent.value = false;
    _verificationId.value = '';
    otpController.clear();
  }

  Future<void> resendOTP() async {
    final phoneNumber = Get.find<PhoneLoginController>().getFullPhoneNumber();
    if (phoneNumber.isNotEmpty) {
      await signInWithPhone(phoneNumber);
      Get.snackbar('Success', 'OTP resent successfully');
    }
  }

  // Verify OTP
  Future<void> verifyOTP() async {
    try {
      isVerifying.value = true;
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId.value,
        smsCode: otpController.text.trim(),
      );

      await _auth.signInWithCredential(credential);
      await _createUserInFirestore();

      // Reset OTP state
      _isOtpSent.value = false;
      otpController.clear();
      Get.offAll(() => MainScaffold(currentIndex: 0));
    } catch (e) {
      Get.snackbar("Error", "Invalid OTP");
    }finally{
      isVerifying.value = false;
    }
  }

  // Create user in Firestore after phone login
  Future<void> _createUserInFirestore() async {
    final user = _auth.currentUser;
    if (user != null) {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      if (!userDoc.exists) {
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'phone': user.phoneNumber ?? '',
          'createdAt': FieldValue.serverTimestamp(),
          'provider': 'phone',
          'name': user.displayName ?? 'User',
          'photoURL': user.photoURL ?? '',
        });
      }
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      debugPrint("[Auth] Logging out user");
      await _auth.signOut();
      debugPrint("[Auth] User signed out");
    } catch (e) {
      debugPrint("[Auth][Logout] Error: $e");
      Get.snackbar("Logout Failed", e.toString());
    }
  }
}
