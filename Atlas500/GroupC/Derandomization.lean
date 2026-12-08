import GroupC.Algorithms
import GroupC.GeneratorMachine
import GroupA.Circuits
namespace Atlas500.GroupC
open AtlasA
open GeneratorMachine
noncomputable section

def writes (M : TM) (x : Bits) (t : ℕ) (y : Bits) := outcome M x t (fun r => r.output = y)
def law {A : Type} [Fintype A] (μ : A → ℝ) := (∀ x, 0 ≤ μ x) ∧ ∑ x, μ x = 1
def TCS7271 : Prop := ∃ (C : ℕ) (E : (n : ℕ) → Cube n → Cube n → Bool) (M : Machine 1) (a b : ℕ),
  ∀ n, 1 ≤ n → (∀ x y, single M (fields [ones n, bits (List.ofFn x), bits (List.ofFn y)])
     (poly a b n) (bits [E n x y])) ∧
  ∀ X Y : Cube n → ℝ, law X → law Y → (∀ x, X x ≤ 1 / ((n:ℝ)*2^C)) →
    (∀ y, Y y ≤ 1 / ((n:ℝ)*2^C)) →
    |(∑ x, ∑ y, if E n x y then X x * Y y else 0)-1/2| ≤ 1/100

def TCS1015 : Prop := ∃ (C Δ a b : ℕ) (P E : Machine 1),
  ∀ n k : ℕ, 2 ≤ n → k ≤ n → ∃ (d m : ℕ) (ext : Cube n → Cube d → Cube m),
    d ≤ C*⌈log₂ n⌉₊ ∧ m ≤ k+d ∧ k+d ≤ m+Δ ∧
    single P (fields [ones n,bits (bin k)]) (poly a b n) (fields [bits (bin d),bits (bin m)]) ∧
    (∀ x y, single E (fields [ones n,bits (bin k),bits (List.ofFn x),bits (List.ofFn y)]) (poly a b n) (bits (List.ofFn (ext x y)))) ∧
    ∀ X : Cube n → ℝ, law X → (∀ x, X x ≤ 1/(2:ℝ)^k) →
    (∑ z : Cube m, |(∑ x, X x * avg (fun y => if ext x y = z then 1 else 0))-1/(2:ℝ)^m|)/2 ≤ 1/100

structure ROBP (n w : ℕ) where
  init : Fin w
  next : Fin n → Bool → Fin w → Fin w
  accepts : Fin w → Bool
def ROBP.eval {n w} (B : ROBP n w) (x : Cube n) :=
  B.accepts ((List.finRange n).foldl (fun state i => B.next i (x i) state) B.init)
def TCS6600 : Prop := ∃ (M : Machine 6) (C D : ℕ), 1 ≤ C ∧ 1 ≤ D ∧ M.letters = 2 ∧
  ∀ n w p : ℕ, 2 ≤ n → 2 ≤ w → 1 ≤ p →
    let q := ⌈log₂ n⌉₊ + ⌈log₂ w⌉₊ + p
    let clock := (n*w*2^p)^D
    let arg (mode : Bool) (u i : Bits) : Fin 6 → Text := ![bits [mode],bits (bin n),bits (bin w),bits (bin p),bits u,bits i]
    ∃ (s : ℕ) (G : Cube s → Cube n), s ≤ C*q ∧
    computes M true (arg false [] []) clock (bits (bin s)) (some (D*q)) ∧
    (∀ u i, computes M true (arg true (List.ofFn u) (bin (i.val+1))) clock (bits [G u i]) (some (D*q))) ∧
    ∀ B : ROBP n w, |avg (fun u => if B.eval (G u) then 1 else 0) -
      avg (fun x => if B.eval x then 1 else 0)| ≤ 1/(2:ℝ)^p

/-- De Morgan circuits internally put the n inputs before the two constants.
The submitted bit string uses the public numbering: constants, inputs, gates. -/
def circBits (n : ℕ) (C : Circuit) : Bits :=
  let index := fun i => if i < n then i+2 else if i < n+2 then i-n else i
  let tag : Kind → Bits := fun | .and => [false,false] | .or => [false,true] | .neg => [true,false] | _ => [true,true]
  satNat n ++ satNat C.gates.length ++ List.replicate n true ++
    C.gates.flatMap (fun g => tag g.kind ++ g.wires.flatMap (fun i => satNat (index i))) ++
    C.outs.flatMap (fun o => satNat (index o))
def TCS7523 : Prop := ∃ (M : TM) (a b : ℕ) (g : ℕ → ℝ), Deterministic M ∧
  (∀ n, 0 ≤ g n) ∧ (∀ ε : ℝ, 0 < ε → ∃ N, ∀ n ≥ N, g n ≤ ε*n) ∧
  ∀ n, 1 ≤ n → ∀ C : Circuit, C.valid n .dm → C.outs.length = 1 →
  let x := circBits n C
  outcome M x ⌊(a+1 : ℝ)*2^(g n)*(x.length+1)^(b+1)⌋₊
    (correct (∃ u : Cube n, C.eval .dm (List.ofFn u) = [true]))

def secureGenerator (hitting : Bool) := ∃ (s : ℕ → ℕ) (G : (n : ℕ) → Cube (s n) → Cube n)
    (A B : Machine 1) (a b : ℕ) (ε : ℕ → ℝ),
  (∀ n ≥ 2, 1 ≤ s n ∧ s n < n ∧ 0 < ε n ∧ ε n ≤ 1 ∧
    single A (ones n) (poly a b n) (bits (bin (s n))) ∧
    ∀ u, single B (fields [ones n,bits (List.ofFn u)]) (poly a b n) (bits (List.ofFn (G n u)))) ∧
  (∀ k : ℕ, ∃ N, ∀ n ≥ N, ε n ≤ 1/(n:ℝ)^k) ∧
  ∀ c : ℕ, 1 ≤ c → ∃ N, ∀ n ≥ max 2 N, ∀ C : Circuit, C.valid n .paidDM → C.outs.length=1 → C.gates.length ≤ n^c →
    let test (x : Cube n) := C.eval .paidDM (List.ofFn x) == [true]
    let u := avg (fun x => if test x then 1 else 0)
    if hitting then (ε n ≤ u → ∃ z, test (G n z) = true)
    else |avg (fun z => if test (G n z) then 1 else 0)-u| ≤ ε n
def TCS5341 : Prop := secureGenerator true → secureGenerator false

def printsEdges {n} (G : Graph n) (output : Bits) : Prop :=
  ∃ edges : List (Fin n × Fin n),
    let ordered := edges.map (fun e => (min e.1 e.2,max e.1 e.2))
    ordered.Nodup ∧ (∀ u v, (u,v) ∈ ordered ↔ u < v ∧ G.Adj u v) ∧
    output = codeNat n ++ edges.flatMap (fun e => codeNat (e.1.val+1) ++ codeNat (e.2.val+1))

def TCS6879 : Prop := by
  classical
  exact ∀ δ : ℚ, 0 < δ → ∃ d₀ : ℕ, 3 ≤ d₀ ∧ ∀ d ≥ d₀,
    ∃ (η : ℚ) (a b : ℕ) (M : TM) (n : ℕ → ℕ) (G : (j : ℕ) → Graph (n j)),
    0 < η ∧ η < 1/2 ∧ Deterministic M ∧ ∀ j ≥ 1, n j < n (j+1) ∧
    outcome M (List.replicate j true) (poly a b j) (fun r => printsEdges (G j) r.output) ∧
    (∀ i, ((G j).neighborFinset i).card = d) ∧
    ∀ S : Subsets (n j), 1 ≤ S.card → (S.card : ℚ) ≤ η*n j →
    ((d:ℚ)-2-δ)*S.card ≤ ((Finset.univ.filter (fun u => u ∉ S ∧ ∃ v ∈ S, (G j).Adj u v)).card : ℚ)

end
end Atlas500.GroupC
