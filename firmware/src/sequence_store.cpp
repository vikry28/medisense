#include "sequence_store.h"

void SequenceStore::begin() {
  preferences_.begin("medisense", false);
  value_ = preferences_.getUInt("seq", 0);
  lastFlushed_ = value_;
}

uint32_t SequenceStore::next() {
  value_ += 1;
  if (value_ - lastFlushed_ >= FLUSH_EVERY) {
    flush();
  }
  return value_;
}

void SequenceStore::flush() {
  preferences_.putUInt("seq", value_);
  lastFlushed_ = value_;
}
