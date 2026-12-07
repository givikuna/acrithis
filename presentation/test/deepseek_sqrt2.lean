structure MyRat where
  num : Int
  den : Nat

inductive Real : Type where
  | ofRat : MyRat -> Real
  | sqrt2 : Real

namespace Real

  def Irrational (x : Real) : Prop :=
    ∀ q : MyRat, x ≠ ofRat q

  theorem sqrt2_irrat : Irrational sqrt2 := by
    intro q h
    cases h

end Real
