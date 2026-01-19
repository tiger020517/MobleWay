import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'
    hide EmailAuthProvider, PhoneAuthProvider;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'guest_book_message.dart';

// 참석 여부를 나타내는 enum (파일 상단에 추가)
enum Attending { yes, no, unknown }

class ApplicationState extends ChangeNotifier {
  bool _loggedIn = false;
  bool _emailVerified = false; // (이 변수는 Codelab 다음 단계를 위해 필요합니다)
  bool get loggedIn => _loggedIn;
  bool get emailVerified => _emailVerified; // (이 Getter도 필요합니다)

  // --- GuestBook 관련 ---
  StreamSubscription<QuerySnapshot>? _guestBookSubscription;
  List<GuestBookMessage> _guestBookMessages = [];
  List<GuestBookMessage> get guestBookMessages => _guestBookMessages;

  // --- Attendees (참석자) 관련 ---
  int _attendees = 0;
  int get attendees => _attendees;

  Attending _attending = Attending.unknown;
  StreamSubscription<DocumentSnapshot>? _attendingSubscription;
  Attending get attending => _attending;

  // 참석자 수 계산을 위한 구독
  StreamSubscription<QuerySnapshot>? _attendeesSubscription;

  // 참석 여부(Attending)를 Firestore에 업데이트하는 Setter
  set attending(Attending attending) {
    final userDoc = FirebaseFirestore.instance
        .collection('attendees')
        .doc(FirebaseAuth.instance.currentUser!.uid);
    if (attending == Attending.yes) {
      userDoc.set(<String, dynamic>{'attending': true});
    } else {
      userDoc.set(<String, dynamic>{'attending': false});
    }
  }

  // --- 초기화 ---
  ApplicationState() {
    init();
  }

  Future<void> init() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform);

      FirebaseUIAuth.configureProviders([
        EmailAuthProvider(),
    ]);

    // (수정) 리스너를 변수에 할당합니다.
    _attendeesSubscription = FirebaseFirestore.instance
        .collection('attendees')
        .where('attending', isEqualTo: true)
        .snapshots()
        .listen((snapshot) {
      _attendees = snapshot.docs.length;
      notifyListeners();
    });

    FirebaseAuth.instance.userChanges().listen((user) {
      if (user != null) {
        _loggedIn = true;
        _emailVerified = user.emailVerified; // (수정) 이메일 인증 상태 저장
        _guestBookSubscription = FirebaseFirestore.instance
            .collection('guestbook')
            .orderBy('timestamp', descending: true)
            .snapshots()
            .listen((snapshot) {
          _guestBookMessages = [];
          for (final document in snapshot.docs) {
            _guestBookMessages.add(
              GuestBookMessage(
                name: (document.data()['name'] as String?) ?? 'Anonymous',
                message: (document.data()['text'] as String?) ?? '',
                timestamp: (document.data()['timestamp'] as int?) ?? 0,
                documentId: document.id,
                userId: (document.data()['userId'] as String?) ?? '',
              ),
            );
          }
          notifyListeners();
        });
        
        _attendingSubscription = FirebaseFirestore.instance
            .collection('attendees')
            .doc(user.uid)
            .snapshots()
            .listen((snapshot) {
          if (snapshot.data() != null) {
            if (snapshot.data()!['attending'] as bool) {
              _attending = Attending.yes;
            } else {
              _attending = Attending.no;
            }
          } else {
            _attending = Attending.unknown;
          }
          notifyListeners();
        });
      } else {
        _loggedIn = false;
        _emailVerified = false;
        _guestBookMessages = [];
        _guestBookSubscription?.cancel();
        _attendingSubscription?.cancel();
        //_attendeesSubscription?.cancel(); // (추가) 로그아웃 시 참석자 리스너 취소
      }
      notifyListeners();
    });
  }

  // Guestbook 메시지 추가
  Future<DocumentReference> addMessageToGuestBook(String message) {
    if (!_loggedIn) {
      throw Exception('Must be logged in');
    }

    return FirebaseFirestore.instance
        .collection('guestbook')
        .add(<String, dynamic>{
      'text': message,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'name': FirebaseAuth.instance.currentUser?.displayName ?? 'Anonymous',
      'userId': FirebaseAuth.instance.currentUser!.uid,
    });
  }

  Future<void> deleteMessageFromGuestBook(String documentId) {
    if (!_loggedIn) {
      throw Exception('Must be logged in');
    }

    return FirebaseFirestore.instance
        .collection('guestbook')
        .doc(documentId)
        .delete();
  }
}