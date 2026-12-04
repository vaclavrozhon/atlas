/-! Černý conjecture, TCS500 card TCS-6558. -/

namespace TCS500.Cerny

/-- A word resets a transition system if it sends every state to the same state. -/
def IsResetWord {State Symbol : Type} (step : State → Symbol → State)
    (word : List Symbol) : Prop :=
  ∃ target : State, ∀ start : State, word.foldl step start = target

/-- Some reset word has at most the specified number of letters. -/
def ResetWithin {State Symbol : Type} (step : State → Symbol → State)
    (bound : Nat) : Prop :=
  ∃ word : List Symbol, word.length ≤ bound ∧ IsResetWord step word

/-- Every synchronizing complete DFA on n ≥ 1 states over a finite nonempty
alphabet has a reset word of length at most (n − 1)². -/
def Statement : Prop :=
  ∀ (n k : Nat), 0 < n → 0 < k → ∀ step : Fin n → Fin k → Fin n,
    (∃ word : List (Fin k), IsResetWord step word) →
    ResetWithin step ((n - 1) ^ 2)

end TCS500.Cerny
