import 'dart:io';

import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';

import '../data/generated_schedule.dart';
import 'generated_schedule_extensions.dart';

enum ExcelExportStyle { report, printable }

class ExcelExportService {
  static Future<File?> exportDailyScheduleExcel({
    required DateTime selectedDay,
    required List<GeneratedSchedule> schedules,
    required ExcelExportStyle style,
  }) async {
    if (style == ExcelExportStyle.printable) {
      return _buildDailyPrintableExcel(
        selectedDay: selectedDay,
        schedules: schedules,
      );
    }

    final excel = Excel.createExcel();
    final sheet = excel['Napi beosztás'];

    _prepareSheet(sheet);

    int rowIndex = 0;

    _setText(sheet, rowIndex, 0, 'Napi beosztás', bold: true);
    rowIndex++;

    _setText(
      sheet,
      rowIndex,
      0,
      'Dátum: ${_formatDate(selectedDay)}',
      bold: true,
    );
    rowIndex += 2;

    _writeHeaderRow(sheet, rowIndex, const [
      'Dátum',
      'Beosztás',
      'Státusz',
      'Munkaállomás',
      'Dolgozó',
    ]);
    rowIndex++;

    final normalizedSchedules = [...schedules]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    for (int i = 0; i < normalizedSchedules.length; i++) {
      final schedule = normalizedSchedules[i];

      if (schedule.allAssignments.isEmpty) {
        _writeDailyRow(
          sheet: sheet,
          rowIndex: rowIndex,
          date: _formatDate(selectedDay),
          scheduleTitle: '${i + 1}. beosztás',
          status: schedule.status,
          workstation: '-',
          employee: '-',
        );
        rowIndex++;
      } else {
        for (final assignment in schedule.allAssignments) {
          _writeDailyRow(
            sheet: sheet,
            rowIndex: rowIndex,
            date: _formatDate(selectedDay),
            scheduleTitle: '${i + 1}. beosztás',
            status: schedule.status,
            workstation: assignment.workstationName,
            employee: assignment.employeeName,
          );
          rowIndex++;
        }
      }
    }

    return _saveExcelFile(
      excel: excel,
      fileName: 'napi_beosztas_${_formatDate(selectedDay)}.xlsx',
    );
  }

  static Future<File?> exportWeeklyScheduleExcel({
    required DateTime weekStart,
    required List<GeneratedSchedule> schedules,
    required ExcelExportStyle style,
  }) async {
    if (style == ExcelExportStyle.printable) {
      return _buildWeeklyPrintableExcel(
        weekStart: weekStart,
        schedules: schedules,
      );
    }

    final excel = Excel.createExcel();
    final sheet = excel['Heti beosztás'];

    _prepareSheet(sheet);

    int rowIndex = 0;
    final weekEnd = weekStart.add(const Duration(days: 6));

    _setText(sheet, rowIndex, 0, 'Heti beosztás', bold: true);
    rowIndex++;

    _setText(
      sheet,
      rowIndex,
      0,
      'Időszak: ${_formatDate(weekStart)} - ${_formatDate(weekEnd)}',
      bold: true,
    );
    rowIndex += 2;

    _writeHeaderRow(sheet, rowIndex, const [
      'Dátum',
      'Nap',
      'Beosztás',
      'Státusz',
      'Munkaállomás',
      'Dolgozó',
    ]);
    rowIndex++;

    final weekDays = List.generate(
      7,
      (index) =>
          DateTime(weekStart.year, weekStart.month, weekStart.day + index),
    );

    for (final day in weekDays) {
      final daySchedules =
          schedules.where((schedule) => _isSameDay(schedule.date, day)).toList()
            ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

      if (daySchedules.isEmpty) {
        _writeWeeklyRow(
          sheet: sheet,
          rowIndex: rowIndex,
          date: _formatDate(day),
          dayName: _dayName(day),
          scheduleTitle: '-',
          status: null,
          workstation: '-',
          employee: '-',
        );
        rowIndex++;
        continue;
      }

      for (int i = 0; i < daySchedules.length; i++) {
        final schedule = daySchedules[i];

        if (schedule.allAssignments.isEmpty) {
          _writeWeeklyRow(
            sheet: sheet,
            rowIndex: rowIndex,
            date: _formatDate(day),
            dayName: _dayName(day),
            scheduleTitle: '${i + 1}. beosztás',
            status: schedule.status,
            workstation: '-',
            employee: '-',
          );
          rowIndex++;
        } else {
          for (final assignment in schedule.allAssignments) {
            _writeWeeklyRow(
              sheet: sheet,
              rowIndex: rowIndex,
              date: _formatDate(day),
              dayName: _dayName(day),
              scheduleTitle: '${i + 1}. beosztás',
              status: schedule.status,
              workstation: assignment.workstationName,
              employee: assignment.employeeName,
            );
            rowIndex++;
          }
        }
      }
    }

    return _saveExcelFile(
      excel: excel,
      fileName: 'heti_beosztas_${_formatDate(weekStart)}.xlsx',
    );
  }

  static Future<File?> _buildDailyPrintableExcel({
    required DateTime selectedDay,
    required List<GeneratedSchedule> schedules,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['Napi nyomtatható'];

    sheet.setDefaultColumnWidth(22);
    sheet.setColumnWidth(0, 8);
    sheet.setColumnWidth(1, 24);
    sheet.setColumnWidth(2, 24);

    int rowIndex = 0;

    _setText(sheet, rowIndex, 0, 'Napi beosztás', bold: true);
    rowIndex++;

    _setText(
      sheet,
      rowIndex,
      0,
      'Dátum: ${_formatDate(selectedDay)}',
      bold: true,
    );
    rowIndex += 2;

    _writeHeaderRow(sheet, rowIndex, const ['#', 'Dolgozó', 'Munkaállomás']);
    rowIndex++;

    final normalizedSchedules = [...schedules]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    int itemIndex = 1;

    for (final schedule in normalizedSchedules) {
      if (schedule.allAssignments.isEmpty) {
        _setBodyCell(
          sheet,
          rowIndex,
          0,
          '$itemIndex.',
          center: true,
          bold: true,
        );
        _setBodyCell(sheet, rowIndex, 1, '-');
        _setBodyCell(sheet, rowIndex, 2, 'Nincs kiosztás');
        rowIndex++;
        itemIndex++;
        continue;
      }

      for (final assignment in schedule.allAssignments) {
        _setBodyCell(
          sheet,
          rowIndex,
          0,
          '$itemIndex.',
          center: true,
          bold: true,
        );
        _setBodyCell(sheet, rowIndex, 1, assignment.employeeName);
        _setBodyCell(sheet, rowIndex, 2, assignment.workstationName);
        rowIndex++;
        itemIndex++;
      }
    }

    return _saveExcelFile(
      excel: excel,
      fileName: 'napi_nyomtathato_${_formatDate(selectedDay)}.xlsx',
    );
  }

  static Future<File?> _buildWeeklyPrintableExcel({
    required DateTime weekStart,
    required List<GeneratedSchedule> schedules,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['Heti nyomtatható'];

    sheet.setDefaultColumnWidth(20);
    sheet.setColumnWidth(0, 14);
    sheet.setColumnWidth(1, 14);
    sheet.setColumnWidth(2, 22);
    sheet.setColumnWidth(3, 22);

    int rowIndex = 0;
    final weekEnd = weekStart.add(const Duration(days: 6));

    _setText(sheet, rowIndex, 0, 'Heti beosztás', bold: true);
    rowIndex++;

    _setText(
      sheet,
      rowIndex,
      0,
      'Időszak: ${_formatDate(weekStart)} - ${_formatDate(weekEnd)}',
      bold: true,
    );
    rowIndex += 2;

    final weekDays = List.generate(
      7,
      (index) =>
          DateTime(weekStart.year, weekStart.month, weekStart.day + index),
    );

    for (final day in weekDays) {
      _writeHeaderRow(sheet, rowIndex, [
        '${_dayName(day)} (${_formatDate(day)})',
        '',
        '',
        '',
      ]);
      rowIndex++;

      _writeHeaderRow(sheet, rowIndex, const [
        '#',
        'Dolgozó',
        'Munkaállomás',
        'Státusz',
      ]);
      rowIndex++;

      final daySchedules =
          schedules.where((schedule) => _isSameDay(schedule.date, day)).toList()
            ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

      int itemIndex = 1;

      if (daySchedules.isEmpty) {
        _setBodyCell(sheet, rowIndex, 0, '-', center: true);
        _setBodyCell(sheet, rowIndex, 1, 'Nincs mentett beosztás');
        _setBodyCell(sheet, rowIndex, 2, '-');
        _setBodyCell(sheet, rowIndex, 3, '-', center: true);
        rowIndex += 2;
        continue;
      }

      for (final schedule in daySchedules) {
        if (schedule.allAssignments.isEmpty) {
          _setBodyCell(
            sheet,
            rowIndex,
            0,
            '$itemIndex.',
            center: true,
            bold: true,
          );
          _setBodyCell(sheet, rowIndex, 1, '-');
          _setBodyCell(sheet, rowIndex, 2, 'Nincs kiosztás');
          _setBodyCell(
            sheet,
            rowIndex,
            3,
            _statusLabel(schedule.status),
            center: true,
            bold: true,
          );
          rowIndex++;
          itemIndex++;
          continue;
        }

        for (final assignment in schedule.allAssignments) {
          _setBodyCell(
            sheet,
            rowIndex,
            0,
            '$itemIndex.',
            center: true,
            bold: true,
          );
          _setBodyCell(sheet, rowIndex, 1, assignment.employeeName);
          _setBodyCell(sheet, rowIndex, 2, assignment.workstationName);
          _setBodyCell(
            sheet,
            rowIndex,
            3,
            _statusLabel(schedule.status),
            center: true,
            bold: true,
          );
          rowIndex++;
          itemIndex++;
        }
      }

      rowIndex++;
    }

    return _saveExcelFile(
      excel: excel,
      fileName: 'heti_nyomtathato_${_formatDate(weekStart)}.xlsx',
    );
  }

  static Future<File?> _saveExcelFile({
    required Excel excel,
    required String fileName,
  }) async {
    final bytes = excel.encode();
    if (bytes == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    final exportDir = Directory('${dir.path}/exports');

    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }

    final file = File('${exportDir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  static void _prepareSheet(Sheet sheet) {
    sheet.setDefaultColumnWidth(18);

    sheet.setColumnWidth(0, 16);
    sheet.setColumnWidth(1, 18);
    sheet.setColumnWidth(2, 18);
    sheet.setColumnWidth(3, 16);
    sheet.setColumnWidth(4, 24);
    sheet.setColumnWidth(5, 24);
  }

  static void _writeHeaderRow(Sheet sheet, int rowIndex, List<String> headers) {
    for (int col = 0; col < headers.length; col++) {
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIndex),
      );

      cell.value = TextCellValue(headers[col]);
      cell.cellStyle = CellStyle(
        bold: true,
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
        leftBorder: Border(
          borderStyle: BorderStyle.Medium,
          borderColorHex: ExcelColor.black,
        ),
        rightBorder: Border(
          borderStyle: BorderStyle.Medium,
          borderColorHex: ExcelColor.black,
        ),
        topBorder: Border(
          borderStyle: BorderStyle.Medium,
          borderColorHex: ExcelColor.black,
        ),
        bottomBorder: Border(
          borderStyle: BorderStyle.Medium,
          borderColorHex: ExcelColor.black,
        ),
      );
    }
  }

  static void _writeDailyRow({
    required Sheet sheet,
    required int rowIndex,
    required String date,
    required String scheduleTitle,
    required ScheduleStatus status,
    required String workstation,
    required String employee,
  }) {
    _setBodyCell(sheet, rowIndex, 0, date);
    _setBodyCell(sheet, rowIndex, 1, scheduleTitle);
    _setStatusCell(sheet, rowIndex, 2, status);
    _setBodyCell(sheet, rowIndex, 3, workstation);
    _setBodyCell(sheet, rowIndex, 4, employee);
  }

  static void _writeWeeklyRow({
    required Sheet sheet,
    required int rowIndex,
    required String date,
    required String dayName,
    required String scheduleTitle,
    required ScheduleStatus? status,
    required String workstation,
    required String employee,
  }) {
    _setBodyCell(sheet, rowIndex, 0, date);
    _setBodyCell(sheet, rowIndex, 1, dayName);
    _setBodyCell(sheet, rowIndex, 2, scheduleTitle);

    if (status == null) {
      _setBodyCell(sheet, rowIndex, 3, '-');
    } else {
      _setStatusCell(sheet, rowIndex, 3, status);
    }

    _setBodyCell(sheet, rowIndex, 4, workstation);
    _setBodyCell(sheet, rowIndex, 5, employee);
  }

  static void _setText(
    Sheet sheet,
    int rowIndex,
    int columnIndex,
    String text, {
    bool bold = false,
  }) {
    final cell = sheet.cell(
      CellIndex.indexByColumnRow(columnIndex: columnIndex, rowIndex: rowIndex),
    );

    cell.value = TextCellValue(text);
    cell.cellStyle = CellStyle(
      bold: bold,
      verticalAlign: VerticalAlign.Center,
      horizontalAlign: HorizontalAlign.Center,
    );
  }

  static void _setBodyCell(
    Sheet sheet,
    int rowIndex,
    int columnIndex,
    String value, {
    bool center = false,
    bool bold = false,
  }) {
    final cell = sheet.cell(
      CellIndex.indexByColumnRow(columnIndex: columnIndex, rowIndex: rowIndex),
    );

    cell.value = TextCellValue(value);
    cell.cellStyle = CellStyle(
      bold: bold,
      verticalAlign: VerticalAlign.Center,
      horizontalAlign: center ? HorizontalAlign.Center : HorizontalAlign.Left,
      leftBorder: Border(
        borderStyle: BorderStyle.Thin,
        borderColorHex: ExcelColor.black,
      ),
      rightBorder: Border(
        borderStyle: BorderStyle.Thin,
        borderColorHex: ExcelColor.black,
      ),
      topBorder: Border(
        borderStyle: BorderStyle.Thin,
        borderColorHex: ExcelColor.black,
      ),
      bottomBorder: Border(
        borderStyle: BorderStyle.Thin,
        borderColorHex: ExcelColor.black,
      ),
    );
  }

  static void _setStatusCell(
    Sheet sheet,
    int rowIndex,
    int columnIndex,
    ScheduleStatus status,
  ) {
    final cell = sheet.cell(
      CellIndex.indexByColumnRow(columnIndex: columnIndex, rowIndex: rowIndex),
    );

    cell.value = TextCellValue(_statusLabel(status));
    cell.cellStyle = CellStyle(
      bold: true,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
      backgroundColorHex: ExcelColor.fromHexString(
        _statusBackgroundColor(status),
      ),
      leftBorder: Border(
        borderStyle: BorderStyle.Thin,
        borderColorHex: ExcelColor.black,
      ),
      rightBorder: Border(
        borderStyle: BorderStyle.Thin,
        borderColorHex: ExcelColor.black,
      ),
      topBorder: Border(
        borderStyle: BorderStyle.Thin,
        borderColorHex: ExcelColor.black,
      ),
      bottomBorder: Border(
        borderStyle: BorderStyle.Thin,
        borderColorHex: ExcelColor.black,
      ),
    );
  }

  static String _statusBackgroundColor(ScheduleStatus status) {
    switch (status) {
      case ScheduleStatus.full:
        return '#C6EFCE';
      case ScheduleStatus.partial:
        return '#FCE4D6';
      case ScheduleStatus.empty:
        return '#FFC7CE';
    }
  }

  static String _formatDate(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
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

  static String _dayName(DateTime date) {
    const names = [
      'Hétfő',
      'Kedd',
      'Szerda',
      'Csütörtök',
      'Péntek',
      'Szombat',
      'Vasárnap',
    ];
    return names[date.weekday - 1];
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
