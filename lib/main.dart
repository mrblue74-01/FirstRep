import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'SUPABASE_URL_BURAYA',
    anonKey: 'SUPABASE_ANON_KEY_BURAYA',
  );
  runApp(const TahminApp());
}

class TahminApp extends StatelessWidget {
  const TahminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Günlük Maç Analizleri',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF16A34A),
          brightness: Brightness.dark,
        ),
      ),
      home: const PredictionsPage(),
    );
  }
}

class PredictionsPage extends StatefulWidget {
  const PredictionsPage({super.key});

  @override
  State<PredictionsPage> createState() => _PredictionsPageState();
}

class _PredictionsPageState extends State<PredictionsPage> {
  final _supabase = Supabase.instance.client;
  late Future<List>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List>> _load() async {
    final res = await _supabase
        .from('predictions')
        .select()
        .order('match_date', ascending: false)
        .order('match_time', ascending: true);
    return List>.from(res);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  Color _color(String status) {
    if (status == 'tuttu') return Colors.greenAccent;
    if (status == 'yatti') return Colors.redAccent;
    return Colors.amberAccent;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Günlük Maç Analizleri'),
        backgroundColor: const Color(0xFF1E293B),
        actions: [
          IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(child: Text('Hata: ${snap.error}'));
            }
            final items = snap.data ?? [];
            if (items.isEmpty) {
              return const Center(child: Text('Henüz analiz eklenmedi.'));
            }
            return ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final item = items[i];
                final status = (item['status'] ?? 'bekliyor').toString();
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${item['league']} • ${item['match_time']}',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                          ),
                          Text(
                            status.toUpperCase(),
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _color(status)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(item['match_name'] ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: const Color(0xFF14532D), borderRadius: BorderRadius.circular(6)),
                        child: Text(item['pick'] ?? '', style: const TextStyle(color: Color(0xFF86EFAC), fontWeight: FontWeight.w600, fontSize: 13)),
                      ),
                      if (item['note'] != null && item['note'].toString().trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(item['note'], style: const TextStyle(fontSize: 13, color: Color(0xFFCBD5E1))),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
