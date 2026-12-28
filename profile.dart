import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'main.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfileState();
}

class _ProfileState extends State<ProfilePage> {
  final name = TextEditingController(), user = TextEditingController(), bio = TextEditingController();
  String? avatar, banner;
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final p = await db.from('profiles').select().eq('id', me).maybeSingle();
      name.text = p?['name'] ?? '';
      user.text = p?['username'] ?? '';
      bio.text = p?['bio'] ?? '';
      avatar = p?['avatar_url'];
      banner = p?['banner_url'];
      if (mounted) setState(() => loaded = true);
    } catch (_) {
      if (mounted) toast(context, 'Не удалось загрузить профиль. Откройте экран заново.');
    }
  }

  Future<void> pick(bool isAvatar) async {
    final file = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 1280, imageQuality: 85);
    if (file == null) return;
    try {
      final path = '$me/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await db.storage.from('media').uploadBinary(path, await file.readAsBytes(),
          fileOptions: FileOptions(contentType: file.mimeType ?? 'image/jpeg'));
      final url = db.storage.from('media').getPublicUrl(path);
      if (mounted) setState(() => isAvatar ? avatar = url : banner = url);
    } catch (_) {
      if (mounted) toast(context, 'Фото не загрузилось. Попробуйте ещё раз.');
    }
  }

  Future<void> save() async {
    try {
      await db.from('profiles').upsert({
        'id': me,
        'name': name.text.trim(),
        'username': user.text.trim().toLowerCase(),
        'bio': bio.text.trim(),
        'avatar_url': avatar,
        'banner_url': banner,
      });
      if (mounted) toast(context, 'Сохранено');
    } on PostgrestException catch (e) {
      if (!mounted) return;
      toast(context, e.code == '23505'
          ? 'Это имя пользователя занято'
          : 'Проверьте имя и юзернейм: 5–32 символа, a–z, 0–9, _');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Профиль'), actions: [
          IconButton(
              tooltip: 'Выйти',
              icon: const Icon(Icons.logout),
              onPressed: () {
                Navigator.pop(context);
                db.auth.signOut();
              }),
        ]),
        body: !loaded
            ? const Center(child: CircularProgressIndicator())
            : ListView(children: [
                SizedBox(
                  height: 208,
                  child: Stack(children: [
                    GestureDetector(
                      onTap: () => pick(false),
                      child: Container(
                        height: 160,
                        decoration: BoxDecoration(
                            color: panel,
                            image: banner == null
                                ? null
                                : DecorationImage(image: NetworkImage(banner!), fit: BoxFit.cover)),
                        child: banner == null ? const Center(child: Text('Добавить баннер')) : null,
                      ),
                    ),
                    Positioned(
                      left: 24,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: () => pick(true),
                        child: CircleAvatar(
                            radius: 48,
                            backgroundColor: saffron,
                            foregroundImage: avatar == null ? null : NetworkImage(avatar!),
                            child: const Icon(Icons.add_a_photo, color: ink)),
                      ),
                    ),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    TextField(controller: name, decoration: const InputDecoration(labelText: 'Имя')),
                    const SizedBox(height: 12),
                    TextField(controller: user, decoration: const InputDecoration(labelText: 'Юзернейм')),
                    const SizedBox(height: 12),
                    TextField(controller: bio, maxLength: 140, decoration: const InputDecoration(labelText: 'О себе')),
                    FilledButton(onPressed: save, child: const Text('Сохранить')),
                  ]),
                ),
              ]),
      );
}
