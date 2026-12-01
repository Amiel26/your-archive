import 'package:supabase_flutter/supabase_flutter.dart';

SupabaseClient get sb => Supabase.instance.client;

class Camera {
  final String id, code, name, subtitle, description, category, status, imageUrl;
  final num dayRate, weekRate;
  final Map<String, dynamic> specs;

  Camera.fromRow(Map<String, dynamic> r)
      : id = r['id'] as String,
        code = (r['code'] ?? '') as String,
        name = (r['name'] ?? '') as String,
        subtitle = (r['subtitle'] ?? '') as String,
        description = (r['description'] ?? '') as String,
        category = (r['categories']?['name'] ?? '') as String,
        status = (r['status'] ?? '') as String,
        dayRate = (r['day_rate'] ?? 0) as num,
        weekRate = (r['week_rate'] ?? 0) as num,
        specs = r['specs'] is Map ? Map<String, dynamic>.from(r['specs']) : {},
        imageUrl = r['image_path'] == null
            ? ''
            : sb.storage.from('camera-images').getPublicUrl(r['image_path'] as String);
}

/// A booked date range. The database sends "[2026-11-30,2026-12-01)": the end is exclusive.
class BookedRange {
  final DateTime start, endExclusive;
  BookedRange(this.start, this.endExclusive);
  bool covers(DateTime d) => !d.isBefore(start) && d.isBefore(endExclusive);

  static BookedRange? parse(dynamic v) {
    final m = RegExp(r'(\d{4}-\d{2}-\d{2}),(\d{4}-\d{2}-\d{2})').firstMatch('$v');
    if (m == null) return null;
    return BookedRange(DateTime.parse(m[1]!), DateTime.parse(m[2]!));
  }
}

class Reservation {
  final String id, ref, cameraName, status, payment, mode;
  final DateTime start, end;
  final num total;

  Reservation.fromRow(Map<String, dynamic> r)
      : id = '${r['id']}',
        ref = '${r['ref'] ?? r['id']}',
        cameraName = (r['camera_name'] ?? '') as String,
        status = '${r['status_label'] ?? r['status'] ?? ''}',
        payment = '${r['payment_label'] ?? ''}',
        mode = '${r['fulfillment_mode'] ?? ''}',
        start = DateTime.parse('${r['start_date']}'),
        end = DateTime.parse('${r['end_date']}'),
        total = (r['total'] ?? 0) as num;
}

/// Today in the Philippines (UTC+8), as a date with no time.
DateTime phToday() {
  final n = DateTime.now().toUtc().add(const Duration(hours: 8));
  return DateTime(n.year, n.month, n.day);
}

class Api {
  static Future<List<Camera>> cameras() async {
    final rows = await sb
        .from('cameras')
        .select('id,code,name,subtitle,description,day_rate,week_rate,specs,status,image_path,categories(name)')
        .order('day_rate');
    return rows.map(Camera.fromRow).toList();
  }

  static Future<List<BookedRange>> bookedRanges(String cameraId) async {
    final rows = await sb.rpc('camera_booked_ranges', params: {'p_camera_id': cameraId}) as List;
    return rows
        .map((r) => BookedRange.parse(r is Map ? r['during'] : r))
        .whereType<BookedRange>()
        .toList();
  }

  static Future<List<Reservation>> myReservations() async {
    final rows = await sb.from('my_reservations').select().order('start_date', ascending: false);
    return rows.map(Reservation.fromRow).toList();
  }
}
