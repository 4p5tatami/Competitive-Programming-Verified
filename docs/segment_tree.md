# Binary Search

Let $P : \{0, 1, \ldots, n-1\} \to \{0, 1\}$ be a boolean predicate defined on $0, 1, \ldots, n-1$ such that it is monotonously increasing, that is

$$
P(l) \leq P(l + 1) \leq \cdots \leq P(r).
$$

This can be expressed via the following formal logic:
$$
\forall i, j \in \mathbb{Z}, \quad i \le j \implies (P(i) \implies P(j)).
$$

Binary search finds the partition point of a half-open interval $[l, r)$
with respect to the predicate $P$. It is particularly useful when the
computation of $P(x)$ requires too much time to actually compute it for
every possible value.

Proof of correctness supposing a transition point exists, that is $f(0) = 0$ and $f(n-1) = 1$: The implementation maintains the *loop invariant* $f(l) = 0, f(r) = 1$. When $r-l > 1$, the choice of $m$ means $r-l$ will always decrease. The loop terminates when $r-l = 1$, giving us our desired transition point.


## first_true

| C++ | Rust |
| --- | --- |
| `T first_true(T l, T r, Pred pred)` | `first_true(l: T, r: T, pred: Pred) -> T` |

The following should be defined:

- The integer type `T`
- The boolean predicate `pred`

### Constraints

- $l \leq r$
- $P$ is monotonically increasing.

### Return value

It returns the smallest integer $ans \in [l, r)$ such that
$P(ans) = 1$, or $r$ if no such integer exists.

In other words, the returned value $ans$ satisfies the following properties:

- $l \leq ans \leq r$.
- If $ans < r$, then $P(ans) = 1$.
- $P(i) = 0$ for every $l \leq i < ans$.

The right endpoint $r$ acts as a sentinel and is never evaluated
by the predicate.

### Complexity

- $O(\log(r-l+1))$ predicate evaluations.

## Formalization

The algorithm is formalized in Lean 4 over the integers $\mathbb{Z}$
with an arbitrary decidable predicate $P : \mathbb{Z} \to \mathrm{Prop}$.

### Termination

When $l < r$, the midpoint is chosen as

$$
m = l + \left\lfloor \frac{r-l}{2} \right\rfloor.
$$

If $P(m)$ holds, the search continues in $[l, m)$.
Otherwise, the search continues in $[m+1, r)$.

In both cases, the interval length $r-l$ strictly decreases.
Termination is established using the well-founded measure
`(r - l).toNat`.

### Correctness

The correctness of the algorithm is established using functional
induction on the recursive definition of `firstTrue`.

- `IsMonotone` defines the monotonicity of the predicate.
- `IsFirstTrue` defines the properties of a correct return value.
- `firstTrue_correct` proves that `firstTrue` satisfies `IsFirstTrue`
  under the stated constraints.

The complexity bound has not been formally verified.

## Reference

The formulation of binary search over an arbitrary monotone predicate
follows the [CP-Algorithms binary search documentation](https://cp-algorithms.com/num_methods/binary_search.html).