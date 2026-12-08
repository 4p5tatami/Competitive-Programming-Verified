#ifndef CP_BINARY_SEARCH_HPP
#define CP_BINARY_SEARCH_HPP

#include <concepts>
#include <numeric>

namespace cp {

// For l <= r and p monotone on [l, r), returns the first true position
// in [l, r), or r if none exists. The sentinel r is never passed to p.
template<std::integral T, typename Pred>
requires (!std::same_as<T, bool>) and std::predicate<Pred&, T>
T first_true(T l, T r, Pred&& p){
    if(l >= r) return l;

    T m = std::midpoint(l, r);
    if(p(m)) return cp::first_true(l, m, p);
    return cp::first_true<T>(m + 1, r, p);
}

} // namespace cp

#endif
