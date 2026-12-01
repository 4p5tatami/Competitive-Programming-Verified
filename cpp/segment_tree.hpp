#ifndef CP_DATA_STRUCTURES_SEGMENT_TREE_HPP
#define CP_DATA_STRUCTURES_SEGMENT_TREE_HPP

#include <cstddef>
#include <span>
#include <stdexcept>
#include <string>
#include <vector>

namespace cp {

// Segment tree over a monoid (T, merge, id). See ../docs/segment_tree.md.
// Positions and inclusive query bounds are one-based.
template<typename T, typename F>
class segtree {

    std::vector<T> t;
    int n;
    T id;
    F merge;

    void build_rec(std::span<const T> a, int v, int tl, int tr){

        if(tl == tr){
            t[v] = a[tl - 1];
            return;
        }

        auto tm = (tl + tr) / 2;

        build_rec(a, v * 2, tl, tm);
        build_rec(a, v * 2 + 1, tm + 1, tr);

        t[v] = merge(t[v * 2], t[v * 2 + 1]);

    }

    void update_rec(int v, int tl, int tr, int pos, T val){

        if(tl == tr){
            t[v] = val;
            return;
        }

        auto tm = (tl + tr) / 2;

        if(pos <= tm) update_rec(v * 2, tl, tm, pos, val);
        else update_rec(v * 2 + 1, tm + 1, tr, pos, val);

        t[v] = merge(t[v * 2], t[v * 2 + 1]);

    }

    T query_rec(int v, int tl, int tr, int l, int r){

        if(l > tr or r < tl) return id;
        if(l <= tl and tr <= r) return t[v];

        auto tm = (tl + tr) / 2;

        T Lchild = query_rec(v * 2, tl, tm, l, r);
        T Rchild = query_rec(v * 2 + 1, tm + 1, tr, l, r);

        return merge(Lchild, Rchild);

    }

public:
    segtree(int n, T id, F merge) : n(n), id(id), merge(merge){

        if(n <= 0){
            throw std::invalid_argument(
                "cp::segtree requires n >= 1 (got " + std::to_string(n) + ")");
        }

        constexpr int max_n = 100'000'000;
        if(n > max_n){
            throw std::length_error(
                "cp::segtree requires n <= " + std::to_string(max_n) +
                " (got " + std::to_string(n) + ")");
        }

        t.assign(4ULL * n + 1, id);

    }

    // The span has exactly n elements. Tree position i reads a[i - 1].
    void build(std::span<const T>a){

        if(a.size() != static_cast<std::size_t>(n)){
            throw std::invalid_argument(
                "cp::segtree::build expected " + std::to_string(n) +
                " elements (got " + std::to_string(a.size()) + ")");
        }

        build_rec(a, 1, 1, n);

    }

    void update(int pos, T val){

        if(pos < 1 or pos > n){
            throw std::out_of_range(
                "cp::segtree::update expected a position in [1, " +
                std::to_string(n) + "] (got " + std::to_string(pos) + ")");
        }

        update_rec(1, 1, n, pos, val);

    }

    T query(int l, int r){ return (l > r) ? id : query_rec(1, 1, n, l, r); }

};

} // namespace cp

#endif
