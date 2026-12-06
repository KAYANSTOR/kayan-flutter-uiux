import 'dart:async';

/// Manages the sequential display of notifications.
/// Prevents visual stacking and enforces max queue limit.
///
/// Supports priority insertion: high-priority tasks jump to position 1
/// (immediately after the currently-running task).
class SnackToastQueue {
  /// Creates a [SnackToastQueue] with a [maxSize].
  SnackToastQueue({required int maxSize}) : _maxSize = maxSize;

  final int _maxSize;
  final List<_QueueEntry> _queue = [];
  bool _isProcessing = false;

  /// Total entries currently pending or active.
  int get length => _queue.length;

  /// Whether the queue has reached its maximum size.
  bool get isFull => _queue.length >= _maxSize;

  /// Adds a task to the queue.
  ///
  /// [highPriority] inserts the task after the currently-running entry
  /// rather than at the end, so it runs next.
  /// Silently drops entries when queue is full.
  void enqueue(Future<void> Function() task, {bool highPriority = false}) {
    if (isFull) return;
    final entry = _QueueEntry(task);
    if (highPriority && _isProcessing && _queue.isNotEmpty) {
      // Insert after the currently-executing entry at index 0.
      _queue.insert(1, entry);
    } else {
      _queue.add(entry);
    }
    _process();
  }

  void _process() {
    if (_isProcessing || _queue.isEmpty) return;
    _isProcessing = true;
    _runNext();
  }

  Future<void> _runNext() async {
    if (_queue.isEmpty) {
      _isProcessing = false;
      return;
    }
    final entry = _queue.first;
    try {
      await entry.task();
    } catch (_) {
      // Swallow individual task errors to keep the queue moving.
    } finally {
      if (_queue.isNotEmpty) _queue.removeAt(0);
      _runNext();
    }
  }

  /// Clears all pending entries. Does NOT cancel the active entry.
  void clear() => _queue.clear();
}

class _QueueEntry {
  const _QueueEntry(this.task);
  final Future<void> Function() task;
}
