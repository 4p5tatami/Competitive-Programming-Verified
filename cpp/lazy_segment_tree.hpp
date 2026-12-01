#ifndef CP_DATA_STRUCTURES_LAZY_SEGMENT_TREE_HPP
#define CP_DATA_STRUCTURES_LAZY_SEGMENT_TREE_HPP

#include <cstddef>
#include <span>
#include <stdexcept>
#include <vector>

namespace cp {

// One-based inclusive bounds. See ../docs/lazy_segment_tree.md.
template<typename T, typename U, typename Merge, typename Apply, typename Compose>
class segtree_lazy {

    std::vector<T> t;
    std::vector<U> lazy;
    int n;
    T id;
    U lazy_id;
    Merge merge;
    Apply apply;
    // compose(f, g) applies g first, then f.
    Compose compose;

    void build_rec(std::span<const T> a, int v, int tl, int tr){

        lazy[v] = lazy_id;
        if(tl == tr){
            t[v] = a[tl - 1];
            return;
        }

        auto tm = (tl + tr) / 2;

        build_rec(a, v * 2, tl, tm);
        build_rec(a, v * 2 + 1, tm + 1, tr);

        t[v] = merge(t[v * 2], t[v * 2 + 1]);

    }

    void push(int v, int tl, int tr){

        const U val = lazy[v];
        if(val == lazy_id) return;

        t[v] = apply(t[v], val, tr - tl + 1);

        if(tl != tr){
            lazy[v * 2] = compose(val, lazy[v * 2]);
            lazy[v * 2 + 1] = compose(val, lazy[v * 2 + 1]);
        }

        lazy[v] = lazy_id;

    }

    void update_rec(int v, int tl, int tr, int l, int r, const U& val){

        // The caller merges both child aggregates, even if only one overlaps.
        push(v, tl, tr);

        if(l > tr or r < tl) return;
        if(l <= tl and tr <= r){
            lazy[v] = val;
            push(v, tl, tr);
            return;
        }

        auto tm = (tl + tr) / 2;

        update_rec(v * 2, tl, tm, l, r, val);
        update_rec(v * 2 + 1, tm + 1, tr, l, r, val);

        t[v] = merge(t[v * 2], t[v * 2 + 1]);

    }

    T query_rec(int v, int tl, int tr, int l, int r){

        if(l > tr or r < tl) return id;

        push(v, tl, tr);
        if(l <= tl and tr <= r) return t[v];

        auto tm = (tl + tr) / 2;

        T left = query_rec(v * 2, tl, tm, l, r);
        T right = query_rec(v * 2 + 1, tm + 1, tr, l, r);
        return merge(left, right);

    }

public:
    segtree_lazy(int n, T id, U lazy_id, Merge merge, Apply apply, Compose compose)
        : n(n), id(id), lazy_id(lazy_id), merge(merge), apply(apply), compose(compose){

        if(n <= 0) throw std::invalid_argument("cp::segtree_lazy requires n >= 1");
        if(n > 100'000'000) throw std::length_error("cp::segtree_lazy requires n <= 100000000");

        t.assign(4ULL * n + 1, id);
        lazy.assign(4ULL * n + 1, lazy_id);

    }

    void build(std::span<const T> a){

        if(a.size() != static_cast<std::size_t>(n)){
            throw std::invalid_argument("cp::segtree_lazy::build requires exactly n elements");
        }

        build_rec(a, 1, 1, n);

    }

    void update(int l, int r, U val){ if(l <= r) update_rec(1, 1, n, l, r, val); }

    T query(int l, int r){ return (l > r) ? id : query_rec(1, 1, n, l, r); }

};

} // namespace cp

#endif
