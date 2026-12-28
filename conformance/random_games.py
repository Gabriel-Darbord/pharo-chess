"""Write random games in PGN, with variations, comments and marks.

    python random_games.py 500 games.pgn [chess960]

The same count gives the same games. Random moves reach what people avoid:
bare kings, 75 moves without a capture, promotions to a knight.
"""

import random
import sys

import chess
import chess.pgn

COMMENTS = ["good", "[%eval 0.17] [%clk 0:01:30]", "an \"open\" file; (really)", "$1 is 50 % off", "caf\u00e9 \u2654"]


def annotate(node, dice):
    if dice.random() < 0.1:
        node.comments = [dice.choice(COMMENTS)]
    if dice.random() < 0.1:
        node.nags.add(dice.randint(1, 139))


def add_line(node, length, dice, depth=0):
    board = node.board()
    for _ in range(length):
        if board.outcome() is not None:
            return
        moves = list(board.legal_moves)
        dice.shuffle(moves)
        child = node.add_variation(moves[0])
        annotate(child, dice)
        if depth < 3:
            for move in moves[1:3]:
                if dice.random() < 0.03:
                    side = node.add_variation(move)
                    annotate(side, dice)
                    if dice.random() < 0.3:
                        side.starting_comments = [dice.choice(COMMENTS)]
                    add_line(side, dice.randint(0, 8), dice, depth + 1)
        board.push(moves[0])
        node = child


def main(count, target, variant="standard"):
    dice = random.Random(int(count))
    with open(target, "w", encoding="utf-8", newline="\n") as output:
        for _ in range(int(count)):
            game = chess.pgn.Game()
            if variant == "chess960":
                game.setup(chess.Board.from_chess960_pos(dice.randrange(960)))
            game.headers["White"] = 'The "\\" player'
            add_line(game, dice.choice([20, 80, 600]), dice)
            board = game.end().board()
            game.headers["Result"] = board.result()
            print(game, file=output, end="\n\n")


if __name__ == "__main__":
    main(*sys.argv[1:])
