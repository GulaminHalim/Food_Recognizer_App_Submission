import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:submission/widget/classification_item.dart';
import 'package:submission/controller/home_controller.dart';

class ResultPage extends StatelessWidget {
  const ResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Result Page'),
      ),
      body: SafeArea(child: const _ResultBody()),
    );
  }
}

class _ResultBody extends StatelessWidget {
  const _ResultBody();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HomeController>();
    final selectedImage = controller.selectedImage;

    return Consumer<ImageClassificationViewmodel>(
      builder: (context, viewmodel, child) {
        final classifications = viewmodel.classifications.entries.toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (selectedImage != null)
                Image.file(selectedImage, height: 200, fit: BoxFit.cover),

              const SizedBox(height: 16),

              if (classifications.isEmpty)
                const Center(
                  child: Text(
                    'No results yet.',
                    style: TextStyle(fontSize: 18),
                  ),
                )
              else
                ...classifications.map(
                  (entry) => ClassificatioinItem(
                    item: entry.key,
                    value: (entry.value * 100).toStringAsFixed(2) + '%',
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
