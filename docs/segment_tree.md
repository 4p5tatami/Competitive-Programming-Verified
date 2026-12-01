# Segment Tree

It is a data structure defined over a [monoid](https://en.wikipedia.org/wiki/Monoid)
$(S, \cdot, e)$, where $\cdot: S \times S \to S$ and $e \in S$,
satisfying the following properties:

- **Associativity:** $\forall x, y, z \in S,\ (x \cdot y) \cdot z = x \cdot (y \cdot z)$.
- **Identity:** $\forall x \in S,\ x \cdot e = e \cdot x = x$.

Given an array $a$ of length $n$ containing elements of $S$,
it supports the following operations in $O(\log n)$ time:

- **Point update:** Replace the element at a given index with a new value.
- **Range query:** Compute the aggregate of the elements in a given interval
  under the monoid operation $\cdot$.

## Constructor

| C++ | Rust |
| --- | --- |
| `segtree(int n, T id, F merge)` | `SegTree::new(n: usize, id: T, merge: F) -> Self` |

The following should be defined:

- The type `T`
- The binary operation `merge`
- The identity element `id`

Creates a segment tree of length `n`, with all elements initialized to `id`.

Examples for Range Minimum Query:

### C++
```cpp
#include <algorithm>
#include <limits>

#include <segment_tree.hpp>

auto merge = [](int a, int b){ return std::min(a, b); };
int id = std::numeric_limits<int>::max();
cp::segtree seg(10, id, merge);
```
### Rust
```rust
use std::cmp::min;

use cp_verified::SegTree;

fn main() {
    let id = i32::MAX;
    let _seg = SegTree::new(10, id, min);
}
```

### Constraints

- $1 \leq n \leq 10^8$

### Complexity

- $O(n)$

## build

| C++ | Rust |
| --- | --- |
| `void build(std::span<const T> v)` | `build(&mut self, v: &[T])` |

It replaces the contents of `a` with `v`.

### Constraints

- `v.size() == n` (C++), `v.len() == n` (Rust)
- $a_i = v[i-1]$ for $1 \leq i \leq n$

### Complexity

- $O(n)$

## update

| C++ | Rust |
| --- | --- |
| `void update(int p, T x)` | `update(&mut self, p: usize, x: T)` |

It assigns $x$ to `a[p]`.

### Constraints

- $1 \leq p \leq n$

### Complexity

- $O(\log n)$

## query

| C++ | Rust |
| --- | --- |
| `T query(int l, int r)` | `query(&self, l: usize, r: usize) -> T` |

### Constraints

- None.

### Return value

Let $L = \max(1,l)$ and $R = \min(n,r)$. It returns the left-to-right fold of $a_L, \ldots, a_R$ under $\cdot$, starting from `id`, or `id` if $L > R$.

### Complexity

- $O(\log n)$

## Formalization

To be implemented.

## Reference

This page follows the layout of the [AtCoder Library segment tree documentation](https://atcoder.github.io/ac-library/production/document_en/segtree.html).
