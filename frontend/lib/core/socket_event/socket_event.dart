enum SocketEvent {
  chatSend('chat:send'),
  chatHistory('chat:history'),
  chatClear('chat:clear'),
  joinRoom('join_room');

  final String value;
  const SocketEvent(this.value);
}