// lib/common/logger/api_log_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'api_logger.dart';

class ApiLogScreen extends StatefulWidget {
  const ApiLogScreen({super.key});

  @override
  State<ApiLogScreen> createState() => _ApiLogScreenState();
}

class _ApiLogScreenState extends State<ApiLogScreen> {
  final Set<int> _expandedIndices = {};

  @override
  Widget build(BuildContext context) {
    final logs = ApiLogger.logs.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('API Logs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              ApiLogger.clearLogs();
              setState(() {});
            },
          ),
        ],
      ),
      body: logs.isEmpty
          ? const Center(child: Text("No logs yet."))
          : ListView.separated(
        itemCount: logs.length,
        separatorBuilder: (_, __) => const Divider(height: 16),
        itemBuilder: (context, index) {
          final log = logs[index];
          final isExpanded = _expandedIndices.contains(index);
          final statusColor = (log.statusCode ?? 0) >= 400
              ? Colors.red
              : Colors.green;

          return ExpansionTile(
            onExpansionChanged: (expanded) {
              setState(() {
                if (expanded) {
                  _expandedIndices.add(index);
                } else {
                  _expandedIndices.remove(index);
                }
              });
            },
            title: Row(
              children: [
                Text(
                  "[${log.statusCode ?? '---'}]",
                  style: TextStyle(color: statusColor),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    children: [
                      Text(
                        "${log.method} ${log.url}",
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        Uri.parse(log.url).path,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy, size: 20),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: log.curl));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Copied cURL to clipboard')),
                    );
                  },
                ),
              ],
            ),
            children: [
              _buildSection("Request Body", log.requestFormatted),
              _buildSection("Response Body", log.responseFormatted),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  "Time: ${log.timestamp.toLocal()}",
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              const SizedBox(height: 8),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$title:", style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.05),
              borderRadius: BorderRadius.circular(4),
            ),
            child: SelectableText(content.isNotEmpty ? content : "(empty)"),
          ),
        ],
      ),
    );
  }
}
