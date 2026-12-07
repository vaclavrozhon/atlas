import GroupB.Hamiltonians
import GroupB.Crypto

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical
def unitaryM {α : Type} [Fintype α] (U : QM α) := ∀ i j, (∑ t, star (U t i)*U t j)=if i=j then 1 else 0
def effect {α : Type} [Fintype α] (E : QM α) := psd E ∧ psd (fun i j => (if i=j then 1 else 0)-E i j)
abbrev QReg (n w : ℕ) := Option (Fin n) × Bool × Fin w
def qbit {n w} (x : Cube n) (z : QReg n w) : QReg n w := (z.1, xor z.2.1 (z.1.elim false x),z.2.2)
def goodProb (b : Bool) (p : ℝ) := if b then p≥2/3 else p≤1/3
def quantumQueries {n} (D : Set (Cube n)) (f : Cube n → Bool) := sInf {t : ℕ | ∃ w : ℕ, 0<w ∧
  ∃ (v : QReg n w → ℂ) (U : Fin t → QM (QReg n w)) (E : QM (QReg n w)), normSqV v=1 ∧ (∀ i, unitaryM (U i)) ∧ effect E ∧
  ∀ x∈D, goodProb (f x) (form E ((List.finRange t).foldl (fun a i => matVecQ (U i) (fun z => a (qbit x z))) v))}
abbrev ClassicalTree (n t : ℕ) := (Fin t → Cube t → Fin n) × (Cube t → Bool)
def walkTree {n t} (d : ClassicalTree n t) (x : Cube n) := d.2 ((List.finRange t).foldl
  (fun z i => Function.update z i (x (d.1 i z))) (fun _ => false))
def randomQueries {n} (f : Cube n → Bool) := sInf {t : ℕ | ∃ p : ClassicalTree n t → ℝ, distribution p ∧
  ∀ x, (∑ h, p h*indicator (walkTree h x=f x))≥2/3}
def tcs0029 (guess : ℝ) : Prop := |guess-sInf {a : ℝ | 0≤a ∧ ∃ C : ℝ, C>0 ∧ ∀ n≥1, ∀ f : Cube n → Bool,
  (∃ x y, f x≠f y) → (randomQueries f : ℝ)≤C*(quantumQueries Set.univ f:ℝ)^a}| ≤ 1/100

def ccomm {X Y : Type} (D : X → Y → Prop) (f : X → Y → Bool) := sInf {t : ℕ | ∃ a b : ℕ, 0<a ∧ 0<b ∧
  ∃ (v : Fin a × Fin b × Bool → ℂ) (A : X → Fin t → QM (Fin a × Bool)) (B : Y → Fin t → QM (Fin b × Bool))
    (E : Y → QM (Fin b)), normSqV v=1 ∧ (∀ x i, unitaryM (A x i)) ∧ (∀ y i, unitaryM (B y i)) ∧ (∀ y, effect (E y)) ∧
    ∀ x y, D x y → let out := (List.finRange t).foldl (fun (s : Fin a × Fin b × Bool → ℂ) i =>
      let s' := fun (j : Fin a) (k : Fin b) (z : Bool) => ∑ p, ∑ r, A x i (j,z) (p,r)*s (p,k,r)
      fun (j,k,z) => ∑ q, ∑ r, B y i (k,z) (q,r)*s' j q r) v
    goodProb (f x y) (form (fun i j => if i.1=j.1 ∧ i.2.2=j.2.2 then E y i.2.1 j.2.1 else 0) out)}
def tcs3709 : Prop := ∃ (C : ℝ) (k : ℕ), C≥1 ∧ ∀ n≥2, ∃ a b : ℕ, a≥1 ∧ b≥1 ∧ ∃ g : Cube a → Cube b → Bool,
  (∃ x y u v, g x y≠g u v) ∧ ∀ D : Set (Cube n), ∀ f : Cube n → Bool,
    let z := fun (x : Fin n → Cube a) (y : Fin n → Cube b) i => g (x i) (y i)
    let cost := 2*ccomm (fun x y => z x y∈D) (fun x y => f (z x y))
    let q := quantumQueries D f
    (q:ℝ)/(C*(logtwo n)^k)≤cost ∧ (cost:ℝ)≤C*(logtwo n)^k*q

inductive OG | localG (g : QGate) | oracleG (input output : List ℕ)
def OG.code : OG → Word | .localG g => false::g.code | .oracleG a b => true::tuple [a.flatMap encNat,b.flatMap encNat]
def OG.valid (w m l : ℕ) : OG → Prop | .localG g => g.valid w | .oracleG a b => a.length=m ∧ b.length=l ∧ (a++b).Nodup ∧ ∀ i∈a++b, i<w
def oqgate {n} (f : Word → Word) (ψ : QState n) (g : OG) : QState n := match g with
  | .localG h => qgate ψ h
  | .oracleG a b => fun x =>
    let mask := f (a.map (atBit x))
    ψ (fun i => xor (x i) (mask[b.idxOf i.val]?.getD false && decide (i.val∈b)))
structure OQC where
  wires : ℕ
  gates : List OG
def OQC.code (c : OQC) := tuple [unary c.wires,tuple (c.gates.map OG.code)]
def OQC.run (c : OQC) (f : Word → Word) (v : QState c.wires) := c.gates.foldl (oqgate f) v
def init0 {n} : QState n := basis (fun _=>false)

def tcs0027 : Prop := ∃ (m : ℕ → ℕ) (F : ℕ → OQC), efficient unary unary m ∧ efficient unary OQC.code F ∧
  ∀ n≥1, let c := F n; n≤c.wires ∧ (∀ g∈c.gates, g.valid c.wires (m n) 1) ∧
  ∀ U : QM (Cube n), unitaryM U → ∃ f : Word → Bool, ∀ v : Cube n × Cube n → ℂ,
    normSqV v=1 → ∀ E : QM (Cube n × Cube n), effect E →
    let embed := fun (r : Cube n) (x : Cube c.wires) =>
      if ∀ j, n≤j.val → x j=false then v (fun i => atBit x i.val,r) else 0
    let full := fun (z : Cube c.wires × Cube n) => c.run (fun w => [f w]) (embed z.2) z.1
    let actual := form (fun (z z' : Cube c.wires × Cube n) => if ∀ i : Fin c.wires, n ≤ i.val → z.1 i=z'.1 i then
        E (fun i => atBit z.1 i.val,z.2) (fun i => atBit z'.1 i.val,z'.2) else 0) full
    let ideal := form E (fun (x,r) => ∑ y, U x y*v (y,r))
    |actual-ideal| ≤ 1/10

def dm {N} (hN : 0<N) (g h : Fin N × Bool) : Fin N × Bool :=
  (⟨(g.1.val+(if g.2 then N-h.1.val else h.1.val))%N,Nat.mod_lt _ hN⟩,xor g.2 h.2)
def subgroupD {N} (hN : 0<N) (H : Set (Fin N × Bool)) := (⟨0,hN⟩,false) ∈ H ∧
  ∀ g∈H, ∀ h∈H, dm hN g h∈H
def fixedBits (width value : ℕ) : Word := List.ofFn (fun i : Fin width => value.testBit (width-1-i.val))

def tcs6521 : Prop := ∃ (F : ℕ × ℕ → OQC) (post : Word → Word), efficient (fun x => tuple [encNat x.1,unary x.2]) OQC.code F ∧ FP post ∧
  ∀ N : ℕ, ∀ h : 2≤N, ∀ l≥1, let hN : 0<N := lt_of_lt_of_le (by decide : 0<2) h; let b := (N-1).log2+1; let c := F (N,l)
    (∀ g∈c.gates, g.valid c.wires (b+1) l) ∧ ∀ H, subgroupD hN H → ∀ f : Fin N × Bool → Cube l,
      (∀ g g', f g=f g' ↔ (dm hN g '' H)=(dm hN g' '' H)) →
      let oracle := fun w : Word => let v := binaryValue (w.take b)
        if hv : v<N then List.ofFn (f (⟨v,hv⟩,w[b]?.getD false)) else List.replicate l false
      (∑ z, Complex.normSq (c.run oracle init0 z) * indicator (∃ out : List (Fin N × Bool),
        post (tuple [encNat N,unary l,List.ofFn z])=tuple (out.map (fun p => fixedBits b p.1.val++[p.2])) ∧
        ∀ S, subgroupD hN S → ((∀ g∈out, g∈S) ↔ H⊆S))) ≥ 2/3
end
end Atlas500.B
