import Checks
import Lax342547Proofs.Counterexample

namespace TCS500.Hadwiger

/-- Instantiate the archived ordinary counterexample and contradict TCS-6651.
The source archive closes its intermediate concept statements using Lax replay. -/
theorem negative : ¬ Statement :=
  fromArchivedCounterexamples Lax342547Proofs.Counterexample.arbitrarily_large_hadwiger_counterexample

end TCS500.Hadwiger
