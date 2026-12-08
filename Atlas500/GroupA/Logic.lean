import GroupA.Automata

namespace AtlasA
def intCode (z : Int) := [decide (z<0)] ++ codeNat z.natAbs
def unaryNat (n : Nat) := List.replicate n true ++ [false]
inductive Fml (Atom : Type) where
  | atom (p : Atom) | neg (f : Fml Atom) | both (f g : Fml Atom)
  | ex (var : Nat) (f : Fml Atom)
def Fml.code {A} (enc : A → Bits) : Fml A → Bits
  | .atom p => [false,false] ++ enc p | .neg f => [false,true] ++ f.code enc
  | .both f g => [true,false] ++ f.code enc ++ g.code enc
  | .ex i f => [true,true] ++ codeNat i ++ f.code enc
def Fml.scoped {A} (args : A → List Nat) : Fml A → List Nat → Prop
  | .atom p, bound => ∀ i ∈ args p, i ∈ bound | .neg f, b => f.scoped args b
  | .both f g, b => f.scoped args b ∧ g.scoped args b | .ex i f, b => f.scoped args (i::b)
def Fml.all {A} (ok : A → Prop) (vars : Nat → Prop) : Fml A → Prop
  | .atom p => ok p | .neg f => f.all ok vars | .both f g => f.all ok vars ∧ g.all ok vars
  | .ex i f => vars i ∧ f.all ok vars
def Fml.eval {A D} (val : A → (Nat → D) → Prop) : Fml A → (Nat → D) → Prop
  | .atom p, v => val p v | .neg f, v => ¬ f.eval val v
  | .both f g, v => f.eval val v ∧ g.eval val v
  | .ex i f, v => ∃ x, f.eval val (Function.update v i x)

inductive Term where | var (n : Nat) | num (z : Int) | neg (t : Term) | add (s t : Term)
  | mul (s t : Term) | exp (t : Term)
def Term.vars : Term → List Nat
  | .var i => [i] | .num _ => [] | .neg t | .exp t => t.vars | .add s t | .mul s t => s.vars++t.vars
def Term.linear : Term → Prop
  | .var _ | .num _ => True | .neg t => t.linear | .add s t => s.linear ∧ t.linear | _ => False
def Term.code : Term → Bits
  | .var n => codeNat 0 ++ codeNat n | .num z => codeNat 1 ++ intCode z
  | .neg t => codeNat 2 ++ t.code | .add s t => codeNat 3 ++ s.code ++ t.code
  | .mul s t => codeNat 4 ++ s.code ++ t.code | .exp t => codeNat 5 ++ t.code
noncomputable def Term.real (v : Nat → ℝ) : Term → ℝ
  | .var n => v n | .num z => z | .neg t => -t.real v | .add s t => s.real v+t.real v
  | .mul s t => s.real v*t.real v | .exp t => Real.exp (t.real v)
def Term.integer (v : Nat → Int) : Term → Int
  | .var n => v n | .num z => z | .neg t => -t.integer v | .add s t => s.integer v+t.integer v
  | .mul s t => s.integer v*t.integer v | .exp _ => 0
inductive ArAtom where | lt (s t : Term) | eq (s t : Term) | prime (s : Term)
def ArAtom.vars : ArAtom → List Nat | .lt s t | .eq s t => s.vars++t.vars | .prime s => s.vars
def ArAtom.code : ArAtom → Bits
  | .lt s t => codeNat 0 ++ s.code ++ t.code
  | .eq s t => codeNat 1 ++ s.code ++ t.code | .prime s => codeNat 2 ++ s.code
def ArAtom.real : ArAtom → (Nat → ℝ) → Prop
  | .lt s t,v => s.real v<t.real v
  | .eq s t,v => s.real v=t.real v | .prime _,_ => False
def ArAtom.integer : ArAtom → (Nat → Int) → Prop
  | .lt s t,v => s.integer v<t.integer v
  | .eq s t,v => s.integer v=t.integer v | .prime t,v => let z:=t.integer v; z≥2 ∧ z.toNat.Prime
def TCS7230 := Recursive fun x => ∃ f : Fml ArAtom, x=f.code ArAtom.code ∧
  f.scoped ArAtom.vars [] ∧ f.all (fun p => match p with | .prime _ => False | _ => True) (fun _ => True) ∧
  f.eval ArAtom.real (fun _ => 0)
def TCS1992 := Recursive fun x => ∃ f : Fml ArAtom, x=f.code ArAtom.code ∧ f.scoped ArAtom.vars [] ∧
  f.all (fun p => match p with | .lt s t | .eq s t => s.linear ∧ t.linear | .prime t => t.linear) (fun _ => True) ∧
  f.eval ArAtom.integer (fun _ => 0)

abbrev SparsePoly (m : Nat) := List (Int × (Fin m → Nat))
def sparseCode {m} (p : SparsePoly m) := codeNat p.length ++ (p.map fun (z,v) =>
  intCode z ++ (List.ofFn fun i => codeNat (v i)).flatten).flatten
noncomputable def sparseVal {m} (x : Fin m → ℝ) (p : SparsePoly m) :=
  (p.map fun (z,e) => (z : ℝ) * ∏ i : Fin m, (x i)^(e i)).sum
/-- The verifier sees two delimited bit strings. Its clock counts both
inputs on every pair. A separate instance-only clock is checked on all
permitted witnesses. Malformed instances reject for all lengths. -/
def certificateVerifier (wellFormed yes : Lang) :=
  ∃ (V : TM) (C k D d : Nat), 1≤C ∧ 1≤k ∧ 1≤D ∧ 1≤d ∧ Deterministic V ∧
    let accepted := fun x w => ∃ r, V.exec (pair x w) (fun _ => false)
      (C*(x.length+w.length+1)^k) (initial V)=some r ∧ r.yes=true
    (∀ x w, ∃ r, V.exec (pair x w) (fun _ => false) (C*(x.length+w.length+1)^k) (initial V)=some r) ∧
    (∀ (x w : Bits), w.length≤C*(x.length+1)^k → ∃ r,
      V.exec (pair x w) (fun _ => false) (D*(x.length+1)^d) (initial V)=some r) ∧
    (∀ x w, accepted x w → wellFormed x) ∧
    ∀ x, yes x ↔ ∃ w, w.length≤C*(x.length+1)^k ∧ accepted x w

inductive ETRFormula (m : Nat)
  | truth (b : Bool) | atom (positive : Bool) (p : SparsePoly m)
  | neg (p : ETRFormula m) | both (p q : ETRFormula m) | either (p q : ETRFormula m)
def ETRFormula.code {m} : ETRFormula m → Bits
  | .truth b => codeNat 0 ++ [b] | .atom b p => codeNat 1 ++ [b] ++ sparseCode p
  | .neg p => codeNat 2 ++ p.code | .both p q => codeNat 3 ++ p.code ++ q.code
  | .either p q => codeNat 4 ++ p.code ++ q.code
noncomputable def ETRFormula.holds {m} (y : Fin m → ℝ) : ETRFormula m → Prop
  | .truth b => b=true | .atom b p => if b then 0<sparseVal y p else sparseVal y p=0
  | .neg p => ¬p.holds y | .both p q => p.holds y ∧ q.holds y | .either p q => p.holds y ∨ q.holds y
def TCS7363 := certificateVerifier
  (fun x => ∃ (m : Nat) (f : ETRFormula m), x=unaryNat m ++ f.code)
  (fun x => ∃ (m : Nat) (f : ETRFormula m), x=unaryNat m ++ f.code ∧ ∃ y, f.holds y)

inductive RAtom where | eq (i j : Nat) | rel (r : Nat) (xs : List Nat)
def RAtom.vars : RAtom → List Nat | .eq i j => [i,j] | .rel _ xs => xs
def RAtom.legal (sig : List Nat) : RAtom → Prop
  | .eq _ _ => True | .rel r xs => sig[r]?=some xs.length
def RAtom.code : RAtom → Bits
  | .eq i j => [false]++ codeNat i ++ codeNat j
  | .rel r xs => [true]++ codeNat r ++ codeNat xs.length ++ natListCode xs
def RAtom.val {D} (R : Nat → List D → Prop) : RAtom → (Nat → D) → Prop
  | .eq i j,v => v i=v j | .rel r xs,v => R r (xs.map v)
def relSentence (sig : List Nat) (f : Fml RAtom) := (∀ k ∈ sig, k≥1) ∧
  f.scoped RAtom.vars [] ∧ f.all (RAtom.legal sig) (fun _ => True)
def spectrum (f : Fml RAtom) (n : Nat) := ∃ (R : Nat → List (Fin n) → Prop) (v : Nat → Fin n), f.eval (RAtom.val R) v
def TCS7232 := ∀ s f, relSentence s f → ∃ t g, relSentence t g ∧ ∀ n ≥ 1, spectrum g n ↔ ¬ spectrum f n
def TCS7432 := Recursive fun x => ∃ (sig : List Nat) (f : Fml RAtom), x=pair (natListCode sig) (f.code RAtom.code) ∧
  sig[0]?=some 2 ∧ (∀ k ∈ sig, k=1 ∨ k=2) ∧ relSentence sig f ∧
  f.all (fun a => ∀ i ∈ a.vars, i<2) (fun i => i<2) ∧
  ∃ (D : Type) (v : Nat → D) (R : Nat → List D → Prop),
    (∀ a b c, R 0 [a,b] → R 0 [b,c] → R 0 [a,c]) ∧ f.eval (RAtom.val R) v

inductive Modal where | var (v : Nat) | bot | neg (p : Modal) | both (p q : Modal) | box (p : Modal)
def Modal.code : Modal → Bits
  | .var v => codeNat 0 ++ codeNat v | .bot => codeNat 1
  | .neg p => codeNat 2 ++ p.code | .both p q => codeNat 3 ++ p.code ++ q.code | .box p => codeNat 4 ++ p.code
def Modal.sub (s : Nat → Modal) : Modal → Modal
  | .var v => s v | .bot => .bot
  | .neg p => .neg (p.sub s) | .both p q => .both (p.sub s) (q.sub s) | .box p => .box (p.sub s)
def Modal.sat {D} (R : D → D → Prop) (val : Nat → D → Prop) : Modal → D → Prop
  | .var v,w => val v w | .bot,_ => False | .neg p,w => ¬ p.sat R val w
  | .both p q,w => p.sat R val w ∧ q.sat R val w | .box p,w => ∀ z, R w z → p.sat R val z
def TCS6643 := Recursive fun x => ∃ f : Modal, x=f.code ∧ ∃ s, ∀ (D : Type) (R : D→D→Prop) v w, (f.sub s).sat R v w

structure LengthAtom (r : Nat) where
  coeff : Fin r → Int
  bound : Int
  equality : Bool
def LengthAtom.code {r} (a : LengthAtom r) := [a.equality] ++ intCode a.bound ++ (List.ofFn fun i => intCode (a.coeff i)).flatten
def wordEqCode {a r} (u v : Pattern a r) := unaryNat a ++ unaryNat r ++ unaryNat u.length ++ unaryNat v.length ++
  ((u++v).flatMap fun s => fixed (a+r).log2.succ (scode s))
def TCS0163 := certificateVerifier
  (fun x => ∃ (a r : Nat) (u v : Pattern a r), a≥1 ∧ x=wordEqCode u v)
  (fun x => ∃ (a r : Nat) (u v : Pattern a r), a≥1 ∧ x=wordEqCode u v ∧ ∃ σ, subst σ u=subst σ v)
def TCS6562 := Recursive fun x => ∃ (a r : Nat) (eqs : List (Pattern a r × Pattern a r)) (cs : List (LengthAtom r)),
  a≥1 ∧ x=codeNat a ++ codeNat r ++ pair (tuple (eqs.map fun (u,v) => pair (patternCode u) (patternCode v))) (tuple (cs.map LengthAtom.code)) ∧
  ∃ σ : Fin r → Word a, (∀ e ∈ eqs, subst σ e.1=subst σ e.2) ∧ ∀ c ∈ cs,
    let z := ∑ i, c.coeff i * ((σ i).length : Int)
    if c.equality then z=c.bound else z≤c.bound

def recCode {k} (c u : Fin k → Int) := codeNat k ++ (List.ofFn fun i => intCode (c i)).flatten ++ (List.ofFn fun i => intCode (u i)).flatten
def recurrence {k} (c u : Fin k → Int) (v : Nat → Int) :=
  (∀ i : Fin k, v i.val=u i) ∧ ∀ t, v (t+k)=∑ j, c j*v (t+j.val)
def TCS5773 := Recursive fun x => ∃ (k : Nat) (c u : Fin k → Int), k≥1 ∧ x=recCode c u ∧
  ∃ v, recurrence c u v ∧ ∃ t, v t=0
def TCS6565 := Recursive fun x => ∃ (k : Nat) (c u : Fin k → Int), k≥1 ∧ x=recCode c u ∧
  ∃ v, recurrence c u v ∧ ∀ t, 0≤v t
end AtlasA
