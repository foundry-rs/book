import type { ArtifactFile, RunDocument, RunIndex } from '../types'
import {
  historyCutoff,
  historyMetrics,
  historyRanges,
  historySeries,
  validHistoryCursor,
  type HistoryRange,
} from '../historySeries'
import { benchmarkMetric } from '../benchmarkMetric'
import { artifactRefs, changedArtifacts, lineCounts } from './lineCounts'

const commits = [
  '9d8c7b6a5e4f32100123456789abcdef01234567',
  '8c7b6a5e4f32100123456789abcdef0123456789',
  '7b6a5e4f32100123456789abcdef0123456789ab',
]

const metrics = [
  {
    compileTime: 1.18,
    creationSize: 128,
    deployGas: 71_200,
    peakMemory: 5_480_000,
    runtimeGas: 18_430,
    runtimeSize: 96,
  },
  {
    compileTime: 1.11,
    creationSize: 126,
    deployGas: 70_820,
    peakMemory: 5_330_000,
    runtimeGas: 18_120,
    runtimeSize: 94,
  },
  {
    compileTime: 1.07,
    creationSize: 124,
    deployGas: 70_510,
    peakMemory: 5_210_000,
    runtimeGas: 17_960,
    runtimeSize: 92,
  },
]

const summaries = commits.map((commit, index) => ({
  benchmarkCount: 2,
  branch: 'main',
  commit,
  metrics: metrics[index],
  pr: null,
  timestamp: `2026-09-0${3 - index}T12:00:00.000Z`,
  title: `Dummy benchmark run ${3 - index}`,
}))

// Small synthetic compiler outputs exercise the viewer without GitHub artifacts.
const artifactContents = new Map<string, string>()
function artifactsFor(commit: string, revision: number) {
  return Object.fromEntries(
    ['demo::factorial', 'demo::fibonacci'].map((benchmark) => {
      const files: ArtifactFile[] = []
      for (const [index, path, language] of [
        [0, 'optimized.yul', 'yul'],
        [1, 'runtime.disasm', 'text'],
        [2, 'abi.json', 'json'],
      ] as const) {
        const storagePath = `${index}.json`
        const compilers = path === 'optimized.yul' ? ['solar', 'solc'] : ['solar', 'solc', 'solx']
        const outputs = compilers.map((compiler, compilerIndex) => {
          const constant = 40 + revision + compilerIndex * 3
          const contents =
            path === 'optimized.yul'
              ? `// Synthetic ${benchmark} output\nobject "Demo" {\n  code {\n    let result := add(calldataload(0), ${constant})\n    mstore(0, result)\n    return(0, 32)\n  }\n}\n`
              : path === 'runtime.disasm'
                ? `PUSH1 0x00 CALLDATALOAD PUSH1 0x${constant.toString(16)} ADD PUSH1 0x00 MSTORE PUSH1 0x20 PUSH1 0x00 RETURN`
                : JSON.stringify([
                    {
                      type: 'function',
                      name: benchmark.split('::')[1],
                      inputs: [{ name: 'n', type: 'uint256' }],
                      outputs: [{ name: '', type: 'uint256' }],
                      stateMutability: 'pure',
                    },
                  ])
          artifactContents.set(`${commit}/${benchmark}/${compiler}/${storagePath}`, contents)
          return contents
        })
        files.push({
          path,
          storagePath,
          language,
          label: path,
          bytes: new TextEncoder().encode(outputs[0]).length,
          compilers,
        })
      }
      return [benchmark, files]
    }),
  )
}

const documents = new Map<string, RunDocument>(
  summaries.map((summary, revision) => [
    summary.commit,
    {
      artifacts: artifactsFor(summary.commit, revision),
      branch: summary.branch,
      commit: summary.commit,
      pr: summary.pr,
      results: [
        {
          compilers: {
            solar: {
              bytecode_size: summary.metrics.creationSize ?? undefined,
              compile_time_seconds: summary.metrics.compileTime ?? undefined,
              deploy_gas: summary.metrics.deployGas ?? undefined,
              peak_rss_bytes: summary.metrics.peakMemory ?? undefined,
              runtime_size: summary.metrics.runtimeSize ?? undefined,
              status: 'ok',
              total_gas: summary.metrics.runtimeGas ?? undefined,
            },
          },
          description: 'A deterministic local benchmark fixture',
          suite: 'demo',
          test_id: 'demo::factorial',
        },
        {
          compilers: {
            solar: {
              bytecode_size: (summary.metrics.creationSize ?? 0) + 8,
              compile_time_seconds: (summary.metrics.compileTime ?? 0) + 0.12,
              deploy_gas: (summary.metrics.deployGas ?? 0) + 1_240,
              peak_rss_bytes: (summary.metrics.peakMemory ?? 0) + 280_000,
              runtime_size: (summary.metrics.runtimeSize ?? 0) + 6,
              status: 'ok',
              total_gas: (summary.metrics.runtimeGas ?? 0) + 410,
            },
          },
          description: 'A second deterministic local benchmark fixture',
          suite: 'demo',
          test_id: 'demo::fibonacci',
        },
      ],
      schemaVersion: 1,
      timestamp: summary.timestamp,
      title: summary.title,
    },
  ]),
)

// Synthetic reference metrics are only served in explicit demo mode, never imported.
for (const document of documents.values()) {
  for (const result of document.results) {
    for (const [compiler, label, factor] of [
      ['solc', 'solc 0.8.36', 1.1],
      ['solx', 'solx 0.1.8', 0.9],
    ] as const) {
      result.compilers[compiler] = {
        ...Object.fromEntries(
          Object.entries(result.compilers.solar).map(([key, value]) => [
            key,
            typeof value === 'number' ? value * factor : value,
          ]),
        ),
        status: 'ok',
        label,
      }
    }
  }
}

const updatedAt = '2026-09-03T12:00:00.000Z'

const index: RunIndex = {
  runs: summaries,
  schemaVersion: 1,
  updatedAt,
}

export function demoResponse(input: string) {
  const url = new URL(input, 'http://demo.local')
  const pathname = url.pathname
  if (pathname === '/api/health') return Response.json({ source: 'demo' })
  if (pathname === '/api/data/index.json') return Response.json(index)
  if (pathname === '/api/data/runs.json' || pathname === '/api/data/viewer.json') {
    const commits = url.searchParams.get('commits')?.split(',') ?? []
    if (!commits.length || commits.length > 2 || commits.some((sha) => !/^[0-9a-f]{40}$/.test(sha)))
      return Response.json({ error: 'Expected one or two full commit SHAs' }, { status: 400 })
    const runs = [...new Set(commits)].map((sha) => documents.get(sha))
    if (runs.some((run) => !run)) return Response.json({ error: 'Run not found' }, { status: 404 })
    return Response.json({
      runs: runs.map((run) => ({
        ...run,
        artifacts: pathname.endsWith('/viewer.json') ? run!.artifacts : {},
        ...(pathname.endsWith('/viewer.json')
          ? {
              artifactBenchmarks: Object.keys(run!.artifacts).filter(
                (benchmark) => run!.artifacts[benchmark].length,
              ),
            }
          : {}),
      })),
    })
  }
  if (pathname === '/api/data/history.json') {
    const metric = url.searchParams.get('metric') ?? 'total_gas'
    const benchmark = url.searchParams.get('benchmark')
    const range = url.searchParams.get('range') ?? '90d'
    const cursor = url.searchParams.get('cursor')
    if (
      !historyRanges.includes(range as HistoryRange) ||
      (cursor !== null && !validHistoryCursor(cursor)) ||
      !historyMetrics.includes(metric) ||
      (benchmark !== null && (!benchmark || benchmark.length > 256))
    )
      return Response.json({ error: 'Invalid history selection' }, { status: 400 })
    // The demo runs are a fixed snapshot, so ranges count back from its last update rather than
    // the wall clock, which would empty the default 90-day view once the snapshot ages.
    const cutoff = historyCutoff(range as HistoryRange, Date.parse(updatedAt))
    const [before, beforeCommit] = cursor?.split(',') ?? []
    return Response.json(
      historySeries(
        [...documents.values()]
          .filter(
            (run) =>
              (!cutoff || Date.parse(run.timestamp) >= Date.parse(cutoff)) &&
              (!before ||
                Date.parse(run.timestamp) < Date.parse(before) ||
                (Date.parse(run.timestamp) === Date.parse(before) && run.commit < beforeCommit)),
          )
          .flatMap(({ commit, timestamp, title, results }) => {
            const selected = results.filter(
              (result) => benchmark === null || result.test_id === benchmark,
            )
            return selected.length
              ? selected.map((result) => ({
                  commit,
                  timestamp,
                  title,
                  test_id: result.test_id,
                  value: benchmarkMetric(result, metric),
                }))
              : [{ commit, timestamp, title, test_id: '', value: null }]
          }),
      ),
    )
  }

  if (pathname === '/api/data/line-counts.json') {
    const commits = url.searchParams.get('commits')?.split(',') ?? []
    const compilers = url.searchParams.get('compilers')?.split(',') ?? []
    const benchmark = url.searchParams.get('benchmark') ?? ''
    const sides = commits.map((sha, index) => {
      const run = documents.get(sha)
      return (
        run &&
        artifactRefs(
          run.artifacts[benchmark] ?? [],
          compilers[index],
          (file) => `${sha}/${benchmark}/${compilers[index]}/${file.storagePath}`,
        )
      )
    })
    if (sides.length !== 2 || !sides[0] || !sides[1])
      return Response.json({ error: 'Run not found' }, { status: 404 })
    return Response.json(lineCounts(changedArtifacts(sides[0], sides[1]), artifactContents))
  }

  const match = /^\/api\/data\/runs\/([0-9a-f]{40})\/(run|artifacts)\.json$/.exec(pathname)
  if (match) {
    const run = documents.get(match[1])
    return run
      ? Response.json(match[2] === 'artifacts' ? run.artifacts : run)
      : Response.json({ error: 'Run not found' }, { status: 404 })
  }

  const artifact =
    /^\/api\/data\/runs\/([0-9a-f]{40})\/([^/]+)\/([^/]+)\/(\d+(?:\.(?:txt|json))?)$/.exec(pathname)
  if (artifact) {
    let benchmark: string
    try {
      benchmark = decodeURIComponent(artifact[2])
    } catch {
      return Response.json({ error: 'Invalid benchmark' }, { status: 400 })
    }
    const contents = artifactContents.get(
      `${artifact[1]}/${benchmark}/${artifact[3]}/${artifact[4].replace(/\.(?:txt|json)$/, '')}.json`,
    )
    return contents === undefined
      ? Response.json({ error: 'Artifact not found' }, { status: 404 })
      : new Response(contents, {
          headers: {
            'content-type': 'text/plain; charset=utf-8',
            'x-content-type-options': 'nosniff',
          },
        })
  }

  return null
}
