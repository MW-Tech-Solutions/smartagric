import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/identification_bloc.dart';

class ResultPage extends StatefulWidget {
  final File imageFile;

  const ResultPage({super.key, required this.imageFile});

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  bool _queued = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Result')),
      body: BlocBuilder<IdentificationBloc, IdentificationState>(
        builder: (context, state) {
          if (state is IdentificationLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Analyzing image with AI...'),
                ],
              ),
            );
          }

          if (state is IdentificationSuccess) {
            final info = state.diseaseInfo;
            final isNotPlant = info.name == 'Not a Plant';
            final isNotRecognized = info.name == 'Plant / Disease Not Recognized';
            
            Color containerColor = Theme.of(context).colorScheme.primaryContainer;
            Color onContainerColor = Theme.of(context).colorScheme.onPrimaryContainer;
            IconData statusIcon = Icons.check_circle_outline_rounded;

            if (isNotPlant) {
              containerColor = Colors.red.shade50;
              onContainerColor = Colors.red.shade900;
              statusIcon = Icons.warning_amber_rounded;
            } else if (isNotRecognized) {
              containerColor = Colors.amber.shade50;
              onContainerColor = Colors.amber.shade900;
              statusIcon = Icons.info_outline_rounded;
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.file(widget.imageFile, height: 300, fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    color: containerColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(
                        color: isNotPlant
                            ? Colors.red.shade200
                            : isNotRecognized
                                ? Colors.amber.shade200
                                : Colors.green.shade200,
                        width: 1.5,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(statusIcon, size: 40, color: onContainerColor),
                          const SizedBox(height: 12),
                          Text(
                            info.name,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: onContainerColor,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          if (!isNotPlant && !isNotRecognized) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Confidence: ${(info.confidence * 100).toStringAsFixed(1)}%',
                              style: TextStyle(
                                color: onContainerColor.withOpacity(0.7),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    isNotPlant
                        ? 'Details'
                        : isNotRecognized
                            ? 'Recommendation'
                            : 'Treatment Advice',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: isNotPlant
                            ? Colors.red.shade100
                            : isNotRecognized
                                ? Colors.amber.shade100
                                : Colors.green.shade100,
                      ),
                    ),
                    child: Text(
                      isNotPlant
                          ? 'No plant part could be confidently identified in this image. '
                              'Please take a close-up photo of a single leaf, ensuring good focus and lighting.'
                          : info.treatment,
                      style: const TextStyle(fontSize: 16, height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Back to Dashboard', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            );
          }

          if (state is IdentificationFailure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.cloud_off_rounded, size: 80, color: Colors.grey),
                    const SizedBox(height: 24),
                    Text(
                      state.message.contains('SocketException') || state.message.contains('Network')
                          ? 'Network error. You seem to be offline or the API request timed out.'
                          : state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'You can save this scan to process it automatically once you get a stable internet connection.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 40),
                    if (!_queued)
                      ElevatedButton.icon(
                        icon: const Icon(Icons.wifi_off_rounded),
                        label: const Text('Save Scan Offline'),
                        onPressed: () {
                          context.read<IdentificationBloc>().add(QueueOfflineScanEvent(widget.imageFile));
                          setState(() {
                            _queued = true;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Scan saved to offline queue!'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          Navigator.popUntil(context, (route) => route.isFirst);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber.shade800,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          return const Center(child: Text('Something went wrong.'));
        },
      ),
    );
  }
}
