import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../data/models.dart';
import '../theme.dart';
import 'sign_in_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  void _open(String page) => launchUrl(Uri.parse('$siteUrl/$page'), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: StreamBuilder<AuthState>(
        stream: sb.auth.onAuthStateChange,
        builder: (context, _) {
          final u = sb.auth.currentUser;
          final name = '${u?.userMetadata?['full_name'] ?? ''}';
          return ListView(padding: const EdgeInsets.all(16), children: [
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.pink,
                  foregroundColor: Colors.white,
                  child: Text(u == null ? '?' : (name.isNotEmpty ? name[0] : u.email![0]).toUpperCase()),
                ),
                title: Text(u == null ? 'Not logged in' : (name.isNotEmpty ? name : u.email!)),
                subtitle: u == null ? const Text('Log in to book and track rentals') : Text(u.email ?? ''),
                trailing: u == null
                    ? FilledButton(
                        onPressed: () =>
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const SignInScreen())),
                        child: const Text('Log in'))
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(children: [
                ListTile(title: const Text('How to rent'), trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => _open('customer-how-to-rent.html')),
                ListTile(title: const Text('FAQ'), trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => _open('customer-faq.html')),
                ListTile(title: const Text('Terms'), trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => _open('customer-terms.html')),
                ListTile(title: const Text('Photography archive'), trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => _open('photoArchive.html')),
              ]),
            ),
            if (u != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => sb.auth.signOut(),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red[700]),
                child: const Text('Log out'),
              ),
            ],
          ]);
        },
      ),
    );
  }
}
