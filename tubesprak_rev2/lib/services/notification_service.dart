import 'dart:async';

class NotificationService {
  // simple in-app notification using stream
  final _controller = StreamController<String>.broadcast();

  Stream<String> get stream => _controller.stream;

  void notify(String message) {
    _controller.add(message);
  }

  void dispose() {
    _controller.close();
  }
}
