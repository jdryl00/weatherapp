import 'package:flutter/material.dart';

/// Card to show AI-generated summary. Accepts optional loading and error states.
class SummaryCard extends StatelessWidget {
  final String? summary;
  final bool isLoading;
  final String? error;

  const SummaryCard({super.key, this.summary, this.isLoading = false, this.error});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AI Summary',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (isLoading) ...[
              const Center(child: CircularProgressIndicator()),
            ] else if (error != null) ...[
              Text('Error: $error', style: const TextStyle(color: Colors.red)),
            ] else if (summary != null && summary!.isNotEmpty) ...[
              Text(summary!),
            ] else ...[
              const Text('No summary available. Search for a city to get started.'),
            ]
          ],
        ),
      ),
    );
  }
}
