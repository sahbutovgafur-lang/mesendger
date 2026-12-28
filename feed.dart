import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'main.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});
  @override
  State<FeedPage> createState() => _FeedState();
}

class _FeedState extends State<FeedPage> {
  final input = TextEditingController();
  List<Map<String, dynamic>> posts = [], stories = [];

  @override
  void initState() {
    super.initState();
    run(() async {});
  }

  Future<void> run(Future<void> Function() action) async {
    try {
      await action();
      final p = await db
          .from('posts')
          .select('*, profiles!posts_author_fkey(name), post_likes(user_id)')
          .order('id')
          .limit(50);
      final s = await db.from('stories').select('*, profiles(name)').order('id');
      if (mounted) {
        setState(() {
          posts = p;
          stories = s;
        });
      }
    } catch (_) {
      if (mounted) toast(context, 'Не получилось. Проверьте интернет и заполните профиль.');
    }
  }

  Future<void> addStory() => run(() async {
        final file = await ImagePicker()
            .pickImage(source: ImageSource.gallery, maxWidth: 1080, imageQuality: 85);
        if (file == null) return;
        final path = '$me/story_${DateTime.now().millisecondsSinceEpoch}.jpg';
        await db.storage.from('media').uploadBinary(path, await file.readAsBytes());
        await db.from('stories').insert({'url': db.storage.from('media').getPublicUrl(path)});
      });

  Future<void> publish() => run(() async {
        final text = input.text.trim();
        if (text.isEmpty) return;
        await db.from('posts').insert({'body': text});
        input.clear();
      });

  Widget post(Map<String, dynamic> p) {
    final likes = p['post_likes'] as List;
    final liked = likes.any((l) => l['user_id'] == me);
    return ListTile(
      title: Text(p['profiles']['name']),
      subtitle: Text(p['body']),
      trailing: TextButton.icon(
        icon: Icon(liked ? Icons.favorite : Icons.favorite_border),
        label: Text('${likes.length}'),
        onPressed: () => run(() async {
          if (liked) {
            await db.from('post_likes').delete().eq('post_id', p['id']).eq('user_id', me);
          } else {
            await db.from('post_likes').insert({'post_id': p['id']});
          }
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Лента')),
        body: RefreshIndicator(
          onRefresh: () => run(() async {}),
          child: ListView(children: [
            SizedBox(
              height: 112,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                IconButton(
                    tooltip: 'Добавить историю',
                    iconSize: 40,
                    onPressed: addStory,
                    icon: const Icon(Icons.add_circle, color: saffron)),
                for (final s in stories)
                  GestureDetector(
                    onTap: () => showDialog(
                        context: context,
                        builder: (_) => Dialog(child: Image.network(s['url']))),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(children: [
                        CircleAvatar(
                            radius: 36,
                            backgroundColor: saffron,
                            child: CircleAvatar(radius: 32, backgroundImage: NetworkImage(s['url']))),
                        Text(s['profiles']['name']),
                      ]),
                    ),
                  ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                  controller: input,
                  maxLength: 280,
                  decoration: InputDecoration(
                      hintText: 'Что нового?',
                      suffixIcon: IconButton(
                          tooltip: 'Опубликовать', onPressed: publish, icon: const Icon(Icons.send)))),
            ),
            for (final p in posts) post(p),
          ]),
        ),
      );
}
