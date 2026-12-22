import 'package:flutter/material.dart';

import '../api/pitch_api.dart';
import '../models/models.dart';
import '../theme.dart';

/// Underlined choices, one selected.
class FilterTabs<T> extends StatelessWidget {
  const FilterTabs({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final (value, label) in options)
              Semantics(
                button: true,
                selected: value == selected,
                child: InkWell(
                  onTap: () => onSelected(value),
                  child: Container(
                    height: 46,
                    margin: const EdgeInsetsDirectional.only(end: 20),
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 3,
                          color: value == selected ? AppColors.turf : Colors.transparent,
                        ),
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        color: value == selected ? AppColors.turf : AppColors.muted,
                        fontWeight: value == selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Filters by area. Stays on "all areas" if the areas can't be loaded.
class AreaTabs extends StatefulWidget {
  const AreaTabs({super.key, required this.api, required this.selected, required this.onSelected});

  final PitchApi api;
  final int? selected;
  final ValueChanged<int?> onSelected;

  @override
  State<AreaTabs> createState() => _AreaTabsState();
}

class _AreaTabsState extends State<AreaTabs> {
  late final Future<List<Area>> _areas = widget.api.getAreas();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _areas,
      builder: (context, snapshot) => FilterTabs<int?>(
        options: [
          (null, 'كل المناطق'),
          for (final area in snapshot.data ?? const <Area>[]) (area.id, area.name),
        ],
        selected: widget.selected,
        onSelected: widget.onSelected,
      ),
    );
  }
}

class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Semantics(header: true, child: Text(text, style: displayStyle(30))),
      ),
    );
  }
}
