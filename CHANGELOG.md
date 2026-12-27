# Changes

## Unreleased

The library is written again from scratch. Nothing of the old code is left, and
the project UnivLille-Meta/Chess is no longer needed.

### Added

- The complete rules of chess and of Chess960, with every end of a game.
- FEN, SAN, the moves of UCI, and PGN read and written with its comments,
  variations and marks. An error gives its line and its column.
- A client for UCI engines that does not block the image, with analysis in
  several lines.
- Tests, and a comparison with published counts and with python-chess.
- The MIT licence.

### Changed

- The baseline loads the rules and the notations only. The group `Engine` adds
  the client for engines, and OSSubprocess with it.
- All classes have new names, which start with `Ch`.

### Removed

- The window to play in, and the export of games as GIF.
