import 'package:flutter/material.dart';

import '../data/goal_options.dart';
import '../services/user_profile_service.dart';
import '../theme/app_colors.dart';
import '../theme/responsive.dart';

/// Pantalla de metas tras crear la cuenta. Guarda en users/{uid}.goals
/// Primer paso tras el registro: elegir y guardar al menos una meta.
class GoalsSelectionScreen extends StatefulWidget {
  const GoalsSelectionScreen({
    super.key,
    required this.uid,
    required this.onCompleted,
    required this.profiles,
  });

  final String uid;
  final VoidCallback onCompleted;
  final UserProfiles profiles;

  @override
  State<GoalsSelectionScreen> createState() => _GoalsSelectionScreenState();
}

class _GoalsSelectionScreenState extends State<GoalsSelectionScreen> {
  UserProfiles get _profiles => widget.profiles;

  final Set<String> _selected = {};
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    if (_selected.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _profiles.saveGoals(widget.uid, _selected.toList());
      if (!mounted) return;
      widget.onCompleted();
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = 'No se pudieron guardar las metas. Inténtalo otra vez.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    assert(
      goalOptions.length == 4,
      'Se esperan exactamente 4 opciones en goal_options.dart',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tus metas'),
      ),
      body: constrainReadingWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '¿Qué te gustaría conseguir con OriGame?\n'
                'Puedes elegir una o varias.',
                style: TextStyle(fontSize: 16),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: goalOptions.length,
                itemBuilder: (context, index) {
                  final option = goalOptions[index];
                  final selected = _selected.contains(option.id);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CheckboxListTile(
                        title: Text(option.title),
                        value: selected,
                        onChanged: _busy
                            ? null
                            : (value) {
                                setState(() {
                                  if (value == true) {
                                    _selected.add(option.id);
                                  } else {
                                    _selected.remove(option.id);
                                  }
                                });
                              },
                      ),
                      if (selected)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: Text(
                            option.description,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      const Divider(height: 1),
                    ],
                  );
                },
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: FilledButton(
                onPressed: (_selected.isEmpty || _busy) ? null : _save,
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Continuar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
