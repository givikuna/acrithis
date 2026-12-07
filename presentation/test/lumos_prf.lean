import Mathlib.Tactic

theorem twelve_divides_square_implies_twelve_divides_number (n : ℤ) :
  12 ∣ n² → 12 ∣ n := by
  intro h

  have 12_eq : 12 = 4 * 3 := rfl
  have two_two : 4 = 2^2 := rfl
  have three : 3 ≠ 0 := by norm_num

  have h_not : ¬(12 ∣ n) := by assumption

  have h2 : ¬(2^2 ∣ n) := by apply Not_dvd_of_not_dvd h_not
  have h3 : ¬(3 ∣ n) := by apply Not_dvd_of_not_dvd h_not

  have h_sq : 12 ∣ n² := by assumption

  obtain h4 : 4 ∣ n², h3_sq : 3 ∣ n²
    := by rwa [12_eq]

  have h2_sq : 2 ∣ n² := by exact h4
  have h2 : 2 ∣ n := by apply Dvd.dvd_mul_left (2 : ℤ) h2_sq

  have contra : False := by contradiction h2 h2'

  show 12 ∣ n from contra
