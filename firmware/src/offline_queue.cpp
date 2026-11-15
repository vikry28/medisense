#include "offline_queue.h"

OfflineQueue::OfflineQueue(size_t capacity) : capacity_(capacity) {
  entries_.reserve(capacity_);
}

void OfflineQueue::push(const String &topic, const String &payload) {
  if (capacity_ == 0) {
    return;
  }
  if (entries_.size() >= capacity_) {
    entries_.erase(entries_.begin());
  }
  entries_.push_back({topic, payload});
}

bool OfflineQueue::peek(String &topic, String &payload) const {
  if (entries_.empty()) {
    return false;
  }
  topic = entries_.front().topic;
  payload = entries_.front().payload;
  return true;
}

void OfflineQueue::pop() {
  if (!entries_.empty()) {
    entries_.erase(entries_.begin());
  }
}
