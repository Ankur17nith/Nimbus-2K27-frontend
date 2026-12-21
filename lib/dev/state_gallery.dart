import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimbus/core/theme/theme_mode.dart';
import 'package:nimbus/data/mock/network.dart';
import 'package:nimbus/data/mock/campus.dart';
import 'package:nimbus/data/models/models.dart';

const previews = <String, String>{'Sign-in': '/sign-in'};

class StateGallery extends ConsumerStatefulWidget {
  const StateGallery({super.key});
  @override
  ConsumerState<StateGallery> createState() => _Gallery();
}

class _Gallery extends ConsumerState<StateGallery> {
  @override
  Widget build(BuildContext context) {
    final data = ref.watch(campusProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Nimbus states')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('CARBON'),
            value: ref.watch(carbonProvider),
            onChanged: ref.read(carbonProvider.notifier).set,
          ),
          ListTile(
            title: const Text('Network'),
            trailing: DropdownButton(
              value: data.network.mode,
              items: [
                for (final m in NetworkMode.values)
                  DropdownMenuItem(value: m, child: Text(m.name)),
              ],
              onChanged: (v) => setState(() => data.network.mode = v!),
            ),
          ),
          ListTile(
            title: const Text('Scan result'),
            trailing: DropdownButton(
              value: data.outcome,
              items: [
                for (final m in Checkin.values)
                  DropdownMenuItem(value: m, child: Text(m.name)),
              ],
              onChanged: (v) => setState(() => data.outcome = v!),
            ),
          ),
          for (final item in previews.entries)
            ListTile(
              title: Text(item.key),
              onTap: () async {
                data.admin = item.value.startsWith('/admin');
                await ref.read(preferences).setBool('signed', true);
                if (context.mounted) await context.push(item.value);
              },
            ),
        ],
      ),
    );
  }
}
