enum FollowWork {
  fromMyWorkflow, // đi từ luồng công việc của tôi
  fromTaskList, // đi từ luồng danh sách công việc
  fromOtherUserWorkflow, // đi từ luồng công việc của các user khác
}

extension FollowWorkExtension on FollowWork {
  String getDescription({String? title, String? user}) {
    switch (this) {
      case FollowWork.fromMyWorkflow:
        return 'Công việc của tôi';
      case FollowWork.fromTaskList:
        return title ?? 'Danh sách công việc';
      case FollowWork.fromOtherUserWorkflow:
        return 'Công việc của $user';
      default:
        return 'Công việc của tôi';
    }
  }
}
