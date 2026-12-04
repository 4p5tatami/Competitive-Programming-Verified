#ifndef CP_BINARY_SEARCH_HPP
#define CP_BINARY_SEARCH_HPP

#include <concepts>
#include <limits>
#include <stdexcept>

namespace cp {

// For l <= r and p monotone on [l, r), returns the first true position
// in [l, r), or r if none exists. The sentinel r is never passed to p.
// When l < r, the interval width must fit in T.
template<std::integral T, typename Pred>
requires (!std::same_as<T, bool>) and std::predicate<Pred&, T>
T first_true(T l, T r, Pred&& p){
    if(l >= r) return l;

    if(l < 0 and r > std::numeric_limits<T>::max() + l){
        throw std::overflow_error("cp::first_true interval width is out of range");
    }

    T m = l + (r - l) / 2;
    if(p(m)) return cp::first_true(l, m, p);
    return cp::first_true(m + 1, r, p);
}

} // namespace cp

#endif
