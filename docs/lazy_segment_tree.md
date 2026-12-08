# Lazy Segment Tree

It is a data structure defined over a monoid $(S,\cdot,e)$, where
$\cdot:S\times S\to S$ and $e\in S$, together with a set $F$ of
length-dependent mappings $f:S\times\mathbb{N}\to S$, where the
second argument represents the segment length.

The following properties must hold:

- **Identity:** $F$ contains the identity mapping $\mathrm{id}$, such that $\forall x\in S,\ \forall k\geq 1,\ \mathrm{id}(x,k)=x$.
- **Closure under composition:** $\forall f,g\in F,\ f\circ g\in F$, where $(f\circ g)(x,k)=f(g(x,k),k)$.
- **Distributivity:** Every mapping in $F$ distributes over the monoid operation with respect to segment lengths, i.e., $\forall f\in F,\ \forall x,y\in S,\ \forall m,n\geq 1,$
  $f(x\cdot y,m+n)=f(x,m)\cdot f(y,n)$.

Given an array of $N$ elements of $S$, it supports the following operations in $O(\log N)$ time:

- **Range update:** Apply a mapping $f\in F$ to every element in a given interval, i.e., $a_i := f(a_i,1)$.
- **Range query:** Compute the aggregate of the elements in a given interval under the monoid operation $\cdot$.

In this document, we assume that the operations `merge`, `apply`, and `compose` work in constant time. If they work in $O(T)$ time, each time complexity in this document is multiplied by $O(T)$.

## Constructor

The following types, values, and functions must be defined:

- The type `T` representing the elements of the monoid $S$.
- The type `U` representing the mappings in $F$.
- The identity element `id` of the monoid $S$.
- The identity mapping `lazy_id` of $F$.
- The binary operation `merge(x, y)` that returns $x \cdot y$.
- The function `apply(x, f, k)` that returns $f(x, k)$, where
  $k$ is the length of the segment represented by $x$.
- The function `compose(f, g)` that returns $f \circ g$,
  i.e., applies $g$ first and then $f$.

Creates a lazy segment tree of length $n$, with all elements
initialized to `id` and all pending updates initialized to `lazy_id`.

Examples for range addition and range sum queries:

### C++
```cpp
#include <cassert>

#include <lazy_segment_tree.hpp>

int main(){

    auto add = [](long long a, long long b){ return a + b; };
    auto apply = [](long long sum, long long delta, int len){ return sum + delta * len; };
    cp::segtree_lazy seg(4, 0LL, 0LL, add, apply, add);

    assert(seg.query(1, 4) == 0);
    seg.update(2, 4, 5);
    assert(seg.query(3, 4) == 10);

}
```

### Rust
```rust
use cp_verified::LazySegTree;

fn main() {
    let add = |a: i64, b: i64| a + b;
    let apply = |sum: i64, delta: i64, len: usize| sum + delta * len as i64;
    let mut seg = LazySegTree::new(4, 0, 0, add, apply, add);

    assert_eq!(seg.query(1, 4), 0);
    seg.update(2, 4, 5);
    assert_eq!(seg.query(3, 4), 10);
}
```

### Constraints

- $1 \leq n \leq 10^8$

### Complexity

- Time: $O(n)$
- Space: $O(n)$

## build

| C++ | Rust |
| --- | --- |
| `void build(std::span<const T> v)` | `build(&mut self, v: &[T])` |

It replaces the contents of `a` with `v` and clears all pending updates.

### Constraints

- `v.size() == n` (C++), `v.len() == n` (Rust)
- $a_i = v[i-1]$ for $1 \leq i \leq n$

### Complexity

- $O(n)$

## update

| C++ | Rust |
| --- | --- |
| `void update(int l, int r, U f)` | `update(&mut self, l: usize, r: usize, f: U)` |

Let $L = \max(1,l)$ and $R = \min(n,r)$. It applies `apply(a[i], f, 1)` to each element from $L$ through $R$. If $L > R$, there is nothing to update.

### Complexity

- $O(\log n)$

## query

| C++ | Rust |
| --- | --- |
| `T query(int l, int r)` | `query(&mut self, l: usize, r: usize) -> T` |

Let $L = \max(1,l)$ and $R = \min(n,r)$. It returns the left-to-right fold of $a_L, \ldots, a_R$ under $\cdot$, starting from `id`, or `id` if $L > R$.

### Complexity

- $O(\log n)$

## Formalization

To be implemented.

## Notes

This doc's layout deliberately differs from that of `segment_tree.md`, as its formalization have not been planned or implemented yet.

## Reference

This page follows the layout of the [AtCoder Library lazy segment tree documentation](https://atcoder.github.io/ac-library/production/document_en/lazysegtree.html).