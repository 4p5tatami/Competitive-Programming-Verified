/// A lazy segment tree with one-based inclusive bounds.
pub struct LazySegTree<T, U, Merge, Apply, Compose>
where
    T: Copy,
    U: Copy + PartialEq,
{
    t: Vec<T>,
    lazy: Vec<U>,
    n: usize,

    id: T,
    lazy_id: U,

    merge: Merge,
    apply: Apply,
    compose: Compose,
}

impl <T, U, Merge, Apply, Compose> LazySegTree<T, U, Merge, Apply, Compose>
where
    T: Copy,
    U: Copy + PartialEq,
    Merge: Fn(T, T) -> T,
    Apply: Fn(T, U, usize) -> T,
    Compose: Fn(U, U) -> U,
{
    /// Creates `n` positions initialized to `id`.
    /// `compose(f, g)` applies `g` first, then `f`.
    /// Panics if `n` is outside `1..=100_000_000`.
    pub fn new(n: usize, id: T, lazy_id: U, merge: Merge, apply: Apply, compose: Compose) -> Self {
        const MAX_N: usize = 100_000_000;
        assert!((1..=MAX_N).contains(&n), "LazySegTree::new expected n in 1..={MAX_N}, got {n}");

        Self {
            t: vec![id; 4 * n + 5],
            lazy: vec![lazy_id; 4 * n + 5],
            n,
            id,
            lazy_id,
            merge,
            apply,
            compose,
        }
    }

    fn build_rec(&mut self, a: &[T], v: usize, tl: usize, tr: usize) {
        self.lazy[v] = self.lazy_id;
        if tl == tr {
            self.t[v] = a[tl - 1];
            return;
        }

        let tm = (tl + tr) / 2;

        self.build_rec(a, v * 2, tl, tm);
        self.build_rec(a, v * 2 + 1, tm + 1, tr);

        self.t[v] = (self.merge)(self.t[v * 2], self.t[v * 2 + 1]);
    }

    /// Replaces the contents with `a` and clears pending updates.
    /// Panics if `a` does not have exactly `n` elements.
    pub fn build(&mut self, a: &[T]) {
        assert_eq!(a.len(), self.n, "LazySegTree::build requires exactly n elements");
        self.build_rec(a, 1, 1, self.n);
    }

    fn push(&mut self, v: usize, tl: usize, tr: usize) {
        if self.lazy[v] == self.lazy_id {
            return;
        }

        self.t[v] = (self.apply)(self.t[v], self.lazy[v], tr - tl + 1);

        if tl != tr {
            self.lazy[v * 2] = (self.compose)(self.lazy[v], self.lazy[v * 2]);
            self.lazy[v * 2 + 1] = (self.compose)(self.lazy[v], self.lazy[v * 2 + 1]);
        }

        self.lazy[v] = self.lazy_id;
    }

    fn update_rec(
        &mut self,
        v: usize,
        tl: usize,
        tr: usize,
        l: usize,
        r: usize,
        val: U,
    ) {
        self.push(v, tl, tr);

        if l > tr || r < tl { return; }

        if l <= tl && tr <= r {
            self.lazy[v] = val;
            self.push(v, tl, tr);
            return;
        }

        let tm = (tl + tr) / 2;
        self.update_rec(v * 2, tl, tm, l, r, val);
        self.update_rec(v * 2 + 1, tm + 1, tr, l, r, val);
        self.t[v] = (self.merge)(self.t[v * 2], self.t[v * 2 + 1]);
    }

    /// Applies `val` to the intersection of `l..=r` and `1..=n`.
    pub fn update(&mut self, l: usize, r: usize, val: U) {
        if l > r { return; }
        self.update_rec(1, 1, self.n, l, r, val);
    }

    fn query_rec(
        &mut self,
        v: usize,
        tl: usize,
        tr: usize,
        l: usize,
        r: usize,
    ) -> T {
        if l > tr || r < tl { return self.id; }

        self.push(v, tl, tr);

        if l <= tl && tr <= r { return self.t[v]; }

        let tm = (tl + tr) / 2;

        let left = self.query_rec(v * 2, tl, tm, l, r);
        let right = self.query_rec(v * 2 + 1, tm + 1, tr, l, r);

        (self.merge)(left, right)
    }

    /// Folds the intersection of `l..=r` and `1..=n` in left-to-right order.
    pub fn query(&mut self, l: usize, r: usize) -> T {
        if l > r { return self.id; }
        self.query_rec(1, 1, self.n, l, r)
    }
}
