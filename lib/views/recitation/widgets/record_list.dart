import 'package:flutter/material.dart';

import '../../../models/recitation_model.dart';
import 'recitation_record_card.dart';

/// Vertical list of recitation records (one card per session).
class RecitationRecordList extends StatelessWidget {
  final List<RecitationRecord> records;

  const RecitationRecordList({super.key, required this.records});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: records.length,
      itemBuilder: (context, index) {
        return RecitationRecordCard(record: records[index]);
      },
    );
  }
}
