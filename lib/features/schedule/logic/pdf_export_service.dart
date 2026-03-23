import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/generated_schedule.dart';
import 'generated_schedule_extensions.dart';

class PdfExportService {
  static Future<pw.Document> buildDailySchedulePdf({
    required DateTime selectedDay,
    required List<GeneratedSchedule> schedules,
  }) async {
    final pdf = pw.Document();

    final normalizedSchedules = [...schedules]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Text(
            'Napi beosztás',
            style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Dátum: ${_formatDate(selectedDay)}',
            style: const pw.TextStyle(fontSize: 14),
          ),
          pw.SizedBox(height: 16),
          if (normalizedSchedules.isEmpty)
            pw.Text('Ehhez a naphoz nincs mentett beosztás.')
          else
            ...normalizedSchedules.asMap().entries.map((entry) {
              final index = entry.key;
              final schedule = entry.value;

              return _buildScheduleCard(
                schedule: schedule,
                title: '${index + 1}. beosztás',
              );
            }),
        ],
      ),
    );

    return pdf;
  }

  static Future<pw.Document> buildWeeklySchedulePdf({
    required DateTime weekStart,
    required List<GeneratedSchedule> schedules,
  }) async {
    final pdf = pw.Document();

    final normalizedWeekStart = DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day,
    );

    final weekDays = List.generate(
      7,
      (index) => normalizedWeekStart.add(Duration(days: index)),
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Text(
            'Heti beosztás',
            style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Időszak: ${_formatDate(weekDays.first)} - ${_formatDate(weekDays.last)}',
            style: const pw.TextStyle(fontSize: 14),
          ),
          pw.SizedBox(height: 16),

          ...weekDays.map((day) {
            final daySchedules =
                schedules
                    .where((schedule) => _isSameDay(schedule.date, day))
                    .toList()
                  ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 18),
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey500),
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    _formatDayHeader(day),
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    'Dátum: ${_formatDate(day)}',
                    style: const pw.TextStyle(fontSize: 11),
                  ),
                  pw.SizedBox(height: 12),
                  if (daySchedules.isEmpty)
                    pw.Text('Ehhez a naphoz nincs mentett beosztás.')
                  else
                    ...daySchedules.asMap().entries.map((entry) {
                      final index = entry.key;
                      final schedule = entry.value;

                      return _buildScheduleCard(
                        schedule: schedule,
                        title: '${index + 1}. beosztás',
                      );
                    }),
                ],
              ),
            );
          }),
        ],
      ),
    );

    return pdf;
  }

  static pw.Widget _buildScheduleCard({
    required GeneratedSchedule schedule,
    required String title,
  }) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 16),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: _statusColor(schedule.status)),
                  borderRadius: pw.BorderRadius.circular(999),
                ),
                child: pw.Text(
                  _statusLabel(schedule.status),
                  style: pw.TextStyle(
                    color: _statusColor(schedule.status),
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 8),
          if (schedule.allAssignments.isEmpty)
            pw.Text('Nincs kiosztás ebben a beosztásban.')
          else
            ...schedule.allAssignments.map(
              (assignment) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 6),
                child: pw.Text(
                  '${assignment.workstationName}: ${assignment.employeeName}',
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static String _formatDayHeader(DateTime date) {
    const weekdayNames = [
      'Hétfő',
      'Kedd',
      'Szerda',
      'Csütörtök',
      'Péntek',
      'Szombat',
      'Vasárnap',
    ];

    return weekdayNames[date.weekday - 1];
  }

  static String _statusLabel(ScheduleStatus status) {
    switch (status) {
      case ScheduleStatus.full:
        return 'Teljes';
      case ScheduleStatus.partial:
        return 'Részleges';
      case ScheduleStatus.empty:
        return 'Sikertelen';
    }
  }

  static PdfColor _statusColor(ScheduleStatus status) {
    switch (status) {
      case ScheduleStatus.full:
        return PdfColors.green;
      case ScheduleStatus.partial:
        return PdfColors.orange;
      case ScheduleStatus.empty:
        return PdfColors.red;
    }
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
