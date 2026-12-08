/// A recursive segment tree over a monoid with one-based, inclusive bounds.
pub struct SegTree<T, F> {
    root: Node<T>,
    id: T,
    merge: F,
}

enum Node<T> {
    Leaf(T),
    Branch(T, Box<Node<T>>, Box<Node<T>>),
}

impl<T: Copy> Node<T> {
    fn value(&self) -> T {
        match self {
            Self::Leaf(val) | Self::Branch(val, _, _) => *val,
        }
    }

    fn build(a: &[T], merge: &impl Fn(T, T) -> T) -> Self {
        if let [val] = a {
            return Self::Leaf(*val);
        }

        let mid = a.len().div_ceil(2);
        let (left, right) = a.split_at(mid);
        let lc = Box::new(Self::build(left, merge));
        let rc = Box::new(Self::build(right, merge));

        let val = merge(lc.value(), rc.value());
        Self::Branch(val, lc, rc)
    }

    fn update(&mut self, tl: usize, tr: usize, pos: usize, new_val: T, merge: &impl Fn(T, T) -> T) {
        match self {
            Self::Leaf(val) => *val = new_val,
            Self::Branch(val, lc, rc) => {
                let tm = tl.midpoint(tr);
                if pos <= tm {
                    lc.update(tl, tm, pos, new_val, merge);
                } else {
                    rc.update(tm + 1, tr, pos, new_val, merge);
                }

                *val = merge(lc.value(), rc.value());
            }
        }
    }

    fn query(
        &self,
        tl: usize,
        tr: usize,
        l: usize,
        r: usize,
        id: T,
        merge: &impl Fn(T, T) -> T,
    ) -> T {
        if l > tr || r < tl {
            return id;
        }

        if l <= tl && tr <= r {
            return self.value();
        }

        match self {
            Self::Leaf(_) => id,
            Self::Branch(_, lc, rc) => {
                let tm = tl.midpoint(tr);
                let lval = lc.query(tl, tm, l, r, id, merge);
                let rval = rc.query(tm + 1, tr, l, r, id, merge);

                merge(lval, rval)
            }
        }
    }
}

impl<T, F> SegTree<T, F>
where
    T: Copy,
    F: Fn(T, T) -> T,
{
    /// Creates a single leaf containing the identity.
    pub fn new(id: T, merge: F) -> Self {
        Self {
            root: Node::Leaf(id),
            id,
            merge,
        }
    }

    /// Builds a tree from a nonempty slice. Pass `1, a.len()` as its root bounds.
    ///
    /// # Panics
    ///
    /// Panics if the slice is empty.
    pub fn build(a: &[T], id: T, merge: F) -> Self {
        assert!(!a.is_empty(), "SegTree::build requires a nonempty slice");

        Self {
            root: Node::build(a, &merge),
            id,
            merge,
        }
    }

    /// Returns the cached value at the root.
    pub fn value(&self) -> T {
        self.root.value()
    }

    /// Assigns `val` to `pos` in `tl..=tr` and returns the updated tree.
    /// The bounds must describe this tree. This consumes the original tree.
    ///
    /// # Panics
    ///
    /// Panics if `pos` is outside `tl..=tr`.
    pub fn update(mut self, tl: usize, tr: usize, pos: usize, val: T) -> Self {
        assert!(
            (tl..=tr).contains(&pos),
            "SegTree::update expected pos in {tl}..={tr}, got {pos}"
        );

        self.root.update(tl, tr, pos, val, &self.merge);
        self
    }

    /// Folds the intersection of `l..=r` and `tl..=tr` in left-to-right order.
    /// The bounds `tl..=tr` must describe this tree.
    pub fn query(&self, tl: usize, tr: usize, l: usize, r: usize) -> T {
        self.root.query(tl, tr, l, r, self.id, &self.merge)
    }
}
