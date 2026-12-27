/**
 * Dogfood tests for the `expect` matchers.
 *
 * These both prove the bindings type-check and serve as runnable examples.
 */
open Vitest

// A thunk that throws, used to exercise the exception matchers.
exception Boom

// The JS `Error` constructor, used to exercise `toBeInstanceOf`.
@val external errorClass: 'a = "Error"

// JS constructors used to exercise `Expect.any`.
@val external stringClass: 'a = "String"
@val external numberClass: 'a = "Number"

describe("Expect — equality", () => {
  test("toBe compares by identity", () => {
    expect(1 + 1)->toBe(2)
    expect("a" ++ "b")->toBe("ab")
  })

  test("toEqual compares structurally", () => {
    expect([1, 2, 3])->toEqual([1, 2, 3])
    expect((1, "x"))->toEqual((1, "x"))
  })

  test("toStrictEqual compares structurally and strictly", () => {
    expect([1, 2, 3])->toStrictEqual([1, 2, 3])
    expect({"a": 1})->toStrictEqual({"a": 1})
    expect({"a": 1})->not_->toStrictEqual({"a": 2})
  })

  test("not_ negates", () => {
    expect(1)->not_->toBe(2)
    expect([1])->not_->toEqual([2])
  })
})

describe("Expect — truthiness & numbers", () => {
  test("truthiness", () => {
    expect(true)->toBeTruthy
    expect(0)->toBeFalsy
    expect(Null.null)->toBeNull
  })

  test("defined / undefined / NaN", () => {
    expect(Some(1))->toBeDefined
    expect(None)->toBeUndefined
    expect(0.0 /. 0.0)->toBeNaN
  })

  test("comparisons", () => {
    expect(5)->toBeGreaterThan(3)
    expect(5)->toBeGreaterThanOrEqual(5)
    expect(2)->toBeLessThan(3)
    expect(2)->toBeLessThanOrEqual(2)
    expect(3.14159)->toBeCloseTo(3.14)
    expect(3.14159)->toBeCloseToWithDigits(3.1416, 4)
  })
})

describe("Expect — strings & collections", () => {
  test("strings", () => {
    expect("hello world")->toContainString("world")
    expect("hello")->toMatch("ell")
    expect("hello")->toMatchRegExp(RegExp.fromString("^h.*o$"))
  })

  test("collections", () => {
    expect([1, 2, 3])->toContain(2)
    expect([1, 2, 3])->toHaveLength(3)
    expect([{"id": 1}])->toContainEqual({"id": 1})
  })

  test("objects", () => {
    expect({"a": 1, "b": 2})->toMatchObject({"a": 1})
    expect({"a": 1})->toHaveProperty("a")
    expect({"a": 1})->toHavePropertyValue("a", 1)
  })
})

describe("Expect — type & predicate matchers", () => {
  test("toBeTypeOf matches the runtime typeof", () => {
    expect("hi")->toBeTypeOf(#string)
    expect(42)->toBeTypeOf(#number)
  })

  test("toBeInstanceOf checks the constructor", () => {
    expect(JsError.make("boom"))->toBeInstanceOf(errorClass)
  })

  test("toBeOneOf checks membership in candidates", () => {
    expect(2)->toBeOneOf([1, 2, 3])
  })

  test("toSatisfy applies a predicate", () => {
    expect(4)->toSatisfy(x => x > 3)
  })
})

describe("Expect — exceptions", () => {
  test("toThrow", () => {
    expect(() => throw(Boom))->toThrow
  })

  test("toThrow with a message", () => {
    expect(() => JsError.throw(JsError.make("kaboom")))->toThrowWithMessage("kaboom")
  })

  test("toThrow matching a regular expression", () => {
    expect(() => JsError.throw(JsError.make("code 42")))->toThrowRegExp(RegExp.fromString("code [0-9]+"))
  })
})

describe("Expect — mock call-argument matchers", () => {
  afterEach(() => Vi.clearAllMocks())

  test("toHaveBeenCalledWith matches a single argument", () => {
    let m = Vi.fn1()
    (m->Vi.MockFn.asFn)("hi")->ignore
    m->Vi.MockFn.asAssertion->toHaveBeenCalledWith("hi")
  })

  test("toHaveBeenCalledWith2 matches two arguments", () => {
    let m = Vi.fn2()
    (m->Vi.MockFn.asFn)(1, 2)->ignore
    m->Vi.MockFn.asAssertion->toHaveBeenCalledWith2(1, 2)
  })

  test("toHaveBeenLastCalledWith inspects the most recent call", () => {
    let m = Vi.fn1()
    let f = m->Vi.MockFn.asFn
    f("a")->ignore
    f("b")->ignore
    m->Vi.MockFn.asAssertion->toHaveBeenLastCalledWith("b")
  })

  test("toHaveBeenLastCalledWith2 inspects the last two-argument call", () => {
    let m = Vi.fn2()
    let f = m->Vi.MockFn.asFn
    f(1, 2)->ignore
    f(3, 4)->ignore
    m->Vi.MockFn.asAssertion->toHaveBeenLastCalledWith2(3, 4)
  })

  test("not_ negates a mock matcher (never called)", () => {
    let m = Vi.fn0()
    m->Vi.MockFn.asAssertion->not_->toHaveBeenCalled
  })

  test("toHaveBeenNthCalledWith inspects a call by index", () => {
    let m = Vi.fn1()
    let f = m->Vi.MockFn.asFn
    f("x")->ignore
    f("y")->ignore
    m->Vi.MockFn.asAssertion->toHaveBeenNthCalledWith(1, "x")

    let m2 = Vi.fn2()
    let g = m2->Vi.MockFn.asFn
    g(1, 2)->ignore
    g(3, 4)->ignore
    m2->Vi.MockFn.asAssertion->toHaveBeenNthCalledWith2(2, 3, 4)
  })

  test("toHaveBeenCalledExactlyOnceWith requires a single matching call", () => {
    let m = Vi.fn1()
    (m->Vi.MockFn.asFn)("only")->ignore
    m->Vi.MockFn.asAssertion->toHaveBeenCalledExactlyOnceWith("only")

    let m2 = Vi.fn2()
    (m2->Vi.MockFn.asFn)(1, 2)->ignore
    m2->Vi.MockFn.asAssertion->toHaveBeenCalledExactlyOnceWith2(1, 2)
  })
})

describe("Expect — mock return-value matchers", () => {
  afterEach(() => Vi.clearAllMocks())

  test("toHaveReturnedTimes counts successful returns", () => {
    let m = Vi.fn0()
    m->Vi.MockFn.mockReturnValue(1)->ignore
    let f = m->Vi.MockFn.asFn
    f()->ignore
    f()->ignore
    m->Vi.MockFn.asAssertion->toHaveReturnedTimes(2)
  })

  test("toHaveReturned is true after a successful return", () => {
    let m = Vi.fn0()
    m->Vi.MockFn.mockReturnValue(1)->ignore
    (m->Vi.MockFn.asFn)()->ignore
    m->Vi.MockFn.asAssertion->toHaveReturned
  })

  test("toHaveReturnedWith matches a returned value", () => {
    let m = Vi.fn0()
    m->Vi.MockFn.mockReturnValue(7)->ignore
    (m->Vi.MockFn.asFn)()->ignore
    m->Vi.MockFn.asAssertion->toHaveReturnedWith(7)
  })

  test("toHaveLastReturnedWith / toHaveNthReturnedWith inspect returns by position", () => {
    let m = Vi.fn1()
    m->Vi.MockFn.mockImplementation(x => x * 2)->ignore
    let f = m->Vi.MockFn.asFn
    f(3)->ignore
    f(5)->ignore
    m->Vi.MockFn.asAssertion->toHaveNthReturnedWith(1, 6)
    m->Vi.MockFn.asAssertion->toHaveLastReturnedWith(10)
  })
})

describe("Expect — async", () => {
  testAsync("resolves", async () => {
    await expect(Promise.resolve(42))->resolves->Async.toBe(42)
  })

  testAsync("resolves with structural equality", async () => {
    await expect(Promise.resolve([1, 2, 3]))->resolves->Async.toEqual([1, 2, 3])
  })

  testAsync("resolves with strict structural equality", async () => {
    await expect(Promise.resolve({"a": 1}))->resolves->Async.toStrictEqual({"a": 1})
  })

  testAsync("rejects", async () => {
    await expect(Promise.reject(Boom))->rejects->Async.toThrow
  })
})

// Regression: `describeAsync` takes an async body, unlike the other `describe`
// variants — exercise it so the distinct signature stays covered.
describeAsync("Expect — describeAsync suite", async () => {
  test("runs a test registered inside an async describe", () => {
    expect(1 + 1)->toBe(2)
  })
})

// Names of the tests below that must run. A body of `expect(1)->toBe(1)` would
// also pass if a binding silently skipped its test, so each such test records
// itself here and the last suite of this file checks the whole list.
let ran: array<string> = []
let mark = name => ran->Array.push(name)

describe("Vitest — test modifiers", () => {
  // The skipped branches carry a body that would fail if it ran.
  testSkipIf(true)("skipped when the condition is true", () => expect(1)->toBe(2))
  testSkipIf(false)("runs when the condition is false", () => mark("test.skipIf(false)"))
  testRunIf(true)("runs when the condition is true", () => mark("test.runIf(true)"))
  testRunIf(false)("skipped when the condition is false", () => expect(1)->toBe(2))

  // `fails` inverts the result: these pass *because* the body throws.
  testFails("passes because the body fails", () => expect(1)->toBe(2))
  testFailsAsync("passes because the async body fails", async () => expect(1)->toBe(2))

  testSequential("runs sequentially", () => mark("testSequential"))
  testSequentialAsync("runs sequentially (async)", async () => mark("testSequentialAsync"))
})

describeConcurrent("Vitest — describe.concurrent", () => {
  test("runs inside a concurrent suite", () => mark("describe.concurrent"))
})

describeSequential("Vitest — describeSequential", () => {
  test("runs inside a sequential suite", () => mark("describeSequential"))
})

// Resolves after `ms` real milliseconds, so concurrently scheduled tests would
// overlap and the ordering checks below would observe it.
let sleep = ms => Promise.make((resolve, _) => setTimeout(() => resolve(), ms)->ignore)

// The sequential helpers bind to the `{concurrent: false}` option (Vitest 5
// removed `.sequential`). These suites prove the option really opts out of an
// enclosing `describe.concurrent`: if the tests ran concurrently, the second
// would start before the first set its flag.
describeConcurrent("Vitest — testSequential inside a concurrent suite", () => {
  let firstDone = ref(false)
  testSequentialAsync("first sequential test finishes before the next starts", async () => {
    await sleep(20)
    firstDone := true
  })
  testSequentialAsync("second sequential test sees the first one finished", async () =>
    expect(firstDone.contents)->toBe(true)
  )
})

describeConcurrent("Vitest — describeSequential inside a concurrent suite", () => {
  describeSequential("sequential inner suite", () => {
    let firstDone = ref(false)
    testAsync("first test finishes before the next starts", async () => {
      await sleep(20)
      firstDone := true
    })
    testAsync("second test sees the first one finished", async () =>
      expect(firstDone.contents)->toBe(true)
    )
  })
})

describeShuffle("Vitest — describe.shuffle", () => {
  test("runs inside a shuffled suite", () => mark("describe.shuffle"))
})

describeTodo("Vitest — describe.todo suite")

describeSkipIf(true)("Vitest — describe.skipIf (skipped)", () => {
  test("would fail but the suite is skipped", () => expect(1)->toBe(2))
})
describeSkipIf(false)("Vitest — describe.skipIf (running)", () => {
  test("runs", () => mark("describe.skipIf(false)"))
})

describeRunIf(true)("Vitest — describe.runIf (running)", () => {
  test("runs", () => mark("describe.runIf(true)"))
})
describeRunIf(false)("Vitest — describe.runIf (skipped)", () => {
  test("would fail but the suite is skipped", () => expect(1)->toBe(2))
})

describeFor([1, 2, 3])("Vitest — describe.for case %i", n => {
  test("the case value reaches the suite", () => mark(`describe.for ${n->Int.toString}`))
})

describe("Expect — asymmetric matchers", () => {
  afterEach(() => Vi.clearAllMocks())

  test("anything matches any present value", () => {
    expect({"id": 1, "name": "a"})->toEqual({"id": Expect.anything(), "name": "a"})
  })

  test("any matches by constructor", () => {
    expect("hello")->toEqual(Expect.any(stringClass))
    expect(42)->toEqual(Expect.any(numberClass))
  })

  test("arrayContaining matches a subset", () => {
    expect([1, 2, 3])->toEqual(Expect.arrayContaining([1, 2]))
  })

  test("objectContaining matches a subset", () => {
    expect({"a": 1, "b": 2})->toEqual(Expect.objectContaining({"a": 1}))
  })

  test("stringContaining / stringMatching match patterns", () => {
    expect("hello world")->toEqual(Expect.stringContaining("world"))
    expect("hello123")->toEqual(Expect.stringMatching("[0-9]+"))
    expect("hello")->toEqual(Expect.stringMatchingRegExp(RegExp.fromString("^h")))
  })

  test("closeTo matches approximate numbers", () => {
    expect(2.004)->toEqual(Expect.closeTo(2.0))
    expect(2.0049)->toEqual(Expect.closeToWithPrecision(2.0, 2))
  })

  test("embeds inside toHaveBeenCalledWith", () => {
    let m = Vi.fn1()
    (m->Vi.MockFn.asFn)("hello world")->ignore
    m->Vi.MockFn.asAssertion->toHaveBeenCalledWith(Expect.stringContaining("world"))
  })
})

describe("Vitest — test.for", () => {
  testFor([1, 2, 3])("for-case %i reaches the body", n => mark(`test.for ${n->Int.toString}`))
})

describe("Expect — assertion guards, soft, poll, unreachable", () => {
  test("assertions counts the assertions that ran", () => {
    Expect.assertions(1)
    expect(1)->toBe(1)
  })

  test("hasAssertions requires at least one assertion", () => {
    Expect.hasAssertions()
    expect(true)->toBeTruthy
  })

  test("soft collects failures without aborting", () => {
    Expect.soft(1)->toBe(1)
    Expect.soft("a")->toBe("a")
  })

  testAsync("poll retries until the matcher passes", async () => {
    let n = ref(0)
    await Expect.poll(() => {
      n := n.contents + 1
      n.contents
    })->Async.toBe(3)
  })

  test("unreachable throws when executed", () => {
    expect(() => Expect.unreachable())->toThrow
    expect(() => Expect.unreachableWithMessage("should not happen"))->toThrow
  })
})

describe("Expect — negated asymmetric matchers", () => {
  test("Not.arrayContaining / objectContaining", () => {
    expect([1, 2, 3])->toEqual(Expect.Not.arrayContaining([9]))
    expect({"a": 1})->toEqual(Expect.Not.objectContaining({"b": 2}))
  })

  test("Not.stringContaining / stringMatching", () => {
    expect("hello")->toEqual(Expect.Not.stringContaining("xyz"))
    expect("hello")->toEqual(Expect.Not.stringMatching("[0-9]"))
    expect("hello")->toEqual(Expect.Not.stringMatchingRegExp(RegExp.fromString("[0-9]")))
  })

  test("Not.closeTo", () => {
    expect(2.5)->toEqual(Expect.Not.closeTo(2.0))
    expect(2.5)->toEqual(Expect.Not.closeToWithPrecision(2.0, 2))
  })
})

describe("Vitest — parameterized suites and tests", () => {
  // Scalar cases: Vitest passes the case itself as the single argument.
  describeEach([1, 2])("describe-each suite %i", n => {
    test("case is positive", () => expect(n > 0)->toBeTruthy)
  })
  testEach(["a", "b"])("test-each case %s is non-empty", s =>
    expect(s->String.length)->toBe(1)
  )
  // Tuple cases: Vitest spreads the row, so every column must reach the
  // callback — a 1-arg binding would silently drop the second column.
  describeEach2([(1, "one"), (2, "two")])("describe-each2 %i = %s", (n, name) => {
    test("both columns arrive", () => expect(name->String.length > n - 1)->toBeTruthy)
  })
  testEach2([(1, 2), (2, 3)])("test-each2 %i + 1 = %i", (a, b) => expect(a + 1)->toBe(b))
  itEach2([("x", 1), ("y", 2)])("it-each2 %s -> %i", (s, n) =>
    expect(s->String.length + n)->toBe(n + 1)
  )
  describeEach3([(1, 2, 3)])("describe-each3 %i + %i = %i", (a, b, c) => {
    test("three columns arrive", () => expect(a + b)->toBe(c))
  })
  testEach3([(1, 2, 3), (2, 3, 5)])("test-each3 %i + %i = %i", (a, b, c) =>
    expect(a + b)->toBe(c)
  )
  itEach3([("a", "b", "ab")])("it-each3 %s ++ %s = %s", (a, b, ab) =>
    expect(a ++ b)->toBe(ab)
  )
})

describe("Vitest — skip and concurrent modifiers", () => {
  // The skipped bodies would fail if they ran; the report shows them as skipped.
  describeSkip("describe.skip is not run", () => {
    test("never runs", () => expect(1)->toBe(2))
  })
  testSkip("test.skip is not run", () => expect(1)->toBe(2))
  itSkip("it.skip is not run", () => expect(1)->toBe(2))
  testConcurrent("test.concurrent runs", async () => mark("test.concurrent"))
})

describe("Vitest — it modifiers", () => {
  itEach([1, 2])("it-each case %i reaches the body", n => mark(`it.each ${n->Int.toString}`))
  itFails("it.fails passes because the body fails", () => expect(1)->toBe(2))
  itSequential("it.sequential runs", () => mark("itSequential"))
  itSkipIf(true)("it.skipIf skips when true", () => expect(1)->toBe(2))
  itRunIf(false)("it.runIf skips when false", () => expect(1)->toBe(2))
  itTodo("it.todo placeholder")
  itConcurrent("it.concurrent runs", async () => mark("it.concurrent"))
})

describe("Vitest — async conditional tests", () => {
  testSkipIfAsync(true)("async test skipped when condition is true", async () => expect(1)->toBe(2))
  testRunIfAsync(true)("async test runs when condition is true", async () =>
    mark("test.runIfAsync(true)")
  )
})

describe("Expect — snapshots", () => {
  // Snapshots are written to __tests__/__snapshots__/ on first run and compared
  // afterwards; inline snapshots embed the expected serialization in this file.
  test("toMatchSnapshot stores a structural snapshot", () => {
    expect({"id": 1, "name": "a"})->toMatchSnapshot
  })

  test("toMatchSnapshotWithName stores a named snapshot", () => {
    expect([1, 2, 3])->toMatchSnapshotWithName("a sample array")
  })

  test("toMatchInlineSnapshot compares against the inline value", () => {
    expect(42)->toMatchInlineSnapshot("42")
  })

  test("toThrowErrorMatchingSnapshot snapshots a thrown error", () => {
    expect(() => JsError.throw(JsError.make("snap boom")))->toThrowErrorMatchingSnapshot
  })

  test("toThrowErrorMatchingInlineSnapshot compares the error inline", () => {
    expect(() => JsError.throw(JsError.make("inline boom")))->toThrowErrorMatchingInlineSnapshot(
      `[Error: inline boom]`,
    )
  })
})

describe("Expect — file snapshot", () => {
  testAsync("toMatchFileSnapshot writes/compares an external snapshot", async () => {
    await expect("file snapshot content\n")->toMatchFileSnapshot("./__file_snapshots__/sample.txt")
  })
})

// Runs last in this file: every test above that must run recorded itself once.
describe("Vitest — modifiers that must run", () => {
  test("every test registered to run did run, exactly once", () => {
    let sorted = names => names->Array.toSorted(String.compare)
    expect(ran->sorted)->toEqual(
      [
        "test.skipIf(false)",
        "test.runIf(true)",
        "testSequential",
        "testSequentialAsync",
        "describe.concurrent",
        "describeSequential",
        "describe.shuffle",
        "describe.skipIf(false)",
        "describe.runIf(true)",
        "describe.for 1",
        "describe.for 2",
        "describe.for 3",
        "test.for 1",
        "test.for 2",
        "test.for 3",
        "test.concurrent",
        "it.each 1",
        "it.each 2",
        "itSequential",
        "it.concurrent",
        "test.runIfAsync(true)",
      ]->sorted,
    )
  })
})

test("seeded integer boundaries distinguish strict and inclusive comparisons", () => {
  let seed = ref(473)
  for _i in 1 to 128 {
    seed := (seed.contents * 25173 + 13849) % 65536
    let x = seed.contents - 32768
    expect(x)->toBeGreaterThanOrEqual(x)
    expect(x)->toBeLessThanOrEqual(x)
    expect(x)->not_->toBeGreaterThan(x)
    expect(x)->not_->toBeLessThan(x)
    expect(x)->toBeGreaterThan(x - 1)
    expect(x)->toBeLessThan(x + 1)
  }
})
