import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/destination.dart';
import '../application/destination_providers.dart';

class DestinationSearchScreen extends ConsumerStatefulWidget {
  const DestinationSearchScreen({super.key});

  @override
  ConsumerState<DestinationSearchScreen> createState() => _DestinationSearchScreenState();
}

class _DestinationSearchScreenState extends ConsumerState<DestinationSearchScreen> {
  final _controller = TextEditingController();

  final _mockStops = const <Destination>[
    Destination(name: 'Paddington Station', subtitle: 'Praed St, London W2 1HQ'),
    Destination(name: "King\'s Cross St. Pancras", subtitle: 'Euston Rd, London N1 9AL'),
    Destination(name: 'Victoria Coach Station', subtitle: '164 Buckingham Palace Rd'),
    Destination(name: 'Heathrow Terminal 5', subtitle: 'Hounslow TW6 2GA'),
    Destination(name: 'The Shard', subtitle: '32 London Bridge St'),
    Destination(name: 'Waterloo Station', subtitle: 'Waterloo Rd, London SE1 8SW'),
  ];

  final _recentChips = <String>['Heathrow T5', 'The Shard', 'Waterloo'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(Destination destination) {
    ref.read(selectedDestinationProvider.notifier).state = destination;
    context.push(AppRoutes.alarmConfiguration);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final query = _controller.text.trim().toLowerCase();
    final results = query.isEmpty
        ? _mockStops.take(3).toList()
        : _mockStops.where((d) => d.name.toLowerCase().contains(query) || d.subtitle.toLowerCase().contains(query)).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'London, UK',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  const _Avatar(size: 30),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
              child: _SearchField(
                controller: _controller,
                hintText: 'Search station, airport, or address',
                onChanged: (_) => setState(() {}),
                onClear: () {
                  _controller.clear();
                  setState(() {});
                },
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                children: [
                  _CurrentLocationCard(
                    title: 'Current Location',
                    subtitle: 'Kingsway, Holborn',
                    onTap: () {},
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'TRANSPORT STOPS',
                          style: textTheme.labelSmall?.copyWith(
                            color: const Color(0xFF7A7A86),
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...results.map(
                    (d) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ResultTile(
                        title: d.name,
                        subtitle: d.subtitle,
                        icon: Icons.train_rounded,
                        onTap: () => _select(d),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'RECENT SEARCHES',
                          style: textTheme.labelSmall?.copyWith(
                            color: const Color(0xFF7A7A86),
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: Text(
                          'Clear All',
                          style: textTheme.labelSmall?.copyWith(color: const Color(0xFF8EA1FF), fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _recentChips
                        .map(
                          (c) => _Chip(
                            text: c,
                            onTap: () {
                              _controller.text = c;
                              _controller.selection = TextSelection.fromPosition(TextPosition(offset: _controller.text.length));
                              setState(() {});
                            },
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(colors: [Color(0xFF2E2E34), Color(0xFF151518)]),
        border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.08)),
      ),
      child: const Icon(Icons.person, size: 16, color: Color(0xFFB7B7C3)),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.06)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: Color(0xFFB7B7C3), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.onSurface),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: textTheme.bodyMedium?.copyWith(color: const Color(0xFF7A7A86)),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              onPressed: onClear,
              icon: const Icon(Icons.close_rounded, color: Color(0xFFB7B7C3), size: 18),
            ),
        ],
      ),
    );
  }
}

class _CurrentLocationCard extends StatelessWidget {
  const _CurrentLocationCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF161616),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.06)),
          ),
          child: Row(
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFF7B78FF).withOpacity(0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.near_me_rounded, color: Color(0xFF7B78FF), size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: textTheme.bodySmall?.copyWith(color: const Color(0xFF8B8B96))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.06)),
          ),
          child: Row(
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A33),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFFB7B7C3), size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: textTheme.bodySmall?.copyWith(color: const Color(0xFF8B8B96))),
                  ],
                ),
              ),
              const Icon(Icons.arrow_outward_rounded, color: Color(0xFF8B8B96), size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF161616),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.06)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.history_rounded, size: 16, color: Color(0xFF8B8B96)),
              const SizedBox(width: 8),
              Text(text, style: textTheme.labelMedium?.copyWith(color: const Color(0xFFB7B7C3), fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

