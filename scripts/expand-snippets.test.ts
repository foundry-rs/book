import { mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { afterEach, beforeEach, expect, test } from "vite-plus/test";
import { expandSnippets, remarkExpandSnippets } from "./expand-snippets.ts";

let directory: string;

beforeEach(() => {
  directory = mkdtempSync(join(tmpdir(), "snippets-"));
  writeFileSync(
    join(directory, "forge-test"),
    `// [!region command]
$ forge test
// [!endregion command]
// [!region output]
Ran 1 test
\u001b[32m[PASS]\u001b[0m test_Increment()
// [!endregion output]
`,
  );
  writeFileSync(
    join(directory, "Counter.sol"),
    `contract Counter {
    // [!region state]
    uint256 public number;
    // [!endregion state]
}
`,
  );
});

afterEach(() => rmSync(directory, { recursive: true }));

test("replaces markers with the region, without terminal colors", () => {
  expect(expandSnippets("// [!include ~/snippets/forge-test:command]", directory)).toBe(
    "$ forge test",
  );
  expect(expandSnippets("// [!include ~/snippets/forge-test:output]", directory)).toBe(
    "Ran 1 test\n[PASS] test_Increment()",
  );
});

test("keeps the code around a marker", () => {
  const code = "// before\n// [!include ~/snippets/Counter.sol:state]\n// after";
  expect(expandSnippets(code, directory)).toBe("// before\n    uint256 public number;\n// after");
});

test("removes terminal colors from code without a marker", () => {
  expect(expandSnippets("\u001b[38;5;10m Min \u001b[39m| Max", directory)).toBe(" Min | Max");
});

test("includes whole files without their region markers", () => {
  expect(expandSnippets("// [!include ~/snippets/Counter.sol]", directory)).toBe(
    "contract Counter {\n    uint256 public number;\n}",
  );
});

test("fails on a missing file or region", () => {
  expect(() => expandSnippets("// [!include ~/snippets/missing]", directory)).toThrow("ENOENT");
  expect(() => expandSnippets("// [!include ~/snippets/Counter.sol:missing]", directory)).toThrow(
    "has no region `missing`",
  );
});

test("expands nested code blocks and leaves other nodes alone", () => {
  const marker = "// [!include ~/snippets/forge-test:command]";
  const tree = {
    type: "root",
    children: [
      { type: "containerDirective", children: [{ type: "code", value: marker }] },
      { type: "inlineCode", value: marker },
    ],
  };
  remarkExpandSnippets(directory)(tree);
  expect(tree.children[0].children?.[0].value).toBe("$ forge test");
  expect(tree.children[1].value).toBe(marker);
});
