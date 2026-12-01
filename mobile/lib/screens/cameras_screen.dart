import 'package:material_ui/material_ui.dart';
import '../data/models.dart';
import '../theme.dart';
import 'camera_detail_screen.dart';
import 'widgets.dart';

class CamerasScreen extends StatefulWidget {
  const CamerasScreen({super.key});
  @override
  State<CamerasScreen> createState() => _CamerasScreenState();
}

class _CamerasScreenState extends State<CamerasScreen> {
  late Future<List<Camera>> _future = Api.cameras();

  Future<void> _reload() async {
    setState(() => _future = Api.cameras());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Archive')),
      body: FutureBuilder<List<Camera>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return ErrorBox('Could not load cameras.\n${snap.error}', onRetry: _reload);
          final cams = snap.data!;
          if (cams.isEmpty) return ErrorBox('No cameras yet.', onRetry: _reload);
          return RefreshIndicator(
            onRefresh: _reload,
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .72),
              itemCount: cams.length,
              itemBuilder: (_, i) => _CameraCard(cams[i]),
            ),
          );
        },
      ),
    );
  }
}

class _CameraCard extends StatelessWidget {
  final Camera c;
  const _CameraCard(this.c);
  @override
  Widget build(BuildContext context) {
    final available = c.status == 'available';
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CameraDetailScreen(c))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: CameraImage(c.imageUrl)),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (c.category.isNotEmpty)
                Text(c.category.toUpperCase(), style: const TextStyle(fontSize: 10, letterSpacing: 1, color: AppColors.muted)),
              Text(c.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
              const SizedBox(height: 4),
              Text('from ${peso(c.rate7plus)} / day', style: const TextStyle(color: AppColors.maroon)),
              if (!available)
                Text(c.status.replaceAll('_', ' '), style: const TextStyle(fontSize: 11, color: AppColors.muted)),
            ]),
          ),
        ]),
      ),
    );
  }
}
