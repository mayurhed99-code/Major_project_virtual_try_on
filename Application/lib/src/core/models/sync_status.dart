enum SyncStage { idle, syncing, queued, failed }

class ResourceSyncStatus {
  const ResourceSyncStatus({
    required this.resource,
    this.stage = SyncStage.idle,
    this.message,
    this.pendingJobs = 0,
    this.updatedAt,
  });

  final String resource;
  final SyncStage stage;
  final String? message;
  final int pendingJobs;
  final DateTime? updatedAt;

  ResourceSyncStatus copyWith({
    SyncStage? stage,
    String? message,
    int? pendingJobs,
    DateTime? updatedAt,
    bool clearMessage = false,
  }) {
    return ResourceSyncStatus(
      resource: resource,
      stage: stage ?? this.stage,
      message: clearMessage ? null : message ?? this.message,
      pendingJobs: pendingJobs ?? this.pendingJobs,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
