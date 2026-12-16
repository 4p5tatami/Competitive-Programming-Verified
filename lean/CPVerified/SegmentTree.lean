import Mathlib

namespace CPVerified

/-! ## Tree Representation -/

inductive SegTree (α : Type) where
  | leaf : α → SegTree α
  | branch : α → SegTree α → SegTree α → SegTree α

def SegTree.value : SegTree α → α
  | .leaf v => v
  | .branch v _ _ => v

def SegTree.aggregate [Monoid α] : SegTree α → α
  | .leaf v => v
  | .branch _ lc rc => lc.aggregate * rc.aggregate

def SegTree.toList : SegTree α → List α
  | .leaf v => [v]
  | .branch _ lc rc => lc.toList ++ rc.toList

def SegTree.size : SegTree α → Nat
  | .leaf _ => 1
  | .branch _ lc rc => lc.size + rc.size

def SegTree.height : SegTree α → Nat
  | .leaf _ => 0
  | .branch _ lc rc => max lc.height rc.height + 1

/-! ## Invariants -/

def SegTree.IsValid [Monoid α] : SegTree α → Prop
  | .leaf _ => True
  | .branch v lc rc =>
    v = lc.value * rc.value ∧ SegTree.IsValid lc ∧ SegTree.IsValid rc

def SegTree.IsBalanced : SegTree α → Prop
  | .leaf _ => True
  | .branch _ lc rc =>
    lc.IsBalanced ∧ rc.IsBalanced ∧ (lc.size = rc.size ∨ lc.size = rc.size + 1)

def SegTree.IsHeightBalanced : SegTree α → Prop
  | .leaf _ => True
  | .branch _ lc rc =>
    lc.IsHeightBalanced ∧ rc.IsHeightBalanced ∧ Nat.dist lc.height rc.height ≤ 1

/-! ## Algebraic Properties -/

theorem SegTree.value_eq_aggregate
    [Monoid α]
    (t : SegTree α)
    (h : t.IsValid) :
    t.value = t.aggregate := by
  induction t with
  | leaf v => rfl
  | branch v lc rc ihl ihr =>
    simp [value, aggregate]
    simp [IsValid] at h
    have hlva := ihl h.2.1
    have hrva := ihr h.2.2
    rw [<-hlva, <-hrva]
    exact h.1

theorem SegTree.aggregate_eq_prod
    [Monoid α]
    (t : SegTree α) :
    t.aggregate = t.toList.prod := by
  induction t with
    simp [aggregate]
  | leaf v => simp [toList, List.prod]
  | branch v lc rc ihl ihr => rw [ihl, ihr, <-List.prod_append, toList]

theorem SegTree.value_eq_prod
    [Monoid α]
    (t : SegTree α)
    (h : t.IsValid) :
    t.value = t.toList.prod :=
  Eq.trans (value_eq_aggregate t h) (aggregate_eq_prod t)

/-! ## Structural Properties -/

theorem SegTree.size_pos (t : SegTree α) :
    0 < t.size := by
  induction t with
    rw [size]
  | leaf _ => omega
  | branch _ _ _ _ _ => omega

theorem SegTree.size_eq_length
    (t : SegTree α) :
    t.size = t.toList.length := by
  induction t with
  | leaf v => rfl
  | branch v lc rc ihl ihr => rw [size, toList, List.length_append, ihl, ihr]

theorem SegTree.left_size
    (v : α)
    (lc rc : SegTree α)
    (h : (SegTree.branch v lc rc).IsBalanced) :
    lc.size = ((SegTree.branch v lc rc).size + 1) / 2 := by
  rw [IsBalanced] at h
  rw [size]
  omega

theorem SegTree.right_size
    (v : α)
    (lc rc : SegTree α)
    (h : (SegTree.branch v lc rc).IsBalanced) :
    rc.size = (SegTree.branch v lc rc).size / 2 := by
  rw [IsBalanced] at h
  rw [size]
  omega

theorem SegTree.height_eq_clog
    (t : SegTree α)
    (h : t.IsBalanced) :
    t.height = Nat.clog 2 t.size := by
  induction t with
  | leaf _ =>
    rw [height, size]
    rfl
  | branch v lc rc ihl ihr =>
    rw [IsBalanced] at h
    have ⟨hlb, hrb, hlr⟩ := h
    have hlh := ihl hlb
    have hrh := ihr hrb
    rw [height]
    have hsz : lc.size ≥ rc.size := by omega
    have hh : lc.height ≥ rc.height := by
      rw [hlh, hrh]
      exact Nat.clog_monotone 2 hsz
    rw [max_eq_left hh, hlh]
    rw [SegTree.left_size v lc rc h]
    have hn : (branch v lc rc).size ≥ 2 := Nat.add_le_add lc.size_pos rc.size_pos
    have hlog := Nat.clog_of_two_le (b := 2) (by omega) hn
    simp [hlog]

theorem SegTree.isHeightBalanced_of_isBalanced
    (t : SegTree α)
    (h : t.IsBalanced) :
    t.IsHeightBalanced := by
  induction t with
  | leaf _ => simp [IsHeightBalanced]
  | branch v lc rc ihl ihr =>
    rw [IsHeightBalanced]
    rw [IsBalanced] at h
    obtain ⟨hlb, hrb, hsz⟩ := h
    refine ⟨ihl hlb,  ihr hrb, ?_⟩
    unfold Nat.dist
    rw [lc.height_eq_clog hlb, rc.height_eq_clog hrb]
    rcases hsz with h | h
    · simp [h]
    · rw [h]
      have h1 : Nat.clog 2 rc.size ≤ Nat.clog 2 (rc.size + 1) :=
        Nat.clog_mono_right 2 (Nat.le_succ _)
      have h2 : Nat.clog 2 (rc.size + 1) ≤ Nat.clog 2 rc.size + 1 := by
        apply Nat.clog_le_of_le_pow
        have : rc.size ≤ 2 ^ Nat.clog 2 rc.size := Nat.le_pow_clog (by omega) rc.size
        have : 0 < 2 ^ Nat.clog 2 rc.size := Nat.two_pow_pos _
        omega
      omega

/-! ## Construction -/

def SegTree.build [Monoid α]
    (a : List α)
    (h : a.length > 0) : SegTree α :=
  match hlen : a.length with
  | 0 => by omega
  | 1 => SegTree.leaf a[0]
  | n + 2 =>
    let mid := (a.length + 1) / 2
    let left := a.take mid
    let right := a.drop mid
    let hleft : left.length > 0 := by
      simp [left]
      omega
    let hright : right.length > 0 := by
      simp [right]
      omega
    let lc := SegTree.build left hleft
    let rc := SegTree.build right hright
    let v := lc.value * rc.value
    SegTree.branch v lc rc
  termination_by a.length

theorem SegTree.build_toList
    [Monoid α]
    (a : List α)
    (h : a.length > 0) :
    (SegTree.build a h).toList = a := by
  induction a, h using SegTree.build.induct with
    (rw [build] ; split <;> try omega)
  | case1 a h hlen =>
    rw [toList]
    obtain ⟨_, hw⟩ := a.length_eq_one_iff.mp hlen
    simp [hw]
  | case2 a h n hlen mid left right hleft hright ihl ihr =>
    change (build left _).toList ++ (build right _).toList = a
    rw [ihl, ihr, List.take_append_drop]

theorem SegTree.build_valid
    [Monoid α]
    (a : List α)
    (h : a.length > 0) :
    (SegTree.build a h).IsValid := by
  induction a, h using SegTree.build.induct with
    (rw [build] ; split <;> try omega)
  | case1 a h hlen => simp [IsValid]
  | case2 a h n hlen mid left right hleft hright ihl ihr =>
    change (branch ((build left hleft).value * (build right hright).value) (build left hleft) (build right hright)).IsValid
    rw [IsValid]
    exact ⟨rfl, ihl, ihr⟩

theorem SegTree.build_balanced
    [Monoid α]
    (a : List α)
    (h : a.length > 0) :
    (SegTree.build a h).IsBalanced := by
  induction a, h using SegTree.build.induct with
    (rw [build] ; split <;> try omega)
  | case1 a h hlen => simp [IsBalanced]
  | case2 a h n hlen mid left right hleft hright ihl ihr =>
    change (branch ((build left hleft).value * (build right hright).value) (build left hleft) (build right hright)).IsBalanced
    rw [IsBalanced]
    refine ⟨ihl, ihr, ?_⟩
    rw [size_eq_length, size_eq_length, build_toList, build_toList]
    rw [List.length_take_of_le (by omega), List.length_drop]
    omega

theorem SegTree.build_heightBalanced
    [Monoid α]
    (a : List α)
    (h : a.length > 0) :
    (SegTree.build a h).IsHeightBalanced :=
  isHeightBalanced_of_isBalanced _ (build_balanced a h)

/-! ## Point Update -/

def SegTree.update [Monoid α]
    (t : SegTree α)
    (tl tr pos : Nat)
    (val : α) : SegTree α :=
  match t with
  | .leaf _ => SegTree.leaf val
  | .branch _ lc rc =>
    let tm := (tl + tr) / 2
    if pos ≤ tm then
      let lc' := lc.update tl tm pos val
      SegTree.branch (lc'.value * rc.value) lc' rc
    else
      let rc' := rc.update (tm + 1) tr pos val
      SegTree.branch (lc.value * rc'.value) lc rc'

theorem SegTree.update_size
    [Monoid α]
    (t : SegTree α)
    (tl tr pos : Nat)
    (val : α) :
    (t.update tl tr pos val).size = t.size := by
  induction t, tl, tr using SegTree.update.induct pos val with
  | case1 tl tr v => rfl
  | case2 tl tr v lc rc tm hpos ih | case3 tl tr v lc rc tm hpos ih =>
    rw [update]
    simp [show (tl + tr) / 2 = tm by rfl, hpos, size, ih]

theorem SegTree.update_valid
    [Monoid α]
    (t : SegTree α)
    (tl tr pos : Nat)
    (val : α)
    (h : t.IsValid) :
    (t.update tl tr pos val).IsValid := by
  induction t, tl, tr using SegTree.update.induct pos val with
    rw [IsValid] at h
  | case1 tl tr v => exact h
  | case2 tl tr v lc rc tm hpos ih
  | case3 tl tr v lc rc tm hpos ih =>
    have ⟨_, hlv, hrv⟩ := h
    rw [update]
    simp [show (tl + tr) / 2 = tm by rfl, hpos, IsValid]
    first
    | exact ⟨ih hlv, hrv⟩
    | exact ⟨hlv, ih hrv⟩

theorem SegTree.update_balanced
    [Monoid α]
    (t : SegTree α)
    (tl tr pos : Nat)
    (val : α)
    (h : t.IsBalanced) :
    (t.update tl tr pos val).IsBalanced := by
  induction t, tl, tr using SegTree.update.induct pos val with
  | case1 tl tr v => exact h
  | case2 tl tr v lc rc tm hpos ih
  | case3 tl tr v lc rc tm hpos ih =>
    rw [IsBalanced] at h
    have ⟨hlb, hrb, hsz⟩ := h
    rw [update]
    simp [show (tl + tr) / 2 = tm by rfl, hpos, IsBalanced]
    first
    | rw [lc.update_size]
      exact ⟨ih hlb, hrb, hsz⟩
    | rw [rc.update_size]
      exact ⟨hlb, ih hrb, hsz⟩

theorem SegTree.update_toList
    [Monoid α]
    (t : SegTree α)
    (tl tr pos : Nat)
    (val : α)
    (hb : t.IsBalanced)
    (hs : t.size = tr - tl + 1)
    (hlp : tl ≤ pos)
    (hpr : pos ≤ tr) :
    (t.update tl tr pos val).toList =
      t.toList.set (pos - tl) val := by
  induction t, tl, tr using SegTree.update.induct pos val with
    rw [toList]
  | case1 tl tr v =>
    rw [size] at hs
    simp [show pos - tl = 0 by omega]
    rfl
  | case2 tl tr v lc rc tm hpos ih
  | case3 tl tr v lc rc tm hpos ih =>
    rw [IsBalanced] at hb
    obtain ⟨hlb, hrb, _⟩ := hb
    rw [size] at hs
    simp [update]
    rw [← show tm = (tl + tr) / 2 by rfl]
    simp [hpos]
    first
    | rw [List.set_append_left]
      have hlist := ih hlb (by omega) hlp hpos
      rw [toList, hlist]
    | rw [List.set_append_right]
      have hlist := ih hrb (by omega) (by omega) hpr
      rw [toList, ← size_eq_length, hlist]
      rw [show pos - (tm + 1) = pos - tl - lc.size by omega]
    rw [← size_eq_length]
    omega

/-! ## Range Query -/

def SegTree.query [Monoid α]
    (t : SegTree α)
    (tl tr l r : Nat) : α :=
  if l > tr ∨ r < tl then
    1
  else if l ≤ tl ∧ tr ≤ r then
    t.value
  else
    match t with
  | .leaf _ => 1
  | .branch _ lc rc =>
    let tm := (tl + tr) / 2
    let lval := lc.query tl tm l r
    let rval := rc.query (tm + 1) tr l r
    lval * rval

def SegTree.querySpec [Monoid α]
    (t : SegTree α)
    (tl tr l r : Nat) : α :=
  let lo := max tl l
  let hi := min tr r
  if lo > hi then
    1
  else
    ((t.toList.drop (lo - tl)).take (hi - lo + 1)).prod

theorem SegTree.query_correct
    [Monoid α]
    (t : SegTree α)
    (tl tr l r : Nat)
    (hv : t.IsValid)
    (hb : t.IsBalanced)
    (hs : t.size = tr - tl + 1)
    (ht : tl ≤ tr) :
    t.query tl tr l r = t.querySpec tl tr l r := by
  induction t, tl, tr using @SegTree.query.induct α ‹Monoid α› l r with
  | case1 t tl tr hno =>
    rw [querySpec, query.eq_def]
    obtain h1 | h2 := hno
    simp [h1]
    simp [h2]
  | case2 t tl tr hno hfull =>
    rw [querySpec, query.eq_def]
    simp [hno, hfull, Nat.not_lt_of_le ht]
    rw [← hs, size_eq_length, List.take_length, t.value_eq_prod hv]
  | case3 tl tr hno hfull v =>
    rw [size] at hs
    omega
  | case4 tl tr hno hfull v lc rc tm ihl ihr =>
    rw [querySpec, query.eq_def]
    rw [IsValid] at hv
    rw [IsBalanced] at hb
    rw [size] at hs
    have ihlt := ihl hv.2.1 hb.1 (by omega) (by omega)
    have ihrt := ihr hv.2.2 hb.2.1 (by omega) (by omega)
    conv_lhs => simp[hno, hfull, show (tl + tr) / 2 = tm by omega]
    rw [ihlt, ihrt, querySpec, querySpec]
    have : lc.toList.length = tm - tl + 1 := by
      rw [← size_eq_length]
      omega
    by_cases hout : max tl l > min tr r
    · simp only [hout, show max tl l > min tm r by omega, show max (tm + 1) l > min tr r by omega, ↓reduceIte, one_mul]
    · simp only [hout, ↓reduceIte]
      by_cases hleft : r ≤ tm
      · simp only [show ¬max tl l > min tm r by omega, show max (tm + 1) l > min tr r by omega, ↓reduceIte, mul_one]
        rw [toList]
        rw [List.drop_append_of_le_length (by omega)]
        rw [List.take_append_of_le_length (by simp [List.length_drop]; omega)]
        rw [show min tm r = min tr r by omega]
      · by_cases hright : tm + 1 ≤ l
        · simp only [show max tl l > min tm r by omega, show ¬max (tm + 1) l > min tr r by omega, ↓reduceIte, one_mul]
          rw [toList, List.drop_append]
          rw [List.drop_eq_nil_of_le (show max tl l - tl ≥ lc.toList.length by omega), List.nil_append]
          rw [show max (tm + 1) l = max tl l by omega]
          rw [show max tl l - (tm + 1) = max tl l - tl - lc.toList.length by omega]
        · simp only [show ¬max tl l > min tm r by omega, show ¬max (tm + 1) l > min tr r by omega, ↓reduceIte]
          rw [toList, List.drop_append]
          rw [show max tl l - tl - lc.toList.length = 0 by omega, List.drop_zero]
          rw [show max (tm + 1) l - (tm + 1) = 0 by omega, List.drop_zero]
          rw [List.take_of_length_le (by simp [List.length_drop]; omega)]
          rw [List.take_append]
          rw [List.take_of_length_le (l := List.drop (max tl l - tl) lc.toList) (by simp [List.length_drop]; omega)]
          rw [List.length_drop]
          rw [show min tr r - max tl l + 1 - (lc.toList.length - (max tl l - tl)) = min tr r - max (tm + 1) l + 1 by omega]
          rw [List.prod_append]

/-! ## Compositional Correctness -/

theorem SegTree.foldl_update_invariants
    [Monoid α]
    (t : SegTree α)
    (n : Nat)
    (updates : List (Nat × α))
    (hv : t.IsValid)
    (hb : t.IsBalanced)
    (hs : t.size = n)
    (hu : ∀ u ∈ updates, 1 ≤ u.1 ∧ u.1 ≤ n) :
    let t' := updates.foldl
      (fun t (pos, val) => t.update 1 n pos val) t
    let values := updates.foldl
      (fun a (pos, val) => a.set (pos - 1) val) t.toList
    t'.IsValid ∧
    t'.IsBalanced ∧
    t'.size = n ∧
    t'.toList = values := by
  induction updates generalizing t with
  | nil =>
    simp only [List.foldl_nil]
    exact ⟨hv, hb, hs, trivial⟩
  | cons u us ih =>
    rcases u with ⟨pos, val⟩
    simp only [List.foldl_cons]
    let t' := t.update 1 n pos val
    have hv' : t'.IsValid := by
      apply SegTree.update_valid
      exact hv
    have hb' : t'.IsBalanced := by
      apply SegTree.update_balanced
      exact hb
    have hs' : t'.size = n := by
      rw [← hs]
      exact SegTree.update_size t 1 n pos val
    have hu' : ∀ u ∈ us, 1 ≤ u.1 ∧ u.1 ≤ n := by
      intro u hmem
      exact hu u (List.mem_cons_of_mem _ hmem)
    have hrec := ih t' hv' hb' hs' hu'
    have hpos : 1 ≤ pos ∧ pos ≤ n := by
      exact hu (pos, val) (by simp)
    have hl' : t'.toList = t.toList.set (pos - 1) val := by
      apply SegTree.update_toList t 1 n pos val hb (by omega) hpos.1 hpos.2
    rw [hl'] at hrec
    exact hrec

/-- A query after a sequence of one-based point assignments agrees with
the product over the corresponding slice of the updated list. -/
theorem SegTree.query_after_updates
    [Monoid α]
    (a : List α)
    (h : a.length > 0)
    (us : List (Nat × α))
    (hu : ∀ u ∈ us, 1 ≤ u.1 ∧ u.1 ≤ a.length)
    (l r : Nat) :
    let n := a.length
    let t := us.foldl (fun t (pos, val) => t.update 1 n pos val) (SegTree.build a h)
    let values := us.foldl (fun a (pos, val) => a.set (pos - 1) val) a
    let lo := max 1 l
    let hi := min n r
    t.query 1 n l r =
      (if lo > hi then 1 else ((values.drop (lo - 1)).take (hi - lo + 1)).prod) := by
  intro n t values lo hi
  have hv := SegTree.build_valid a h
  have hb := SegTree.build_balanced a h
  have hsz : (SegTree.build a h).size = n := by
    rw [size_eq_length, build_toList]
  have hfold := (SegTree.build a h).foldl_update_invariants n us hv hb hsz hu
  obtain ⟨hv', hb', hs', hl'⟩ := hfold
  change t.IsValid at hv'
  change t.IsBalanced at hb'
  change t.size = n at hs'
  rw [SegTree.build_toList] at hl'
  change t.toList = values at hl'
  rw [query_correct t 1 n l r hv' hb' (by omega) (by omega)]
  unfold SegTree.querySpec
  rw [hl']

end CPVerified
