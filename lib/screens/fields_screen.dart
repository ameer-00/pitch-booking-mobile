import 'package:flutter/material.dart';

import '../api/pitch_api.dart';
import '../models/models.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/async_view.dart';
import '../widgets/favorite_button.dart';
import '../widgets/filter_tabs.dart';
import '../widgets/pitch.dart';
import 'field_details_screen.dart';

class FieldsScreen extends StatefulWidget {
  const FieldsScreen({super.key, required this.api});

  final PitchApi api;

  @override
  State<FieldsScreen> createState() => _FieldsScreenState();
}

class _FieldsScreenState extends State<FieldsScreen> {
  int? _areaId;

  Future<void> _open(FieldSummary field, Future<void> Function() reload) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FieldDetailsScreen(api: widget.api, fieldId: field.id),
      ),
    );
    if (mounted) await reload();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const ScreenTitle('الملاعب'),
        AreaTabs(
          api: widget.api,
          selected: _areaId,
          onSelected: (areaId) => setState(() => _areaId = areaId),
        ),
        Expanded(
          child: AsyncView<List<FieldSummary>>(
            key: ValueKey(_areaId),
            load: () => widget.api.getFields(areaId: _areaId),
            builder: (context, fields, reload) => fields.isEmpty
                ? const EmptyList(message: 'ما في ملاعب بهاي المنطقة لسا.')
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    itemCount: fields.length,
                    separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (context, index) => _FieldRow(
                      key: ValueKey(fields[index].id),
                      api: widget.api,
                      field: fields[index],
                      onTap: () => _open(fields[index], reload),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({super.key, required this.api, required this.field, required this.onTap});

  final PitchApi api;
  final FieldSummary field;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final price = field.price;
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: const SizedBox(width: 84, height: 60, child: PitchPlaceholder()),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          field.name,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, height: 1.6),
                        ),
                        Text(field.area, style: mutedStyle),
                        if (price != null)
                          Text(
                            '${formatPrice(price)} للاعب',
                            style: const TextStyle(fontSize: 13, height: 1.5),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        FavoriteButton(api: api, fieldId: field.id, initialValue: field.isFavorite),
      ],
    );
  }
}
