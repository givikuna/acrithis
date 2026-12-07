private theorem even_or_odd (p : Nat) : (∃ k, p = 2 * k) ∨ (∃ k, p = 2 * k + 1) := by
  induction p with
  | zero => exact Or.inl ⟨0, rfl⟩
  | succ p ih =>
    cases ih with
    | inl h =>
      cases h with
      | intro k hk => exact Or.inr ⟨k, by rw [hk]⟩
    | inr h =>
      cases h with
      | intro k hk => exact Or.inl ⟨k + 1, by rw [hk]; simp [Nat.mul_add]⟩

private theorem two_mul_add_one_ne_two_mul : ∀ a b : Nat, 2 * a + 1 ≠ 2 * b
  | 0, 0 => by simp
  | 0, b + 1 => by simp [Nat.mul_add]
  | a + 1, 0 => by simp
  | a + 1, b + 1 => by
    simp [Nat.mul_add]
    exact two_mul_add_one_ne_two_mul a b

private theorem even_of_sq_even (p m : Nat) (h : p * p = 2 * m) : ∃ k, p = 2 * k := by
  cases even_or_odd p with
  | inl heven => exact heven
  | inr hodd =>
    cases hodd with
    | intro k hk =>
      rw [hk] at h
      have hsq : (2 * k + 1) * (2 * k + 1) = 2 * (2 * k * k + k + k) + 1 := by
        simp [Nat.mul_add, Nat.add_mul, Nat.mul_assoc, Nat.mul_left_comm, Nat.add_assoc]
      rw [hsq] at h
      exact False.elim (two_mul_add_one_ne_two_mul (2 * k * k + k + k) m h)

private theorem two_mul_inj {a b : Nat} (h : 2 * a = 2 * b) : a = b := by
  induction a generalizing b with
  | zero =>
    cases b with
    | zero => rfl
    | succ b => simp [Nat.mul_add] at h
  | succ a ih =>
    cases b with
    | zero => simp [Nat.mul_add] at h
    | succ b =>
      simp [Nat.mul_add] at h
      exact congrArg Nat.succ (ih h)

private theorem sq_pos {q : Nat} (hq : q ≠ 0) : 0 < q * q := by
  cases q with
  | zero => exact False.elim (hq rfl)
  | succ r => simp [Nat.mul_add, Nat.add_mul]

private theorem lt_of_sq_eq_two_mul_sq {p q : Nat} (hq : q ≠ 0) (h : p * p = 2 * (q * q)) : q < p := by
  apply Nat.lt_of_not_ge
  intro hpq
  have h1 : p * p ≤ q * q := Nat.mul_le_mul hpq hpq
  have htwo : 2 * (q * q) = q * q + q * q := by simp [Nat.add_mul]
  have h2 : q * q < 2 * (q * q) := by
    rw [htwo]
    exact Nat.add_lt_add_left (sq_pos hq) (q * q)
  have hlt : p * p < 2 * (q * q) := Nat.lt_of_le_of_lt h1 h2
  rw [h] at hlt
  exact Nat.lt_irrefl _ hlt

theorem sqrt2_irrational : ∀ p q : Nat, q ≠ 0 → p * p ≠ 2 * (q * q) := by
  intro p
  induction p using Nat.strongRecOn with
  | ind p ih =>
    intro q hq h
    have hlt : q < p := lt_of_sq_eq_two_mul_sq hq h
    cases even_of_sq_even p (q * q) h with
    | intro k hk =>
      rw [hk] at h
      have h1 : (2 * k) * (2 * k) = 2 * (2 * (k * k)) := by
        simp [Nat.mul_assoc, Nat.mul_left_comm]
      rw [h1] at h
      have h2 : q * q = 2 * (k * k) := (two_mul_inj h).symm
      have hk_ne : k ≠ 0 := by
        intro hk0
        rw [hk0] at h2
        simp at h2
        exact hq h2
      exact ih q hlt k hk_ne h2
