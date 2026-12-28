import 'package:flutter/material.dart';
import 'main.dart';

class ClansPage extends StatefulWidget {
  const ClansPage({super.key});
  @override
  State<ClansPage> createState() => _ClansState();
}

class _ClansState extends State<ClansPage> {
  final input = TextEditingController();
  List<Map<String, dynamic>> clans = [];
  bool developer = false;

  @override
  void initState() {
    super.initState();
    run(() async {});
  }

  Future<void> run(Future<void> Function() action) async {
    try {
      await action();
      final c = await db.from('clans').select('*, clan_members(user_id)').order('name');
      final d = await db.from('developers').select().eq('user_id', me);
      if (mounted) {
        setState(() {
          clans = c;
          developer = d.isNotEmpty;
        });
      }
    } catch (_) {
      if (mounted) toast(context, 'Не получилось. Возможно, такое название уже занято.');
    }
  }

  Widget clan(Map<String, dynamic> c) {
    final members = c['clan_members'] as List;
    final joined = members.any((m) => m['user_id'] == me);
    return ListTile(
      title: Text(c['name']),
      subtitle: Text('Участников: ${members.length}'),
      trailing: OutlinedButton(
        onPressed: () => run(() async {
          if (joined) {
            await db.from('clan_members').delete().eq('clan_id', c['id']).eq('user_id', me);
          } else {
            await db.from('clan_members').insert({'clan_id': c['id']});
          }
        }),
        child: Text(joined ? 'Выйти' : 'Вступить'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Кланы')),
        body: ListView(children: [
          if (developer)
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                  controller: input,
                  decoration: const InputDecoration(hintText: 'Название нового клана'),
                  onSubmitted: (v) => run(() async {
                        await db.from('clans').insert({'name': v.trim()});
                        input.clear();
                      })),
            ),
          if (clans.isEmpty) const ListTile(title: Text('Кланов пока нет')),
          for (final c in clans) clan(c),
        ]),
      );
}
