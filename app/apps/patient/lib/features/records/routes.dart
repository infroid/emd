import 'package:emd_frame/emd_frame.dart';

import 'anatomy_screen.dart';
import 'cat_detail_screen.dart';
import 'ehr_screen.dart';
import 'lab_detail_screen.dart';
import 'organ_screen.dart';
import 'rec_group_screen.dart';
import 'record_detail_screen.dart';
import 'share_screen.dart';
import 'upload_screen.dart';

List<EmdScreen> recordsScreens() => [
  EmdScreen('ehr', '/records', (_) => const EhrScreen(), tab: 1),
  EmdScreen('upload', '/records/upload', (_) => const UploadScreen()),
  EmdScreen(
    'share',
    '/records/share',
    (p) => ShareScreen(ids: p.list('ids'), category: p['category'], what: p['what']),
    sample: const {'ids': 'lipid', 'what': 'Lipid panel'},
  ),
  EmdScreen('anatomy', '/records/body', (_) => const AnatomyScreen()),
  EmdScreen('organ', '/records/body/:id', (p) => OrganScreen(id: p.id), sample: const {'id': 'heart'}),
  EmdScreen('recGroup', '/records/groups/:id', (p) => RecGroupScreen(id: p.id), sample: const {'id': 'tests'}),
  EmdScreen(
    'catDetail',
    '/records/categories/:id',
    (p) => CatDetailScreen(id: p.id),
    sample: const {'id': 'lab_reports'},
  ),
  EmdScreen('labDetail', '/records/labs/:id', (p) => LabDetailScreen(id: p.id), sample: const {'id': 'lipid'}),
  EmdScreen(
    'recordDetail',
    '/records/papers/:id',
    (p) => RecordDetailScreen(id: p.id),
    sample: const {'id': 'cardiology-follow-up'},
  ),
];
