# Changes

## Unreleased

The library is written again from scratch. Nothing of the old code is left, and
the project UnivLille-Meta/Chess is no longer needed.

### Added

- A window to play in, against a person, an opponent written in Pharo, or an engine
  such as Stockfish. It starts from any position in FEN, lists the moves, takes moves
  back, says why a game ended, and opens and saves PGN.
- An opponent that plays in Pharo alone, at five levels.
- A board made with Bloc, which other windows can use.
- Games as animated GIF, from PGN and FEN, without opening a window.
- The complete rules of chess and of Chess960, with every end of a game.
- FEN, SAN, the moves of UCI, and PGN read and written with its comments,
  variations and marks. An error gives its line and its column.
- A client for UCI engines that does not block the image, with analysis in
  several lines.
- Tests, and a comparison with published counts and with python-chess.
- The MIT licence.

### Changed

- The baseline loads the rules and the notations only. The group `Engine` adds
  the client for engines, and OSSubprocess with it. The group `Window` adds the
  window, and Bloc with it.
- All classes have new names, which start with `Ch`.
