# Competitive Programming Verified

An ongoing effort to algebraically generalize and formally verify algorithms and data structures I have personally used in competitive programming. The implementations are written in C++ and Rust, and the formalizations are written in Lean.

| Algorithm or data structure | Reference | C++ | Rust | Lean |
| --- | --- | --- | --- | --- |
| Segment tree | [Specification](docs/segment_tree/segment_tree.md) | [Header](cpp/segment_tree.hpp) | [Implementation](rust/src/segment_tree.rs) | [Proof](lean/CPVerified/SegmentTree.lean) · [Notes](docs/segment_tree/formalization.md) |
| Lazy segment tree | [Specification](docs/lazy_segment_tree.md) | [Header](cpp/lazy_segment_tree.hpp) | [Implementation](rust/src/lazy_segment_tree.rs) | To be implemented |
| Binary search | [Specification](docs/binary_search.md) | [Header](cpp/binary_search.hpp) | [Implementation](rust/src/binary_search.rs) | [Proof](lean/CPVerified/BinarySearch.lean#L26) |

The C++ library uses C++20 or later. The Rust library is a standalone Cargo crate.
