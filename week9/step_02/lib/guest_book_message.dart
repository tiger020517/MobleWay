
class GuestBookMessage {
  GuestBookMessage(
    {
      required this.name, 
      required this.message, 
      required this.timestamp, 
      required this.documentId, // (수정) 문서 ID 필드 추가
      required this.userId, // (수정) 사용자 ID 필드 추가
    }
  );

  final String name;
  final String message;
  final int timestamp;
  final String documentId; // (수정)
  final String userId; // (수정)
}