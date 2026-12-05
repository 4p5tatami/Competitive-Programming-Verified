/// A one-based segment tree over a monoid.
pub struct SegTree<T, F> {
    t: Vec<T>,
    n: usize,
    id: T,
    merge: F,
}

impl<T, F> SegTree<T, F>
where
    T: Copy,
    F: Fn(T, T) -> T,
{
    /// Creates a tree with `n` positions initialized to `id`.
    ///
    /// # Panics
    ///
    /// Panics if `n` is outside `1..=100_000_000`.
    pub fn new(n: usize, id: T, merge: F) -> Self {
        const MAX_N: usize = 100_000_000;
        assert!(
            (1..=MAX_N).contains(&n),
            "SegTree::new expected n in 1..={MAX_N}, got {n}"
        );

        Self {
            t: vec![id; 4 * n + 1],
            n,
            id,
            merge,
        }
    }

    fn build_rec(&mut self, a: &[T], v: usize, tl: usize, tr: usize) {
        if tl == tr {
            self.t[v] = a[tl - 1];
            return;
        }

        let tm = (tl + tr) / 2;

        self.build_rec(a, v * 2, tl, tm);
        self.build_rec(a, v * 2 + 1, tm + 1, tr);

        self.t[v] = (self.merge)(self.t[v * 2], self.t[v * 2 + 1]);
    }

    /// Replaces the tree with the contents of `a`, starting at position 1.
    ///
    /// # Panics
    ///
    /// Panics if `a` does not have exactly `n` elements.
    pub fn build(&mut self, a: &[T]) {
        assert_eq!(
            a.len(),
            self.n,
            "SegTree::build requires exactly n elements"
        );

        self.build_rec(a, 1, 1, self.n);
    }

    fn update_rec(&mut self, v: usize, tl: usize, tr: usize, pos: usize, val: T) {
        if tl == tr {
            self.t[v] = val;
            return;
        }

        let tm = (tl + tr) / 2;

        if pos <= tm {
            self.update_rec(v * 2, tl, tm, pos, val);
        } else {
            self.update_rec(v * 2 + 1, tm + 1, tr, pos, val);
        }

        self.t[v] = (self.merge)(self.t[v * 2], self.t[v * 2 + 1]);
    }

    /// Assigns `val` to the one-based position `pos`.
    ///
    /// # Panics
    ///
    /// Panics if `pos` is outside `1..=n`.
    pub fn update(&mut self, pos: usize, val: T) {
        assert!(
            (1..=self.n).contains(&pos),
            "SegTree::update expected a position in 1..={}, got {pos}",
            self.n
        );

        self.update_rec(1, 1, self.n, pos, val);
    }

    fn query_rec(&self, v: usize, tl: usize, tr: usize, l: usize, r: usize) -> T {
        if l > tr || r < tl {
            return self.id;
        }

        if l <= tl && tr <= r {
            return self.t[v];
        }

        let tm = (tl + tr) / 2;

        let left = self.query_rec(v * 2, tl, tm, l, r);
        let right = self.query_rec(v * 2 + 1, tm + 1, tr, l, r);

        (self.merge)(left, right)
    }

    /// Folds the intersection of `l..=r` and `1..=n` in left-to-right order.
    pub fn query(&self, l: usize, r: usize) -> T {
        if l > r {
            return self.id;
        }

        self.query_rec(1, 1, self.n, l, r)
    }
}
