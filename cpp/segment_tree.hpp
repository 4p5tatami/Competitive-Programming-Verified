#ifndef CP_DATA_STRUCTURES_SEGMENT_TREE_HPP
#define CP_DATA_STRUCTURES_SEGMENT_TREE_HPP

#include <memory>
#include <numeric>
#include <span>
#include <stdexcept>
#include <utility>
#include <variant>

namespace cp {

// Segment tree over a monoid (T, merge, id).
// Pass [1, n] as the inclusive node bounds for a tree built from n elements.
template<typename T, typename F>
class segtree {
    struct Node;

    struct Leaf {
        T val;
    };

    struct Branch {
        T val;
        std::unique_ptr<Node> lc, rc;
    };

    struct Node {
        std::variant<Leaf, Branch> data;

        T value() const {
            if(auto* leaf = std::get_if<Leaf>(&data)) return leaf->val;

            return std::get<Branch>(data).val;
        }

        static Node build(std::span<const T> a, F& merge){
            if(a.size() == 1) return Node{Leaf{a[0]}};

            auto mid = (a.size() + 1) / 2;
            auto left = a.subspan(0, mid);
            auto right = a.subspan(mid);

            auto lc = std::make_unique<Node>(build(left, merge));
            auto rc = std::make_unique<Node>(build(right, merge));
            auto val = merge(lc->value(), rc->value());

            return Node{Branch{val, std::move(lc), std::move(rc)}};
        }

        void update(int tl, int tr, int pos, T val, F& merge){
            if(auto* leaf = std::get_if<Leaf>(&data)){
                leaf->val = val;
                return;
            }

            auto& branch = std::get<Branch>(data);
            auto tm = std::midpoint(tl, tr);
            if(pos <= tm) branch.lc->update(tl, tm, pos, val, merge);
            else branch.rc->update(tm + 1, tr, pos, val, merge);

            branch.val = merge(branch.lc->value(), branch.rc->value());
        }

        T query(int tl, int tr, int l, int r, const T& id, F& merge){
            if(l > tr or r < tl) return id;
            if(l <= tl and tr <= r) return value();

            auto* branch = std::get_if<Branch>(&data);
            if(!branch) return id;

            auto tm = std::midpoint(tl, tr);
            auto lval = branch->lc->query(tl, tm, l, r, id, merge);
            auto rval = branch->rc->query(tm + 1, tr, l, r, id, merge);

            return merge(lval, rval);
        }
    };

    T id;
    F merge;
    Node root;

public:
    // Creates a single leaf containing the identity.
    segtree(T id, F merge) : id(id), merge(std::move(merge)), root{Leaf{id}} {}

    // Rebuilds this tree from a nonempty span using its existing monoid.
    void build(std::span<const T> a){
        if(a.empty()) throw std::invalid_argument("cp::segtree::build requires a nonempty span");

        root = Node::build(a, merge);
    }

    // Assigns val to pos in place. [tl, tr] must describe this tree.
    void update(int tl, int tr, int pos, T val){
        if(tl < 1 or tr < tl) throw std::invalid_argument("cp::segtree::update requires 1 <= tl <= tr");
        if(pos < tl or pos > tr) throw std::out_of_range("cp::segtree::update requires pos in [tl, tr]");

        root.update(tl, tr, pos, val, merge);
    }

    // Folds the intersection of [l, r] and [tl, tr] in left-to-right order.
    T query(int tl, int tr, int l, int r){
        if(tl < 1 or tr < tl) throw std::invalid_argument("cp::segtree::query requires 1 <= tl <= tr");

        return root.query(tl, tr, l, r, id, merge);
    }
};

} // namespace cp

#endif
