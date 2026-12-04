import GroupC.Algorithms
import GroupA.Circuits
namespace Atlas500.GroupC
open AtlasA
noncomputable section

def writes (M : TM) (x : Bits) (t : ℕ) (y : Bits) := outcome M x t (fun r => r.output = y)
def law {A : Type} [Fintype A] (μ : A → ℝ) := (∀ x, 0 ≤ μ x) ∧ ∑ x, μ x = 1
def TCS7271 : Prop := ∃ (C : ℕ) (E : (n : ℕ) → Cube n → Cube n → Bool) (L : Lang), P L ∧
  ∀ n, 1 ≤ n → (∀ x y, L (tuple [unary n,List.ofFn x,List.ofFn y]) ↔ E n x y = true) ∧
  ∀ X Y : Cube n → ℝ, law X → law Y → (∀ x, X x ≤ 1 / ((n:ℝ)*2^C)) →
    (∀ y, Y y ≤ 1 / ((n:ℝ)*2^C)) →
    |(∑ x, ∑ y, if E n x y then X x * Y y else 0)-1/2| ≤ 1/100

def TCS1015 : Prop := ∃ (C Δ a b : ℕ) (P E : TM), Deterministic P ∧ Deterministic E ∧
  ∀ n k : ℕ, 2 ≤ n → k ≤ n → ∃ (d m : ℕ) (ext : Cube n → Cube d → Cube m),
    d ≤ C*⌈log₂ n⌉₊ ∧ m ≤ k+d ∧ k+d ≤ m+Δ ∧
    writes P (pair (unary n) (bin k)) (poly a b n) (pair (bin d) (bin m)) ∧
    (∀ x y, writes E (tuple [unary n,bin k,List.ofFn x,List.ofFn y]) (poly a b n) (List.ofFn (ext x y))) ∧
    ∀ X : Cube n → ℝ, law X → (∀ x, X x ≤ 1/(2:ℝ)^k) →
    (∑ z : Cube m, |(∑ x, X x * avg (fun y => if ext x y = z then 1 else 0))-1/(2:ℝ)^m|)/2 ≤ 1/100

structure ROBP (n w : ℕ) where
  init : Fin w
  next : Fin n → Bool → Fin w → Fin w
  accepts : Fin w → Bool
def ROBP.eval {n w} (B : ROBP n w) (x : Cube n) :=
  B.accepts ((List.finRange n).foldl (fun state i => B.next i (x i) state) B.init)
def TCS6600 : Prop := ∃ (M : TM) (C D : ℕ), 1 ≤ C ∧ 1 ≤ D ∧ Deterministic M ∧
  ∀ n w p : ℕ, 2 ≤ n → 2 ≤ w → 1 ≤ p →
    let q := ⌈log₂ n⌉₊ + ⌈log₂ w⌉₊ + p
    let clock := (n*w*2^p)^D; let args := tuple [bin n,bin w,bin p]
    ∃ (s : ℕ) (G : Cube s → Cube n), s ≤ C*q ∧
    outcome M (false::args) clock (fun r => r.output = bin s ∧ r.work ≤ D*q) ∧
    (∀ u i, outcome M (true::(tuple [args,List.ofFn u,bin i.val])) clock
      (fun r => r.output = [G u i] ∧ r.work ≤ D*q)) ∧
    ∀ B : ROBP n w, |avg (fun u => if B.eval (G u) then 1 else 0) -
      avg (fun x => if B.eval x then 1 else 0)| ≤ 1/(2:ℝ)^p

def circBits (n : ℕ) (C : Circuit) : Bits :=
  let tag : Kind → ℕ := fun | .and => 0 | .or => 1 | .neg => 2 | _ => 3
  unary n ++ listCode (fun g : Gate => codeNat (tag g.kind) ++ listCode codeNat g.wires) C.gates ++
    listCode codeNat C.outs
def TCS7523 : Prop := ∃ (M : TM) (a b : ℕ) (g : ℕ → ℝ), Deterministic M ∧
  (∀ n, 0 ≤ g n) ∧ (∀ ε : ℝ, 0 < ε → ∃ N, ∀ n ≥ N, g n ≤ ε*n) ∧
  ∀ n, 1 ≤ n → ∀ C : Circuit, C.valid n .dm → C.outs.length = 1 →
  let x := circBits n C
  outcome M x (⌈(2:ℝ)^(g n)⌉₊ * poly a b x.length) (correct (∃ u : Cube n, C.eval .dm (List.ofFn u) = [true]))

def secureGenerator (hitting : Bool) := ∃ (s : ℕ → ℕ) (G : (n : ℕ) → Cube (s n) → Cube n)
    (A B : TM) (a b : ℕ) (ε : ℕ → ℝ), Deterministic A ∧ Deterministic B ∧
  (∀ n ≥ 2, 1 ≤ s n ∧ s n < n ∧ 0 < ε n ∧ ε n ≤ 1 ∧
    writes A (unary n) (poly a b n) (bin (s n)) ∧
    ∀ u, writes B (pair (unary n) (List.ofFn u)) (poly a b n) (List.ofFn (G n u))) ∧
  (∀ k : ℕ, ∃ N, ∀ n ≥ N, ε n ≤ 1/(n:ℝ)^k) ∧
  ∀ c : ℕ, ∃ N, ∀ n ≥ max 2 N, ∀ C : Circuit, C.valid n .dm → C.outs.length=1 → C.gates.length ≤ n^c →
    let test (x : Cube n) := C.eval .dm (List.ofFn x) == [true]
    let u := avg (fun x => if test x then 1 else 0)
    if hitting then (ε n ≤ u → ∃ z, test (G n z) = true)
    else |avg (fun z => if test (G n z) then 1 else 0)-u| ≤ ε n
def TCS5341 : Prop := secureGenerator true → secureGenerator false

def TCS6879 : Prop := by
  classical
  exact ∀ δ : ℚ, 0 < δ → ∃ d₀ : ℕ, 3 ≤ d₀ ∧ ∀ d ≥ d₀,
    ∃ (η : ℚ) (a b : ℕ) (M : TM) (n : ℕ → ℕ) (G : (j : ℕ) → Graph (n j)),
    0 < η ∧ η < 1/2 ∧ Deterministic M ∧ ∀ j ≥ 1, n j < n (j+1) ∧
    writes M (List.replicate j true) (poly a b j) (graphBits (G j)) ∧
    (∀ i, ((G j).neighborFinset i).card = d) ∧
    ∀ S : Subsets (n j), 1 ≤ S.card → (S.card : ℚ) ≤ η*n j →
    ((d:ℚ)-2-δ)*S.card ≤ ((Finset.univ.filter (fun u => u ∉ S ∧ ∃ v ∈ S, (G j).Adj u v)).card : ℚ)

end
end Atlas500.GroupC
