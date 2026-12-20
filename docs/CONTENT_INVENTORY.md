# Content inventory, baseline 4.1

Reviewed against the actual HTML shipped in the latest macOS installer. Counts are of existing authored entries or possible combinations, not an independently validated question count.

| Category | Games |
|---|---|
| Memory | Memory Matrix; Digit Span; Matching Pairs; Word Recall; Reverse Recall; Object Memory |
| Attention | Odd One Out; Symbol Search; Stroop Colors; Visual Matching; Count the Target; Letter Detective |
| Logic | Mental Rotation; Number Patterns; Mini Sudoku; Analogies; Logic Deductions; Missing Shape |
| Speed | Rapid Comparison; Reaction Time; Direction Switch; Speed Matching; Quick Arithmetic; Color Match |
| Mathematics | Mental Arithmetic; Sum Estimation; Missing Number; Fractions; Percentages; Number Ordering |
| Language | Word Scramble; Missing Letter; Word Association; Synonyms; Antonyms; Category Challenge |

## Fixed data
| Source | English | Arabic |
|---|---:|---:|
| Unique words (deduplicated union of bank entries) | 302 | 254 |
| Synonym/antonym triples | 45 | 35 |
| Associations | 54 | 50 |
| Vocabulary categories | 8 | 8 |
| Categorized word entries | 80 | 69 |
| Analogies (currently inline in app.js) | 9 | 9 |
| Eligible scramble words, highest level | 286 | 190 |
| Eligible missing-letter words | 287 | 190 |

The object bank has 30 emoji and the visual symbol bank has 16 symbols. Some other games use tiny inline sets (colors, directions, letters, names).

## Generated content
- Memory Matrix: grid grows 4x4 to 6x6; possible positions range from 1,820 at level 1 to 600,805,296 at level 8. This reflects combinations not independently designed puzzles.
- Digit/reverse span: 4–11 digits, from 10,000 to 100 billion possible sequences.
- Pattern generation: 3 formula types initially, 5 at higher levels.
- Sudoku: 384 single-blank displayed grids from a permutation of one 4x4 Sudoku structure. It isn't a full Sudoku solver/player yet.
- Arithmetic and estimation: random operands, selectable difficulty; fractions 130 equivalent-fraction prompts.
- Other procedural games randomize symbols, counts, direction rules, object lists, comparisons and word selections.

## Known content issues
Language distractors are not independently curated for unique correctness; contextual associations and missing letters may be ambiguous. Several speed games are not genuinely timed and some duplicate other mechanics. Difficulty does not affect all games. A full pedagogical content review, improved timing, varied logic templates and puzzle validators are needed.
