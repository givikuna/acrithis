-- The original Nat statement is false:
-- 0 - 1 = 0 in Nat, but 0 ≠ 1.
example : ¬ ∀ a b : Nat, a - b = 0 → a = b := by
  intro h
  have h01 : (0 : Nat) = 1 := h 0 1 rfl
  exact Nat.zero_ne_one h01

-- The corresponding statement for integers is true.
theorem int_sub_eq_zero {a b : Int} (h : a - b = 0) : a = b := by
  exact sub_eq_zero.mp h
