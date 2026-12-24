# deque

Use this package when you need a queue that pushes, pops and peeks at both ends, including for move-only elements.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/deque", branch: "main")`
- `.product(name: "Deque", package: "deque")`
- `.product(name: "Deque Small", package: "deque")`
- `.product(name: "Deque Stealing", package: "deque")`, which needs `traits: ["Stealing"]` on the `.package` line

## Products

- `Deque` (library)
- `Deque Small` (library)
- `Deque Stealing` (library)

## Traits

- `Stealing`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Deque

- `Deque` (typealias)
- `__Queue.DoubleEnded` (typealias)
- `__QueueDoubleEnded` (struct)

### Deque_Small

- `__QueueDoubleEnded.Small` (typealias)

### Deque_Stealing

- `__QueueDoubleEnded.Stealing` (typealias)
- `__QueueDoubleEndedStealing` (struct)
- `__QueueDoubleEndedStealing.Steal` (enum)
- `__QueueDoubleEndedStealing.Thief` (struct)
