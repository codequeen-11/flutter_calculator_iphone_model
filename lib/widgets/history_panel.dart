import 'package:flutter/material.dart';

class HistoryPanel extends StatelessWidget {
  final List<Map<String, String>> history;
  final VoidCallback? onClear;

  const HistoryPanel({
    super.key,
    required this.history,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Text('History', style: TextStyle(fontSize: 18)),
                const Spacer(),
                TextButton(
                  onPressed: onClear,
                  child: const Text('Clear'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 300,
              child: history.isEmpty
                  ? const Center(child: Text('No history yet'))
                  : ListView.separated(
                itemCount: history.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, idx) {
                  final entry = history[idx];
                  return ListTile(
                    dense: true,
                    title: Text(entry['expr'] ?? ''),
                    subtitle: Text(entry['result'] ?? ''),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
