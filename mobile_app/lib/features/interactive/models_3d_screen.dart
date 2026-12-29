import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/grade_models.dart';
import '../../core/services/download_service.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/empty_state_card.dart';
import '../../core/widgets/glass_card.dart';

class Models3dScreen extends StatelessWidget {
  const Models3dScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AppController>();
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('education_3d'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ScienceCard(
            child: Row(
              children: [
                const Icon(Icons.bolt_rounded, color: Color(0xFF6366F1)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.isFa
                        ? 'برای کاهش حجم و مصرف اینترنت، مدل‌های سه‌بعدی (.glb) فقط هنگام بازکردن بارگذاری می‌شوند.'
                        : 'To save data and storage, 3D models (.glb) are lazy-loaded only when opened.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (ctrl.models3d.isEmpty)
            EmptyStateCard.pendingAdmin(
              context,
              onRetry: () => ctrl.refreshContentForGrade(ctrl.profile.gradeId),
            )
          else
            ...ctrl.models3d.map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ScienceCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => _Model3dViewerPage(model: m),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6366F1).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.view_in_ar_rounded,
                            color: Color(0xFF6366F1), size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.titleFa,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 15)),
                            if (m.descriptionFa.isNotEmpty)
                              Text(m.descriptionFa,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall),
                            if (m.fileSizeBytes > 0)
                              Text(
                                DownloadService.formatBytes(m.fileSizeBytes),
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                          ],
                        ),
                      ),
                      const Icon(Icons.open_in_new_rounded),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Model3dViewerPage extends StatelessWidget {
  const _Model3dViewerPage({required this.model});
  final Model3DItem model;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(model.titleFa)),
      body: Column(
        children: [
          Expanded(
            child: ModelViewer(
              src: model.glbUrl,
              alt: model.titleFa,
              autoRotate: true,
              cameraControls: true,
              ar: false,
            ),
          ),
          if (model.descriptionFa.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: ScienceCard(
                child: Text(
                  model.descriptionFa,
                  style: const TextStyle(height: 1.6),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
