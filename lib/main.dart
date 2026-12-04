import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const navy = Color(0xFF12304A);
const green = Color(0xFF1F9D6B);

void main() => runApp(const GuideApp());

class GuideApp extends StatelessWidget {
  const GuideApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'دليل الاستيوارد',
      debugShowCheckedModeBanner: false,
      builder: (c, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: navy, primary: navy, secondary: green),
        scaffoldBackgroundColor: const Color(0xFFF4F7F9),
        appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: Colors.white),
      ),
      home: const Loader(),
    );
  }
}

class Loader extends StatelessWidget {
  const Loader({super.key});
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: rootBundle.loadString('assets/data.json'),
      builder: (c, s) {
        if (!s.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        return HomePage(data: jsonDecode(s.data!) as Map<String, dynamic>);
      },
    );
  }
}

Color dangerColor(String d) =>
    d == 'high' ? const Color(0xFFC62828) : d == 'med' ? const Color(0xFFEF8F00) : green;
String dangerLabel(String d) => d == 'high' ? 'خطورة عالية' : d == 'med' ? 'خطورة متوسطة' : 'خطورة منخفضة';

class HomePage extends StatelessWidget {
  final Map<String, dynamic> data;
  const HomePage({super.key, required this.data});
  @override
  Widget build(BuildContext context) {
    final chems = data['chemicals'] as List;
    return Scaffold(
      appBar: AppBar(title: const Text('دليل الاستيوارد')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('أهلاً بك', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('${chems.length} مادة كيميائية مع الاحتياطات والإسعافات الأولية',
                style: const TextStyle(color: Colors.white70, fontSize: 15)),
          ]),
        ),
        const SizedBox(height: 16),
        _tile(context, Icons.science, 'المواد الكيميائية', 'قائمة المنتجات وتفاصيل كل منتج',
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChemicalsPage(data: data)))),
        _tile(context, Icons.health_and_safety, 'السلامة', 'الاحتياطات ومعدات الوقاية والإسعافات',
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => SafetyPage(safety: data['safety'])))),
      ]),
    );
  }

  Widget _tile(BuildContext c, IconData i, String t, String s, VoidCallback f) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: CircleAvatar(backgroundColor: green, child: Icon(i, color: Colors.white)),
          title: Text(t, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          subtitle: Text(s),
          trailing: const Icon(Icons.chevron_left),
          onTap: f,
        ),
      );
}

class ChemicalsPage extends StatefulWidget {
  final Map<String, dynamic> data;
  const ChemicalsPage({super.key, required this.data});
  @override
  State<ChemicalsPage> createState() => _ChemicalsPageState();
}

class _ChemicalsPageState extends State<ChemicalsPage> {
  String cat = 'all';
  String q = '';
  @override
  Widget build(BuildContext context) {
    final cats = widget.data['categories'] as Map<String, dynamic>;
    final list = (widget.data['chemicals'] as List).cast<Map<String, dynamic>>().where((c) {
      final inCat = cat == 'all' || (c['category'] as List).contains(cat);
      final s = q.toLowerCase();
      final hit = s.isEmpty ||
          (c['nameEn'] as String).toLowerCase().contains(s) ||
          (c['nameAr'] as String).contains(q);
      return inCat && hit;
    }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('المواد الكيميائية')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'ابحث بالاسم',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
            onChanged: (v) => setState(() => q = v),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              for (final e in cats.entries)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(e.value['label'] as String),
                    selected: cat == e.key,
                    onSelected: (_) => setState(() => cat = e.key),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (c, i) {
              final x = list[i];
              return Card(
                child: ListTile(
                  title: Text(x['nameEn'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${x['nameAr']}\n${x['desc']}'),
                  isThreeLine: true,
                  trailing: SizedBox(
                    width: 84,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: dangerColor(x['danger'] as String), borderRadius: BorderRadius.circular(8)),
                      child: Text(dangerLabel(x['danger'] as String),
                          style: const TextStyle(color: Colors.white, fontSize: 11)),
                    ),
                  ),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductPage(c: x))),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

class ProductPage extends StatelessWidget {
  final Map<String, dynamic> c;
  const ProductPage({super.key, required this.c});
  @override
  Widget build(BuildContext context) {
    final col = dangerColor(c['danger'] as String);
    return Scaffold(
      appBar: AppBar(title: Text(c['nameEn'] as String)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(c['nameAr'] as String, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(c['desc'] as String, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: col.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: col)),
          child: Text(c['hazard'] as String, style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 15)),
        ),
        _section('التخفيف', [c['dilution'] as String, c['dilutionNote'] as String]),
        _section('معدات الوقاية', [for (final p in c['ppe'] as List) '${p['icon']} ${p['label']}']),
        _section('الاستخدام', [c['usage'] as String]),
        _section('التخزين', [c['storage'] as String]),
        _section('الإسعافات الأولية', [for (final f in c['firstAid'] as List) '${f['icon']} ${f['text']}']),
      ]),
    );
  }
}

Widget _section(String title, List<String> lines) => Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: navy)),
            const SizedBox(height: 8),
            for (final l in lines) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(l, style: const TextStyle(fontSize: 15, height: 1.5))),
          ]),
        ),
      ),
    );

class SafetyPage extends StatelessWidget {
  final Map<String, dynamic> safety;
  const SafetyPage({super.key, required this.safety});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('السلامة')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFFC62828), borderRadius: BorderRadius.circular(12)),
          child: Text(safety['precautionsAlert'] as String,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        ),
        _section('الاحتياطات', [for (final p in safety['precautions'] as List) '• $p']),
        _section('معدات الوقاية', [for (final p in safety['ppe'] as List) '${p['icon']} ${p['name']} — ${p['when']}']),
        _section('الإسعافات الأولية', [for (final p in safety['firstAid'] as List) '${p['icon']} ${p['label']}: ${p['text']}', safety['firstAidNote'] as String]),
      ]),
    );
  }
}
