/* Assessment of a solution to the benchmark question, used by the reader and map. */
(() => {
  const labels = {
    lean: 'Lean-verified',
    likely: 'Public solution likely',
    uncertain: 'Uncertain',
    open: 'Likely open',
  };
  function status(card) {
    const a = card.solution_assessment;
    if (a?.solved === true) return a.lean_proof ? 'lean' : 'likely';
    return a?.solved === false ? 'open' : 'uncertain';
  }
  window.ATLAS_SOLUTION = {labels, status};
})();
