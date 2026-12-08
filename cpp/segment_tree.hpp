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

    // Builds from a nonempty span. The left subtree gets the extra element when the length is odd.
    static std::unique_ptr<segtree> build(std::span<const T> a, T id, F merge){
        if(a.empty()) throw std::invalid_argument("cp::segtree::build requires a nonempty span");
        if(a.size() == 1) return std::make_unique<segtree>(id, merge, a[0]);

        auto mid = (a.size() + 1) / 2;
        auto left = a.subspan(0, mid);
        auto right = a.subspan(mid);

        auto lc = build(left, id, merge);
        auto rc = build(right, id, merge);
        auto val = merge(lc->val, rc->val);

        return std::make_unique<segtree>(id, merge, val, std::move(lc), std::move(rc));
    }

    // Assigns val to pos in place. [tl, tr] must describe this subtree.
    void update(int tl, int tr, int pos, T val){
        if(tl < 1 or tr < tl) throw std::invalid_argument("cp::segtree::update requires 1 <= tl <= tr");
        if(pos < tl or pos > tr) throw std::out_of_range("cp::segtree::update requires pos in [tl, tr]");

        if(!lc and !rc){
            this->val = val;
            return;
        }

        auto tm = std::midpoint(tl, tr);
        if(pos <= tm) lc->update(tl, tm, pos, val);
        else rc->update(tm + 1, tr, pos, val);

        this->val = merge(lc->val, rc->val);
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
