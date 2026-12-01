# Segtree

It is the data structure for [monoids](https://en.wikipedia.org/wiki/Monoid) $(S, \cdot: S \times S \to S, e \in S)$, i.e., the algebraic structure that satisfies the following properties.

- associativity: $(a \cdot b) \cdot c$ = $a \cdot (b \cdot c)$ for all $a, b, c \in S$
- existence of the identity element: $a \cdot e$ = $e \cdot a$ = $a$ for all $a \in S$

Given an array $a$ of length $n$, it processes the following queries in $O(\log n)$ time.

- Updating an element
- Calculating the product of the elements of an interval

For simplicity, in this document, we assume that `merge`, element copies, and assignments work in constant time. If these operations work in $O(T)$ time, each time complexity appear in this document is multipled by $O(T)$.

## Constructor

| C++ | Rust |
| --- | --- |
| `segtree(int n, T id, F merge)` | `SegTree::new(n: usize, id: T, merge: F) -> Self` |

The following should be defined.

- The type `T`
- The binary operation `merge`
- The identity element `id`

For example, for Range Minimum Query, the definitions are as follows.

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

It creates an array `a` of length `n`. All the elements are initialized to `id`.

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

It returns $a_L \cdot \ldots \cdot a_R$, assuming the properties of the monoid. It returns `id` if $L > R$.

### Constraints

- $[l,r]$, $L = \max(1,l)$, $R = \min(n,r)$

### Complexity

- $O(\log n)$

## Formalization

To be implemented.

## Reference

This page follows the wording and layout of the [AtCoder Library segment tree documentation](https://atcoder.github.io/ac-library/production/document_en/segtree.html).
