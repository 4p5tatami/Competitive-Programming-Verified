# Segment Tree Formalization

The segment tree is formalized in Lean 4 using Mathlib's `Monoid`
typeclass. The formalization establishes the correctness of the
recursive tree structure, its cached aggregates, and its construction,
point update, and range query operations over an arbitrary monoid.
The proofs do not require the monoid operation to be commutative.

## Definitions and Invariants

### Abstract Sequence

The function `SegTree.toList` extracts the leaf values of a segment
tree in left-to-right order.

```lean
def SegTree.toList : SegTree α → List α
  | .leaf v => [v]
  | .node _ lc rc => lc.toList ++ rc.toList
```

This provides an abstract sequence representation against which
the correctness of segment tree operations can be specified,
independently of the tree's internal structure and cached aggregates.

### Aggregate

The function `SegTree.aggregate` recursively computes the aggregate
of the leaf values without relying on the cached values of
internal nodes.

```lean
def SegTree.aggregate [Monoid α] : SegTree α → α
  | .leaf v => v
  | .node _ lc rc => lc.aggregate * rc.aggregate
```

### Validity

A segment tree is valid if every internal node stores the
product of its children's cached values and both children
are themselves valid.

```lean
def SegTree.IsValid [Monoid α] : SegTree α → Prop
  | .leaf _ => True
  | .node v lc rc =>
    v = lc.value * rc.value ∧
    lc.IsValid ∧ rc.IsValid
```

Validity expresses the cached aggregate invariant throughout
the entire tree.

### Size

The size of a segment tree is defined as the number of leaves,
rather than the total number of nodes.

```lean
def SegTree.size : SegTree α → Nat
  | .leaf _ => 1
  | .node _ lc rc => lc.size + rc.size
```

### Balance

A segment tree is balanced if both of its subtrees are balanced
and the number of leaves in its left subtree is either equal to
or exactly one greater than that of its right subtree.

```lean
def SegTree.IsBalanced : SegTree α → Prop
  | .leaf _ => True
  | .node _ lc rc =>
    lc.IsBalanced ∧ rc.IsBalanced ∧
    (lc.size = rc.size ∨ lc.size = rc.size + 1)
```

This invariant captures the left-heavy partitioning used during
construction. It also establishes the structural correspondence
between the recursive subtrees and the midpoint-based interval
partitioning used by updates and queries.

### Height

The height of a segment tree is defined recursively, with
a leaf having height zero.

```lean
def SegTree.height : SegTree α → Nat
  | .leaf _ => 0
  | .node _ lc rc => max lc.height rc.height + 1
```

A tree is height-balanced if both of its subtrees are
height-balanced and their heights differ by at most one.

Size balance and height balance are distinct properties.
The formalization establishes that size balance implies
height balance for this representation.

## Correctness

Let $\mathcal{T}(S)$ denote the segment trees with values in $S$, and
let $S^*$ denote finite lists of elements of $S$. The aggregate and
construction propositions use a monoid on $S$.

### Aggregate Correctness

| Theorem | Proposition | Guarantee |
| --- | --- | --- |
| `value_eq_aggregate` | $\forall t \in \mathcal{T}(S),\ \mathrm{IsValid}(t) \Rightarrow \mathrm{value}(t) = \mathrm{aggregate}(t)$ | The cached value of a valid tree equals its recursively computed aggregate. |
| `aggregate_eq_prod` | $\forall t \in \mathcal{T}(S),\ \mathrm{aggregate}(t) = \mathrm{prod}(\mathrm{toList}(t))$ | The recursively computed aggregate equals the monoid product of the tree's leaf sequence. |
| `value_eq_prod` | $\forall t \in \mathcal{T}(S),\ \mathrm{IsValid}(t) \Rightarrow \mathrm{value}(t) = \mathrm{prod}(\mathrm{toList}(t))$ | The cached value of a valid tree equals the monoid product of its leaf sequence. |

### Structural Correctness

The following theorems establish fundamental properties
of the recursive representation. In the two subtree size propositions,
$t$ abbreviates $\mathrm{node}(v,lc,rc)$.

| Theorem | Proposition | Guarantee |
| --- | --- | --- |
| `size_pos` | $\forall t \in \mathcal{T}(S),\ 0 < \mathrm{size}(t)$ | Every segment tree contains at least one leaf. |
| `size_eq_length` | $\forall t \in \mathcal{T}(S),\ \mathrm{size}(t) = \lvert\mathrm{toList}(t)\rvert$ | The size of a tree equals the length of its abstract sequence. |
| `left_size` | $\forall v \in S,\ \forall lc,rc \in \mathcal{T}(S),\ \mathrm{IsBalanced}(t) \Rightarrow \mathrm{size}(lc) = \left\lceil \frac{\mathrm{size}(t)}{2} \right\rceil$ | The left subtree of a balanced internal node contains the ceiling of half its leaves. |
| `right_size` | $\forall v \in S,\ \forall lc,rc \in \mathcal{T}(S),\ \mathrm{IsBalanced}(t) \Rightarrow \mathrm{size}(rc) = \left\lfloor \frac{\mathrm{size}(t)}{2} \right\rfloor$ | The right subtree of a balanced internal node contains the floor of half its leaves. |

### Construction Correctness

The function `SegTree.build` constructs a segment tree from
a nonempty list. Nonemptiness is expressed as a proof argument,
ensuring that construction cannot be invoked on an empty list.
Construction recursively partitions the input into two
nonempty sublists, using the left-heavy partitioning rule.
Termination is established using the decreasing length
of the input list.

| Theorem | Proposition | Guarantee |
| --- | --- | --- |
| `build_toList` | $\forall a \in S^*,\ \lvert a\rvert > 0 \Rightarrow \mathrm{toList}(\mathrm{build}(a)) = a$ | Construction preserves every input element in its original order. |
| `build_valid` | $\forall a \in S^*,\ \lvert a\rvert > 0 \Rightarrow \mathrm{IsValid}(\mathrm{build}(a))$ | The constructed tree satisfies the cached aggregate invariant. |
| `build_balanced` | $\forall a \in S^*,\ \lvert a\rvert > 0 \Rightarrow \mathrm{IsBalanced}(\mathrm{build}(a))$ | The constructed tree satisfies the size balance invariant. |

Together with aggregate correctness, these properties establish
that the root of the constructed tree stores the monoid product
of the entire input sequence.

### Height and Balance Correctness

The formalization establishes the exact height of a balanced segment tree.

| Theorem | Proposition | Guarantee |
| --- | --- | --- |
| `height_eq_clog` | $\forall t \in \mathcal{T}(S),\ \mathrm{IsBalanced}(t) \Rightarrow \mathrm{height}(t) = \left\lceil \log_2 \mathrm{size}(t) \right\rceil$ | The height of a balanced tree equals the ceiling of the base-two logarithm of its size. |
| `isHeightBalanced_of_isBalanced` | $\forall t \in \mathcal{T}(S),\ \mathrm{IsBalanced}(t) \Rightarrow \mathrm{IsHeightBalanced}(t)$ | Size balance implies height balance. |
| `build_heightBalanced` | $\forall a \in S^*,\ \lvert a\rvert > 0 \Rightarrow \mathrm{IsHeightBalanced}(\mathrm{build}(a))$ | Construction produces a height-balanced tree. |

These results establish the structural foundation for the
logarithmic complexity of point updates and range queries.

### Point Update Correctness

The function `SegTree.update` implements a purely functional
point update. At each internal node, the algorithm uses the midpoint of the
current interval to determine which subtree contains the
update position. Only that subtree is recursively updated. The resulting internal node is reconstructed using the updated
child, the unchanged child, and their recomputed aggregate.

The correctness theorems establish both preservation of
the tree's invariants and correctness with respect to its
abstract sequence.

Fix a monoid on $S$. The propositions quantify over all $t \in \mathcal{T}(S)$,
$tl,tr,p \in \mathbb{N}$, and $x \in S$. Write
$t' = \mathrm{update}(t,tl,tr,p,x)$ and let
$\mathrm{set}(a,j,x)$ replace the element at zero-based index $j$ in $a$.

| Theorem | Proposition | Guarantee |
| --- | --- | --- |
| `update_size` | $\mathrm{size}(t') = \mathrm{size}(t)$ | Updating a tree preserves its number of leaves. |
| `update_valid` | $\mathrm{IsValid}(t) \Rightarrow \mathrm{IsValid}(t')$ | Updating a valid tree produces a valid tree. |
| `update_balanced` | $\mathrm{IsBalanced}(t) \Rightarrow \mathrm{IsBalanced}(t')$ | Updating a balanced tree produces a balanced tree. |
| `update_toList` | $\mathrm{IsBalanced}(t) \land \mathrm{size}(t) = tr-tl+1 \land tl \leq p \leq tr \Rightarrow \mathrm{toList}(t') = \mathrm{set}(\mathrm{toList}(t),p-tl,x)$ | Updating a tree corresponds to replacing the specified element of its abstract sequence. |

Let $t$ be a valid, balanced segment tree representing
the interval $[tl,tr]$, where

```math
\mathrm{size}(t) = tr - tl + 1.
```

For an update position $p \in [tl,tr]$ and a replacement value $x$, the updated tree satisfies

```math
\mathrm{size}(t') = \mathrm{size}(t),
```

```math
\mathrm{IsValid}(t'),
```

and

```math
\mathrm{IsBalanced}(t').
```

Let $a = \mathrm{toList}(t)$ and
$a' = \mathrm{toList}(t')$, using zero-based indexing
for the abstract sequences.

Then

```math
a'_j =
\begin{cases}
x & \text{if } j = p - tl, \\
a_j & \text{otherwise}.
\end{cases}
```

Thus, the update changes exactly the intended element while
preserving the remaining sequence, cached aggregate invariant,
and balance invariant.

Since size and balance are preserved, the exact height of
the tree is also preserved.

### Range Query Correctness

The function `SegTree.query` implements range aggregation
using the cached values of fully covered subtrees. Its correctness is specified independently through
`SegTree.querySpec`, which computes the expected result
directly from the abstract leaf sequence. The specification determines the intersection of the node
interval and the query interval, extracts the corresponding
subsequence using list operations, and computes its monoid
product.

Let

```math
L = \max(tl,l), \qquad R = \min(tr,r).
```

For $a = \mathrm{toList}(t)$, the specification is

```math
\mathrm{querySpec}(t,tl,tr,l,r)
=
\begin{cases}
e & \text{if } L > R, \\
\displaystyle\prod_{j=L-tl}^{R-tl} a_j
  & \text{otherwise}.
\end{cases}
```

Here, the abstract sequence $a$ uses zero-based indexing,
and the product is taken in increasing index order.

The theorem `query_correct` establishes that the recursive
query implementation equals this specification, assuming:

- The tree is valid.
- The tree is balanced.
- The node interval is well-formed: $tl \leq tr$.
- The node interval corresponds to the size of the tree:
  $\mathrm{size}(t) = tr - tl + 1$.

Under these assumptions,

```math
\mathrm{query}(t,tl,tr,l,r)
=
\mathrm{querySpec}(t,tl,tr,l,r).
```

The query interval may extend beyond the node interval.

Therefore, the correctness guarantee includes:

- Queries completely contained within the node interval.
- Queries partially overlapping the node interval.
- Queries completely covering the node interval.
- Disjoint queries.
- Empty query intervals.

The proof establishes correctness for arbitrary monoids,
including those whose operation is noncommutative.

### Compositional Correctness

The proof proceeds by induction on the list of updates.
`foldl_update_invariants` applies the point update theorems at each
step. `query_after_updates` combines this result with the construction
theorems and `query_correct`.

Fix a monoid on $S$ and a size $n$. Let
$((p_1,x_1),\ldots,(p_k,x_k))$ be a sequence of assignments with
$1 \leq p_i \leq n$ and $x_i \in S$ for each $i$. Starting from a
tree $t$ and a list $a$, define $t^{(0)} = t$ and $a^{(0)} = a$. For
$i = 1,\ldots,k$, define

```math
\begin{aligned}
t^{(i)} &= \mathrm{update}(t^{(i-1)},1,n,p_i,x_i), \\
a^{(i)} &= \mathrm{set}(a^{(i-1)},p_i-1,x_i).
\end{aligned}
```

Here $\mathrm{set}$ uses zero-based indices. The final tree and list
are $t' = t^{(k)}$ and $a' = a^{(k)}$, respectively.

In the first proposition, take $a = \mathrm{toList}(t)$. In the
second, start from a nonempty list $a$ of length $n$ and take
$t = \mathrm{build}(a)$. For any query bounds $l,r \in \mathbb{N}$,
let $L = \max(1,l)$ and $R = \min(n,r)$. The product is taken in
increasing index order and equals the identity if $L > R$.

| Theorem | Proposition | Guarantee |
| --- | --- | --- |
| `foldl_update_invariants` | $\mathrm{IsValid}(t) \land \mathrm{IsBalanced}(t) \land \mathrm{size}(t) = n$ <br> $\Rightarrow \mathrm{IsValid}(t') \land \mathrm{IsBalanced}(t') \land \mathrm{size}(t') = n \land \mathrm{toList}(t') = a'$ | A sequence of valid point updates preserves validity, balance, and size, and produces the same leaf sequence as updating the list directly. |
| `query_after_updates` | $\mathrm{query}(t',1,n,l,r) = \prod_{i=L}^{R} a'_{i-1}$ | After building from a nonempty list and applying any sequence of valid point updates, a query returns the product over the corresponding slice of the updated list. |

## Scope of Verification

The formalization establishes:

- Correctness of cached aggregates over arbitrary monoids.
- Preservation of input elements and their order during construction.
- Structural balance of constructed trees.
- Exact logarithmic height and height balance.
- Correctness of point updates with respect to the abstract sequence.
- Preservation of structural and aggregate invariants under updates.
- Correctness of range queries with respect to an independent
  list-based specification.
- End-to-end correctness of queries after construction and any finite
  sequence of valid point updates.
- Termination of the recursive Lean definitions.

The following are outside the current scope of verification:

- Formal bounds on operation counts and runtime complexity.
- Machine-checked correspondence with C++ and Rust language semantics.
- Fixed-width integer arithmetic and overflow behavior.
- Memory allocation, ownership, and runtime memory safety.
- Refinement to an array-backed segment tree representation.

The correctness theorems apply directly to the Lean model.
The executable C++ and Rust implementations follow the same
recursive algorithms. See the [implementation comparison](segment_tree.md#implementation-comparison).