import 'package:flutter/material.dart';
import 'chat.dart';
import 'main.dart';
import 'card.dart';

class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key});
  @override
  State<ChatsPage> createState() => _ChatsState();
}

class _ChatsState extends State<ChatsPage> {
  final messages = db.from('messages').stream(primaryKey: ['id']).order('id').limit(500);
  final search = TextEditingController();

  void open(Map<String, dynamic> p) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => ChatPage(peer: p)));

  Future<void> find(String q) async {
    try {
      final p = await db
          .from('profiles')
          .select()
          .eq('username', q.trim().replaceFirst('@', '').toLowerCase())
          .maybeSingle();
      if (!mounted) return;
      p == null || p['id'] == me ? toast(context, 'Никого не нашли') : open(p);
    } catch (_) {
      if (mounted) toast(context, 'Поиск не удался. Проверьте интернет.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Чаты'), actions: [
          IconButton(
              tooltip: 'Профиль',
              icon: const Icon(Icons.person),
              onPressed: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => UserPage(id: me)))),
        ]),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
                controller: search,
                onSubmitted: find,
                decoration: const InputDecoration(
                    hintText: 'Найти по @юзернейму', prefixIcon: Icon(Icons.search))),
          ),
          Expanded(
            child: StreamBuilder(
              stream: messages,
              builder: (_, snap) {
                if (snap.hasError) return const Center(child: Text('Нет связи с сервером'));
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final last = <String, String>{};
                for (final m in snap.data!) {
                  last.putIfAbsent(
                      m['sender'] == me ? m['recipient'] : m['sender'], () => m['body']);
                }
                if (last.isEmpty) {
                  return const Center(child: Text('Найдите друга и напишите первым'));
                }
                return ListView(children: [
                  for (final e in last.entries)
                    FutureBuilder(
                      key: ValueKey(e.key),
                      future: db.from('profiles').select().eq('id', e.key).single(),
                      builder: (_, p) => p.data == null
                          ? const SizedBox(height: 72)
                          : ListTile(
                              leading: CircleAvatar(
                                  foregroundImage: p.data!['avatar_url'] == null
                                      ? null
                                      : NetworkImage(p.data!['avatar_url']),
                                  child: Text(p.data!['name'].characters.first)),
                              title: Text(p.data!['name']),
                              subtitle: Text(e.value, maxLines: 1, overflow: TextOverflow.ellipsis),
                              onTap: () => open(p.data!),
                            ),
                    ),
                ]);
              },
            ),
          ),
        ]),
      );
}
