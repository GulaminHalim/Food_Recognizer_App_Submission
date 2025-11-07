import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:submission/controller/home_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Food Recognizer App'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: const _HomeBody(),
        ),
      ),
    );
  }
}

class _HomeBody extends StatefulWidget {
  const _HomeBody();

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  late ImageClassificationViewmodel viewmodel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    viewmodel = context.read<ImageClassificationViewmodel>();
  }

  @override
  void dispose() {
    Future.microtask(() async => await viewmodel.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HomeController>();
    final selectedImage = controller.selectedImage;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Center(
            child: GestureDetector(
              onTap: () async {
                await controller.pickImageFromGallery();
              },
              child: Align(
                alignment: Alignment.center,
                child:
                    selectedImage == null
                        ? const Icon(Icons.image, size: 100)
                        : Image.file(
                          selectedImage,
                          height: 200,
                          fit: BoxFit.cover,
                        ),
              ),
            ),
          ),
        ),
        FilledButton.tonal(
          onPressed:
              selectedImage == null
                  ? null
                  : () async {
                    await viewmodel.runClassificationFromFile(selectedImage);
                    controller.goToResultPage(context);
                  },
          child: const Text("Analyze"),
        ),
      ],
    );
  }
}
