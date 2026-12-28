import 'package:flutter/material.dart';
import 'chats.dart';
import 'clans.dart';
import 'feed.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomeState();
}

class _HomeState extends State<HomePage> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: const [ChatsPage(), FeedPage(), ClansPage()][tab],
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Чаты'),
            NavigationDestination(icon: Icon(Icons.dynamic_feed), label: 'Лента'),
            NavigationDestination(icon: Icon(Icons.shield_outlined), label: 'Кланы'),
          ],
        ),
      );
}
