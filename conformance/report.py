"""Write what python-chess knows of the games of a PGN file.

    python report.py games.pgn python.txt

ChGameReport writes the same lines in Pharo, and its comment explains them.
"""

import sys

import chess
import chess.pgn

REASONS = {
    chess.Termination.CHECKMATE: "checkmate",
    chess.Termination.STALEMATE: "stalemate",
    chess.Termination.INSUFFICIENT_MATERIAL: "insufficientMaterial",
    chess.Termination.SEVENTYFIVE_MOVES: "seventyFiveMoves",
    chess.Termination.FIVEFOLD_REPETITION: "fivefoldRepetition",
    chess.Termination.FIFTY_MOVES: "fiftyMoves",
    chess.Termination.THREEFOLD_REPETITION: "threefoldRepetition",
}


def reason(board, claim):
    outcome = board.outcome(claim_draw=claim)
    return REASONS[outcome.termination] if outcome else "ongoing"


def text(comments):
    return " ".join(" ".join(comments).split())


def fields(node, board, uci, san):
    return [
        str(len(board.move_stack)),
        uci,
        san,
        ",".join(str(nag) for nag in sorted(node.nags)),
        board.fen(),
        str(board.legal_moves.count()),
        reason(board, claim=False),
        reason(board, claim=True),
        text(node.starting_comments) if node.parent else "",
        text(node.comments),
    ]


def write_game(game, output):
    board = game.board()
    print("|".join(fields(game, board, "", "")), file=output)
    # Each entry is a node to play, or None to take the last move back.
    todo = list(reversed(game.variations))
    while todo:
        node = todo.pop()
        if node is None:
            board.pop()
            continue
        uci, san = board.uci(node.move), board.san(node.move)
        board.push(node.move)
        print("|".join(fields(node, board, uci, san)), file=output)
        todo.append(None)
        todo.extend(reversed(node.variations))


def main(source, target):
    number = unreadable = 0
    with open(source, encoding="utf-8-sig") as games, open(target, "w", encoding="utf-8", newline="\n") as output:
        while (game := chess.pgn.read_game(games)) is not None:
            if game.errors:
                unreadable += 1
                print("unreadable game", file=output)
                print(f"{source}, unreadable: {game.errors[0]}")
                continue
            number += 1
            print(f"game {number} {game.headers['Result']}", file=output)
            write_game(game, output)
    print(f"{source}: {number} games, {unreadable} unreadable")


if __name__ == "__main__":
    main(*sys.argv[1:])
