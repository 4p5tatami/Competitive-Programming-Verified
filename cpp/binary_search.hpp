#ifndef CP_BINARY_SEARCH_HPP
#define CP_BINARY_SEARCH_HPP

#include <concepts>
#include <limits>
#include <stdexcept>

namespace cp {

// Returns the first true position for a monotone predicate with p(r) true.
// The caller may also use r as a sentinel. The interval width must fit in T.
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
