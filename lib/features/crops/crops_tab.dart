import 'package:flutter/material.dart';
import 'package:sanglimsoft_design/sanglimsoft_design.dart';

import '../../core/l10n.dart';
import '../../data/providers.dart';
import 'crop_detail_page.dart';
import 'crop_form_page.dart';

Future<void> openCrop(BuildContext context, String id) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => CropDetailPage(id)));

Future<void> openCropForm(BuildContext context, [String? id]) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => CropFormPage(id)));

class CropsTab extends StatefulWidget {
  const CropsTab(this.library, {super.key});

  final Library library;

  @override
  State<CropsTab> createState() => _CropsTabState();
}

class _CropsTabState extends State<CropsTab> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final library = widget.library;
    final crops = library.search(_query);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: context.tr('Search crops', '작물 검색'),
            ),
            onChanged: (text) => setState(() => _query = text),
          ),
        ),
        Expanded(
          child: crops.isEmpty
              ? Center(
                  child: Text(context.tr('No matching crop', '맞는 작물이 없습니다')),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(SlGap.m),
                  gridDelegate: tileGrid(context, captions: true),
                  itemCount: crops.length,
                  itemBuilder: (context, i) {
                    final crop = crops[i];
                    return SlTile(
                      icon: Icons.eco_outlined,
                      label: library.cropName(crop.id, korean: context.korean),
                      caption: [
                        if (library.isCustom(crop.id))
                          context.tr('mine', '내 작물'),
                        context.familyName(crop.family),
                        formatLength(
                          crop.spacingCm,
                          inches: library.data.inches,
                        ),
                      ].join(' · '),
                      onTap: () => openCrop(context, crop.id),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
