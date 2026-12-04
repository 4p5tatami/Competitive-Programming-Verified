use num_traits::PrimInt;

/// Finds the first true position for a monotone predicate with `p(r)` true.
/// The caller may also use `r` as a sentinel.
///
/// # Panics
///
/// Panics if `l < r` and the interval width `r - l` cannot fit in `T`.
pub fn first_true<T, Pred>(l: T, r: T, p: Pred) -> T
where
    T: PrimInt,
    Pred: Fn(T) -> bool,
{
    if l >= r {
        return l;
    }

    let one = T::one();
    let width = r
        .checked_sub(&l)
        .expect("first_true interval width is out of range");
    let m = l + width / (one + one);
    if p(m) {
        first_true(l, m, p)
    } else {
        first_true(m + one, r, p)
    }
}
