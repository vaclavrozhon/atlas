import GroupC.Machines

namespace Atlas500.GroupC.GeneratorMachine
open AtlasA

/-- The delimiter is distinct from either data bit. Blank and the two endmarkers are
read-only tape symbols and cannot be written to the output. -/
inductive Letter where | bit (b : Bool) | sep deriving DecidableEq
abbrev Text := List Letter
def bits (s : Bits) : Text := s.map Letter.bit
def ones (n : ℕ) : Text := List.replicate n (.bit true)
def fields (xs : List Text) : Text := List.intercalate [.sep] xs

inductive Read where | data (a : Letter) | left | right | blank
inductive Action (Q Γ Input Work : Type) where
  | halt
  | step (state : Q) (readMove : Input → Motion)
      (write : Work → Γ) (workMove : Work → Motion) (emit : Option Letter)

/-- All arguments to the transition function have finite types, giving one fixed
finite table. Symbol 0 is blank. Work tapes are indexed by natural numbers. -/
structure Machine (inputs : ℕ) where
  states : ℕ
  letters : ℕ
  tapes : ℕ
  transition : Fin (states+1) → (Fin inputs → Read) → (Fin tapes → Fin (letters+1)) →
    Action (Fin (states+1)) (Fin (letters+1)) (Fin inputs) (Fin tapes)

structure Config {k : ℕ} (M : Machine k) where
  q : Fin (M.states+1)
  pos : Fin k → ℕ
  head : Fin M.tapes → ℕ
  tape : Fin M.tapes → ℕ → Fin (M.letters+1)
  high : Fin M.tapes → ℕ
  outputRev : Text

def move (p : ℕ) : Motion → ℕ
  | .left => p-1 | .stay => p | .right => p+1

def readAt (marked : Bool) (x : Text) (p : ℕ) : Read :=
  if marked then
    if p = 0 then .left else (x[p-1]?.map Read.data).getD .right
  else (x[p]?.map Read.data).getD .blank

def run {k} (M : Machine k) (marked : Bool) (x : Fin k → Text) :
    ℕ → Config M → Option (Text × ℕ)
  | 0, _ => none
  | fuel+1, s =>
    match M.transition s.q (fun i => readAt marked (x i) (s.pos i)) (fun i => s.tape i (s.head i)) with
    | .halt => some (s.outputRev.reverse, (List.ofFn fun i => s.high i + 1).sum)
    | .step q readMove write workMove emit =>
      let head i := move (s.head i) (workMove i)
      run M marked x fuel {
        q, pos := fun i => if marked then min ((x i).length+1) (move (s.pos i) (readMove i))
                            else move (s.pos i) (readMove i)
        head, tape := fun i j => if j = s.head i then write i else s.tape i j
        high := fun i => max (s.high i) (head i)
        outputRev := match emit with | none => s.outputRev | some a => a :: s.outputRev }

def computes {k} (M : Machine k) (marked : Bool) (x : Fin k → Text) (time : ℕ)
    (out : Text) (space : Option ℕ := none) : Prop :=
  let initial : Config M := ⟨0, fun _ => 0, fun _ => 0, fun _ _ => 0, fun _ => 0, []⟩
  ∃ cells, run M marked x time initial = some (out,cells) ∧ ∀ b, space = some b → 2*cells ≤ b

def single (M : Machine 1) (x : Text) (time : ℕ) (out : Text) :=
  computes M false (fun _ => x) time out

end Atlas500.GroupC.GeneratorMachine
