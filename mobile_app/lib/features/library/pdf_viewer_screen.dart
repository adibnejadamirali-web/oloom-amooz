import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/grade_models.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/empty_state_card.dart';

class PdfViewerScreen extends StatefulWidget {
  const PdfViewerScreen({
    super.key,
    required this.book,
    this.initialPage,
  });

  final ScienceBook book;
  final int? initialPage;

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  final PdfViewerController _pdfCtrl = PdfViewerController();
  late int _currentPage;
  List<int> _bookmarks = [];
  bool _downloading = false;
  double _downloadProgress = 0;
  String? _localPath;

  @override
  void initState() {
    super.initState();
    final ctrl = context.read<AppController>();
    final saved = ctrl.storage.getPdfProgress(widget.book.id);
    _currentPage = widget.initialPage ?? ((saved?['last_page'] as num?)?.toInt() ?? 1);
    _bookmarks = List<int>.from(
      (saved?['bookmarks'] as List? ?? const []).map((e) => (e as num).toInt()),
    );
    final dl = ctrl.findDownload('pdf_${widget.book.id}');
    _localPath = dl?.localPath;
  }

  Future<void> _persistProgress() async {
    await context.read<AppController>().storage.savePdfProgress(
      widget.book.id,
      {'last_page': _currentPage, 'bookmarks': _bookmarks},
    );
  }

  Future<void> _downloadForOffline() async {
    final url = widget.book.pdfUrl;
    if (url == null || url.isEmpty) return;
    setState(() {
      _downloading = true;
      _downloadProgress = 0;
    });
    try {
      final ctrl = context.read<AppController>();
      final item = await ctrl.downloader.downloadFile(
        id: 'pdf_${widget.book.id}',
        title: widget.book.titleFa,
        type: 'pdf',
        url: url,
        extension: 'pdf',
        onProgress: (p) {
          if (mounted) setState(() => _downloadProgress = p);
        },
      );
      await ctrl.registerDownload(item);
      if (mounted) {
        setState(() => _localPath = item.localPath);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).isFa
                  ? 'کتاب برای مطالعه آفلاین دانلود شد.'
                  : 'Textbook downloaded for offline reading.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('خطا در دانلود: $e')));
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  void _toggleBookmark() {
    setState(() {
      if (_bookmarks.contains(_currentPage)) {
        _bookmarks.remove(_currentPage);
      } else {
        _bookmarks.add(_currentPage);
        _bookmarks.sort();
      }
    });
    _persistProgress();
  }

  void _showBookmarksSheet() {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.isFa ? 'صفحات نشان‌شده' : 'Bookmarked Pages',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            if (_bookmarks.isEmpty)
              Text(l10n.isFa
                  ? 'هنوز صفحه‌ای نشان‌گذاری نشده است.'
                  : 'No bookmarked pages yet.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _bookmarks
                    .map(
                      (p) => ActionChip(
                        label: Text(l10n.isFa ? 'صفحه $p' : 'Page $p'),
                        onPressed: () {
                          Navigator.pop(context);
                          _pdfCtrl.goToPage(pageNumber: p);
                        },
                      ),
                    )
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final url = widget.book.pdfUrl;
    final hasFile = (_localPath != null && _localPath!.isNotEmpty) ||
        (url != null && url.isNotEmpty);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book.titleFa),
        actions: [
          IconButton(
            tooltip: l10n.isFa ? 'نشان‌گذاری صفحه' : 'Bookmark page',
            icon: Icon(
              _bookmarks.contains(_currentPage)
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
            ),
            onPressed: hasFile ? _toggleBookmark : null,
          ),
          IconButton(
            tooltip: l10n.isFa ? 'لیست نشان‌ها' : 'Bookmarks',
            icon: const Icon(Icons.bookmarks_outlined),
            onPressed: hasFile ? _showBookmarksSheet : null,
          ),
          if (url != null && url.isNotEmpty && _localPath == null)
            IconButton(
              tooltip: l10n.isFa ? 'دانلود آفلاین' : 'Download offline',
              icon: _downloading
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        value: _downloadProgress > 0 ? _downloadProgress : null,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.download_rounded),
              onPressed: _downloading ? null : _downloadForOffline,
            ),
        ],
      ),
      body: !hasFile
          ? Padding(
              padding: const EdgeInsets.all(20),
              child: EmptyStateCard(
                icon: Icons.picture_as_pdf_outlined,
                title: l10n.isFa
                    ? 'فایل PDF این کتاب هنوز بارگذاری نشده است'
                    : 'No PDF uploaded for this book yet',
                description: widget.book.licenseNote.isNotEmpty
                    ? widget.book.licenseNote
                    : l10n.t('pending_admin_hint'),
              ),
            )
          : (_localPath != null
              ? PdfViewer.file(
                  _localPath!,
                  controller: _pdfCtrl,
                  params: PdfViewerParams(
                    onPageChanged: (page) {
                      if (page != null && mounted) {
                        setState(() => _currentPage = page);
                        _persistProgress();
                      }
                    },
                  ),
                  initialPageNumber: _currentPage,
                )
              : PdfViewer.uri(
                  Uri.parse(url!),
                  controller: _pdfCtrl,
                  params: PdfViewerParams(
                    onPageChanged: (page) {
                      if (page != null && mounted) {
                        setState(() => _currentPage = page);
                        _persistProgress();
                      }
                    },
                  ),
                  initialPageNumber: _currentPage,
                )),
      bottomNavigationBar: hasFile
          ? SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.isFa
                          ? 'صفحه فعلی: $_currentPage'
                          : 'Page: $_currentPage',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if (_localPath != null)
                      const Chip(
                        avatar: Icon(Icons.offline_pin_rounded, size: 16),
                        label: Text('آفلاین'),
                      ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
