#ifndef CP_DATA_STRUCTURES_SEGMENT_TREE_HPP
#define CP_DATA_STRUCTURES_SEGMENT_TREE_HPP

#include <memory>
#include <numeric>
#include <span>
#include <stdexcept>
#include <utility>

namespace cp {

// Segment tree over a monoid (T, merge, id).
// Pass [1, n] as the inclusive node bounds for a tree built from n elements.
template<typename T, typename F>
struct segtree {
    T id;
    F merge;
    T val;
    std::unique_ptr<segtree> lc, rc;

    // Creates a single leaf containing the identity.
    segtree(T id, F merge) : segtree(id, merge, id) {}

    // A leaf has no children. An internal node has two children and caches their merge.
    segtree(T id, F merge, T val, std::unique_ptr<segtree> lc = nullptr, std::unique_ptr<segtree> rc = nullptr)
        : id(id), merge(merge), val(val), lc(std::move(lc)), rc(std::move(rc)) {}

    // Rebuilds this tree from a nonempty span using its existing monoid.
    void build(std::span<const T> a){
        if(a.empty()) throw std::invalid_argument("cp::segtree::build requires a nonempty span");

        if(a.size() == 1){
            val = a[0];
            lc.reset();
            rc.reset();
            return;
        }

        auto mid = (a.size() + 1) / 2;
        auto left = a.subspan(0, mid);
        auto right = a.subspan(mid);

        auto new_lc = std::make_unique<segtree>(id, merge);
        auto new_rc = std::make_unique<segtree>(id, merge);

        new_lc->build(left);
        new_rc->build(right);

        val = merge(new_lc->val, new_rc->val);
        lc = std::move(new_lc);
        rc = std::move(new_rc);
    }

    // Assigns new_val to pos in place. [tl, tr] must describe this subtree.
    void update(int tl, int tr, int pos, T new_val){
        if(tl < 1 or tr < tl) throw std::invalid_argument("cp::segtree::update requires 1 <= tl <= tr");
        if(pos < tl or pos > tr) throw std::out_of_range("cp::segtree::update requires pos in [tl, tr]");

        if(!lc and !rc){
            val = new_val;
            return;
        }

        auto tm = std::midpoint(tl, tr);
        if(pos <= tm) lc->update(tl, tm, pos, new_val);
        else rc->update(tm + 1, tr, pos, new_val);

        val = merge(lc->val, rc->val);
    }

    // Folds the intersection of [l, r] and [tl, tr] in left-to-right order.
    // [tl, tr] must describe this subtree.
    T query(int tl, int tr, int l, int r){
        if(tl < 1 or tr < tl) throw std::invalid_argument("cp::segtree::query requires 1 <= tl <= tr");

        if(l > tr or r < tl) return id;
        if(l <= tl and tr <= r) return val;

        auto tm = std::midpoint(tl, tr);
        auto lval = lc->query(tl, tm, l, r);
        auto rval = rc->query(tm + 1, tr, l, r);

        return merge(lval, rval);
    }
};

} // namespace cp

#endif
