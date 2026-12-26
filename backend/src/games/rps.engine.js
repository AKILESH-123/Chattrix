const VALID_CHOICES = ['rock', 'paper', 'scissors'];

function createInitialState(player1Id, player2Id, bestOf = 3) {
  return {
    players: [player1Id, player2Id],
    bestOf: bestOf === 5 ? 5 : 3,
    targetWins: bestOf === 5 ? 3 : 2,
    round: 1,
    scores: { [player1Id]: 0, [player2Id]: 0 },
    picks: {},
    lastRound: null,
    winnerId: null,
  };
}

function submitPick(state, userId, choice) {
  if (state.winnerId) {
    return { ok: false, error: 'Match has already ended.' };
  }
  if (!state.players.includes(userId)) {
    return { ok: false, error: 'You are not a player in this match.' };
  }
  if (!VALID_CHOICES.includes(choice)) {
    return { ok: false, error: 'Invalid choice.' };
  }
  if (state.picks[userId]) {
    return { ok: false, error: 'You already submitted your pick for this round.' };
  }

  const picks = { ...state.picks, [userId]: choice };
  const [p1, p2] = state.players;

  if (!picks[p1] || !picks[p2]) {
    return {
      ok: true,
      revealed: false,
      state: { ...state, picks },
    };
  }

  const c1 = picks[p1];
  const c2 = picks[p2];
  let roundWinner = null;
  if (c1 !== c2) {
    const p1Wins =
      (c1 === 'rock' && c2 === 'scissors') ||
      (c1 === 'paper' && c2 === 'rock') ||
      (c1 === 'scissors' && c2 === 'paper');
    roundWinner = p1Wins ? p1 : p2;
  }

  const scores = { ...state.scores };
  if (roundWinner) scores[roundWinner] = (scores[roundWinner] || 0) + 1;

  const winnerId =
    scores[p1] >= state.targetWins
      ? p1
      : scores[p2] >= state.targetWins
        ? p2
        : null;

  return {
    ok: true,
    revealed: true,
    state: {
      ...state,
      scores,
      picks: {},
      round: winnerId ? state.round : state.round + 1,
      lastRound: { picks: { [p1]: c1, [p2]: c2 }, winnerId: roundWinner },
      winnerId,
    },
  };
}

module.exports = { createInitialState, submitPick, VALID_CHOICES };
