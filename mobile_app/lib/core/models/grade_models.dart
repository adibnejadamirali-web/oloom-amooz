class ScienceBook {
  const ScienceBook({
    required this.id,
    required this.gradeId,
    required this.titleFa,
    this.titleEn = '',
    this.academicYear = '',
    this.publisherInfo = '',
    this.licenseNote = '',
    this.pdfUrl,
    this.coverUrl,
    this.pageCount = 0,
    this.fileSizeBytes = 0,
    this.version = '1.0',
  });

  final String id;
  final int gradeId;
  final String titleFa;
  final String titleEn;
  final String academicYear;
  final String publisherInfo;
  final String licenseNote;
  final String? pdfUrl;
  final String? coverUrl;
  final int pageCount;
  final int fileSizeBytes;
  final String version;

  factory ScienceBook.fromJson(Map<String, dynamic> j) => ScienceBook(
        id: j['id'].toString(),
        gradeId: ((j['grade_id'] ?? 7) as num).toInt(),
        titleFa: (j['title_fa'] ?? '').toString(),
        titleEn: (j['title_en'] ?? '').toString(),
        academicYear: (j['academic_year'] ?? '').toString(),
        publisherInfo: (j['publisher_info'] ?? '').toString(),
        licenseNote: (j['license_note'] ?? '').toString(),
        pdfUrl: j['pdf_public_url']?.toString(),
        coverUrl: j['cover_url']?.toString(),
        pageCount: ((j['page_count'] ?? 0) as num).toInt(),
        fileSizeBytes: ((j['file_size_bytes'] ?? 0) as num).toInt(),
        version: (j['version'] ?? '1.0').toString(),
      );
}

class ChapterModel {
  const ChapterModel({
    required this.id,
    required this.gradeId,
    required this.chapterNumber,
    required this.titleFa,
    this.bookId,
    this.titleEn = '',
    this.summaryFa = '',
    this.lessonBodyMd = '',
    this.bookletSummaryMd = '',
    this.bookletExamTipsMd = '',
    this.bookletDefinitions = const [],
    this.bookletQuestions = const [],
    this.bookletRecapMd = '',
    this.supplementaryMd = '',
    this.startPage,
    this.endPage,
    this.estimatedMinutes = 30,
    this.has3dModel = false,
    this.hasVirtualLab = false,
  });

  final String id;
  final int gradeId;
  final String? bookId;
  final int chapterNumber;
  final String titleFa;
  final String titleEn;
  final String summaryFa;
  final String lessonBodyMd;
  final String bookletSummaryMd;
  final String bookletExamTipsMd;
  final List<Map<String, dynamic>> bookletDefinitions;
  final List<Map<String, dynamic>> bookletQuestions;
  final String bookletRecapMd;
  final String supplementaryMd;
  final int? startPage;
  final int? endPage;
  final int estimatedMinutes;
  final bool has3dModel;
  final bool hasVirtualLab;

  factory ChapterModel.fromJson(Map<String, dynamic> j) => ChapterModel(
        id: j['id'].toString(),
        gradeId: ((j['grade_id'] ?? 7) as num).toInt(),
        bookId: j['book_id']?.toString(),
        chapterNumber: ((j['chapter_number'] ?? 1) as num).toInt(),
        titleFa: (j['title_fa'] ?? '').toString(),
        titleEn: (j['title_en'] ?? '').toString(),
        summaryFa: (j['summary_fa'] ?? '').toString(),
        lessonBodyMd: (j['lesson_body_md'] ?? '').toString(),
        bookletSummaryMd: (j['booklet_summary_md'] ?? '').toString(),
        bookletExamTipsMd: (j['booklet_exam_tips_md'] ?? '').toString(),
        bookletDefinitions: List<Map<String, dynamic>>.from(
          (j['booklet_definitions_json'] as List? ?? const []).map(
            (e) => Map<String, dynamic>.from(e as Map),
          ),
        ),
        bookletQuestions: List<Map<String, dynamic>>.from(
          (j['booklet_questions_json'] as List? ?? const []).map(
            (e) => Map<String, dynamic>.from(e as Map),
          ),
        ),
        bookletRecapMd: (j['booklet_recap_md'] ?? '').toString(),
        supplementaryMd: (j['supplementary_md'] ?? '').toString(),
        startPage: (j['start_page'] as num?)?.toInt(),
        endPage: (j['end_page'] as num?)?.toInt(),
        estimatedMinutes: ((j['estimated_minutes'] ?? 30) as num).toInt(),
        has3dModel: (j['has_3d_model'] ?? false) as bool,
        hasVirtualLab: (j['has_virtual_lab'] ?? false) as bool,
      );
}

class ChapterVideo {
  const ChapterVideo({
    required this.id,
    required this.chapterId,
    required this.gradeId,
    required this.titleFa,
    required this.videoUrl,
    this.descriptionFa = '',
    this.instructorName = '',
    this.thumbnailUrl,
    this.durationSeconds = 0,
    this.licenseNote = '',
  });

  final String id;
  final String chapterId;
  final int gradeId;
  final String titleFa;
  final String videoUrl;
  final String descriptionFa;
  final String instructorName;
  final String? thumbnailUrl;
  final int durationSeconds;
  final String licenseNote;

  factory ChapterVideo.fromJson(Map<String, dynamic> j) => ChapterVideo(
        id: j['id'].toString(),
        chapterId: (j['chapter_id'] ?? '').toString(),
        gradeId: ((j['grade_id'] ?? 7) as num).toInt(),
        titleFa: (j['title_fa'] ?? '').toString(),
        videoUrl: (j['video_url'] ?? '').toString(),
        descriptionFa: (j['description_fa'] ?? '').toString(),
        instructorName: (j['instructor_name'] ?? '').toString(),
        thumbnailUrl: j['thumbnail_url']?.toString(),
        durationSeconds: ((j['duration_seconds'] ?? 0) as num).toInt(),
        licenseNote: (j['license_note'] ?? '').toString(),
      );
}

class Model3DItem {
  const Model3DItem({
    required this.id,
    required this.gradeId,
    required this.titleFa,
    required this.glbUrl,
    this.chapterId,
    this.descriptionFa = '',
    this.posterUrl,
    this.fileSizeBytes = 0,
    this.licenseNote = '',
  });

  final String id;
  final int gradeId;
  final String? chapterId;
  final String titleFa;
  final String glbUrl;
  final String descriptionFa;
  final String? posterUrl;
  final int fileSizeBytes;
  final String licenseNote;

  factory Model3DItem.fromJson(Map<String, dynamic> j) => Model3DItem(
        id: j['id'].toString(),
        gradeId: ((j['grade_id'] ?? 7) as num).toInt(),
        chapterId: j['chapter_id']?.toString(),
        titleFa: (j['title_fa'] ?? '').toString(),
        glbUrl: (j['glb_url'] ?? '').toString(),
        descriptionFa: (j['description_fa'] ?? '').toString(),
        posterUrl: j['poster_url']?.toString(),
        fileSizeBytes: ((j['file_size_bytes'] ?? 0) as num).toInt(),
        licenseNote: (j['license_note'] ?? '').toString(),
      );
}

class RecommendedWebsite {
  const RecommendedWebsite({
    required this.id,
    required this.titleFa,
    required this.url,
    this.gradeId,
    this.descriptionFa = '',
    this.category = 'science',
  });

  final String id;
  final int? gradeId;
  final String titleFa;
  final String descriptionFa;
  final String url;
  final String category;

  factory RecommendedWebsite.fromJson(Map<String, dynamic> j) =>
      RecommendedWebsite(
        id: j['id'].toString(),
        gradeId: (j['grade_id'] as num?)?.toInt(),
        titleFa: (j['title_fa'] ?? '').toString(),
        descriptionFa: (j['description_fa'] ?? '').toString(),
        url: (j['url'] ?? '').toString(),
        category: (j['category'] ?? 'science').toString(),
      );
}
