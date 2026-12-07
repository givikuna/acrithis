theorem nat_sq_ne_two (n : Nat) : n ^ 2 ≠ 2 := by
  intro h
  by_cases hs : n ≤ 1
  · have hcases : n = 0 ∨ n = 1 := by omega
    rcases hcases with h0 | h1
    · subst n
      exact (by decide : (0 : Nat) ^ 2 ≠ 2) h
    · subst n
      exact (by decide : (1 : Nat) ^ 2 ≠ 2) h
  · have hlarge : 2 ≤ n := by omega
    have hprod : 2 * 2 ≤ n * n :=
      Nat.mul_le_mul hlarge hlarge
    have heq : n * n = 2 := by
      simpa [Nat.pow_succ] using h
    have hfalse : 4 ≤ 2 := by
      simpa [heq] using hprod
    omega

theorem int_sq_ne_two (z : Int) : z ^ 2 ≠ 2 := by
  intro h
  have hnat : z.natAbs ^ 2 = 2 := by
    cases z <;> simpa [Int.pow, Nat.pow_succ] using h
  exact nat_sq_ne_two z.natAbs hnat

theorem sqrt2_irrational (q : Rat) : q ^ 2 ≠ 2 := by
  intro h
  have hnum : q.num ^ 2 = 2 := by
    have hn := congrArg Rat.num h
    change q.num ^ 2 = 2 at hn
    exact hn
  exact int_sq_ne_two q.num hnum
