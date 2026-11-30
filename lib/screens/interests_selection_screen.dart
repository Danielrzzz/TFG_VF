import 'package:flutter/material.dart';

import '../data/interest_options.dart';
import '../theme/responsive.dart';

/// Permite elegir gustos; al guardar devuelve sus identificadores.
class InterestsSelectionScreen extends StatefulWidget {
  const InterestsSelectionScreen({
    super.key,
    required this.initialInterestIds,
    required this.onSave,
  });

  final List<String> initialInterestIds;
  final Future<void> Function(List<String> interestIds) onSave;

  @override
  State<InterestsSelectionScreen> createState() =>
      _InterestsSelectionScreenState();
}

class _InterestsSelectionScreenState extends State<InterestsSelectionScreen> {
  late final Set<String> _selected = widget.initialInterestIds.toSet();
  bool _isSaving = false;
  String? _error;

  /// Guarda los gustos en Firestore mediante la función recibida.
  Future<void> _save() async {
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await widget.onSave(_selected.toList());
      if (mounted) Navigator.of(context).pop(_selected.toList());
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'No se pudieron guardar tus gustos. Inténtalo de nuevo.';
        });
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis gustos')),
      body: constrainReadingWidth(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Text(
                'Elige los temas que te interesan. Te mostraremos los origamis '
                'disponibles relacionados con ellos.',
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final option in interestOptions)
                    CheckboxListTile(
                      secondary: Icon(
                        option.icon,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(option.title),
                      value: _selected.contains(option.id),
                      onChanged: _isSaving
                          ? null
                          : (selected) {
                              setState(() {
                                if (selected == true) {
                                  _selected.add(option.id);
                                } else {
                                  _selected.remove(option.id);
                                }
                              });
                            },
                    ),
                ],
              ),
            ),
            if (_error != null)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isSaving ? null : _save,
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Guardar gustos'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
