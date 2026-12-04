import GroupC.WordGraphs
namespace Atlas500.GroupC
noncomputable section
inductive RealMode | compare | additive | field deriving DecidableEq
inductive RealInstr where
  | basic (i : WordRAM.Instr)
  | realConst (dst : ℕ) (v : ℚ)
  | read (dst addr : ℕ) | store (addr src : ℕ) | copy (dst src : ℕ)
  | less (a b pc : ℕ) | arith (dst a b : ℕ) (op : Fin 4)
  | coin (dst : ℕ) | emitReal (src : ℕ) | emitInfinity
def permitted (mode : RealMode) (random : Bool) : RealInstr → Prop
  | .basic (.random _) => False
  | .coin _ => random=true
  | .realConst .. | .emitReal .. | .emitInfinity => mode ≠ .compare
  | .arith _ _ _ op => mode=.field ∨ mode=.additive ∧ op.val < 2
  | _ => True

structure RealState (w : ℕ) where
  ctl : WordRAM.State w
  regs : ℕ → ℝ
  mem : BitVec w → ℝ
  out : List (Option ℝ)
def realStart (w : ℕ) (words : List ℤ) (keys : List ℝ) : RealState w :=
  ⟨WordRAM.start w words,fun _ => keys.getD 0 0,fun i => keys.getD i.toNat (keys.getD 0 0),[]⟩
abbrev RealProgram := List RealInstr
def realRun {w} (P : RealProgram) : (t : ℕ) → Cube t → RealState w → Option (List (BitVec w) × List (Option ℝ))
  | 0,_,_ => none
  | t+1,r,s => Id.run do
    let c := s.ctl; let nxt := {c with pc:=c.pc+1}
    let cont (v : RealState w) := realRun P t (fun i => r i.succ) v
    let wr (i : ℕ) (x : ℝ) := cont {s with ctl:=nxt, regs:=Function.update s.regs i x}
    match P[c.pc]? with
    | none => return none
    | some (.basic _) =>
      let Q := P.map (fun op => match op with | .basic i => i | _ => WordRAM.Instr.jump 0)
      match WordRAM.step Q c with
      | .halt _ => return some (c.outRev.reverse,s.out.reverse)
      | .go c' => return cont {s with ctl:=c'}
      | .draw _ => return none
    | some (.coin dst) => return cont {s with ctl:={nxt with reg:=Function.update c.reg dst (BitVec.ofNat w (r 0).toNat)}}
    | some (.realConst dst v) => return wr dst v
    | some (.read dst addr) => return wr dst (s.mem (c.reg addr))
    | some (.store addr src) => return cont {s with ctl:=nxt,mem:=Function.update s.mem (c.reg addr) (s.regs src)}
    | some (.copy dst src) => return wr dst (s.regs src)
    | some (.less a b pc) => return cont {s with ctl:={c with pc:=if s.regs a<s.regs b then pc else c.pc+1}}
    | some (.arith dst a b op) =>
      let x := s.regs a; let y := s.regs b
      if op.val=3 ∧ y=0 then return none
      return wr dst (match op.val with | 0 => x+y | 1 => x-y | 2 => x*y | _ => x/y)
    | some (.emitReal src) => return cont {s with ctl:=nxt,out:=some (s.regs src)::s.out}
    | some .emitInfinity => return cont {s with ctl:=nxt,out:=none::s.out}

def connects {n m} (E : Fin m → Arc n) (S : Subsets m) := ∀ i j : Fin n,
  Relation.ReflTransGen (fun a b => ∃ s ∈ S, E s=(a,b) ∨ E s=(b,a)) i j
def TCS6536 : Prop := ∃ (B C : ℕ) (p : RealProgram), 2 ≤ B ∧ (∀ i ∈ p, permitted .compare false i) ∧
  ∀ n m (E : Fin m → Arc n) (d : Fin m → ℝ), 1 ≤ n → validEdges E → connects E Finset.univ →
  let N := n+m+2; let w := B*WordRAM.clog N
  ∃ (idx : List (Fin m)) (out : List (BitVec w)), realRun p ((C+1)*(n+m)) (fun _ => false)
      (realStart w (edgeList E) (List.ofFn d)) = some (out,[]) ∧
    out.map BitVec.toNat = idx.map Fin.val ∧ idx.length=n-1 ∧ idx.Nodup ∧ connects E idx.toFinset ∧
    ∀ T : Subsets m, T.card=n-1 → connects E T → (∑ j ∈ idx.toFinset, d j) ≤ ∑ j ∈ T, d j

def TCS7263 : Prop := ∃ (B C : ℕ) (p : RealProgram), 3 ≤ B ∧ (∀ i ∈ p, permitted .additive false i) ∧
  ∀ n m (E : Fin m → Arc n) (d : Fin m → ℝ) (s : Fin n), 2 ≤ n →
  Function.Injective E → (∀ i, (E i).1 ≠ (E i).2 ∧ 0 ≤ d i) →
  let w := B*WordRAM.clog (n+2)
  let path (j : Fin n) (cost : ℝ) := Relation.ReflTransGen (fun a b : Fin n × ℝ =>
    ∃ i, E i=(a.1,b.1) ∧ b.2=a.2+d i) (s,0) (j,cost)
  ∃ D : Fin n → Option ℝ, realRun p ((C+1)*(n+m)) (fun _ => false)
      (realStart w ((s.val:ℤ)::edgeList E) (List.ofFn d)) = some ([],List.ofFn D) ∧
    ∀ i, match D i with
      | none => ¬∃ v, path i v
      | some d => path i d ∧ ∀ v, path i v → d ≤ v
end
end Atlas500.GroupC
