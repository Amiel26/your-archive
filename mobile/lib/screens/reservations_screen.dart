import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../data/models.dart';
import '../theme.dart';
import 'sign_in_screen.dart';
import 'widgets.dart';

class ReservationsScreen extends StatelessWidget {
  const ReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Reservations')),
      body: StreamBuilder<AuthState>(
        stream: sb.auth.onAuthStateChange,
        builder: (context, _) {
          if (sb.auth.currentUser == null) return const _SignedOut();
          // Key on the user so switching accounts reloads the list
          return _List(key: ValueKey(sb.auth.currentUser!.id));
        },
      ),
    );
  }
}

class _SignedOut extends StatelessWidget {
  const _SignedOut();
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Log in to see your reservations.', style: TextStyle(color: AppColors.muted)),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignInScreen())),
              child: const Text('Log in'),
            ),
          ]),
        ),
      );
}

class _List extends StatefulWidget {
  const _List({super.key});
  @override
  State<_List> createState() => _ListState();
}

class _ListState extends State<_List> {
  late Future<List<Reservation>> _future = Api.myReservations();

  Future<void> _reload() async {
    setState(() => _future = Api.myReservations());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Reservation>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return ErrorBox('Could not load your reservations.\n${snap.error}', onRetry: _reload);
        final list = snap.data!;
        if (list.isEmpty) return ErrorBox('No reservations yet. Pick a camera in the Cameras tab.', onRetry: _reload);
        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) => i == list.length ? const _WebNote() : _Card(list[i]),
          ),
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  final Reservation r;
  const _Card(this.r);
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(r.ref, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              const Spacer(),
              Chip(
                label: Text(r.status, style: const TextStyle(fontSize: 11)),
                visualDensity: VisualDensity.compact,
                backgroundColor: AppColors.blush,
                side: const BorderSide(color: AppColors.line),
              ),
            ]),
            Text(r.cameraName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.ink)),
            const SizedBox(height: 4),
            Text('${shortDate(r.start)} – ${shortDate(r.end)}'),
            Text('${peso(r.total)}${r.payment.isNotEmpty ? '  ·  ${r.payment}' : ''}',
                style: const TextStyle(color: AppColors.maroon)),
            if (r.mode.isNotEmpty) Text(r.mode, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ]),
        ),
      );
}

class _WebNote extends StatelessWidget {
  const _WebNote();
  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: () => launchUrl(Uri.parse('$siteUrl/customer-my-reservations.html'),
            mode: LaunchMode.externalApplication),
        child: const Text('Upload a receipt, extend or cancel on the website →'),
      );
}
