import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'src/widgets.dart';
import 'guest_book_message.dart';

class GuestBook extends StatefulWidget {
  const GuestBook({
    super.key,
    required this.addMessage,
    required this.messages,
    required this.deleteMessage,
  });


  final FutureOr<void> Function(String message) addMessage;
  final FutureOr<void> Function(String documentId) deleteMessage;
  final List<GuestBookMessage> messages; // new

  @override
  _GuestBookState createState() => _GuestBookState();

}

class _GuestBookState extends State<GuestBook> {
  final _formKey = GlobalKey<FormState>(debugLabel: '_GuestBookState');
  final _controller = TextEditingController();

  @override
  // Modify from here...
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Form(
            key: _formKey,
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Leave a message',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter your message to continue';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                StyledButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      await widget.addMessage(_controller.text);
                      _controller.clear();
                    }
                  },
                  child: Row(
                    children: const [
                      Icon(Icons.send),
                      SizedBox(width: 4),
                      Text('SEND'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (var message in widget.messages)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. 메시지 내용 (Column)
                // Expanded로 감싸서 긴 메시지일 때 오버플로우 방지
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1-1. 이름과 메시지
                      Paragraph(
                        '${message.name}: ${message.message}',
                      ),
                      // 1-2. 타임스탬프
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          DateTime.fromMillisecondsSinceEpoch(message.timestamp)
                              .toLocal()
                              .toString(),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // 2. 삭제 버튼 (조건부 표시)
                // 현재 사용자의 ID와 메시지 작성자의 ID가 같을 때만 버튼 표시
                if (currentUserId == message.userId)
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      // (수정) deleteMessage 콜백 호출
                      widget.deleteMessage(message.documentId);
                    },
                  ),
              ],
            ),
          ),

        const SizedBox(height: 8),
      ],
      // ...to here.
    );
  }
}