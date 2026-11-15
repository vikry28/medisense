#pragma once

#include <Arduino.h>

#include <vector>

/**
 * Bounded in-memory outbox used while the broker is unreachable. The oldest
 * entry is dropped when the queue is full so recent ECG data wins. Payloads
 * keep their original messageId, so retries are idempotent on the backend.
 */
class OfflineQueue {
 public:
  explicit OfflineQueue(size_t capacity = 24);

  void push(const String &topic, const String &payload);
  bool peek(String &topic, String &payload) const;
  void pop();
  bool empty() const { return entries_.empty(); }
  size_t size() const { return entries_.size(); }

 private:
  struct Entry {
    String topic;
    String payload;
  };

  std::vector<Entry> entries_;
  size_t capacity_;
};
