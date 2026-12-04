import '../../core/network/api_client.dart';
import '../../data/demo/demo_store.dart';
import '../../features/approvals/data/datasources/approval_data_source.dart';
import '../../features/approvals/data/repositories/approval_repository_impl.dart';
import '../../features/approvals/domain/usecases/approval_usecases.dart';
import '../../features/attendance/data/datasources/attendance_data_source.dart';
import '../../features/attendance/data/repositories/attendance_repository_impl.dart';
import '../../features/attendance/domain/usecases/attendance_usecases.dart';
import '../../features/auth/data/datasources/auth_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/camera/data/datasources/camera_data_source.dart';
import '../../features/camera/data/repositories/camera_repository_impl.dart';
import '../../features/camera/domain/usecases/camera_usecases.dart';
import '../../features/checklists/data/datasources/checklist_data_source.dart';
import '../../features/checklists/data/repositories/checklist_repository_impl.dart';
import '../../features/checklists/domain/usecases/checklist_usecases.dart';
import '../../features/hr/data/datasources/hr_data_source.dart';
import '../../features/hr/data/repositories/hr_repository_impl.dart';
import '../../features/hr/domain/usecases/hr_usecases.dart';
import '../../features/library/data/datasources/library_data_source.dart';
import '../../features/library/data/repositories/library_repository_impl.dart';
import '../../features/library/domain/usecases/library_usecases.dart';
import '../../features/notifications/data/datasources/notification_data_source.dart';
import '../../features/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/notifications/domain/usecases/notification_usecases.dart';
import '../../features/tasks/data/datasources/task_data_source.dart';
import '../../features/tasks/data/repositories/task_repository_impl.dart';
import '../../features/tasks/domain/usecases/task_usecases.dart';
import '../../features/team/data/datasources/team_data_source.dart';
import '../../features/team/data/repositories/team_repository_impl.dart';
import '../../features/team/domain/usecases/team_usecases.dart';

class AppDependencies {
  final AuthUseCases auth;
  final AttendanceUseCases attendance;
  final TaskUseCases tasks;
  final NotificationUseCases notifications;
  final ChecklistUseCases checklists;
  final LibraryUseCases documents;
  final TeamUseCases team;
  final ApprovalUseCases approvals;
  final CameraUseCases phoneCamera;
  final HrUseCases hr;

  const AppDependencies({
    required this.auth,
    required this.attendance,
    required this.tasks,
    required this.notifications,
    required this.checklists,
    required this.documents,
    required this.team,
    required this.approvals,
    required this.phoneCamera,
    required this.hr,
  });

  factory AppDependencies.api(ApiClient api) {
    return AppDependencies(
      auth: AuthUseCases(AuthRepositoryImpl(AuthApiDataSource(api))),
      attendance: AttendanceUseCases(
          AttendanceRepositoryImpl(AttendanceApiDataSource(api))),
      tasks: TaskUseCases(TaskRepositoryImpl(TaskApiDataSource(api))),
      notifications: NotificationUseCases(
          NotificationRepositoryImpl(NotificationApiDataSource(api))),
      checklists: ChecklistUseCases(
          ChecklistRepositoryImpl(ChecklistApiDataSource(api))),
      documents:
          LibraryUseCases(LibraryRepositoryImpl(LibraryApiDataSource(api))),
      team: TeamUseCases(TeamRepositoryImpl(TeamApiDataSource(api))),
      approvals:
          ApprovalUseCases(ApprovalRepositoryImpl(ApprovalApiDataSource(api))),
      phoneCamera:
          CameraUseCases(CameraRepositoryImpl(CameraApiDataSource(api))),
      hr: HrUseCases(HrRepositoryImpl(HrApiDataSource(api))),
    );
  }

  factory AppDependencies.demo(DemoStore store) {
    return AppDependencies(
      auth: AuthUseCases(AuthRepositoryImpl(AuthDemoDataSource(store))),
      attendance: AttendanceUseCases(
          AttendanceRepositoryImpl(AttendanceDemoDataSource(store))),
      tasks: TaskUseCases(TaskRepositoryImpl(TaskDemoDataSource(store))),
      notifications: NotificationUseCases(
          NotificationRepositoryImpl(NotificationDemoDataSource(store))),
      checklists: ChecklistUseCases(
          ChecklistRepositoryImpl(ChecklistDemoDataSource(store))),
      documents:
          LibraryUseCases(LibraryRepositoryImpl(LibraryDemoDataSource(store))),
      team: TeamUseCases(TeamRepositoryImpl(TeamDemoDataSource(store))),
      approvals: ApprovalUseCases(
          ApprovalRepositoryImpl(ApprovalDemoDataSource(store))),
      phoneCamera:
          CameraUseCases(CameraRepositoryImpl(CameraDemoDataSource(store))),
      hr: HrUseCases(HrRepositoryImpl(HrDemoDataSource(store))),
    );
  }
}
