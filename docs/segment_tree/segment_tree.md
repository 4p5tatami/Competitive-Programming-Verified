# Segment Tree

## Mathematical Foundations 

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

## Tree Representation

A segment tree is represented as a recursive full binary tree, where
each node corresponds to an inclusive interval $[tl, tr]$ of the
underlying array.

- **Leaf:** Represents a singleton interval $[i, i]$ and stores $a_i$.
- **Internal node:** Contains a left child, a right child, and a cached
  aggregate of the values represented by its children.

### Interval Partitioning

The root represents the interval $[1, n]$. For every internal node
representing $[tl, tr]$, the midpoint is defined as

```math
tm = \left\lfloor \frac{tl + tr}{2} \right\rfloor.
```

The interval is partitioned into two disjoint subintervals:

- Left subtree: $[tl, tm]$
- Right subtree: $[tm + 1, tr]$

For an interval of length $k = tr - tl + 1$, the left and right
subtrees contain $\lceil k/2 \rceil$ and $\lfloor k/2 \rfloor$
leaves, respectively. Thus, when the interval length is odd, the
left subtree receives the extra element.

For example, a segment tree constructed from five elements has
the following structure:

```text
                  [1, 5]
                 /      \
            [1, 3]      [4, 5]
            /    \       /    \
        [1, 2]  [3, 3] [4, 4] [5, 5]
         /   \
     [1, 1] [2, 2]
```

The interval boundaries are not stored in the nodes. They are
passed explicitly during updates and queries and determined
recursively through midpoint partitioning.

### Cached Aggregate Invariant

Let $\mathrm{value}(t)$ denote the value stored at the root
of a subtree $t$.

For every leaf representing the singleton interval $[i, i]$,

```math
\mathrm{value}(t) = a_i.
```

For every internal node with children $lc$ and $rc$,

```math
\mathrm{value}(t) =
\mathrm{value}(lc) \cdot \mathrm{value}(rc).
```

Consequently, a valid segment tree node representing $[tl, tr]$
stores the aggregate

```math
\mathrm{value}(t) =
a_{tl} \cdot a_{tl+1} \cdots a_{tr}.
```

The aggregation order is preserved from left to right. Since
commutativity is not required by the monoid, the order of the
operands must not be reversed.

### Structural Properties

A segment tree constructed from $n \geq 1$ elements contains:

- $n$ leaf nodes.
- $n-1$ internal nodes.
- $2n-1$ nodes in total.

The recursive partitioning ensures that the number of leaves in
the left subtree of every internal node is either equal to or
exactly one greater than that of its right subtree.

With the height of a leaf defined as $0$, the height of the
constructed tree is

```math
h = \lceil \log_2 n \rceil.
```

This logarithmic height enables efficient point updates and
range queries.

## Implementations

The segment tree is implemented in Lean, C++, and Rust using
the same recursive tree representation, interval partitioning,
and aggregation order.

### Lean

The formal model is defined as an inductive type:

```lean
inductive SegTree (α : Type) where
  | leaf : α → SegTree α
  | node : α → SegTree α → SegTree α → SegTree α
```

A leaf stores a single element, while an internal node stores
a cached aggregate and two recursively defined subtrees.

The monoid operation and identity element are supplied through
Mathlib's `Monoid` typeclass.

All operations are purely functional. In particular, an update
returns a new tree without modifying the original tree.

### C++

The C++ implementation represents each node as a struct containing
a cached aggregate and two exclusively owned child pointers.

```cpp
template<typename T, typename F>
struct segtree {
    T id;
    F merge;
    T val;
    std::unique_ptr<segtree> lc, rc;

    // ...
};
```

A leaf has two null child pointers, whereas an internal node
has two non-null child pointers. The monoid operation and identity element are supplied explicitly
and stored in each node. Updates are performed in place, reusing the existing nodes
without allocating new ones. Exclusive ownership through
`std::unique_ptr` ensures automatic memory reclamation.

### Rust

The Rust implementation uses an enum to distinguish between
leaf and internal nodes.

```rust
enum Node<T> {
    Leaf(T),
    Branch(T, Box<Node<T>>, Box<Node<T>>),
}
```

This representation closely follows Lean's inductive definition.
Child nodes are exclusively owned through `Box`. The monoid operation and identity element are stored separately
from the recursive node structure.

```rust
pub struct SegTree<T, F> {
    root: Node<T>,
    id: T,
    merge: F,
}
```

Updates mutate the tree in place through a mutable reference, reusing
the existing nodes without allocating new ones.

### Implementation Comparison

| Property | Lean | C++ | Rust |
| --- | --- | --- | --- |
| Node representation | Inductive type | Struct | Enum |
| Child representation | Recursive values | `std::unique_ptr` | `Box` |
| Leaf representation | `leaf` constructor | Null children | `Leaf` variant |
| Internal node representation | `node` constructor | Non-null children | `Branch` variant |
| Monoid specification | `Monoid` typeclass | Explicit operation and identity | Explicit operation and identity |
| Monoid storage | Typeclass instance | Per node | Per tree |
| Build and update semantics | Functional | In-place mutation | In-place mutation |
| Ownership | Managed by Lean | Exclusive | Exclusive |
| Persistence | Yes | No | No |

Despite differences in ownership and mutation semantics, the
three implementations follow the same recursive algorithms.

The C++ and Rust implementations are designed to produce
the same abstract tree after an update as the functional
Lean implementation. Preserving previous versions of the
tree is not required by the segment tree specification.

The correctness proofs apply directly to the Lean model.
The correspondence between this model and the C++ and Rust
implementations is justified by their shared recursive structure
and algorithms.

## API Reference

All implementations use one-based indexing and inclusive intervals.
For a tree constructed from $n$ elements, the root interval is $[1,n]$.

The type `T` (or `α` in Lean), the binary operation, and the identity
element must satisfy the monoid axioms.

The complexity bounds below assume that the monoid operation and
the copying of individual values take $O(1)$ time.

### Constructor

| Language | Signature |
| --- | --- |
| Lean | `SegTree.leaf (v : α) : SegTree α` |
| C++ | `segtree(T id, F merge)` |
| Rust | `SegTree::new(id: T, merge: F) -> Self` |

Creates a single leaf containing the identity element in C++ and
Rust. In Lean, the `leaf` constructor accepts an arbitrary value,
and an identity-valued leaf can be constructed using `SegTree.leaf 1`.

The following must be specified:

- The element type.
- The binary operation `merge`.
- The identity element `id`.

In Lean, the operation and identity are supplied implicitly through
the `Monoid` typeclass.

#### Example: Range Minimum Query

**C++**

```cpp
#include <algorithm>
#include <limits>
#include <vector>

#include <segment_tree.hpp>

auto merge = [](int a, int b){ return std::min(a, b); };
int id = std::numeric_limits<int>::max();

cp::segtree seg(id, merge);
```

**Rust**

```rust
use std::cmp::min;
use cp_verified::SegTree;

let id = i32::MAX;
let mut seg = SegTree::new(id, min);
```

#### Complexity

- Time: $O(1)$
- Space: $O(1)$

### build

| Language | Signature |
| --- | --- |
| Lean | `SegTree.build a h` |
| C++ | `void build(std::span<const T> a)` |
| Rust | `build(&mut self, a: &[T])` |

Constructs a segment tree from a sequence of $n$ elements, where
$a_i$ corresponds to the element at index $i-1$ in the input sequence.

The input is recursively partitioned into two subsequences until
each subsequence contains exactly one element. For a subsequence
of length $k$, the left and right subsequences have lengths
$\lceil k/2 \rceil$ and $\lfloor k/2 \rfloor$, respectively.

Each internal node caches the merge of its children's values.

#### Constraints

- $n \geq 1$.
- Lean requires a proof `h` that the input list is nonempty.
- C++ throws `std::invalid_argument` for an empty span.
- Rust panics for an empty slice.

#### Build Semantics

Lean returns a tree. C++ and Rust replace the contents of the existing
tree using the operation and identity supplied at construction. The
resulting tree stores the input in its original order with all
aggregates computed. After a rebuild, use the new length $n$ for the
root bounds $[1,n]$.

#### Example

**C++**

```cpp
std::vector<int> a = {5, 3, 8, 1, 4};

seg.build(a);
```

**Rust**

```rust
let a = [5, 3, 8, 1, 4];

seg.build(&a);
```

#### Complexity

- Time in C++ and Rust: $O(n)$ to build the new tree. Splitting a span or slice takes constant time. Replacing a tree of size $m$ also takes $O(m)$ time to destroy its old nodes.
- Time in Lean: $O(n \log n)$. Computing list lengths and splitting lists takes linear time in the total number of elements at each level.
- Space for the resulting tree: $O(n)$.
- Auxiliary recursion stack for the tree traversal: $O(\log n)$. Lean also uses $O(n)$ auxiliary space for intermediate lists. Destroying the previous C++ or Rust tree uses $O(\log m)$ stack space.

### update

| Language | Signature |
| --- | --- |
| Lean | `SegTree.update t tl tr pos val` |
| C++ | `void update(int tl, int tr, int pos, T new_val)` |
| Rust | `update(&mut self, tl: usize, tr: usize, pos: usize, val: T)` |

Assigns `val` to $a_{pos}$.

Starting from the root, the algorithm recursively descends into
the subtree containing `pos`. Once the corresponding leaf is
reached, its value is replaced.

The cached aggregates of all nodes along the traversal path are
recomputed in bottom-up order. Nodes outside this path remain
unchanged.

#### Constraints

- $1 \leq tl \leq tr$.
- $tl \leq pos \leq tr$.
- $[tl,tr]$ must describe the subtree on which the operation
  is invoked.
- At the root, $tl = 1$ and $tr = n$.

C++ checks the interval ordering and update position, throwing
`std::invalid_argument` or `std::out_of_range` when the corresponding
constraints are violated.

Rust panics if the update position is outside `tl..=tr`.
The caller still supplies bounds that describe the subtree.
The Lean correctness theorems explicitly require the relevant
preconditions.

#### Update Semantics

- **Lean:** Returns a new tree without modifying the original tree.
- **C++ and Rust:** Mutate the existing tree in place.

The C++ and Rust implementations do not allocate new tree nodes
during an update.

#### Example

Assign $2$ to the third element of a segment tree containing
five elements.

**Lean**

```lean
let t' := t.update 1 5 3 2
```

**C++**

```cpp
seg.update(1, 5, 3, 2);
```

**Rust**

```rust
seg.update(1, 5, 3, 2);
```

#### Complexity

- Time: $O(\log n)$
- Auxiliary recursion stack: $O(\log n)$
- Newly constructed tree nodes:
  - Lean: $O(\log n)$
  - C++: $O(1)$ (no new nodes)
  - Rust: $O(1)$ (no new nodes)

### query

| Language | Signature |
| --- | --- |
| Lean | `SegTree.query t tl tr l r` |
| C++ | `T query(int tl, int tr, int l, int r)` |
| Rust | `query(&self, tl: usize, tr: usize, l: usize, r: usize) -> T` |

Computes the aggregate of the elements in the intersection of
the query interval $[l,r]$ and the node interval $[tl,tr]$.

For each visited node, the algorithm considers three cases:

- **No overlap:** Return the identity element.
- **Complete overlap:** Return the cached aggregate.
- **Partial overlap:** Recursively query both children and merge
  their results in left-to-right order.

#### Constraints

- $1 \leq tl \leq tr$.
- $[tl,tr]$ must describe the subtree on which the operation
  is invoked.
- At the root, $tl = 1$ and $tr = n$.
- The query interval may extend beyond the node interval.

C++ throws `std::invalid_argument` if $tl < 1$ or $tr < tl$.

#### Return Value

Let

```math
L = \max(tl,l), \qquad R = \min(tr,r).
```

The result is defined as

```math
\mathrm{query}(t,tl,tr,l,r) =
\begin{cases}
e & \text{if } L > R, \\
a_L \cdot a_{L+1} \cdots a_R & \text{otherwise}.
\end{cases}
```

The order of aggregation is preserved. The operation does not
require the monoid to be commutative.

#### Example

Query the aggregate of the elements in $[2,4]$ from a segment
tree containing five elements.

**Lean**

```lean
t.query 1 5 2 4
```

**C++**

```cpp
auto result = seg.query(1, 5, 2, 4);
```

**Rust**

```rust
let result = seg.query(1, 5, 2, 4);
```

#### Complexity

- Time: $O(\log n)$
- Auxiliary recursion stack: $O(\log n)$
- Newly allocated tree nodes: None

### Implementation-Specific Constraints

Lean uses natural numbers (`Nat`) for interval boundaries and
positions, whereas C++ uses `int` and Rust uses `usize`.

Lean's natural-number arithmetic is not subject to fixed-width
integer overflow. The executable implementations must account
for the limitations of their respective integer types.

C++ uses `std::midpoint(tl, tr)` and Rust uses `tl.midpoint(tr)` to
compute the midpoint without overflowing. For valid node bounds
$1 \leq tl \leq tr$, C++ rounds toward the first argument and Rust's
unsigned midpoint rounds down. Both therefore return
$\lfloor (tl + tr)/2 \rfloor$, the same value as Lean's
`(tl + tr) / 2` on natural numbers.

The monoid operation must also respect the numeric limits of
the underlying element type in the executable implementations.

The caller is responsible for ensuring that the supplied node
interval matches the actual subtree structure. Checking the
ordering of the interval boundaries alone does not establish
this correspondence.

### Complexity Summary

| Operation | Time | Auxiliary Space |
| --- | --- | --- |
| Constructor | $O(1)$ | $O(1)$ |
| build | C++ and Rust: $O(n)$<br>Lean: $O(n \log n)$ | C++ and Rust: $O(\log n)$<br>Lean: $O(n)$ |
| update | $O(\log n)$ | $O(\log n)$ |
| query | $O(\log n)$ | $O(\log n)$ |

The build row gives the cost of constructing the new tree. Rebuilding
in C++ or Rust also incurs the cost of destroying the previous tree.

The space required to store a constructed segment tree is $O(n)$.

These bounds follow from the logarithmic height of the tree and the costs of the operations at each node. 
A formalization of the operation counts themselves are also planned.

## Formalization

The Lean model proves correctness of construction, point updates, and
range queries over an arbitrary monoid.

- [Lean formalization](../../lean/CPVerified/SegmentTree.lean)
- [Formalization notes](formalization.md)
