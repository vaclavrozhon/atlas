import GroupB.Query
import GroupB.Protocols

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical
abbrev Cyc (N : ℕ) := Bool × Fin N
def cosetV {N} (s u : Fin N) (x : Cyc N) : ℂ :=
  if (!x.1 ∧ x.2=u) ∨ (x.1=true ∧ x.2.val=(u.val+s.val)%N) then 1/(Real.sqrt 2:ℝ) else 0
def cosetM {N k} (s : Fin N) : QM (Fin k → Cyc N) := fun x y =>
  ∏ i, ((∑ u : Fin N, cosetV s u (x i)*star (cosetV s u (y i)))/(N:ℂ))
def diagInv {α : Type} [Fintype α] (G T P : QM α) := ∃ (U : QM α) (l : α → ℝ),
  unitaryM U ∧ (∀ i, 0≤l i) ∧ ∀ i j,
    G i j = ∑ t, U i t*(l t:ℂ)*star (U j t) ∧
    T i j = ∑ t, U i t*((Real.sqrt (l t))⁻¹:ℝ)*star (U j t) ∧
    P i j = ∑ t, if 0<l t then U i t*star (U j t) else 0
def cosetInput {N k} (x : Fin k → Cyc N) := (List.ofFn x).flatMap (fun (b,i) => b::fixedBits ((N-1).log2+1) i.val)
def tcs4811 : Prop := ∃ (F : Word → QC) (out : Word → Word), efficient id (fun c => unary c.wires++c.code) F ∧ FP out ∧
  ∀ N k m : ℕ, 2≤N → 1≤k → 2≤m →
  let w := tuple [encNat N,unary k,unary m]; let c := F w; let h := k*(2+(N-1).log2)
  c.valid ∧ h≤c.wires ∧
  ∀ T P : QM (Fin k → Cyc N), diagInv (∑ s : Fin N, cosetM s) T P →
  let E : Option (Fin N) → QM (Fin k → Cyc N) := fun j => match j with
    | none => fun i l => (if i=l then 1 else 0)-P i l
    | some s => T * cosetM s * T
  ∀ v : (Fin k → Cyc N) → ℂ, normSqV v=1 →
    let start : QState c.wires := fun x => ∑ z, if cosetInput z++List.replicate (c.wires-h) false=List.ofFn x then v z else 0
    let ψ := c.gates.foldl qgate start
    let dec := fun z => out (tuple [w,List.ofFn z])
    (∀ z : Cube c.wires, dec z=[] ∨ ∃ i : Fin N, dec z=encNat i.val) ∧
    (∑ j : Option (Fin N), |(∑ z, if dec z=j.elim [] (fun i => encNat i.val) then Complex.normSq (ψ z) else 0)-form (E j) v|)/2 ≤ 1/(m:ℝ)

def bosonPermanent {n} (A : CMat (Fin n) (Fin n)) := ∑ σ : Equiv.Perm (Fin n), ∏ i, A i (σ i)
def dyad (d : ℤ × ℕ) : ℝ := d.1/(2:ℝ)^d.2
def dyadWord (d : ℤ × ℕ) := encInt d.1++unary d.2++[false]
def tcs6933 : Prop := ¬∃ M : Sampler Word Word, fastSampler id id M ∧
  ∀ m n k : ℕ, 1≤n → n≤m → k≥2 → ∀ w : Entries m n ((ℤ × ℕ) × (ℤ × ℕ)),
  let B : CMat (Fin m) (Fin n) := fun i j => (dyad (w i j).1:ℂ)+(dyad (w i j).2:ℂ)*Complex.I
  let inp := tuple [matWord (fun (a,b) => dyadWord a++dyadWord b) w,unary k]
  let gram : QM (Fin n) := fun i j => (∑ t, star (B t i)*B t j)-(if i=j then 1 else 0)
  (∀ x : Fin n → ℂ, normSqV (matVecQ gram x) ≤ normSqV x/4) →
  ∀ A : CMat (Fin m) (Fin n), (∀ i, let v := fun j => B j i-∑ k, if k < i then A j k*(∑ h, star (A h k)*B h i) else 0
    ∀ j, A j i=v j/(Real.sqrt (normSqV v):ℝ)) →
  let occ := fun z : Fin m → Fin (n+1) => (∑ j, (z j).val)=n
  let code := fun z : Fin m → Fin (n+1) => vector (fun j : Fin (n+1) => encNat j.val) z
  (∀ r : Cube (randLen M id inp), ∃ z, occ z ∧ M.sample inp (List.ofFn r)=code z) ∧
  (∑ z : Fin m → Fin (n+1), if occ z then
    let rows := (List.finRange m).flatMap (fun j => List.replicate (z j).val j)
    let perm := @bosonPermanent n (fun i j => (rows[i.val]?.map (fun row => A row j)).getD 0)
    |mean M id inp (fun o => indicator (o=code z)) - Complex.normSq perm/(∏ j, ((z j).val.factorial:ℝ))| else 0)/2 ≤ 1/(k:ℝ)

structure ArbitraryGate where
  arity : ℕ
  op : QM (Cube arity)
def locAction {n} (pos : List (Fin n)) (G : ArbitraryGate) (v : QState n) (x : Cube n) : ℂ :=
  ∑ y : Cube n, if ∀ j, j∉pos → x j=y j then
    let bits := fun (z : Cube n) (i : Fin G.arity) => (pos[i.val]?.map z).getD false
    G.op (bits x) (bits y)*v y else 0
inductive CGate | conj | disj | inv | constB (b : Bool) | modG (m : ℕ)
abbrev WideGate := CGate × List ℕ
def refsOK (n d : ℕ) (l : List WideGate) (o : ℕ) :=
  o<n+l.length ∧ (∀ i : Fin l.length, ∀ j∈l[i].2, j<n+i.val) ∧
  let dep := l.foldl (fun dep g => dep++[1+(g.2.map (fun v => dep[v]?.getD 0)).foldl max 0]) (List.replicate n 0)
  dep[o]?.getD 0 ≤ d
def wideValue (x : Word) (l : List WideGate) (o : ℕ) : Bool :=
  ((l.foldl (fun env (g,refs) => let b := refs.map (fun j => env[j]?.getD false)
    env++[match g with | .conj => b.all id | .disj => b.any id | .inv => !(b.head?.getD false) | .constB v => v
                       | .modG m => decide (b.count true % m=0)]) x)[o]?.getD false)
def tcs4894 : Prop := ∀ (C k d : ℕ) (ε : ℝ), 0<ε → ∃ N : ℕ, ∀ n≥N, ∀ m : ℕ, m≤polyBound C k n →
  ∀ layers : List (List (List (Fin (n+m)) × ArbitraryGate)), layers.length≤d → layers.flatten.length≤polyBound C k n →
  (∀ L∈layers, (L.flatMap Prod.fst).Nodup ∧ ∀ u∈L, u.1.length=u.2.arity ∧ 1≤u.2.arity ∧ u.2.arity≤2 ∧ unitaryM u.2.op) →
  ∀ (h : List WideGate) (o : ℕ), refsOK (n+m) d h o → (∀ g∈h, (∀ v, g.1≠.modG v) ∧ (g.1=.inv → g.2.length=1)) →
    h.length+(h.flatMap Prod.snd).length≤polyBound C k n →
    |dollars n (fun x => let w := List.ofFn x++List.replicate m false
      let v := layers.flatten.foldl (fun ψ g => locAction g.1 g.2 ψ) (fun z => if List.ofFn z=w then 1 else 0)
      ∑ z, Complex.normSq (v z)*(if wideValue (List.ofFn z) h o then 1 else -1)*(-1)^((List.ofFn x).count true))|≤ε

def algebraicC (z : ℂ) := ∃ l : List ℚ, (∃ a∈l, a≠0) ∧ (∑ i : Fin l.length, (l[i]:ℂ)*z^i.val)=0
structure GUses (G : List ArbitraryGate) where
  wires : ℕ
  initial : Word
  gates : List (Fin G.length × List (Fin wires))
  out : Fin wires
def GUses.code {G : List ArbitraryGate} (c : GUses G) := tuple ([unary c.wires,c.initial,encNat c.out.val]++
  c.gates.map (fun (i,p) => tuple [encNat i.val,p.flatMap (fun j => encNat j.val)]))
def gclass (G : List ArbitraryGate) (L : Language) := ∃ F : Word → GUses G, efficient id GUses.code F ∧ ∀ x,
  let c := F x; c.initial.length=c.wires ∧ (∀ u∈c.gates, u.2.Nodup ∧ u.2.length=G[u.1].arity) ∧
  let v := c.gates.foldl (fun z (g,p) => locAction p G[g] z) (fun z => if List.ofFn z=c.initial then 1 else 0)
  goodProb (decide (L x)) (∑ z, if z c.out then Complex.normSq (v z) else 0)
def pauliM {n} (p : Fin n → Fin 4) (k : Fin 4) : QM (Cube n) :=
  fun x y => Complex.I^k.val*(∏ i, pauli (p i) (x i) (y i))
def clifford {n} (V : QM (Cube n)) := ∀ p k, ∃ p' k', V*pauliM p k*V.conjTranspose=pauliM p' k'
def tcs4927 : Prop := ∃ G : List ArbitraryGate, (∀ g∈G, g.arity≥1 ∧ unitaryM g.op ∧ ∀ i j, algebraicC (g.op i j)) ∧
  (∀ L, InP L → gclass G L) ∧ (∃ L, gclass G L ∧ ¬InP L) ∧ (∀ L, gclass G L → bqp L) ∧ (∃ L, bqp L ∧ ¬gclass G L) ∧
  ¬∃ U : QM Bool, unitaryM U ∧ ∀ g∈G, let V : QM (Cube g.arity) := fun x y => ∏ i, U (x i) (y i)
    clifford (V*g.op*V.conjTranspose)
end
end Atlas500.B
