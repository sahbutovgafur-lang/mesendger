import 'package:flutter/material.dart';
import 'card.dart';
import 'main.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.peer});
  final Map<String, dynamic> peer;
  @override
  State<ChatPage> createState() => _ChatState();
}

class _ChatState extends State<ChatPage> {
  final input = TextEditingController();
  late final Stream<List<Map<String, dynamic>>> messages = db
      .from('messages')
      .stream(primaryKey: ['id'])
      .eq('chat_key', ([me, widget.peer['id'] as String]..sort()).join(':'))
      .order('id')
      .limit(200);

  Future<void> send() async {
    final text = input.text.trim();
    if (text.isEmpty) return;
    input.clear();
    try {
      await db.from('messages').insert({'recipient': widget.peer['id'], 'body': text});
    } catch (_) {
      if (!mounted) return;
      input.text = text;
      toast(context, 'Не отправлено. Попробуйте ещё раз.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => UserPage(id: widget.peer['id']))),
                child: Text(widget.peer['name']))),
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: StreamBuilder(
                stream: messages,
                builder: (_, snap) => ListView(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  children: [
                    for (final m in snap.data ?? const [])
                      Align(
                        alignment: m['sender'] == me ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 300),
                          margin: const EdgeInsets.symmetric(vertical: 3),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: m['sender'] == me ? saffron : panel,
                            borderRadius: BorderRadius.circular(18).copyWith(
                              bottomRight: m['sender'] == me ? const Radius.circular(4) : null,
                              bottomLeft: m['sender'] != me ? const Radius.circular(4) : null,
                            ),
                          ),
                          child: Text(m['body'],
                              style: TextStyle(color: m['sender'] == me ? ink : Colors.white)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(children: [
                Expanded(
                    child: TextField(
                        controller: input,
                        minLines: 1,
                        maxLines: 5,
                        decoration: const InputDecoration(hintText: 'Сообщение'))),
                IconButton.filled(tooltip: 'Отправить', onPressed: send, icon: const Icon(Icons.send)),
              ]),
            ),
          ]),
        ),
      );
}
