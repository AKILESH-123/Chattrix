const WIN_LINES = [
  [0, 1, 2], [3, 4, 5], [6, 7, 8],
  [0, 3, 6], [1, 4, 7], [2, 5, 8],
  [0, 4, 8], [2, 4, 6],
];

function createInitialState(playerXId, playerOId) {
  return {
    board: Array(9).fill(null),
    players: { X: playerXId, O: playerOId },
    currentTurn: 'X',
    winner: null,
    winLine: null,
    isDraw: false,
    moves: 0,
  };
}

function applyMove(state, userId, cellIndex) {
  if (state.winner || state.isDraw) {
    return { ok: false, error: 'Game has already ended.' };
  }
  const symbol = state.players.X === userId ? 'X' : state.players.O === userId ? 'O' : null;
  if (!symbol) {
    return { ok: false, error: 'You are not a player in this match.' };
  }
  if (symbol !== state.currentTurn) {
    return { ok: false, error: 'Not your turn.' };
  }
  if (!Number.isInteger(cellIndex) || cellIndex < 0 || cellIndex > 8) {
    return { ok: false, error: 'Invalid cell index.' };
  }
  if (state.board[cellIndex] !== null) {
    return { ok: false, error: 'Cell is already occupied.' };
  }

  const board = [...state.board];
  board[cellIndex] = symbol;
  const moves = state.moves + 1;

  let winner = null;
  let winLine = null;
  for (const line of WIN_LINES) {
    const [a, b, c] = line;
    if (board[a] && board[a] === board[b] && board[a] === board[c]) {
      winner = board[a];
      winLine = line;
      break;
    }
  }
  const isDraw = !winner && moves === 9;

  return {
    ok: true,
    state: {
      ...state,
      board,
      moves,
      winner,
      winLine,
      isDraw,
      currentTurn: winner || isDraw ? state.currentTurn : symbol === 'X' ? 'O' : 'X',
    },
  };
}

module.exports = { createInitialState, applyMove };
