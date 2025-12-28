import 'package:flutter/material.dart';

class AboutUsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'About Us Screen',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    );
  }
}
