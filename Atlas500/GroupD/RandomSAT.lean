import GroupD.Codes
namespace TCS500.Full.D
open scoped Classical BigOperators
noncomputable section
def satSuccess (k n : Nat) (α : ℝ) (M : Machine) (K d : Nat) :=
  let m := ⌊α*n⌋₊
  let L := Fin n × Bool
  let lim := K*(n+m*k*(n.log2+2)+(code n).length+(code k).length+(code m).length+1)^d
  let samp := Fin m → Fin k → L
  let enc := fun (F : samp) => code n ++ code k ++ code m ++
    (List.ofFn (fun i => (List.ofFn (fun j => (F i j).2 :: binWidth (n.log2+1) (F i j).1.val)).flatten)).flatten
  let ok := fun (a : samp × (Fin lim → Bool)) => ∃ v : Fin n → Bool,
    run M lim a.2 (initial M (enc a.1))=some (true,List.ofFn v) ∧ ∀ i, ∃ j, v (a.1 i j).1=(a.1 i j).2
  (countTrue ok:ℝ)/Fintype.card (samp × (Fin lim → Bool))
def satDensity (k : Nat) := sSup {α : ℝ | 0≤α ∧ ∃ (M : Machine) (K d : Nat), ∀ ε : ℝ, 0<ε →
  ∃ N : Nat, ∀ n ≥ max 1 N, 1-ε ≤ satSuccess k n α M K d}
def randomSatThreshold := ∀ ε : ℝ, 0<ε → ∃ K : Nat, ∀ k ≥ max 3 K,
  |satDensity k / ((2:ℝ)^k * Real.log k / k)-1|<ε
def suffixErrors {a} (x y : List (Fin a)) (j : Nat) := ((x.drop j).zip (y.drop j)).countP (fun t => t.1≠t.2)
def explicitTreeCodes := ∃ (q : Nat) (δ α : ℝ) (E D : Machine) (K k : Nat) (enc : Nat → Bits → List (Fin q)),
  2≤q ∧ 0<δ ∧ δ<1 ∧ 0<α ∧ α<δ/2 ∧ ∀ N : Nat, 1≤N →
  let send := fun (v : List (Fin q)) => v.flatMap (fun i => binWidth ((q-1).log2+1) i.val)
  let header := List.replicate N true ++ [false]
  (∀ x : Bits, x.length≤N → (enc N x).length=x.length ∧
    (∀ j ≤ x.length, enc N (x.take j)=(enc N x).take j) ∧
    detRun E (header++x) (K*(N+1)^k)=some (true,send (enc N x))) ∧
  (∀ (x y : Bits) (j : Nat), x.length=y.length → x.length≤N → j<x.length → x.take j=y.take j →
    x[j]?≠y[j]? → δ*(x.length-j:Nat) ≤ (suffixErrors (enc N x) (enc N y) j:ℝ)) ∧
  ∀ v : List (Fin q), 1≤v.length → v.length≤N → ∃ b out,
    detRun D (header++send v) (K*(N+1)^k)=some (b,out) ∧ (b=true → out.length=v.length) ∧
    ∀ x : Bits, x.length=v.length →
      (∀ j < v.length, (suffixErrors v (enc N x) j:ℝ) ≤ α*(v.length-j:Nat)) → b=true ∧ out=x
end
end TCS500.Full.D
