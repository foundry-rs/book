import { execFileSync } from "node:child_process";
import { existsSync, readFileSync, readdirSync, writeFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { parseArgs } from "node:util";
import { pathToFileURL } from "node:url";
import { mdxSafe } from "./import-config-reference.ts";

export type Item = {
  kind: "function" | "type" | "error";
  name: string;
  /** Source text of the declaration, without `virtual`, `override` or a body. */
  signature: string;
  natspec?: string;
  /** Comma-separated names of the return values, which NatSpec repeats after `@return`. */
  returns?: string;
};
export type Contract = { name: string; items: Item[] };
export type Snapshot = {
  schemaVersion: 1;
  source: { repository: "foundry-rs/forge-std"; version: string; commit: string };
  contracts: Contract[];
};
type AstNode = {
  nodeType: string;
  kind?: string;
  name: string;
  src: string;
  nameLocation: string;
  nodes: AstNode[];
  body?: { src: string } | null;
  visibility?: string;
  constant?: boolean;
  documentation?: { text: string } | null;
  returnParameters?: { parameters: { name: string }[] };
};

export const snapshotPath = "scripts/forge-std-reference.json";
export const pagesPath = "src/pages/reference/forge-std";
export const endMarker = "{/* forge-std:end */}";
const beginPattern = /\{\/\* forge-std:begin\b([^]*?)\*\/\}/g;
// The region name that renders the forge-std version instead of a contract.
const versionRegion = "version";
// Documented elsewhere, or they only combine the rest: `Vm` is the cheatcode reference, the
// consoles share the console logging page, `Config` has its own page, and `Base`, `Script` and
// `Test` only assemble other contracts.
const excludedFiles = [
  "Base.sol",
  "Config.sol",
  "Script.sol",
  "Test.sol",
  "Vm.sol",
  "console.sol",
  "console2.sol",
  "safeconsole.sol",
];
// `stdStorageSafe` repeats `stdStorage` for scripts.
const excludedContracts = ["stdStorageSafe"];
// A handwritten page shares the name, but documents a different function.
const unrelatedPages = ["LibVariable.assertEq"];
const kinds: Record<string, Item["kind"]> = {
  FunctionDefinition: "function",
  ModifierDefinition: "function",
  VariableDeclaration: "function",
  StructDefinition: "type",
  EnumDefinition: "type",
  ErrorDefinition: "error",
};

const read = (root: string, path: string) => readFileSync(join(root, path), "utf8");
const git = (cwd: string, ...args: string[]) =>
  execFileSync("git", ["-C", cwd, ...args], {
    encoding: "utf8",
    stdio: ["ignore", "pipe", "ignore"],
  }).trim();
const groupBy = <T>(items: T[], key: (item: T) => string) => {
  const groups = new Map<string, T[]>();
  for (const item of items) groups.set(key(item), [...(groups.get(key(item)) ?? []), item]);
  return [...groups];
};

const isPublicApi = (node: AstNode) =>
  node.nodeType in kinds &&
  (node.nodeType !== "VariableDeclaration" || node.constant) &&
  node.visibility !== "private" &&
  !node.name.startsWith("_");

// Read one declaration from the source. AST offsets count bytes, not characters.
function readItem(source: Buffer, node: AstNode): Item {
  const range = (src: string) => {
    const [start, length] = src.split(":").map(Number);
    return [start, start + length];
  };
  if (node.name && source.subarray(...range(node.nameLocation)).toString() !== node.name)
    throw new Error(`the AST of ${node.name} does not match its source; rebuild forge-std`);
  const [start, end] = range(node.src);
  const kind = kinds[node.nodeType];
  let signature = source.subarray(start, node.body ? range(node.body.src)[0] : end).toString();
  if (kind === "function")
    signature = signature.replace(/\s+(virtual|override(\s*\([^)]*\))?)(?!\w)/g, "");
  // Remove the indentation of the declaration from its following lines.
  const indent = start - (source.lastIndexOf("\n", start) + 1);
  signature = signature.trimEnd().replace(new RegExp(`\n {0,${indent}}`, "g"), "\n");
  if (!/[;}]$/.test(signature)) signature += ";";
  const returns = node.returnParameters?.parameters.map(({ name }) => name).join();
  return {
    kind,
    // A constructor has no name, only a kind.
    name: node.name || node.kind!,
    signature,
    natspec: node.documentation?.text,
    returns: /\w/.test(returns ?? "") ? returns : undefined,
  };
}

// Read the public API of one source file from the AST that `forge build src --ast` wrote.
function readContracts(checkout: string, file: string): Contract[] {
  const artifacts = join(checkout, "out", file);
  const artifact = existsSync(artifacts)
    ? readdirSync(artifacts).find((name) => name.endsWith(".json"))
    : undefined;
  const ast = artifact
    ? (JSON.parse(read(artifacts, artifact)) as { ast?: AstNode }).ast
    : undefined;
  if (!ast) throw new Error(`no AST for src/${file}; run \`forge build src --ast\` in ${checkout}`);
  const source = readFileSync(join(checkout, "src", file));
  const contracts = ast.nodes.filter(({ nodeType }) => nodeType === "ContractDefinition");
  // File-level types belong to the last contract of their file.
  const shared = ast.nodes.filter(({ nodeType }) => nodeType !== "ContractDefinition");
  return contracts
    .map((contract, index) => ({
      name: contract.name,
      items: [...(index === contracts.length - 1 ? shared : []), ...contract.nodes]
        .filter(isPublicApi)
        .map((node) => readItem(source, node)),
    }))
    .filter(({ name, items }) => !excludedContracts.includes(name) && items.length);
}

export function readForgeStd(checkout: string): Snapshot {
  const { version } = JSON.parse(read(checkout, "package.json")) as { version: string };
  const commit = git(checkout, "rev-parse", "HEAD");
  if (git(checkout, "status", "--porcelain", "--", "src"))
    throw new Error("commit src in the forge-std checkout before importing");
  const contracts = readdirSync(join(checkout, "src"))
    .filter((file) => file.endsWith(".sol") && !excludedFiles.includes(file))
    .sort()
    .flatMap((file) => readContracts(checkout, file));
  return {
    schemaVersion: 1,
    source: { repository: "foundry-rs/forge-std", version, commit },
    contracts,
  };
}

// Turn NatSpec into Markdown: the notice, the dev notes, then the described params and returns.
export function describeItem({ natspec = "", returns = "" }: Item): string {
  const notice: string[] = [];
  const dev: string[] = [];
  const bullets: string[] = [];
  const names = returns.split(",");
  let returned = 0;
  // Every line of a NatSpec comment keeps the space after `///` and any alignment.
  for (const part of natspec.replace(/\n[ \t]+/g, "\n").split(/^(?=@\w)/m)) {
    const [, tag = "notice", body] = part.match(/^(?:@(\S+))?\s*([^]*?)\s*$/)!;
    const [, first = "", rest = ""] = body.match(/^(\S*)\s*([^]*)$/)!;
    const bullet = (label: string, text: string) => {
      if (text) bullets.push(`- ${label}: ${text.replace(/\s*\n\s*/g, " ")}`);
    };
    if (tag === "notice") notice.push(body);
    else if (tag === "dev") dev.push(body);
    else if (tag === "param") bullet(`\`${first.replace(/:$/, "")}\``, rest);
    else if (tag === "return") {
      const name = names[returned++];
      if (name && first === name) bullet(`Returns \`${name}\``, rest);
      else bullet("Returns", body);
    }
  }
  return [...notice, ...dev, bullets.join("\n")].filter(Boolean).join("\n\n");
}

const codeBlock = (code: string[]) =>
  `\`\`\`solidity\n${code.join(code.some((entry) => entry.includes("\n")) ? "\n\n" : "\n")}\n\`\`\``;

// Render the reference of one contract. `handwritten` maps a name to the slug of its own page.
export function renderContract(contract: Contract, handwritten: Map<string, string>): string {
  const of = (kind: Item["kind"]) => contract.items.filter((item) => item.kind === kind);
  const sections = groupBy(of("function"), ({ name }) => name).map(([name, overloads]) => {
    const parts = [`#### \`${name}\``];
    for (const [description, items] of groupBy(overloads, describeItem)) {
      parts.push(codeBlock(items.map(({ signature }) => signature)));
      if (description) parts.push(mdxSafe(description));
    }
    const page = handwritten.get(name);
    if (page && !unrelatedPages.includes(`${contract.name}.${name}`))
      parts.push(`See [\`${name}\`](/reference/forge-std/${page}) for examples.`);
    return parts.join("\n\n");
  });
  for (const [title, kind] of [
    ["Types", "type"],
    ["Errors", "error"],
  ] as const) {
    const code = of(kind).map(({ natspec, signature }) =>
      natspec ? `${natspec.replace(/^ ?/gm, "/// ")}\n${signature}` : signature,
    );
    if (code.length) sections.push(`#### ${title}\n\n${codeBlock(code)}`);
  }
  return sections.join("\n\n");
}

// Parse the generated regions of one page, rejecting malformed or nested markers.
export function parseRegions(text: string, file: string) {
  const regions = [...text.matchAll(beginPattern)].map((match) => {
    const where = `${file}:${text.slice(0, match.index).split("\n").length}`;
    const name = match[1].trim();
    if (!/^\w+$/.test(name)) throw new Error(`${where}: expected forge-std:begin <contract>`);
    const start = match.index + match[0].length;
    const end = text.indexOf(endMarker, start);
    if (end < 0 || text.slice(start, end).includes("forge-std:begin"))
      throw new Error(`${where}: forge-std region has no end marker`);
    return { name, start, end };
  });
  if (text.split(endMarker).length - 1 !== regions.length)
    throw new Error(`${file}: unmatched forge-std end marker`);
  return regions;
}

// Render every generated region without writing anything, and list contracts without one.
export function render(root: string, { source, contracts }: Snapshot) {
  const texts = new Map(
    readdirSync(join(root, pagesPath))
      .filter((file) => file.endsWith(".mdx"))
      .sort()
      .map((file) => [file, read(root, `${pagesPath}/${file}`)]),
  );
  const handwritten = new Map(
    [...texts].flatMap(([file, text]) => {
      const name = text.match(/^## `(\w+)`$/m)?.[1];
      return name ? [[name, file.replace(/\.mdx$/, "")] as const] : [];
    }),
  );
  const { version } = source;
  const release = `The generated function reference describes [forge-std v${version}](https://github.com/foundry-rs/forge-std/releases/tag/v${version}).`;
  const claimed = new Map<string, string>();
  const files = new Map<string, string>();
  for (const [file, text] of texts) {
    const path = `${pagesPath}/${file}`;
    let output = "";
    let cursor = 0;
    for (const { name, start, end } of parseRegions(text, path)) {
      const contract = contracts.find((contract) => contract.name === name);
      if (!contract && name !== versionRegion) throw new Error(`${path}: unknown contract ${name}`);
      const other = claimed.get(name);
      if (other) throw new Error(`${name} has two forge-std regions: ${other} and ${path}`);
      claimed.set(name, path);
      const body = contract ? renderContract(contract, handwritten) : release;
      output += `${text.slice(cursor, start)}\n\n${body}\n\n`;
      cursor = end;
    }
    if (cursor) files.set(path, output + text.slice(cursor));
  }
  const missing = contracts.map(({ name }) => name).filter((name) => !claimed.has(name));
  return { files, missing };
}

export function readSnapshot(root: string): Snapshot {
  const snapshot = JSON.parse(read(root, snapshotPath)) as Snapshot;
  if (
    snapshot.schemaVersion !== 1 ||
    snapshot.source?.repository !== "foundry-rs/forge-std" ||
    !/^[a-f0-9]{40}$/.test(snapshot.source.commit)
  )
    throw new Error(`${snapshotPath}: invalid snapshot`);
  return snapshot;
}

export type Options = { "forge-std"?: string; check?: boolean };

// Import (or with check, verify) the reference from a built forge-std checkout, or re-render the
// committed snapshot without one. Returns the changed files; throws when the book is stale or
// invalid.
export function run(root: string, options: Options): string[] {
  const checkout = options["forge-std"];
  const snapshot = checkout ? readForgeStd(resolve(checkout)) : readSnapshot(root);
  const { files, missing } = render(root, snapshot);
  if (missing.length) {
    const message = `contracts without a forge-std region: ${missing.join(", ")}`;
    if (options.check) throw new Error(message);
    console.warn(`warning: ${message}`);
  }
  files.set(snapshotPath, `${JSON.stringify(snapshot, null, 2)}\n`);
  const changed = [...files].filter(
    ([path, text]) => !existsSync(join(root, path)) || read(root, path) !== text,
  );
  if (options.check) {
    if (changed.length)
      throw new Error(
        `generated forge-std reference is stale; run import:forge-std:\n${changed.map(([path]) => path).join("\n")}`,
      );
  } else for (const [path, text] of changed) writeFileSync(join(root, path), text);
  return changed.map(([path]) => path);
}

export function main(
  args = process.argv.slice(2),
  root = resolve(import.meta.dirname, ".."),
): void {
  const { values } = parseArgs({
    args: args.filter((arg) => arg !== "--"),
    options: {
      "forge-std": { type: "string" },
      check: { type: "boolean" },
      help: { type: "boolean" },
    },
  });
  if (values.help) {
    console.log(
      "Usage: vp run import:forge-std -- [--forge-std <checkout>] [--check]\n\nImport the NatSpec of a forge-std checkout, built with `forge build src --ast`, into the\ngenerated regions of src/pages/reference/forge-std/. Without --forge-std, re-render the committed\nscripts/forge-std-reference.json snapshot offline. --check never writes files.",
    );
    return;
  }
  const changed = run(root, values);
  console.log(
    `${values.check ? "Checked" : "Imported"} forge-std reference; ${changed.length} changed files.`,
  );
}

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) main();
