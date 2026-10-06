import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/attendance_model.dart';
import 'attendance_state.dart';

class AttendanceCubit extends Cubit<AttendanceState> {
  AttendanceCubit() : super(const AttendanceState());

  Future<void> fetchAttendance() async {
    emit(state.copyWith(status: AttendanceStatus.loading));

    try {
      // Simulate API request
      await Future.delayed(const Duration(milliseconds: 400));

      const mockData = AttendancePageData(
        summary: AttendanceSummary(
          attendanceRate: 92,
          totalSessions: 24,
          lateSessions: 2,
          absentSessions: 1,
        ),
        records: [
          AttendanceRecord(
            id: '1',
            sessionName: 'حلقة الفجر',
            date: '17/9/2026',
            kind: AttendanceKind.present,
            description: 'حضر الطالب الحلقة في وقتها، وتم تسميع سورة الملك.',
          ),
          AttendanceRecord(
            id: '2',
            sessionName: 'حلقة المساء',
            date: '16/9/2026',
            kind: AttendanceKind.late,
            description: 'حضر الطالب الحلقة متأخراً بدقائق، مع اعتذار مسبق من ولي الأمر.',
          ),
          AttendanceRecord(
            id: '3',
            sessionName: 'حلقة الفجر',
            date: '15/9/2026',
            kind: AttendanceKind.present,
            description: 'حضر الطالب الحلقة في وقتها، وأتم مراجعة جزء عم.',
          ),
          AttendanceRecord(
            id: '4',
            sessionName: 'حلقة المساء',
            date: '14/9/2026',
            kind: AttendanceKind.absent,
            description: 'غياب بعذر مرسل إلى إدارة المسجد.',
          ),
          AttendanceRecord(
            id: '5',
            sessionName: 'حلقة الفجر',
            date: '13/9/2026',
            kind: AttendanceKind.present,
            description: 'حضر الطالب الحلقة في وقتها، وتم اختبار الحفظ الشهري.',
          ),
          AttendanceRecord(
            id: '6',
            sessionName: 'حلقة المساء',
            date: '12/9/2026',
            kind: AttendanceKind.present,
            description: 'حضر الطالب الحلقة في وقتها، وتم استلام تذكرة المعلم.',
          ),
        ],
      );

      emit(state.copyWith(
        status: AttendanceStatus.success,
        data: mockData,
      ));
    } catch (e) {
      emit(state.copyWith(status: AttendanceStatus.failure));
    }
  }

  void filterBySession(String? session) {
    emit(AttendanceState(
      status: state.status,
      data: state.data,
      selectedSession: session,
      selectedKind: state.selectedKind,
    ));
  }

  void filterByKind(AttendanceKind? kind) {
    emit(AttendanceState(
      status: state.status,
      data: state.data,
      selectedSession: state.selectedSession,
      selectedKind: kind,
    ));
  }

  void clearFilters() {
    emit(AttendanceState(status: state.status, data: state.data));
  }
}
