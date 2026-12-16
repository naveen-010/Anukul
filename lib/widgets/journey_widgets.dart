import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'app_widgets.dart';

class JourneyPage extends StatelessWidget {
  const JourneyPage(
      {required this.eyebrow,
      required this.title,
      required this.subtitle,
      required this.children,
      this.bottom,
      super.key});
  final String eyebrow, title, subtitle;
  final List<Widget> children;
  final Widget? bottom;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: const BackButton(),
            title: Text(eyebrow.toUpperCase(),
                style: context.text.bodySmall?.copyWith(letterSpacing: 1.5))),
        body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(title, style: context.text.headlineLarge),
              const SizedBox(height: 12),
              Text(subtitle,
                  style: context.text.bodyLarge
                      ?.copyWith(color: AppColors.inkMuted)),
              const SizedBox(height: 28),
              ...children,
            ]),
        bottomNavigationBar: bottom == null
            ? null
            : SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: bottom!),
      );
}

class NoteCard extends StatelessWidget {
  const NoteCard(
      {required this.title,
      required this.body,
      this.icon = Icons.info_outline_rounded,
      this.dark = false,
      super.key});
  final String title, body;
  final IconData icon;
  final bool dark;
  @override
  Widget build(BuildContext context) => AppCard(
      color: dark ? AppColors.forest : AppColors.sageSoft,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: dark ? AppColors.mint : AppColors.forest),
        const SizedBox(width: 14),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: context.text.titleMedium
                  ?.copyWith(color: dark ? AppColors.paper : AppColors.forest)),
          const SizedBox(height: 6),
          Text(body,
              style: context.text.bodyMedium?.copyWith(
                  color: dark ? AppColors.sageSoft : AppColors.inkMuted)),
        ])),
      ]));
}

class ChoiceTile extends StatelessWidget {
  const ChoiceTile(
      {required this.title,
      required this.subtitle,
      required this.selected,
      required this.onTap,
      this.icon = Icons.tune_rounded,
      super.key});
  final String title, subtitle;
  final bool selected;
  final VoidCallback onTap;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
          selected: selected,
          child: AppCard(
            color: selected ? AppColors.sageSoft : AppColors.paper,
            onTap: onTap,
            semanticLabel: '$title. $subtitle',
            child: Row(children: [
              Icon(icon, color: AppColors.forest),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(title, style: context.text.titleMedium),
                    const SizedBox(height: 4),
                    Text(subtitle, style: context.text.bodySmall)
                  ])),
              const SizedBox(width: 10),
              Icon(
                  selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                  color: selected ? AppColors.forest : AppColors.inkMuted,
                  size: 22)
            ]),
          )));
}

class StepRow extends StatelessWidget {
  const StepRow(this.number, this.title, this.body, {super.key});
  final String number, title, body;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                color: AppColors.sageSoft, shape: BoxShape.circle),
            child: Text(number, style: context.text.titleMedium)),
        const SizedBox(width: 16),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: context.text.titleMedium),
          const SizedBox(height: 4),
          Text(body,
              style:
                  context.text.bodyMedium?.copyWith(color: AppColors.inkMuted))
        ])),
      ]));
}

class Pill extends StatelessWidget {
  const Pill(this.text, {this.dark = false, super.key});
  final String text;
  final bool dark;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
          color: dark ? Colors.white12 : AppColors.sageSoft,
          borderRadius: BorderRadius.circular(99)),
      child: Text(text,
          style: context.text.bodySmall?.copyWith(
              color: dark ? AppColors.mint : AppColors.forest,
              fontWeight: FontWeight.w700)));
}
