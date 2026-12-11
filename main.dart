import 'package:flutter/material.dart';

void main() => runApp(const AquaApp());

const navy = Color(0xFF102A43);
const blue = Color(0xFF2F80ED);
const pale = Color(0xFFEAF4FF);
const bg = Color(0xFFF4F7FB);

class AquaApp extends StatelessWidget {
  const AquaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'AQUA', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: blue),
      appBarTheme: const AppBarTheme(backgroundColor: bg, foregroundColor: navy, elevation: 0)),
    home: const AquaHome(),
  );
}

class Tank {
  const Tank(this.name, this.object, this.capacity, this.liters, this.color);
  final String name, object;
  final int capacity, liters;
  final Color color;
  double get level => liters / capacity;
  int get free => capacity - liters;
}

const tanks = <Tank>[
  Tank('Бак во дворе', 'Дом', 2000, 1385, blue),
  Tank('Бак в гараже', 'Дом', 1500, 630, Color(0xFF17A589)),
  Tank('Бак в бане', 'Дача', 1000, 850, Color(0xFF8E63CE)),
];

class AquaHome extends StatefulWidget {
  const AquaHome({super.key});
  @override State<AquaHome> createState() => _AquaHomeState();
}
class _AquaHomeState extends State<AquaHome> {
  int tab = 0;
  int get total => tanks.fold(0, (s, t) => s + t.liters);
  int get capacity => tanks.fold(0, (s, t) => s + t.capacity);
  @override
  Widget build(BuildContext context) {
    final pages = [_home(), const HistoryPage(), const OrdersPage(), const SettingsPage()];
    return Scaffold(
      appBar: AppBar(title: Row(children: [Container(width: 36, height: 36,
        decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.water_drop, color: Colors.white)), const SizedBox(width: 10),
        const Text('AQUA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1))]),
        actions: [IconButton(onPressed: () => showDialog(context: context, builder: (_) => const AlertDialog(
          title: Text('Уведомления'), content: Text('В демо-режиме уведомлений пока нет.'))), icon: const Icon(Icons.notifications_none))]),
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v),
        backgroundColor: Colors.white, indicatorColor: pale, destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Главная'),
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'История'),
          NavigationDestination(icon: Icon(Icons.local_shipping_outlined), label: 'Заказ'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Настройки'),
        ]),
    );
  }
  Widget _home() => ListView(padding: const EdgeInsets.all(16), children: [
    Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [navy, Color(0xFF1D4E78)]), borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('ОБЩИЙ ЗАПАС ВОДЫ', style: TextStyle(color: Color(0xFFB9D8F3), fontSize: 11, letterSpacing: 1.1)),
        const SizedBox(height: 8), Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('$total', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
          const Padding(padding: EdgeInsets.only(left: 6, bottom: 7), child: Text('литров', style: TextStyle(color: Colors.white70))),
          const Spacer(), Text('${(total / capacity * 100).round()}%', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        ]), const SizedBox(height: 12), ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(
          value: total / capacity, minHeight: 9, backgroundColor: Colors.white24, color: const Color(0xFF65C7FF))),
        const SizedBox(height: 8), Text('Из $capacity л · ${capacity-total} л свободно', style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ])),
    const SizedBox(height: 20), const Text('Мои объекты', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: navy)),
    const SizedBox(height: 12), _object('Дом', '2 бака · 2 015 / 3 500 л', Icons.home),
    ...tanks.where((t) => t.object == 'Дом').map((t) => TankCard(tank: t)),
    const SizedBox(height: 8), _object('Дача', '1 бак · 850 / 1 000 л', Icons.cabin),
    ...tanks.where((t) => t.object == 'Дача').map((t) => TankCard(tank: t)),
    const SizedBox(height: 12), OutlinedButton.icon(onPressed: () => _notice(context, 'Добавление и редактирование баков подключим следующим этапом.'),
      icon: const Icon(Icons.add), label: const Text('Добавить бак'), style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50))),
    const SizedBox(height: 12), const Text('Демонстрационные показания · датчик не подключён', textAlign: TextAlign.center,
      style: TextStyle(fontSize: 11, color: Colors.blueGrey)),
  ]);
  Widget _object(String name, String detail, IconData icon) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
    Container(width: 36, height: 36, decoration: BoxDecoration(color: pale, borderRadius: BorderRadius.circular(11)), child: Icon(icon, color: blue)),
    const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(name, style: const TextStyle(color: navy, fontWeight: FontWeight.bold)), Text(detail, style: const TextStyle(color: Colors.blueGrey, fontSize: 11))])),
  ]));
}

class TankCard extends StatelessWidget {
  const TankCard({super.key, required this.tank}); final Tank tank;
  @override Widget build(BuildContext context) => Card(margin: const EdgeInsets.only(bottom: 10), child: InkWell(
    borderRadius: BorderRadius.circular(20), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TankPage(tank: tank))),
    child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
      SizedBox(width: 58, height: 58, child: Gauge(value: tank.level, color: tank.color, size: 58)), const SizedBox(width: 13),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tank.name, style: const TextStyle(fontWeight: FontWeight.bold, color: navy)),
        Text('${tank.liters} из ${tank.capacity} л', style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
        const SizedBox(height: 8), ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: tank.level, minHeight: 5, color: tank.color, backgroundColor: const Color(0xFFE9EFF5))),
      ])), const SizedBox(width: 10), Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text('${(tank.level*100).round()}%', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: navy)),
        Text('свободно ${tank.free} л', style: const TextStyle(fontSize: 10, color: Colors.blueGrey)),
      ]),
    ]))));
}

class Gauge extends StatelessWidget {
  const Gauge({super.key, required this.value, required this.color, this.size = 130});
  final double value, size; final Color color;
  @override Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: GaugePainter(value.clamp(0,1), color),
    child: Center(child: Text('${(value*100).round()}%', style: TextStyle(fontWeight: FontWeight.w900, color: navy, fontSize: size*.22))));
}
class GaugePainter extends CustomPainter {
  GaugePainter(this.value, this.color); final double value; final Color color;
  @override void paint(Canvas canvas, Size size) { final r = Offset.zero & size; final w = size.width*.09;
    final p = Paint()..style=PaintingStyle.stroke..strokeWidth=w..strokeCap=StrokeCap.round;
    canvas.drawArc(r.deflate(w), -1.5708, 6.2832, false, p..color=const Color(0xFFE9EFF5));
    canvas.drawArc(r.deflate(w), -1.5708, 6.2832*value, false, p..color=color); }
  @override bool shouldRepaint(covariant GaugePainter old) => old.value != value || old.color != color;
}

class TankPage extends StatelessWidget {
  const TankPage({super.key, required this.tank}); final Tank tank;
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(tank.name)), body: ListView(padding: const EdgeInsets.all(16), children: [
    Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(children: [const Text('ТЕКУЩИЙ УРОВЕНЬ', style: TextStyle(color: Colors.blueGrey, letterSpacing: 1, fontSize: 11)),
      const SizedBox(height: 18), Gauge(value: tank.level, color: tank.color, size: 150), const SizedBox(height: 14),
      Text('${tank.liters} л', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: navy)), Text('из ${tank.capacity} литров', style: const TextStyle(color: Colors.blueGrey))]))),
    const SizedBox(height: 12), Card(child: ListTile(leading: const Icon(Icons.water_outlined, color: blue), title: const Text('Свободно'), trailing: Text('${tank.free} л', style: const TextStyle(fontWeight: FontWeight.bold)))),
    Card(child: const ListTile(leading: Icon(Icons.sensors, color: blue), title: Text('Датчик не подключён'), subtitle: Text('Отображаются демонстрационные данные'))),
    const SizedBox(height: 10), const Text('История графика и реальные показания появятся после подключения сервера и датчика.', style: TextStyle(color: Colors.blueGrey)),
  ]));
}

class HistoryPage extends StatelessWidget { const HistoryPage({super.key}); @override Widget build(BuildContext context) => const InfoPage(title: 'История', icon: Icons.show_chart, text: 'Графики уровня, расход и прогноз появятся после подключения датчика.'); }
class OrdersPage extends StatelessWidget { const OrdersPage({super.key}); @override Widget build(BuildContext context) => const InfoPage(title: 'Заказ воды', icon: Icons.local_shipping_outlined, text: 'Здесь будут поставщики, контакты и подготовка заявки на доставку воды.'); }
class SettingsPage extends StatelessWidget { const SettingsPage({super.key}); @override Widget build(BuildContext context) => const InfoPage(title: 'Настройки', icon: Icons.settings_outlined, text: 'Аккаунт, семейный доступ, уведомления и оформление будут подключены на следующем этапе.'); }
class InfoPage extends StatelessWidget { const InfoPage({super.key, required this.title, required this.icon, required this.text}); final String title, text; final IconData icon;
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [Text(title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: navy)), const SizedBox(height: 16), Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: blue, size: 34), const SizedBox(height: 14), Text(text, style: const TextStyle(color: navy, height: 1.4))])))]); }
void _notice(BuildContext context, String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
