# Changelog

## Unreleased

### Fixed

- **Breaking type correction.** `VitestConfig.defineConfigFn` now returns `configEnv => config`, matching Vitest 4 and 5. Pass the returned function to Vitest directly, or call it with an environment before reading config fields.

## 0.3.0 (2026-10-29)

### Added

- Vitest 5 support. The `vitest` peer dependency is now `^4.0.0 || ^5.0.0`, and CI runs the test suite on both majors.

### Changed

- `describeSequential`, `testSequential`, `testSequentialAsync` and `itSequential` now compile to `describe` / `test` / `it` with the `{concurrent: false}` option instead of the `.sequential` modifier, which Vitest 5 removed. Their ReScript signatures are unchanged and the behavior is the same on Vitest 4.
- Doc comments on `Vi.mock` / `Vi.hoisted`, `Expect.poll` and `toThrowWithMessage` note the Vitest 5 behavior changes (top-level hoisted calls, poll timeouts, empty-string messages).

## 0.2.0 (2026-08-30)

### Added

- `describeEach2` / `describeEach3`, `testEach2` / `testEach3`, `itEach2` / `itEach3` — parameterized suites and tests over tuple cases. Vitest spreads array cases into positional arguments, so the 1-arg `*Each` bindings silently dropped every column after the first; use these for `(a, b)` / `(a, b, c)` cases.
- `Vi.MockFn.mockResult` / `Vi.MockFn.mockResultType` — the `{type_, value}` shape of `mock.results` entries.
- `Vi.timerTickMode` — the closed set of fake-timer tick modes.

### Changed

- **Breaking:** `Vi.MockFn.calls` now returns `array<array<'arg>>` (one argument list per call), matching `mock.calls`. It was typed `array<'args>`, which never matched the runtime shape for 1-arg mocks.
- **Breaking:** `Vi.MockFn.results` now returns `array<Vi.MockFn.mockResult<'ret>>` (`{type_: #return | #throw | #incomplete, value}`) instead of `array<'ret>`. Read `.value` for the raw return value.
- **Breaking:** `Vi.setTimerTickMode` takes `#manual` / `#nextTimerAsync` / `#interval` instead of a `string`; `Vi.setTimerTickModeWithInterval` now takes only the interval (`int`) and supplies the `"interval"` mode itself.

### Fixed

- CI now runs `oxfmt --check` and `oxlint` alongside build and test.

## 0.1.1 (2026-06-19)

### Added

- `Vi.setTimerTickModeWithInterval` — the `"interval"` tick mode now accepts its `interval` (ms) argument.
- `Vitest.aroundAll` / `Vitest.aroundEach` — Vitest 4 lifecycle wrappers; the callback receives a `runSuite` / `runTest` thunk to await.
- `Vi.useFakeTimersWith` — install fake timers with explicit `FakeTimerInstallOpts` (`now`, `toFake`, `shouldAdvanceTime`, …).
- `Vi.waitForWith` / `Vi.waitUntilWith` — `waitFor` / `waitUntil` taking an explicit `{interval?, timeout?}` options record.

### Changed

- **Breaking:** `onTestFailed` / `onTestFinished` (and their `…Async` variants) callbacks now receive the per-test `testContext` value (`testContext => unit`) instead of taking no argument. Update callbacks from `() => …` to `_ctx => …`.
- **Breaking:** `Vi.doMock` now returns a `Vi.disposable` handle (matching Vitest 4) instead of `unit`.
- **Breaking:** Closed-set arguments are now polymorphic variants instead of `string`: `toBeTypeOf` (e.g. `#string`), `spyOnAccessor` (`#get` / `#set`) and `coverage.provider` (`#istanbul` / `#v8` / `#custom`). `pool` and `environment` stay `string` (extensible unions). Update call sites from string literals to variant tags.

## 0.1.0 (2026-06-19)

Initial release: type-safe ReScript bindings covering the Vitest 4 surface.

### Added

- Mock call-argument matchers: `toHaveBeenCalledWith`, `toHaveBeenLastCalledWith`, `toHaveBeenNthCalledWith`, `toHaveBeenCalledExactlyOnceWith` (each with a two-argument `…With2` variant).
- Mock return-value matchers: `toHaveReturnedTimes`, `toHaveReturnedWith`, `toHaveLastReturnedWith`, `toHaveNthReturnedWith`.
- `Vi.MockFn` lifecycle helpers: `mockResolvedValueOnce`, `mockRejectedValueOnce`, `mockReturnThis`, `getMockName`, `mockName`, `getMockImplementation`, `withImplementation`.
- `Vi` mock inspection and hoisting helpers: `mocked`, `isMockFunction`, `hoisted`.
- Per-test lifecycle hooks: `onTestFailed`, `onTestFinished` (each with an `…Async` variant).
- Type and predicate matchers: `toBeTypeOf`, `toBeInstanceOf`, `toBeOneOf`, `toSatisfy`.
- Async-mock resolve matchers: `toHaveResolved`, `toHaveResolvedTimes`, `toHaveResolvedWith`, `toHaveLastResolvedWith`, `toHaveNthResolvedWith`.
- Async fake timers: `advanceTimersByTimeAsync`, `runAllTimersAsync`, `runOnlyPendingTimersAsync`, `advanceTimersToNextTimerAsync`, `advanceTimersToNextFrame`.
- Timer inspection: `isFakeTimers`, `getTimerCount`, `getMockedSystemTime`, `getRealSystemTime`.
- Waiting utilities: `waitFor`, `waitUntil`.
- Accessor spies: `spyOnGetter`, `spyOnSetter`.
- Global and environment stubs: `stubGlobal`, `stubEnv`, `unstubAllGlobals`, `unstubAllEnvs`.
- Module mocking completion: `importActual`, `importMock`, `doUnmock`, `mockObject`, `dynamicImportSettled`.
- Test modifiers: `testSkipIf`, `testRunIf`, `testFails`, `testFailsAsync`, `testSequential`, `testSequentialAsync`.
- Describe modifiers: `describeTodo`, `describeConcurrent`, `describeSequential`, `describeShuffle`, `describeSkipIf`, `describeRunIf`, `describeFor`.
- Asymmetric matchers (`Expect` module): `anything`, `any`, `arrayContaining`, `objectContaining`, `stringContaining`, `stringMatching`, `stringMatchingRegExp`, `closeTo`, `closeToWithPrecision`.
- Parameterized test `testFor` (`test.for`).
- Assertion guards and special assertions (`Expect` module): `assertions`, `hasAssertions`, `soft`, `poll`, `unreachable`, `unreachableWithMessage`.
- File snapshot matcher: `toMatchFileSnapshot`.
- Negated asymmetric matchers (`Expect.Not` module): `arrayContaining`, `objectContaining`, `stringContaining`, `stringMatching`, `stringMatchingRegExp`, `closeTo`, `closeToWithPrecision`.
- `it` modifiers: `itTodo`, `itConcurrent`, `itEach`, `itFails`, `itSequential`, `itSkipIf`, `itRunIf`.
- Async-body conditional tests: `testSkipIfAsync`, `testRunIfAsync`.
- Fake-timer tick mode: `setTimerTickMode`.

<!-- Template for new releases:

## x.y.z (YYYY-MM-DD)

### Added
- New feature description

### Changed
- Changed behavior description

### Fixed
- Bug fix description

### Removed
- Removed feature description
-->
