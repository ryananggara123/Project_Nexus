import 'package:flutter/material.dart';

import '../../core/theme/project_nexus_colors.dart';
import 'getting_started.dart';

/// Panduan singkat di Beranda untuk siswa baru: berapa langkah yang sudah
/// selesai dan langkah berikutnya. Kartu tidak ditampilkan lagi setelah
/// semua langkah selesai.
class GettingStartedCard extends StatelessWidget {
  const GettingStartedCard({
    required this.progress,
    required this.onOpen,
    super.key,
  });

  final StartProgress progress;
  final ValueChanged<StartTarget> onOpen;

  @override
  Widget build(BuildContext context) {
    final next = progress.next;
    return Container(
      key: const Key('getting_started_card'),
      padding: const EdgeInsets.all(AppSpacing.card),
      decoration: BoxDecoration(
        color: ProjectNexusColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: ProjectNexusColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Langkah memulai',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${progress.completed} dari ${progress.steps.length} selesai',
                style: const TextStyle(
                  color: ProjectNexusColors.muted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: progress.fraction,
                minHeight: 6,
                backgroundColor: ProjectNexusColors.field,
                color: ProjectNexusColors.teal,
              ),
            ),
          ),
          if (next != null) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(next.icon, size: 22, color: ProjectNexusColors.teal),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        next.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        next.hint,
                        style: const TextStyle(
                          color: ProjectNexusColors.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Tombol turun ke baris baru bila layar terlalu sempit.
            OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              children: [
                TextButton(
                  key: const Key('getting_started_all'),
                  onPressed: () =>
                      showGettingStartedSheet(context, progress, onOpen),
                  child: const Text('Lihat semua langkah'),
                ),
                FilledButton.tonal(
                  key: const Key('getting_started_next'),
                  onPressed: () => onOpen(next.target),
                  child: Text(next.action),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Daftar seluruh langkah beserta statusnya.
Future<void> showGettingStartedSheet(
  BuildContext context,
  StartProgress progress,
  ValueChanged<StartTarget> onOpen,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Langkah memulai',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '${progress.completed} dari ${progress.steps.length} langkah '
            'sudah selesai. Ikuti langkah berikut agar siap bergabung dalam '
            'tim proyek dan lomba.',
            style: const TextStyle(color: ProjectNexusColors.muted),
          ),
          const SizedBox(height: 16),
          for (final step in progress.steps)
            _StepTile(
              step: step,
              onOpen: () {
                Navigator.pop(context);
                onOpen(step.target);
              },
            ),
        ],
      ),
    ),
  ),
);

class _StepTile extends StatelessWidget {
  const _StepTile({required this.step, required this.onOpen});

  final StartStep step;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: Key('start_step_${step.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: ProjectNexusColors.border),
      ),
      child: Row(
        children: [
          Icon(
            step.done
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            color: step.done
                ? ProjectNexusColors.success
                : ProjectNexusColors.muted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  step.hint,
                  style: const TextStyle(
                    color: ProjectNexusColors.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (step.done)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Selesai',
                style: TextStyle(
                  color: ProjectNexusColors.success,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            TextButton(
              key: Key('start_open_${step.id}'),
              onPressed: onOpen,
              child: Text(step.action),
            ),
        ],
      ),
    );
  }
}
