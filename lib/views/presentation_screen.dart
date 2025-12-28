import 'package:flutter/material.dart';

class PresentationScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Presentation Screen',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    );
  }
}
