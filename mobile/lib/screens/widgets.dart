import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../theme.dart';

final _peso = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 0);
String peso(num v) => _peso.format(v);
String shortDate(DateTime d) => DateFormat('MMM d, y').format(d);

class ErrorBox extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorBox(this.message, {super.key, required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
          ]),
        ),
      );
}

/// Camera photo on white, never cropped (same as the website catalog).
class CameraImage extends StatelessWidget {
  final String url;
  final double? height;
  const CameraImage(this.url, {super.key, this.height});
  @override
  Widget build(BuildContext context) => Container(
        height: height,
        color: Colors.white,
        padding: const EdgeInsets.all(10),
        alignment: Alignment.center,
        child: url.isEmpty
            ? const Icon(Icons.photo_camera_outlined, size: 40, color: AppColors.line)
            : Image.network(url, fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined, color: AppColors.line)),
      );
}
