import GroupA.Streams

namespace AtlasA
attribute [local instance] Classical.propDecidable
abbrev CNF3 := List (List (Bool × Nat))
def cnfBytes (F : CNF3) := codeNat F.length ++ (F.flatMap fun c => codeNat c.length ++ c.flatMap fun (b,i) => b::codeNat i)
def satisfiable (F : CNF3) := ∃ v : Nat → Bool, ∀ c ∈ F, ∃ l ∈ c, v l.2=l.1
/-- Here no clause-width restriction is imposed. The deterministic verifier
rejects all malformed inputs and every certificate for every satisfiable CNF,
including certificates longer than the short-witness guarantee. -/
def TCS0002 := ∃ (V : Lang) (c k : Nat), P V ∧
  (∀ x, V x → ∃ (F : CNF3) (π : Bits), x=pair (cnfBytes F) π ∧ ¬satisfiable F) ∧
  ∀ F : CNF3, ¬satisfiable F → ∃ π : Bits, π.length≤poly c k (cnfBytes F).length ∧ V (pair (cnfBytes F) π)
def answers (next : Bits → Bits) (input random : Bits) (π : Nat → Nat) : Nat → List Nat
  | 0 => []
  | n+1 =>
    let old := answers next input random π n
    old ++ [π (unsigned (next (tuple [input,random,natListCode old])))]
def pcpAccept (next finish : Bits → Bits) (x R : Bits) (π : Nat → Nat) (q : Nat) :=
  finish (tuple [x,R,natListCode (answers next x R π q)])=[true]
def TCS7268 := ∃ (next finish : Bits → Bits) (a b q k : Nat), FP next ∧ FP finish ∧ 0<a ∧ 0<b ∧ 0<q ∧ 0<k ∧
  ∀ F : CNF3, (∀ c ∈ F, c.length≤3 ∧ ∀ l ∈ c, 0<l.2) →
    let x:=cnfBytes F; let N:=x.length; let m:=(N+2)^b; let r:=((N+2)^a-1).log2+1
    let proof := fun (p : Fin m → Fin m) i => if h : i<m then (p ⟨_,h⟩).val else 0
    (∀ p R, R ∈ allBits r → ∀ j<q, unsigned (next (tuple [x,R,natListCode (answers next x R (proof p) j)]))<m) ∧
    (satisfiable F → ∃ p, ∀ R ∈ allBits r, pcpAccept next finish x R (proof p) q) ∧
    (¬satisfiable F → ∀ p, (N+2)*((allBits r).countP (fun R => decide (pcpAccept next finish x R (proof p) q)))^k ≤ (2^r)^k)

def byteList (xs : List Nat) := (List.intercalate [[true,false]] (xs.map fun n => (bin n).map fun b => [false,b])).flatten
def SteinerInput {n} (g : Graph n) (terms : Finset (Fin n)) (w : Fin n → Fin n → ℚ) :=
  let es:=undirectedList g
  byteList ([n]++(List.range n).map (·+1)++[es.length]++(es.flatMap fun (i,j) =>
    [i.val+1,j.val+1,(w i j).num.natAbs,(w i j).den])++[terms.card]++
    ((List.finRange n).filter (· ∈ terms)).map (fun i => i.val+1))
def steiner {n} (g : Graph n) (ts : Finset (Fin n)) (fs : List (Fin n × Fin n)) :=
  let vs:=ts ∪ (fs.flatMap (fun (i,j) => [i,j])).toFinset
  fs.Nodup ∧ (∀ e ∈ fs, e ∈ undirectedList g) ∧ fs.length+1=vs.card ∧
    ∀ i ∈ vs, ∀ j ∈ vs, reachable (fun a b => decide ((a,b) ∈ fs ∨ (b,a) ∈ fs)) i j
def steinerOut {n} (g : Graph n) (fs : List (Fin n × Fin n)) :=
  byteList (fs.length::fs.map fun e => (undirectedList g).idxOf e+1)
noncomputable def steinerRatio (r : ℝ) := 1≤r ∧ ∃ (M : TM) (c d : Nat),
  (∀ x ω, ∃ z, M.exec x ω (poly c d x.length) (initial M)=some z) ∧
  ∀ (n : Nat) (g : Graph n) (ts : Finset (Fin n)) (w : Fin n → Fin n → ℚ),
    simple g → connected g → 2≤ts.card → (∀ i j, w i j≥0 ∧ w i j=w j i) →
    let x:=SteinerInput g ts w; let budget:=poly c d x.length
    ∃ out : Bits → List (Fin n × Fin n), (∀ coins ∈ allBits budget, ∃ z,
      M.exec x (fun i => coins.getD i false) budget (initial M)=some z ∧
      steiner g ts (out coins) ∧ (out coins).Pairwise (fun a b => (undirectedList g).idxOf a < (undirectedList g).idxOf b) ∧
      z.output=steinerOut g (out coins)) ∧
    ∀ fs, steiner g ts fs →
      (((allBits budget).map fun t => ((out t).map fun (i,j) => (w i j : ℝ)).sum).sum) ≤
        2^budget*r*(fs.map fun (i,j) => (w i j : ℝ)).sum
noncomputable def steinerOptRatio := sInf {r : ℝ | steinerRatio r}
def TCS7358 (answer : ℝ) := |answer-steinerOptRatio|≤1/100
theorem steiner_of_bounds {L U : ℝ} (lower : L≤steinerOptRatio)
    (upper : steinerOptRatio≤U) (width : U-L≤1/50) : TCS7358 ((L+U)/2) :=
  midpoint_error lower upper width

def combos : List (List Nat) → List (List Nat)
  | [] => [[]] | a::as => a.flatMap fun i => (combos as).map (i::·)
structure LLL (n m : Nat) where
  dom : Fin m → Nat
  pos : ∀ j, 0<dom j
  law : (j : Fin m) → Fin (dom j) → ℚ
  nonneg : ∀ j v, 0≤law j v
  total : ∀ j, ∑ v, law j v=1
  names : Fin m → Nat
  distinct : Function.Injective names
  vars : Fin n → List (Fin m)
  uniq : ∀ i, (vars i).Nodup
  bad : Fin n → List Nat → Bool
def LLL.dep {n m} (I : LLL n m) (i j : Fin n) := decide (i≠j ∧ ∃ v ∈ I.vars i, v ∈ I.vars j)
def LLL.badFor {n m} (I : LLL n m) (i : Fin n) (v : (j : Fin m) → Fin (I.dom j)) := I.bad i ((I.vars i).map fun j => (v j).val)
noncomputable def LLL.badProb {n m} (I : LLL n m) (i : Fin n) := ∑ v : ((j : Fin m) → Fin (I.dom j)),
  if I.badFor i v then ∏ j, I.law j (v j) else 0
def LLL.info {n m} (I : LLL n m) (i : Fin n) :=
  tuple ((I.vars i).map fun j => codeNat (I.names j) ++ codeNat (I.dom j) ++ (List.ofFn fun v => ratCode (I.law j v)).flatten) ++
    (combos ((I.vars i).map fun j => List.range (I.dom j))).map (I.bad i)
def TCS6554 := ∃ c ≥ 2, ∀ d ≥ 2, ∃ (A : LocalProc) (K : Nat), ∀ (n m : Nat) (I : LLL n m) (N : Net n) (id : Fin n → Nat),
  2≤n → N.g=I.dep → maxDeg N≤d → idOK id → (∀ i, I.badProb i*d^c<1/2) →
    protocol A N (fun i => pair (localInput N id [d] true i) (I.info i)) none (K*logSize (logSize n)) (1-1/(n:ℚ)^3)
      (fun y => ∃ v : (j : Fin m) → Fin (I.dom j), ∀ i, I.badFor i v=false ∧ y i=natListCode ((I.vars i).map fun j => (v j).val))

inductive Probe where | ask (id port : Nat) | answer (port : Option Nat)
def Probe.code : Probe → Bits
  | .ask id j => [false]++codeNat id++codeNat j | .answer none => [true,false]
  | .answer (some j) => [true,true]++codeNat j
def probeView {n} (N : Net n) (id : Fin n → Nat) (color : Fin n → Bool) (i : Fin n) :=
  codeNat (id i) ++ codeNat (N.ports i).length ++ [color i]
inductive ProbeRun {n} (N : Net n) (id : Fin n → Nat) (color : Fin n → Bool) (alg : Bits → Bits) :
    Bits → Finset (Fin n) → Option Nat → Finset (Fin n) → Prop where
  | halt {h S p} : alg h=(Probe.answer p).code → ProbeRun N id color alg h S p S
  | step {h S u j v p U} : u ∈ S → alg h=(Probe.ask (id u) j).code → (N.ports u)[j]?=some v →
    ProbeRun N id color alg (pair h (probeView N id color v ++ codeNat ((N.ports v).idxOf u))) (insert v S) p U →
    ProbeRun N id color alg h S p U
def TCS0519 := ∃ (alg : Bits → Bits) (C k : Nat), Computed alg ∧ ∀ (n Δ : Nat) (N : Net n) (id : Fin n → Nat) (col : Fin n → Bool),
  0<n → 0<Δ → maxDeg N≤Δ → idOK id → simple N.g → (∀ i j, N.g i j=true → col i≠col j) →
  ∃ mate : Fin n → Option (Fin n), (∀ i, ∃ U port, ProbeRun N id col alg
    (natListCode [n,Δ] ++ probeView N id col i) {i} port U ∧ U.card≤C*(Δ+1)^k ∧
    (match port with | none => mate i=none | some j => ∃ v, (N.ports i)[j]?=some v ∧ mate i=some v)) ∧
  (∀ i j, mate i=some j → mate j=some i) ∧ ∀ i j, N.g i j=true → mate i≠none ∨ mate j≠none
end AtlasA
