import { execFileSync } from "node:child_process";
import { mkdtempSync, mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { beforeEach, describe, expect, test, vi } from "vite-plus/test";
import {
  describeItem,
  endMarker,
  pagesPath,
  parseRegions,
  readSnapshot,
  renderContract,
  run,
  type Item,
} from "./import-forge-std.ts";

// The character before the braces of a body is the end of the signature. `y²` makes byte and
// character offsets differ.
const source = `// y² = x³ + 7
struct Point {
    uint256 x;
}

contract stdMath {
    uint256 internal constant ONE = 1;

    constructor(uint256 seed) {}

    /// @notice Adds.
    function add(uint256 a, uint256 b)
        internal
        pure
        virtual
        override(Base)
        returns (uint256 sum)
    {}

    function add(uint256 a) internal pure virtual returns (uint256) {}

    function _hidden() internal {}

    function secret() private {}
}
`;

// The AST node solc writes for a declaration in `source`.
const node = (nodeType: string, name: string, declaration: string, extra = {}) => {
  const offset = (end: number) => Buffer.byteLength(source.slice(0, end));
  const start = source.indexOf(declaration);
  const range = (from: number, to: number) => `${offset(from)}:${offset(to) - offset(from)}:0`;
  const named = start + declaration.indexOf(` ${name}`) + 1;
  const end = start + declaration.length;
  return {
    nodeType,
    name,
    src: range(start, end),
    nameLocation: range(named, named + name.length),
    body: nodeType === "FunctionDefinition" ? { src: range(end - 2, end) } : undefined,
    ...extra,
  };
};
const ast = {
  nodes: [
    node("StructDefinition", "Point", "struct Point {\n    uint256 x;\n}"),
    {
      nodeType: "ContractDefinition",
      name: "stdMath",
      nodes: [
        node("VariableDeclaration", "ONE", "uint256 internal constant ONE = 1", { constant: true }),
        node("FunctionDefinition", "", "constructor(uint256 seed) {}", {
          kind: "constructor",
          nameLocation: "-1:-1:-1",
        }),
        node(
          "FunctionDefinition",
          "add",
          "function add(uint256 a, uint256 b)\n        internal\n        pure\n        virtual\n        override(Base)\n        returns (uint256 sum)\n    {}",
          {
            documentation: { text: "@notice Adds." },
            returnParameters: { parameters: [{ name: "sum" }] },
          },
        ),
        node(
          "FunctionDefinition",
          "add",
          "function add(uint256 a) internal pure virtual returns (uint256) {}",
        ),
        node("FunctionDefinition", "_hidden", "function _hidden() internal {}"),
        node("FunctionDefinition", "secret", "function secret() private {}", {
          visibility: "private",
        }),
      ],
    },
  ],
};

let root: string;
let checkout: string;
const put = (base: string, path: string, text: string) => {
  mkdirSync(dirname(join(base, path)), { recursive: true });
  writeFileSync(join(base, path), text);
};
const read = (path: string) => readFileSync(join(root, path), "utf8");
const git = (...args: string[]) => execFileSync("git", ["-C", checkout, ...args]);
const region = (attributes: string) => `{/* forge-std:begin ${attributes} */}\n${endMarker}`;
const page = (name: string, text: string) => put(root, `${pagesPath}/${name}.mdx`, text);
const item = (name: string, signature: string, natspec?: string): Item => ({
  kind: "function",
  name,
  signature,
  natspec,
});

beforeEach(() => {
  const temporary = mkdtempSync(join(tmpdir(), "book-forge-std-import-"));
  root = join(temporary, "book");
  checkout = join(temporary, "forge-std");
  put(checkout, "package.json", '{ "version": "1.2.3" }');
  put(checkout, "src/StdMath.sol", source);
  put(checkout, "src/Test.sol", "// Not documented, so it needs no AST.\n");
  put(checkout, "out/StdMath.sol/stdMath.json", JSON.stringify({ ast }));
  git("init", "-q");
  git("add", "src", "package.json");
  git(
    "-c",
    "user.name=Importer test",
    "-c",
    "user.email=importer@example.invalid",
    "-c",
    "commit.gpgsign=false",
    "commit",
    "-qm",
    "test: add fixture",
  );
  page("overview", `## Overview\n\n${region("version")}\n`);
  page("std-math", `## Std Math\n\n${region("stdMath")}\n\nAuthored outro.\n`);
  mkdirSync(join(root, "scripts"));
  return () => rmSync(temporary, { recursive: true, force: true });
});

describe("import", () => {
  test("reads signatures of the public API from the source", () => {
    run(root, { "forge-std": checkout });
    const { source, contracts } = readSnapshot(root);
    expect(source.version).toBe("1.2.3");
    expect(contracts).toHaveLength(1);
    expect(contracts[0].items.map(({ signature }) => signature)).toEqual([
      "struct Point {\n    uint256 x;\n}",
      "uint256 internal constant ONE = 1;",
      "constructor(uint256 seed);",
      "function add(uint256 a, uint256 b)\n    internal\n    pure\n    returns (uint256 sum);",
      "function add(uint256 a) internal pure returns (uint256);",
    ]);
    expect(contracts[0].items[3].returns).toBe("sum");
    expect(read(`${pagesPath}/std-math.mdx`)).toContain("#### `ONE`");
    expect(read(`${pagesPath}/std-math.mdx`)).toContain("#### `constructor`");
    expect(read(`${pagesPath}/std-math.mdx`)).toContain(
      "#### Types\n\n```solidity\nstruct Point {",
    );
    expect(read(`${pagesPath}/std-math.mdx`)).toContain(`${endMarker}\n\nAuthored outro.\n`);
    expect(read(`${pagesPath}/overview.mdx`)).toContain("[forge-std v1.2.3](");
  });

  test("changes nothing when rendered twice", () => {
    expect(run(root, { "forge-std": checkout })).toHaveLength(3);
    expect(run(root, { "forge-std": checkout })).toEqual([]);
    expect(run(root, {})).toEqual([]);
    expect(run(root, { check: true })).toEqual([]);
  });
});

describe("check", () => {
  beforeEach(() => {
    run(root, { "forge-std": checkout });
  });

  test("fails on a stale page", () => {
    page("std-math", read(`${pagesPath}/std-math.mdx`).replace("Adds.", "Subtracts."));
    expect(() => run(root, { check: true })).toThrow(`stale; run import:forge-std:\n${pagesPath}`);
    expect(read(`${pagesPath}/std-math.mdx`)).toContain("Subtracts.");
  });

  test("fails on an unknown contract", () => {
    page("other", region("StdMissing"));
    expect(() => run(root, { check: true })).toThrow("other.mdx: unknown contract StdMissing");
  });

  test("fails on a contract with two regions", () => {
    page("other", region("stdMath"));
    expect(() => run(root, { check: true })).toThrow("stdMath has two forge-std regions");
  });

  test("fails on a contract without a region, which an import only warns about", () => {
    page("std-math", "## Std Math\n");
    expect(() => run(root, { check: true })).toThrow("without a forge-std region: stdMath");
    const warn = vi.spyOn(console, "warn").mockImplementation(() => {});
    run(root, {});
    expect(warn).toHaveBeenCalledWith("warning: contracts without a forge-std region: stdMath");
    warn.mockRestore();
  });

  test("rejects malformed markers", () => {
    expect(() => parseRegions("{/* forge-std:begin stdMath */}\n", "p")).toThrow("no end marker");
    expect(() => parseRegions(`${endMarker}\n`, "p")).toThrow("unmatched");
    expect(() => parseRegions(region("std Math"), "p")).toThrow("expected");
    expect(() => parseRegions(`{/* forge-std:begin a */}\n${region("b")}`, "p")).toThrow(
      "no end marker",
    );
  });
});

describe("rendering", () => {
  const render = (items: Item[], handwritten = new Map<string, string>(), name = "stdMath") =>
    renderContract({ name, items }, handwritten);

  test("shares a heading between overloads and a block between equal descriptions", () => {
    expect(
      render([
        item("eq", "function eq(uint256 a);", "@notice Compares."),
        item("eq", "function eq(int256 a);", "@notice Compares."),
        item("eq", "function eq(bool a);", "@notice Compares flags."),
      ]),
    ).toBe(
      "#### `eq`\n\n```solidity\nfunction eq(uint256 a);\nfunction eq(int256 a);\n```\n\nCompares.\n\n```solidity\nfunction eq(bool a);\n```\n\nCompares flags.",
    );
  });

  test("lists described params and return values after the notice and dev notes", () => {
    expect(
      describeItem({
        ...item(
          "f",
          "",
          "@notice Notice\n         continues.\n @dev Dev.\n @param a: The a\n that wraps.\n @param b\n @return sum The sum.\n @return The rest.",
        ),
        returns: "sum,",
      }),
    ).toBe(
      "Notice\ncontinues.\n\nDev.\n\n- `a`: The a that wraps.\n- Returns `sum`: The sum.\n- Returns: The rest.",
    );
  });

  test("escapes MDX outside code and writes NatSpec of types and errors as comments", () => {
    expect(render([item("f", "function f();", "@notice Takes <a> {b} and `<c>`.")])).toContain(
      "Takes \\<a> \\{b\\} and `<c>`.",
    );
    expect(
      render([{ kind: "error", name: "E", signature: "error E();", natspec: "@notice <Bad>." }]),
    ).toBe("#### Errors\n\n```solidity\n/// @notice <Bad>.\nerror E();\n```");
  });

  test("links to the handwritten page of a name", () => {
    const pages = new Map([["assertEq", "assertEq"]]);
    const items = [item("assertEq", "function assertEq();")];
    const link = "See [`assertEq`](/reference/forge-std/assertEq) for examples.";
    expect(render(items, pages)).toContain(link);
    expect(render(items)).not.toContain(link);
    expect(render(items, pages, "LibVariable")).not.toContain(link);
  });

  test("takes the handwritten page from its title", () => {
    page("add-page", "## `add`\n");
    run(root, { "forge-std": checkout });
    expect(read(`${pagesPath}/std-math.mdx`)).toContain("](/reference/forge-std/add-page)");
  });
});
