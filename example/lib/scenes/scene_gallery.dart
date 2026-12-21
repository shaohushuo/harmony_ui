import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

import 'album_scene.dart';
import 'booking_scene.dart';
import 'contacts_scene.dart';
import 'discover_scene.dart';
import 'journal_scene.dart';
import 'player_scene.dart';
import 'scene_frame.dart';
import 'settings_scene.dart';
import 'storage_scene.dart';

class GalleryScene {
  const GalleryScene(
    this.title,
    this.summary,
    this.icon,
    this.body,
    this.controls,
  );

  final String title;
  final String summary;
  final IconData icon;
  final Widget body;

  /// 主演示控件与视觉对照页的 slug 对应。
  final List<String> controls;
}

class SceneGallery extends StatelessWidget {
  const SceneGallery({super.key});

  static const scenes = [
    GalleryScene(
      '岛屿散步',
      '浏览路线、滑动封面、收藏地点',
      Icons.explore_outlined,
      DiscoverScene(),
      [
        'bottomtab',
        'chipsgroup',
        'chips',
        'swiper',
        'subheader',
        'badge',
        'popup',
        'bindsheet',
      ],
    ),
    GalleryScene(
      '沿岸相册',
      '选片、分享、撤销移除',
      Icons.photo_library_outlined,
      AlbumScene(),
      [
        'image',
        'blank',
        'togglebutton',
        'toolbar',
        'menu',
        'component_snackbar',
        'qrcode',
      ],
    ),
    GalleryScene('阅读显示', '设置外观、定时模式与图案锁', Icons.tune, SettingsScene(), [
      'titlebar',
      'list',
      'scrollbar',
      'button',
      'radio',
      'checkbox',
      'toggleswitch',
      'dialog',
      'toast',
      'patternlock',
    ]),
    GalleryScene(
      '岛上通讯录',
      '搜索、按字母定位、新建联系人',
      Icons.contacts_outlined,
      ContactsScene(),
      ['alphabetindexer', 'segmentbutton', 'search', 'textinput'],
    ),
    GalleryScene('岸边唱片', '切换曲目、播放和定位进度', Icons.headphones, PlayerScene(), [
      'component_actionbar',
      'slider',
    ]),
    GalleryScene(
      '潮汐手记',
      '阅读、选中文字和调整标题颜色',
      Icons.auto_stories_outlined,
      JournalScene(),
      ['text', 'divider', 'textselection', 'textclock', 'color'],
    ),
    GalleryScene(
      '海湾船票',
      '选择班次、人数和出发日',
      Icons.directions_boat_outlined,
      BookingScene(),
      ['select', 'counter', 'rating', 'picker'],
    ),
    GalleryScene(
      '离线资料',
      '查看存储构成和区域缓存进度',
      Icons.offline_pin_outlined,
      StorageScene(),
      ['datapanel', 'progress'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    return SceneFrame(
      title: '场景演示',
      maxWidth: 960,
      body: SceneList(
        children: [
          LayoutBuilder(
            builder: (context, size) => GridView.builder(
              shrinkWrap: true,
              primary: false,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: scenes.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: size.maxWidth >= 620 ? 2 : 1,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent:
                    104 *
                    MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.7),
              ),
              itemBuilder: (context, index) {
                final scene = scenes[index];
                return SceneSurface(
                  child: OhosPressFeedback(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) => scene.body),
                    ),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: theme.policy.tint(
                                theme.highlightColor,
                                .12,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              scene.icon,
                              color: theme.highlightColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                OhosText(
                                  scene.title,
                                  level: OhosTextLevel.titleMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                OhosText(
                                  scene.summary,
                                  level: OhosTextLevel.bodySmall,
                                  maxLines: 2,
                                  color: theme.textSecondaryColor,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: theme.textSecondaryColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
