## Binary Search

Let $P : \mathbb{Z} \to \{0, 1\}$ be a boolean predicate that is
nondecreasing on the interval $[l, r)$. If $l < r$, then

$$
P(l) \le P(l+1) \le \cdots \le P(r-1).
$$

This can be expressed as the following proposition:

$$
\forall i, j \in \mathbb{Z}, \quad l \le i \le j < r \implies (P(i) \implies P(j)).
$$

Binary search finds the partition point of a half-open interval $[l, r)$
with respect to the predicate $P$. It is particularly useful when evaluating 
$P(x)$ for every possible $x$ is computationally infeasible.

Given $l \le r$, binary search finds the smallest integer $ans \in [l, r)$
such that $P(ans) = 1$, or returns $r$ if no such integer exists.
In other words, the returned value $ans$ satisfies the following properties:

- $l \le ans \le r$.
- If $ans < r$, then $P(ans) = 1$.
- $P(i) = 0$ for every $l \le i < ans$.

This can be expressed as the following proposition:

$$
\begin{aligned}
& l \le \mathrm{ans} \le r \\
& {}\land (\mathrm{ans} < r \implies P(\mathrm{ans})) \\
& {}\land \bigl(\forall i \in \mathbb{Z},\; (l \le i < \mathrm{ans}) \implies \neg P(i)\bigr).
\end{aligned}
$$

The right endpoint $r$ acts as a sentinel and is never evaluated by
the predicate. If $P$ is $0$ throughout the interval or the interval 
is empty ($l = r$), the algorithm returns $r$.

### Implementations

- [C++](../cpp/binary_search.hpp)
- [Rust](../rust/src/binary_search.rs)
- [Lean implementation and proof](../lean/CPVerified/BinarySearch.lean)

### Formalization

The implementation maintains the invariant that the partition point
lies within the current candidate interval $[l, r]$, where $r$ is
the sentinel of the current half-open search interval.

When $l < r$, we choose the midpoint

```math
m = \left\lfloor \frac{l+r}{2} \right\rfloor.
```

If $P(m) = 1$, the partition point lies in $[l, m]$, and we
continue searching in $[l, m)$ with $m$ as the new sentinel.

Otherwise, by monotonicity, $P(i) = 0$ for every $l \le i \le m$, and
the partition point lies in $[m+1, r]$. We therefore continue
searching in $[m+1, r)$.

In both cases, the invariant is preserved and the interval length
$r-l$ strictly decreases. The algorithm terminates when $l=r$,
giving us the desired partition point.

Correctness is proved for the mathematical algorithm over Lean's
unbounded `Int` by functional induction on `firstTrue`, assuming the
predicate is nondecreasing on $[l, r)$. Termination uses the
well-founded measure $(r-l).\mathrm{toNat}$.

### Implementation-Specific Constraints

Lean computes the midpoint as `(l + r) / 2` on unbounded integers.
Division by the positive integer $2$ rounds down, including for
negative sums.

C++ uses `std::midpoint(l, r)`, which rounds toward the first
argument. Since the algorithm only computes a midpoint when $l < r$,
rounding toward $l$ rounds down, giving the same result as Lean
without overflowing.

Rust's generic `midpoint` helper computes
`(l & r) + ((l ^ r) >> 1)`. The shared bits contribute twice to
the sum. Shifting the differing bits right divides their contribution
by two and rounds down, including when a signed result is negative.
This gives the same midpoint as Lean without forming the full sum
or the interval width. For example, the midpoint of $-4$ and $-1$
is $-3$.

In both implementations $l \le m < r$, so the successor $m+1$ fits
in the endpoint type. The formal proof covers the algorithm over
Lean’s unbounded integers.

### Complexity

The candidate interval starts with $r-l+1$ positions, including the
sentinel. Each step reduces its size to at most half, rounded up. After
$h$ steps, at most $\lceil (r-l+1)/2^h \rceil$ candidates remain.

One candidate remains once $2^h \ge r-l+1$. Taking $\log_2$ gives at
most $\lceil \log_2(r-l+1) \rceil$ steps, so binary search uses
$O(\log(r-l+1))$ predicate evaluations.

A Lean proof of the $\lceil \log_2(r-l+1) \rceil$ bound on predicate evaluations is planned.

### Example

Solution of [Leetcode 153](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array) using cp::first_true:

```cpp
// Leetcode 153: Find Minimum in Rotated Sorted Array

class Solution {
public:
    int findMin(vector<int>& nums) {
        int n = nums.size();
        int ans = cp::first_true(0, n, [&](int x){ return nums[x] < nums[0]; });
        return nums[ans % n];
    }
};
```
