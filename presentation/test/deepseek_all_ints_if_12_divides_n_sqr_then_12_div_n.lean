theorem counterexample :
    ¬ (∀ n : Int, (12 : Int) ∣ n ^ 2 → (12 : Int) ∣ n) := by
  intro h
  have hsq : (12 : Int) ∣ (6 : Int) ^ 2 := by
    exact ⟨3, by decide⟩
  have h6 : (12 : Int) ∣ (6 : Int) := h 6 hsq
  have hnot : ¬ ((12 : Int) ∣ (6 : Int)) := by
    decide
  exact hnot h6
