import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tools_providers.dart';
import 'tools_screen.dart';

/// Ana sayfada 112 butonunun altında: kayıtlı yakını tek dokunuşla ara.
/// Kayıtlı kişi yoksa hiçbir şey göstermez.
class ContactCallButton extends ConsumerWidget {
  const ContactCallButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contact = ref.watch(emergencyContactProvider).value;
    if (contact == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: OutlinedButton.icon(
        onPressed: () => callContact(context, contact),
        icon: const Icon(Icons.contact_phone_outlined),
        label: Text('${contact.name} kişisini ara'),
      ),
    );
  }
}
