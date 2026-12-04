import GroupC.Derandomization
namespace Atlas500.GroupC
open AtlasA
noncomputable section

def serverCost {X : Type} [MetricSpace X] {k : ℕ}
    (pick : List X → Fin k) : List X → (Fin k → X) → List X → ℝ
  | _,_,[] => 0
  | h,c,q::s => by
    classical
    exact if ∃ i, c i=q then serverCost pick (q::h) c s
    else let i := pick (q::h); dist (c i) q + serverCost pick (q::h) (Function.update c i q) s
def TCS6575 : Prop := ∀ k : ℕ, 1 ≤ k → ∀ (X : Type) [MetricSpace X],
  Nonempty (Fin (k+1) ↪ X) → ∀ c : Fin k → X, ∃ (pick : List X → Fin k) (β : ℝ),
  0 ≤ β ∧ ∀ (s : List X) (offline : List X → Fin k),
    serverCost pick [] c s ≤ k*serverCost offline [] c s + β

def randomServer {n k : ℕ} (d : Fin n → Fin n → ℝ)
    (policy : List (Fin n × Option (Fin k)) → Fin n → Fin k → ℝ) :
    List (Fin n × Option (Fin k)) → (Fin k → Fin n) → List (Fin n) → ℝ
  | _,_,[] => 0
  | h,c,q::s => if ∃ i, c i=q then randomServer d policy ((q,none)::h) c s
    else ∑ i, policy h q i * (d (c i) q + randomServer d policy ((q,some i)::h) (Function.update c i q) s)
def TCS7317 : Prop := ∃ C : ℝ, 0 < C ∧ ∀ k n : ℕ, 2 ≤ k → k+1 ≤ n →
  ∀ d : Fin n → Fin n → ℝ, metricCost d → (∀ i j, d i j=d j i) → (∀ i j, d i j=0 → i=j) →
  ∀ c : Fin k → Fin n, ∃ (A : List (Fin n × Option (Fin k)) → Fin n → Fin k → ℝ) (β : ℝ),
    (∀ h q, law (A h q)) ∧ 0 ≤ β ∧ ∀ (s : List (Fin n)) (B : List (Fin n × Option (Fin k)) → Fin n → Fin k),
    randomServer d A [] c s ≤ C*(log₂ (k+1))^2 *
      randomServer d (fun h q i => if B h q = i then 1 else 0) [] c s + β

def packable {n : ℕ} (x : Fin n → ℝ) (p : Fin n → ℕ) :=
  ∀ b, (∑ i ∈ Finset.univ.filter (fun i => p i=b), x i) ≤ 1
def bins {n : ℕ} (p : Fin n → ℕ) := (Finset.univ.image p).card
def binOpt {n : ℕ} (x : Fin n → ℝ) := sInf {k : ℕ | ∃ p, packable x p ∧ bins p=k}
def allowedSizes {n} (x : Fin n → ℝ) := ∀ i, 0 < x i ∧ x i ≤ 1
def TCS7473 (a : ℝ) : Prop :=
  |a-sInf {r : ℝ | 1 ≤ r ∧ ∃ (A : List ℝ → ℕ) (β : ℝ), 0 ≤ β ∧
    ∀ n (x : Fin n → ℝ), allowedSizes x →
    let p (i : Fin n) := A ((List.ofFn x).take (i.val+1))
    packable x p ∧ bins p ≤ r*binOpt x + β}| ≤ 1/100

def bestFit (loads : List ℝ) (v : ℝ) : List ℝ := by
  classical
  let eligible := (List.finRange loads.length).filter (fun i => loads[i.val] + v ≤ 1)
  match eligible with
  | [] => exact loads ++ [v]
  | i::rest =>
    let best := rest.foldl (fun j k => if loads[j.val] < loads[k.val] then k else j) i
    exact loads.set best.val (loads[best.val]+v)
def permAvg {n} (f : Equiv.Perm (Fin n) → ℝ) : ℝ :=
  (∑ p, f p)/Fintype.card (Equiv.Perm (Fin n))
def TCS7381 (a : ℝ) : Prop :=
  |a - sInf {v : ℝ | ∃ M : ℕ, 1 ≤ M ∧ ∀ n (x : Fin n → ℝ), allowedSizes x →
      M ≤ binOpt x → permAvg (fun p => (((List.ofFn fun i => x (p i)).foldl bestFit []).length:ℝ)) /
        binOpt x ≤ v}| ≤ 1/100

def TCS6640 : Prop := ∃ (C a b : ℕ) (A : TM), ∀ n (x : Fin n → ℚ), allowedSizes (fun i => x i) →
  let input := listCode ratBits (List.ofFn x); let t := poly a b input.length
  let fit (r : Result) (p : Fin n → ℕ) := packable (fun i => x i) p ∧ r.output = listCode codeNat (List.ofFn p)
  everyRun A input t (fun r => ∃ p, fit r p) ∧
    2/3 ≤ chance A input t (fun r => ∃ p, fit r p ∧ bins p ≤ binOpt (fun i => x i) + C)

def assignBits {n m} (p : Fin n → Fin m) := listCode codeNat (List.ofFn fun i => (p i).val)
def possible {m n} (t : Fin m → Fin n → Option ℚ) (p : Fin n → Fin m) := ∀ j, (t (p j) j).isSome
def loadAt {m n} (t : Fin m → Fin n → Option ℚ) (p : Fin n → Fin m) (i : Fin m) :=
  ∑ j ∈ Finset.univ.filter (fun j => p j = i), (t i j).getD 0
def makespan {m n} (t : Fin m → Fin n → Option ℚ) (p : Fin n → Fin m) :=
  (List.ofFn (loadAt t p)).foldl max 0
def TCS6638 : Prop := ∃ ε : ℝ, 0 < ε ∧ ε < 1 ∧ detPoly (fun x r =>
  ∀ m n (t : Fin m → Fin n → Option ℚ), 0 < m → (∀ i j z, t i j=some z → 0 ≤ z) →
    (∃ p, possible t p) → x=codeNat m++codeNat n++table (fun z => match z with
      | none => [true] | some p => false::ratBits p) t →
    ∃ p, possible t p ∧ r.output=assignBits p ∧ ∀ q, possible t q →
      (makespan t p : ℝ) ≤ (2-ε)*((makespan t q:ℚ):ℝ))

def sched {m n} (p : Fin n → ℕ) (D : Fin n → Fin n → Bool)
    (a : Fin n → Fin m) (s : Fin n → ℕ) :=
  (∀ i j, D i j = true → s i+p i ≤ s j) ∧
  ∀ i j, i ≠ j → a i=a j → s i+p i ≤ s j ∨ s j+p j ≤ s i
def finish {n} (p s : Fin n → ℕ) : ℕ := (List.ofFn fun i => s i+p i).foldl max 0
def TCS6676 : Prop := ∃ ε : ℝ, 0 < ε ∧ ε < 1 ∧ detPoly (fun x r =>
  ∀ n m (p : Fin n → ℕ) (D : Fin n → Fin n → Bool), 0 < n → 0 < m →
  (∀ i, 0 < p i) → (∀ l, 1 ≤ l → ¬cyclic (fun i j => D i j=true) l) →
  x=codeNat n++codeNat m++(List.ofFn fun i => codeNat (p i)).flatten++table (fun b => [b]) D →
  ∃ (a : Fin n → Fin m) (s : Fin n → ℕ), sched p D a s ∧
    r.output=assignBits a++listCode codeNat (List.ofFn s) ∧
    ∀ (b : Fin n → Fin m) (t : Fin n → ℕ), sched p D b t → (finish p s:ℝ) ≤ (2-ε)*finish p t)

end
end Atlas500.GroupC
