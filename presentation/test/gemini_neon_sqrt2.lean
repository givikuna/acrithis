private theorem even_or_odd (n : Nat) : (∃ k, n = 2 * k) ∨ (∃ k, n = 2 * k + 1) := by
  induction n with
  | zero => exact Or.inl ⟨0, rfl⟩
  | succ n ih =>
    cases ih with
    | inl h =>
      cases h with
      | intro k hk => exact Or.inr ⟨k, congrArg Nat.succ hk⟩
    | inr h =>
      cases h with
      | intro k hk => exact Or.inl ⟨k + 1, congrArg Nat.succ hk⟩

private theorem even_ne_odd : ∀ a b : Nat, 2 * a ≠ 2 * b + 1
  | 0, _, h => Nat.noConfusion h
  | _ + 1, 0, h => Nat.noConfusion (Nat.succ.inj h)
  | a + 1, b + 1, h => even_ne_odd a b (Nat.succ.inj (Nat.succ.inj h))

private theorem mul_two_inj : ∀ {a b : Nat}, 2 * a = 2 * b → a = b
  | 0, 0, _ => rfl
  | 0, _ + 1, h => Nat.noConfusion h
  | _ + 1, 0, h => Nat.noConfusion h
  | a + 1, b + 1, h => congrArg Nat.succ (mul_two_inj (Nat.succ.inj (Nat.succ.inj h)))

private theorem two_mul_add (a : Nat) : ∀ b : Nat, 2 * a + 2 * b = 2 * (a + b)
  | 0 => rfl
  | b + 1 => congrArg (fun x => x + 2) (two_mul_add a b)

private theorem two_mul_mul (a : Nat) : ∀ b : Nat, (2 * a) * b = 2 * (a * b)
  | 0 => rfl
  | b + 1 => Eq.trans (congrArg (fun x => x + 2 * a) (two_mul_mul a b)) (two_mul_add (a * b) a)

private theorem even_sq (k : Nat) : (2 * k) * (2 * k) = 2 * (2 * (k * k)) := by
  rw [two_mul_mul, Nat.mul_comm k (2 * k), two_mul_mul]

private theorem odd_sq (k : Nat) :
    (2 * k + 1) * (2 * k + 1) = 2 * (k * (2 * k + 1) + k) + 1 := by
  change (2 * k + 1) * (2 * k) + 2 * k + 1 = 2 * (k * (2 * k + 1) + k) + 1
  rw [Nat.mul_comm (2 * k + 1) (2 * k), two_mul_mul, two_mul_add]

private theorem even_of_sq_even {p m : Nat} (h : p * p = 2 * m) : ∃ k, p = 2 * k := by
  cases even_or_odd p with
  | inl hk => exact hk
  | inr hk =>
    cases hk with
    | intro k hk =>
      rw [hk, odd_sq] at h
      exact False.elim (even_ne_odd m (k * (2 * k + 1) + k) h.symm)

private theorem le_two_mul : ∀ k : Nat, k ≤ 2 * k
  | 0 => Nat.le.refl
  | k + 1 => Nat.le.step (Nat.succ_le_succ (le_two_mul k))

private theorem half_le_pred {q n : Nat} (hq : q ≠ 0) (h : 2 * q ≤ n + 1) : q ≤ n := by
  cases q with
  | zero => exact False.elim (hq rfl)
  | succ k =>
    have h' : Nat.succ (2 * k) ≤ n := Nat.le_of_succ_le_succ h
    exact Nat.le_trans (Nat.succ_le_succ (le_two_mul k)) h'

private theorem sqrt2_irrational_aux (n : Nat) :
    ∀ p q : Nat, q ≤ n → q ≠ 0 → p * p ≠ 2 * (q * q) := by
  induction n with
  | zero =>
    intro _ q hle hq
    cases q with
    | zero => exact False.elim (hq rfl)
    | succ k => exact False.elim (Nat.not_succ_le_zero k hle)
  | succ n ih =>
    intro p q hle hq heq
    cases even_of_sq_even heq with
    | intro p' hp =>
      rw [hp, even_sq] at heq
      have hq2 : q * q = 2 * (p' * p') := (mul_two_inj heq).symm
      cases even_of_sq_even hq2 with
      | intro q' hq' =>
        rw [hq', even_sq] at hq2
        have heq' : p' * p' = 2 * (q' * q') := (mul_two_inj hq2).symm
        have hq'0 : q' ≠ 0 := by
          intro h0
          rw [h0] at hq'
          exact hq hq'
        rw [hq'] at hle
        exact ih p' q' (half_le_pred hq'0 hle) hq'0 heq'

/-- There are no natural numbers `p, q` with `q ≠ 0` such that `p² = 2q²`. -/
theorem sqrt2_irrational (p q : Nat) (hq : q ≠ 0) : p * p ≠ 2 * (q * q) :=
  sqrt2_irrational_aux q p q Nat.le.refl hq

/-- There are no integers `p, q` with `q ≠ 0` such that `p² = 2q²`. -/
theorem sqrt2_irrational_int (p q : Int) (hq : q ≠ 0) : p * p ≠ 2 * (q * q) := by
  intro h
  cases p with
  | ofNat a =>
    cases q with
    | ofNat b =>
      have hb : b ≠ 0 := fun hb => hq (congrArg Int.ofNat hb)
      exact sqrt2_irrational a b hb (Int.ofNat.inj h)
    | negSucc b =>
      exact sqrt2_irrational a (b + 1) (fun hb => Nat.noConfusion hb) (Int.ofNat.inj h)
  | negSucc a =>
    cases q with
    | ofNat b =>
      have hb : b ≠ 0 := fun hb => hq (congrArg Int.ofNat hb)
      exact sqrt2_irrational (a + 1) b hb (Int.ofNat.inj h)
    | negSucc b =>
      exact sqrt2_irrational (a + 1) (b + 1) (fun hb => Nat.noConfusion hb) (Int.ofNat.inj h)
