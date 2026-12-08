use num_traits::PrimInt;

// The shared bits contribute twice to the sum, so only the differing bits
// need a right shift. A signed right shift rounds down even for negative sums.
fn midpoint<T: PrimInt>(l: T, r: T) -> T {
    (l & r) + ((l ^ r) >> 1)
}

/// For `l <= r` and `p` monotone on `l..r`, returns the first true position
/// in `l..r`, or `r` if none exists. The sentinel `r` is never passed to `p`.
pub fn first_true<T, Pred>(l: T, r: T, p: Pred) -> T
where
    T: PrimInt,
    Pred: Fn(T) -> bool,
{
    if l >= r {
        return l;
    }

    let one = T::one();
    let m = midpoint(l, r);
    if p(m) {
        first_true(l, m, p)
    } else {
        first_true(m + one, r, p)
    }
}
