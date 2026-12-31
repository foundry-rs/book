import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { stripVTControlCharacters } from "node:util";

const snippets = resolve(import.meta.dirname, "../src/snippets");

type Node = { type: string; value?: string; children?: Node[] };

/**
 * Remark plugin that replaces `// [!include ~/snippets/<file>:<region>]` lines in code blocks and
 * removes terminal colors from them.
 *
 * Vocs does both only in the HTML pages, so the Markdown pages and `llms-full.txt` would show the
 * marker instead of the code. The includes can be removed here once Vocs expands them there as
 * well: https://github.com/wevm/vocs/issues/690
 */
export function remarkExpandSnippets(directory = snippets) {
  return (tree: Node) => {
    const nodes = [tree];
    for (const node of nodes) {
      if (node.type === "code" && node.value) node.value = expandSnippets(node.value, directory);
      nodes.push(...(node.children ?? []));
    }
  };
}

export function expandSnippets(code: string, directory = snippets) {
  const expanded = code.replace(
    /^\/\/ \[!include ~\/snippets\/([^\s:\]]+)(?::([^\s\]]+))?\]$/gm,
    (_, file: string, region?: string) => readSnippet(join(directory, file), region),
  );
  return stripVTControlCharacters(expanded);
}

function readSnippet(path: string, region?: string) {
  const lines: string[] = [];
  let found = !region;
  let inside = !region;
  for (const line of readFileSync(path, "utf8").trimEnd().split("\n")) {
    const marker = line.match(/\/\/ \[!(region|endregion) (.*)\]/);
    if (!marker) {
      if (inside) lines.push(line);
    } else if (marker[2] === region) {
      inside = marker[1] === "region";
      found = true;
    }
  }
  if (!found) throw new Error(`${path} has no region \`${region}\``);
  return lines.join("\n");
}
