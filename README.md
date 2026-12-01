# Competitive Programming Verified

An ongoing effort to algebraically generalize and formally verify algorithms and data structures I have personally used in competitive programming. The implementations are written in C++ and Rust, and the formalizations are planned to be in Lean.

| Data structure | Reference | C++ | Rust | Lean |
| --- | --- | --- | --- | --- |
| Segment tree | [Specification and examples](docs/segment_tree.md) | [Header](cpp/segment_tree.hpp) | [Implementation](rust/src/segment_tree.rs) | To be implemented |
| Lazy segment tree | [Specification](docs/lazy_segment_tree.md) | [Header](cpp/lazy_segment_tree.hpp) | [Implementation](rust/src/lazy_segment_tree.rs) | To be implemented |

The C++ library uses C++20 or later. The Rust library is a standalone Cargo crate with no external dependencies. The reference explains how to run both examples.
