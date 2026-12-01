import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../data/models.dart';
import '../theme.dart';
import 'widgets.dart';

class CameraDetailScreen extends StatelessWidget {
  final Camera camera;
  const CameraDetailScreen(this.camera, {super.key});

  Future<void> _reserve(BuildContext context) async {
    // Booking still finishes on the website (IDs, contract, payment), starting on this camera.
    final url = Uri.parse('$siteUrl/customer-availability.html?cam=${Uri.encodeComponent('#${camera.code}')}');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open the website.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = camera;
    final available = c.status == 'available';
    return Scaffold(
      appBar: AppBar(title: Text(c.name)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ClipRRect(borderRadius: BorderRadius.circular(12), child: CameraImage(c.imageUrl, height: 260)),
        const SizedBox(height: 16),
        if (c.category.isNotEmpty)
          Text(c.category.toUpperCase(), style: const TextStyle(fontSize: 11, letterSpacing: 1, color: AppColors.muted)),
        Text(c.name, style: const TextStyle(fontSize: 24, fontFamily: 'serif', color: AppColors.ink)),
        if (c.subtitle.isNotEmpty) Text(c.subtitle, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 10),
        RateStrip(c),
        if (c.description.isNotEmpty) ...[const SizedBox(height: 12), Text(c.description)],
        if (c.specs.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text('Specs', style: TextStyle(fontWeight: FontWeight.w600)),
          ...c.specs.entries.map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  Expanded(child: Text(e.key, style: const TextStyle(color: AppColors.muted))),
                  Expanded(child: Text('${e.value}', textAlign: TextAlign.right)),
                ]),
              )),
        ],
        const SizedBox(height: 20),
        const Text('Availability', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        AvailabilityCalendar(cameraId: c.id),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: available ? () => _reserve(context) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(available ? 'Reserve this camera' : 'Not available right now'),
          ),
        ),
      ]),
    );
  }
}

/// The three per-day rates, in the same pink pill as the website.
class RateStrip extends StatelessWidget {
  final Camera camera;
  const RateStrip(this.camera, {super.key});
  @override
  Widget build(BuildContext context) {
    Widget cell(num v, String l) => Expanded(
          child: Column(children: [
            Text.rich(TextSpan(children: [
              TextSpan(text: NumberFormat('#,##0').format(v), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const TextSpan(text: '/day', style: TextStyle(fontSize: 11)),
            ])),
            Text(l, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: .6)),
          ]),
        );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(999), border: Border.all(color: const Color(0xFFE3A6BF), width: 2)),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: AppColors.pinkDark),
        child: Row(children: [
          cell(camera.dayRate, '1-3 DAYS'),
          cell(camera.rate4to6, '4-6 DAYS'),
          cell(camera.rate7plus, '7+ DAYS'),
        ]),
      ),
    );
  }
}

/// Month calendar that marks booked days (and dims past days).
class AvailabilityCalendar extends StatefulWidget {
  final String cameraId;
  const AvailabilityCalendar({super.key, required this.cameraId});
  @override
  State<AvailabilityCalendar> createState() => _AvailabilityCalendarState();
}

class _AvailabilityCalendarState extends State<AvailabilityCalendar> {
  final today = phToday();
  late DateTime month = DateTime(today.year, today.month);
  late Future<List<BookedRange>> _ranges = Api.bookedRanges(widget.cameraId);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: FutureBuilder<List<BookedRange>>(
          future: _ranges,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
            }
            if (snap.hasError) {
              return ErrorBox('Could not load availability.',
                  onRetry: () => setState(() => _ranges = Api.bookedRanges(widget.cameraId)));
            }
            final ranges = snap.data!;
            final first = DateTime(month.year, month.month, 1);
            final days = DateTime(month.year, month.month + 1, 0).day;
            final lead = first.weekday % 7; // weeks start on Sunday
            final canGoBack = month.isAfter(DateTime(today.year, today.month));
            return Column(children: [
              Row(children: [
                IconButton(
                    onPressed: canGoBack ? () => setState(() => month = DateTime(month.year, month.month - 1)) : null,
                    icon: const Icon(Icons.chevron_left)),
                Expanded(
                    child: Text(DateFormat('MMMM y').format(month),
                        textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600))),
                IconButton(
                    onPressed: () => setState(() => month = DateTime(month.year, month.month + 1)),
                    icon: const Icon(Icons.chevron_right)),
              ]),
              Row(children: [
                for (final d in const ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
                  Expanded(
                      child: Text(d,
                          textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: AppColors.muted))),
              ]),
              const SizedBox(height: 4),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (var i = 0; i < lead; i++) const SizedBox(),
                  for (var d = 1; d <= days; d++) _day(DateTime(month.year, month.month, d), ranges),
                ],
              ),
              const SizedBox(height: 6),
              const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _Legend(color: Colors.white, label: 'Free'),
                SizedBox(width: 16),
                _Legend(color: AppColors.line, label: 'Booked'),
              ]),
            ]);
          },
        ),
      ),
    );
  }

  Widget _day(DateTime d, List<BookedRange> ranges) {
    final past = d.isBefore(today);
    final booked = ranges.any((r) => r.covers(d));
    return Container(
      margin: const EdgeInsets.all(2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: booked ? AppColors.line : Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: d == today ? Border.all(color: AppColors.pink) : null,
      ),
      child: Text('${d.day}',
          style: TextStyle(
            fontSize: 13,
            color: past ? Colors.black26 : (booked ? AppColors.muted : AppColors.ink),
            decoration: booked ? TextDecoration.lineThrough : null,
          )),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
                color: color, border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
      ]);
}
