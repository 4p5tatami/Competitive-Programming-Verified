namespace CPVerified

def IsMonotone (P : Int → Prop) : Prop :=
  ∀ i j : Int, i <= j → P i → P j

def IsFirstTrue (l r ans : Int) (P : Int → Prop) : Prop :=
  l <= ans ∧
  ans <= r ∧
  (ans < r → P ans) ∧
  ∀ i, l <= i ∧ i < ans → ¬ P i

def firstTrue
    (l r : Int)
    (P : Int → Prop)
    [DecidablePred P] :=
  if l >= r then
    l
  else
    let m := l + (r - l) / 2
    if P m then
      firstTrue l m P
    else
      firstTrue (m + 1) r P
  termination_by (r - l).toNat

theorem firstTrue_correct
    (P : Int → Prop)
    [DecidablePred P]
    (l r : Int)
    (hmono : IsMonotone P)
    (hlr : l ≤ r) :
    IsFirstTrue l r (firstTrue l r P) P := by
  induction l, r using firstTrue.induct P with
    simp [IsFirstTrue]
  | case1 l r hbase =>
    obtain rfl := Int.le_antisymm hbase hlr
    simp [firstTrue]
    omega
  | case2 l r hbase m hm ih =>
    have ift := ih (by omega)
    rw [IsFirstTrue] at ift
    obtain ⟨h1, _, h3, h4⟩ := ift
    rw [firstTrue]
    simp [hbase]
    have hm_eq : m = l + (r - l) / 2 := rfl
    rw [← hm_eq]
    simp [hm]
    refine ⟨h1, by omega, ?_, fun i hli hib => h4 i ⟨hli, hib⟩⟩
    intro hfr
    by_cases heq : firstTrue l m P = m
    · rw [heq]
      exact hm
    · exact h3 (by omega)
  | case3 l r hbase m hnm ih =>
    rw [firstTrue]
    simp [hbase]
    have hm_eq : m = l + (r - l) / 2 := rfl
    rw [← hm_eq]
    simp [hnm]
    have ift := ih (by omega)
    rw [IsFirstTrue] at ift
    obtain ⟨_, h2, h3, h4⟩ := ift
    refine ⟨by omega, h2, h3, ?_,⟩
    intro i _ _
    by_cases him : i <= m
    · exact fun hi => hnm (hmono i m him hi)
    · exact h4 i (by omega)

end CPVerified
