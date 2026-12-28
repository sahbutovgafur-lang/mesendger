import 'package:flutter/material.dart';
import 'main.dart';
import 'profile.dart';

class UserPage extends StatefulWidget {
  const UserPage({super.key, required this.id});
  final String id;
  @override
  State<UserPage> createState() => _UserState();
}

class _UserState extends State<UserPage> {
  Map<String, dynamic>? p, w;
  List<Map<String, dynamic>> gifts = [], shop = [];
  bool get mine => widget.id == me;

  @override
  void initState() {
    super.initState();
    run(() async {});
  }

  Future<void> run(Future<void> Function() action) async {
    try {
      await action();
      final a = await db.from('profiles').select().eq('id', widget.id).maybeSingle();
      final b = await db.from('wallets').select().eq('user_id', widget.id).maybeSingle();
      final g = await db.from('gifts').select('*, catalog(*)').eq('owner', widget.id).order('id');
      final s = await db.from('catalog').select().order('price');
      if (mounted) {
        setState(() {
          p = a;
          w = b;
          gifts = g;
          shop = s;
        });
      }
    } catch (_) {
      if (mounted) toast(context, 'Не получилось: не хватает кристаллов, номер занят или нет связи.');
    }
  }

  Future<String?> ask(String title, String hint) {
    var value = '';
    return showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: TextField(onChanged: (v) => value = v, decoration: InputDecoration(hintText: hint)),
        actions: [TextButton(onPressed: () => Navigator.pop(c, value.trim()), child: const Text('Готово'))],
      ),
    );
  }

  Widget tile(Map<String, dynamic> item, String label, VoidCallback? onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(color: Color(item['color']), borderRadius: BorderRadius.circular(16)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(item['emoji'], style: const TextStyle(fontSize: 44)),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
          ]),
        ),
      );

  void details(Map<String, dynamic> g) {
    final c = g['catalog'];
    showModalBottomSheet(
      context: context,
      builder: (s) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(c['emoji'], style: const TextStyle(fontSize: 80)),
          Text('${c['name']} #${g['serial']}', style: Theme.of(context).textTheme.titleLarge),
          ListTile(title: const Text('Модель'), trailing: Text(c['model'])),
          ListTile(title: const Text('Выпущено'), trailing: Text('${c['sold']} из ${c['supply']}')),
          if (mine)
            OverflowBar(children: [
              TextButton(
                  onPressed: () {
                    Navigator.pop(s);
                    run(() => db.rpc('wear_gift', params: {'p_gift': g['id']}));
                  },
                  child: Text(g['worn'] ? 'Снять' : 'Носить')),
              TextButton(
                  onPressed: () async {
                    Navigator.pop(s);
                    final u = await ask('Кому передать', 'юзернейм');
                    if (u != null && u.isNotEmpty) {
                      run(() => db.rpc('send_gift', params: {'p_gift': g['id'], 'p_username': u}));
                    }
                  },
                  child: const Text('Передать')),
            ]),
        ]),
      ),
    );
  }

  Widget grid(List<Widget> children) => GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: children);

  @override
  Widget build(BuildContext context) {
    final until = DateTime.tryParse(w?['premium_until'] ?? '');
    final premium = until != null && until.isAfter(DateTime.now());
    final worn = gifts.where((g) => g['worn']).map((g) => g['catalog']).firstOrNull;
    return Scaffold(
      appBar: AppBar(actions: [
        if (mine)
          TextButton(
              onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage()));
                if (mounted) run(() async {});
              },
              child: const Text('Изменить')),
      ]),
      body: ListView(children: [
        Container(
          height: 200,
          decoration: BoxDecoration(
              color: worn == null ? panel : Color(worn['color']),
              image: p?['banner_url'] == null
                  ? null
                  : DecorationImage(image: NetworkImage(p!['banner_url']), fit: BoxFit.cover)),
          alignment: Alignment.center,
          child: CircleAvatar(
              radius: 56,
              foregroundImage: p?['avatar_url'] == null ? null : NetworkImage(p!['avatar_url']),
              child: const Icon(Icons.person, size: 48)),
        ),
        ListTile(
          title: Text('${p?['name'] ?? 'Заполните профиль'} ${premium ? '💎' : ''} ${worn?['emoji'] ?? ''}',
              textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
          subtitle: Text('Уровень ${(w?['spent'] ?? 0) ~/ 100 + 1}', textAlign: TextAlign.center),
        ),
        if (w?['number'] != null)
          ListTile(title: Text(w!['number']), subtitle: const Text('Коллекционный номер')),
        if (p != null) ListTile(title: Text('@${p!['username']}'), subtitle: Text(p!['bio'])),
        Card(
          color: saffron,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: ListTile(
            textColor: ink,
            title: Text('${w?['balance'] ?? 1000} кристаллов', style: const TextStyle(fontSize: 24)),
            subtitle: Text(gifts.map((g) => g['catalog']['emoji']).take(6).join(' ')),
          ),
        ),
        if (mine && p != null)
          OverflowBar(alignment: MainAxisAlignment.center, children: [
            TextButton(
                onPressed: () => run(() => db.rpc('buy_premium')),
                child: const Text('Premium на 30 дней · 300')),
            TextButton(
                onPressed: () async {
                  final n = await ask('Номер за 100', '+888 1234 5678');
                  if (n != null && n.isNotEmpty) {
                    run(() => db.rpc('buy_number', params: {'p_number': n}));
                  }
                },
                child: const Text('Купить номер')),
          ]),
        grid([for (final g in gifts) tile(g['catalog'], '#${g['serial']}', () => details(g))]),
        if (mine && p != null) ...[
          const ListTile(title: Text('Магазин подарков')),
          grid([
            for (final c in shop)
              tile(c, '${c['name']}\n${c['price']}',
                  c['sold'] < c['supply'] ? () => run(() => db.rpc('buy_gift', params: {'p_item': c['id']})) : null)
          ]),
        ],
      ]),
    );
  }
}
