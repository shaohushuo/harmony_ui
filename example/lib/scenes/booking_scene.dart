import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

import 'scene_frame.dart';

class BookingScene extends StatefulWidget {
  const BookingScene({super.key});

  @override
  State<BookingScene> createState() => _BookingSceneState();
}

class _BookingSceneState extends State<BookingScene> {
  final _dateChoices = ['周五', '周六', '周日'];
  final _routeChoices = ['晨间航线', '午后航线', '落日航线'];
  int _route = 1;
  String _date = '周六';
  int _seats = 2;
  double _rating = 4;

  @override
  Widget build(BuildContext context) => SceneFrame(
    title: '海湾船票',
    maxWidth: 560,
    body: SceneList(
      children: [
        const SizedBox(
          height: 156,
          width: double.infinity,
          child: ScenePhoto(3, label: '海湾码头'),
        ),
        const OhosSubheader(title: '出海路线', secondaryTitle: '东岸出发 · 往返 70 分钟'),
        SceneSurface(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OhosSelect<int>(
                compact: true,
                value: _route,
                options: [
                  for (int i = 0; i < _routeChoices.length; i++)
                    OhosSelectOption(label: _routeChoices[i], value: i),
                ],
                onChanged: (value) => setState(() => _route = value),
              ),
              const SizedBox(height: 14),
              OhosListTile(
                padding: EdgeInsets.zero,
                divider: false,
                title: const Text('出发日'),
                trailing: Text(_date),
                onTap: _chooseDate,
              ),
              const SizedBox(height: 6),
              OhosCounter(
                label: '同行人数',
                value: _seats,
                min: 1,
                max: 8,
                editable: true,
                onChanged: (value) => setState(() => _seats = value),
              ),
            ],
          ),
        ),
        const OhosSubheader(title: '航线体验评分'),
        SceneSurface(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
          child: Column(
            children: [
              OhosRatingBar(
                value: _rating,
                onChanged: (value) => setState(() => _rating = value),
              ),
              const SizedBox(height: 8),
              OhosText(
                '${_rating.toStringAsFixed(1)} 分',
                level: OhosTextLevel.bodySmall,
              ),
            ],
          ),
        ),
      ],
    ),
    footer: Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: OhosButton(
        onPressed: () => showOhosDialog(
          context: context,
          title: '确认行程',
          content: '$_date · ${_routeChoices[_route]} · $_seats 人',
          actions: [
            OhosDialogAction(
              label: '返回修改',
              onPressed: () => Navigator.of(context).pop(),
            ),
            OhosDialogAction(
              label: '确认',
              onPressed: () {
                Navigator.of(context).pop();
                showOhosToast(context, '行程已添加');
              },
            ),
          ],
        ),
        child: const Center(child: Text('查看行程')),
      ),
    ),
  );

  Future<void> _chooseDate() async {
    final value = await showOhosPicker<String>(
      context: context,
      title: '选择出发日',
      initialValue: _date,
      items: [
        for (final day in _dateChoices) OhosPickerItem(label: day, value: day),
      ],
    );
    if (mounted && value != null) setState(() => _date = value);
  }
}
