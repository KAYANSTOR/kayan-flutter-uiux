/// Priority level for queued toast notifications.
enum SnackToastPriority {
  /// Normal priority — appended to end of queue (FIFO).
  normal,

  /// High priority — inserted immediately after the currently-running toast.
  /// Use for error conditions and critical feedback that must not wait.
  high,
}
