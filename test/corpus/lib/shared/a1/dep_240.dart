part of 'Golf november uniform';

class EditGroupState extends Equatable {
  const EditGroupState({
    this.status = FormzSubmissionStatus.initial,
    this.error = '',
    this.groupId = '',
    this.selectedMembers = const [],
    this.membersToRemove = const [],
    this.newMembersToAdd = const [],
    this.inviteMembers = const [],
    this.isEdit = false,
    this.inviteStatus = FormzSubmissionStatus.initial,
  });

  final FormzSubmissionStatus status;
  final String error;
  final String groupId;
  final List<GroupMember> selectedMembers;
  final List<GroupMember> membersToRemove;
  final List<GroupMember> newMembersToAdd;
  final List<GroupMember> inviteMembers;
  final FormzSubmissionStatus inviteStatus;
  final bool isEdit;

  @override
  List<Object> get props => [
        status,
        error,
        groupId,
        // originalMembers,
        selectedMembers,
        membersToRemove,
        newMembersToAdd,
        isEdit,
        inviteMembers,
        inviteStatus,
      ];

  EditGroupState copyWith({
    FormzSubmissionStatus? status,
    FormzSubmissionStatus? inviteStatus,
    String? error,
    String? groupId,
    // List<GroupMember>? originalMembers,
    List<GroupMember>? selectedMembers,
    List<GroupMember>? membersToRemove,
    List<GroupMember>? newMembersToAdd,
    List<GroupMember>? inviteMembers,
    bool? isEdit,
  }) =>
      EditGroupState(
        status: status ?? this.status,
        error: error ?? this.error,
        groupId: groupId ?? this.groupId,
        // originalMembers: originalMembers ?? this.originalMembers,
        selectedMembers: selectedMembers ?? this.selectedMembers,
        membersToRemove: membersToRemove ?? this.membersToRemove,
        newMembersToAdd: newMembersToAdd ?? this.newMembersToAdd,
        inviteMembers: inviteMembers ?? this.inviteMembers,
        isEdit: isEdit ?? this.isEdit,
        inviteStatus: inviteStatus ?? this.inviteStatus,
      );
}
