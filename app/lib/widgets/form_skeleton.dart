import 'package:flutter/material.dart';

/// Animated skeleton loader shown while a form is being fetched.
class FormSkeleton extends StatefulWidget {
  const FormSkeleton({super.key});

  @override
  State<FormSkeleton> createState() => _FormSkeletonState();
}

class _FormSkeletonState extends State<FormSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..repeat(reverse: true);
    _opacity = Tween<double>(
      begin: 0.35,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _box(height: 26, width: 180), // title
              const SizedBox(height: 28),
              _box(height: 56), // text field
              const SizedBox(height: 20),
              _box(height: 56), // text field
              const SizedBox(height: 20),
              _box(height: 56), // number field
              const SizedBox(height: 20),
              _box(height: 136), // radio group
              const SizedBox(height: 20),
              _box(height: 56), // dropdown
              const SizedBox(height: 20),
              _box(height: 56), // date
              const SizedBox(height: 20),
              _box(height: 56), // checkbox
              const SizedBox(height: 28),
              _box(height: 52), // submit button
            ],
          ),
        ),
      ),
    );
  }

  Widget _box({required double height, double? width}) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
