import 'package:flutter/material.dart';

import 'tea_design.dart';

class TeaFormCard extends StatelessWidget {
  const TeaFormCard({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
  });
  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: 2,
    shadowColor: const Color(0x33503729),
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 21, color: Tea.brown),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Tea.brown,
                  ),
                ),
              ),
            ],
          ),
          for (final child in children) ...[const SizedBox(height: 12), child],
        ],
      ),
    ),
  );
}

class TeaFormField extends StatelessWidget {
  const TeaFormField(this.label, this.child, {super.key});
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, color: Tea.brown),
        ),
        const SizedBox(height: 6),
        child,
      ],
    ),
  );
}

class TeaFormAction extends StatelessWidget {
  const TeaFormAction(
    this.label,
    this.onPressed, {
    super.key,
    this.icon = Icons.save_outlined,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData icon;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 20),
          label: Text(label),
        ),
      ),
    ),
  );
}

/// The scroll area shrinks above the footer when the keyboard opens.
class TeaFormBody extends StatelessWidget {
  const TeaFormBody({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
    required this.action,
  });
  final String title;
  final IconData icon;
  final List<Widget> children;
  final Widget action;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [TeaFormCard(title: title, icon: icon, children: children)],
        ),
      ),
      action,
    ],
  );
}
